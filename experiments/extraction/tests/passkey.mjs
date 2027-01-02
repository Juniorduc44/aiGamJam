import test from 'node:test'
import assert from 'node:assert/strict'
import {readdirSync,readFileSync,existsSync} from 'node:fs'
import {createRequire} from 'node:module'
import {dirname,resolve} from 'node:path'
import {DatabaseSync} from 'node:sqlite'
import {Run} from '../src/stats.ts'
import {scoreFor} from '../src/scores.ts'
import {options,authorize} from '../server/passkeys.mjs'

const rpId='extraction-london.goofypond65536.chatgpt.site'
const migrations=new URL('../drizzle/',import.meta.url)
const score=(name='Fixture 雨',time=30)=>scoreFor(name,new Run().read({wave:1,steps:0,kills:0,time}),'2027-01-02T10:00:00.000Z')

function database(t){
 const sql=new DatabaseSync(':memory:')
 t.after(()=>sql.close())
 for(const file of readdirSync(migrations).filter(f=>f.endsWith('.sql')).sort()){
  sql.exec(readFileSync(new URL(file,migrations),'utf8'))
 }
 return {raw:sql,async batch(stmts){
  sql.exec('BEGIN');try{const results=[];for(const stmt of stmts)results.push(await stmt.run());sql.exec('COMMIT');return results}catch(e){sql.exec('ROLLBACK');throw e}
 },prepare(query){
  const statement=sql.prepare(query)
  const bind=(...args)=>({
   bind,
   async run(){return {success:true,meta:{changes:statement.run(...args).changes}}},
   async all(){return {success:true,results:statement.all(...args)}},
   async first(key){
    const row=statement.get(...args)
    return row?(key?row[key]:row):null
   }
  })
  return bind()
 }}
}

test('new handles get fresh registration options without reserving a name on cancellation',async t=>{
 const db=database(t),entry=await score()
 const first=await options(db,entry)
 assert.equal(first.kind,'register')
 assert.equal(first.options.rp.id,rpId)
 assert.equal(first.options.user.name,entry.name)
 assert.equal(first.options.authenticatorSelection.userVerification,'required')
 assert.match(first.options.challenge,/^[a-zA-Z0-9_-]+$/)
 assert.ok(first.options.pubKeyCredParams.some(p=>p.type==='public-key'))
 await assert.rejects(authorize(db,entry,undefined),/Passkey required/)
 await assert.rejects(authorize(db,entry,{challenge:first.options.challenge,response:null}))
 assert.equal(await db.prepare('SELECT nonce FROM challenges WHERE nonce=?').bind(first.options.challenge).first(),null)
 assert.equal(await db.prepare('SELECT COUNT(*) AS count FROM players').first('count'),0)
 const retry=await options(db,entry)
 assert.equal(retry.kind,'register')
 assert.notEqual(retry.options.challenge,first.options.challenge)
})

test('SQLite tracks the challenge against the run and reclaims expired requests',async t=>{
 const db=database(t),entry=await score()
 const {options:{challenge}}=await options(db,entry)
 const pending=()=>db.prepare('SELECT * FROM challenges WHERE nonce=?').bind(challenge).first()
 const row=await pending()
 assert.equal(row.score_hash,entry.integrityHash)
 assert.equal(row.kind,'register')
 assert.ok(row.deadline>Date.now())
 t.mock.method(Date,'now',()=>row.deadline+1000)
 await options(db,entry)
 assert.equal(await pending(),null)
})

// Playwright is an optional local test dependency. No network requests, saved
// browser profile, or physical security key is used by this fixture.
async function virtualDevice(t){
 const require=createRequire(import.meta.url)
 let chromium
 try{({chromium}=require('playwright'))}
 catch(e){if(e.code!=='MODULE_NOT_FOUND')throw e}
 const executablePath=process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH||chromium?.executablePath()
 if(!chromium||!executablePath||!existsSync(executablePath)){
  t.skip('Offline WebAuthn interop needs Playwright and Chromium')
  return
 }
 const browser=await chromium.launch({executablePath})
 t.after(()=>browser.close())
 const context=await browser.newContext({offline:true,serviceWorkers:'block'})
 const location='https://'+rpId+'/'
 await context.route('**/*',route=>route.request().url()===location
  ?route.fulfill({contentType:'text/html',body:'<!doctype html><title>Offline passkey fixture</title>'})
  :route.abort())
 const page=await context.newPage()
 await page.goto(location)
 const lib=dirname(require.resolve('@simplewebauthn/browser'))
 await page.addScriptTag({path:resolve(lib,'../dist/bundle/index.umd.min.js')})
 const session=await context.newCDPSession(page)
 await session.send('WebAuthn.enable')
 await session.send('WebAuthn.addVirtualAuthenticator',{options:{
  protocol:'ctap2',transport:'internal',hasResidentKey:true,hasUserVerification:true,
  isUserVerified:true,automaticPresenceSimulation:true
 }})
 return async ({kind,options})=>{
  const response=await page.evaluate(({kind,optionsJSON})=>{
   const api=window.SimpleWebAuthnBrowser
   return kind==='register'?api.startRegistration({optionsJSON}):api.startAuthentication({optionsJSON})
  },{kind,optionsJSON:options})
  return {challenge:options.challenge,response}
 }
}

test('offline WebAuthn enrollment and sign-in protect the handle and reject reused or expired confirmations',{timeout:30000},async t=>{
 const device=await virtualDevice(t)
 if(!device)return
 const db=database(t),first=await score()
 const enrollment=await device(await options(db,first))
 assert.equal(await authorize(db,first,enrollment),true)
 await assert.rejects(authorize(db,first,enrollment))
 const next=await score(first.name,74),login=await options(db,next)
 assert.equal(login.kind,'authenticate')
 assert.equal(login.options.rpId,rpId)
 assert.equal(login.options.userVerification,'required')
 const confirmation=await device(login)
 assert.equal(await authorize(db,next,confirmation),true)
 await assert.rejects(authorize(db,next,confirmation))
 const changed=await score(first.name,75)
 await assert.rejects(authorize(db,changed,await device(await options(db,next))))
 const other=await score('Another Fixture',74)
 await assert.rejects(authorize(db,other,await device(await options(db,next))))
 assert.equal((await options(db,other)).kind,'register')
 const stale=await device(await options(db,next))
 const later=Date.now()+3600_000
 t.mock.method(Date,'now',()=>later)
 await assert.rejects(authorize(db,next,stale))
})

test('two devices racing to reserve an exact handle keep one owner while case and width variants are separate',{timeout:30000},async t=>{
 const firstDevice=await virtualDevice(t)
 if(!firstDevice)return
 const secondDevice=await virtualDevice(t)
 const db=database(t),owner=await score('Night 雨'),variant=await score('ＮＩＧＨＴ 雨')
 // Both registration prompts opened while the handle was still free.
 const a=await options(db,owner),b=await options(db,owner)
 assert.equal(a.kind,'register')
 assert.equal(b.kind,'register')
 const [first,second]=await Promise.all([firstDevice(a),secondDevice(b)])
 assert.notEqual(first.response.id,second.response.id)
 assert.equal(await authorize(db,owner,first),true)
 await assert.rejects(authorize(db,owner,second),/UNIQUE constraint|Name unavailable/)
 assert.equal(await db.prepare('SELECT COUNT(*) AS count FROM players').first('count'),1)
 const alias=await score('nIgHt 雨',47)
 assert.equal((await options(db,variant)).kind,'register')
 const link=await options(db,alias,owner.name)
 assert.equal(link.kind,'link')
 assert.equal(await authorize(db,alias,await firstDevice(link)),true)
 for(const entry of [owner,alias]){
  const retry=await options(db,entry)
  assert.equal(retry.kind,'authenticate')
  assert.deepEqual(retry.options.allowCredentials.map(c=>c.id),[first.response.id])
 }
 // A distinct spelling can instead be claimed by another account.
 assert.equal(await authorize(db,variant,await secondDevice(await options(db,variant))),true)
 const otherProof=await secondDevice(await options(db,variant))
 const request=await options(db,alias)
 await assert.rejects(authorize(db,alias,{challenge:request.options.challenge,response:otherProof.response}),/Wrong player/)
 assert.equal(await authorize(db,alias,await firstDevice(await options(db,alias))),true)
})

// Disposable software authenticator: real ES256 keypairs and signatures,
// no browser, no physical device, no credentials from the user or production.
// The production SimpleWebAuthn verifiers execute without mocks.
import {generateKeyPairSync,randomBytes,createHash,sign} from 'node:crypto'
import {isoCBOR} from '@simplewebauthn/server/helpers'
function softwareDevice(){
 const {publicKey,privateKey}=generateKeyPairSync('ec',{namedCurve:'prime256v1'})
 const jwk=publicKey.export({format:'jwk'}),credential=randomBytes(32)
 const id=credential.toString('base64url')
 const cose=isoCBOR.encode(new Map([[1,2],[3,-7],[-1,1],[-2,new Uint8Array(Buffer.from(jwk.x,'base64url'))],[-3,new Uint8Array(Buffer.from(jwk.y,'base64url'))]]))
 const digest=bytes=>createHash('sha256').update(bytes).digest()
 let counter=0,userId
 const base=(flags,count)=>{const n=Buffer.alloc(4);n.writeUInt32BE(count);return Buffer.concat([digest(rpId),Buffer.from([flags]),n])}
 const b64=bytes=>Buffer.from(bytes).toString('base64url')
 const proof=({kind,options},flags=5)=>{
  const register=kind==='register',client=Buffer.from(JSON.stringify({type:register?'webauthn.create':'webauthn.get',challenge:options.challenge,origin:'https://'+rpId,crossOrigin:false}))
  const response={id,rawId:id,type:'public-key',clientExtensionResults:{},response:{clientDataJSON:b64(client)}}
  if(register){
   userId=options.user.id
   const len=Buffer.alloc(2);len.writeUInt16BE(credential.length)
   const auth=Buffer.concat([base(flags|64,0),Buffer.alloc(16),len,credential,cose])
   response.response.attestationObject=b64(isoCBOR.encode(new Map([['fmt','none'],['attStmt',new Map()],['authData',new Uint8Array(auth)]])))
  }else{
   const auth=base(flags,++counter)
   response.response.authenticatorData=b64(auth);response.response.signature=b64(sign('sha256',Buffer.concat([auth,digest(client)]),privateKey))
   if(userId)response.response.userHandle=userId
  }
  return {challenge:options.challenge,response}
 }
 return {proof,id,cose}
}

test('real cryptographic WebAuthn verification links exact Unicode aliases to one private key, rejects other keys and replay',async t=>{
 const db=database(t),a=softwareDevice(),b=softwareDevice(),first=await score('DuukaSmash')
 assert.equal(await authorize(db,first,a.proof(await options(db,first))),true)
 const aliases=['Duukasmash','DUUKASMASH','ＤｕｕｋａＳｍａｓｈ','東京/夜✦','서울_玩家','العَرَبِيَّة','ไทย\u200b玩家','नमस्ते','e\u0301','é','👩🏽‍🚀 & <nerd>','a ',' a','a']
 for(const name of aliases){
  const entry=await score(name)
  const link=await options(db,entry,first.name)
  assert.equal(link.kind,'link');assert.equal(link.options.allowCredentials[0].id,a.id)
  const proof=a.proof(link)
  assert.equal(await authorize(db,entry,proof),true)
  await assert.rejects(authorize(db,entry,proof),/Invalid confirmation/)
  const next=await options(db,entry)
  assert.equal(next.kind,'authenticate');assert.equal(next.options.allowCredentials[0].id,a.id)
  assert.equal(await authorize(db,entry,a.proof(next)),true)
 }
 assert.equal(db.raw.prepare('SELECT COUNT(*) AS n FROM players').get().n,1)
 assert.equal(db.raw.prepare('SELECT COUNT(*) AS n FROM arcade_aliases').get().n,aliases.length+1)
 assert.equal(db.raw.prepare('SELECT COUNT(DISTINCT alias_id) AS n FROM arcade_aliases').get().n,aliases.length+1)
 const other=await score('duukasmash')
 assert.equal(await authorize(db,other,b.proof(await options(db,other))),true)
 await assert.rejects(options(db,first,other.name),/does not own/)
 await assert.rejects(authorize(db,first,b.proof(await options(db,first))),/Wrong player/)
 // A valid signature without the UV flag is still rejected.
 await assert.rejects(authorize(db,first,a.proof(await options(db,first),1)),/user verifi/i)
 const contested=await score('🧪race')
 const ca=await options(db,contested,first.name),cb=await options(db,contested,other.name)
 assert.equal(await authorize(db,contested,a.proof(ca)),true)
 await assert.rejects(authorize(db,contested,b.proof(cb)),/UNIQUE constraint|Name unavailable/)
 assert.equal((await options(db,contested)).options.allowCredentials[0].id,a.id)
 const exact=await score('e\u0301',42),different=await score('é',42)
 await assert.rejects(authorize(db,different,a.proof(await options(db,exact))),/Invalid confirmation/)
})

test('exact alias migration preserves three authenticated historical runs and the old credential; unsigned names stay unclaimed',async t=>{
 const sql=new DatabaseSync(':memory:');t.after(()=>sql.close())
 for(const file of ['0000_scores','0001_handles','0002_version_admin'])sql.exec(readFileSync(new URL('../drizzle/'+file+'.sql',import.meta.url),'utf8'))
 const a=softwareDevice(),userId=randomBytes(32).toString('base64url')
 sql.prepare('INSERT INTO players(player_key,user_id,credential,public_key,counter) VALUES (?,?,?,?,?)').run('duukasmash',userId,a.id,Buffer.from(a.cose).toString('base64url'),0)
 const player=sql.prepare('SELECT * FROM players').get(),old=[
  await score('DuukaSmash',1024),await score('DuukaSmash',11),await score('Duukasmash',12),await score('Unsigned',10)
 ]
 const insert=sql.prepare('INSERT INTO scores(hash,payload,waves,kills,seconds,created,player_key) VALUES (?,?,?,?,?,?,?)')
 old.forEach((r,i)=>insert.run(r.integrityHash,JSON.stringify(r),r.wavesLasted,r.kills,r.totalTimeSeconds,i,i===3?null:'duukasmash'))
 sql.exec('BEGIN');sql.exec(readFileSync(new URL('../drizzle/0003_exact_aliases.sql',import.meta.url),'utf8'));sql.exec('COMMIT')
 assert.deepEqual(sql.prepare('SELECT * FROM players').get(),player)
 const rows=sql.prepare('SELECT hash,payload,player_key,alias_id FROM scores ORDER BY created').all()
 assert.deepEqual(rows.map(r=>r.payload),old.map(r=>JSON.stringify(r)))
 assert.deepEqual(rows.map(r=>r.hash),old.map(r=>r.integrityHash))
 assert.equal(rows[0].alias_id,rows[1].alias_id);assert.notEqual(rows[0].alias_id,rows[2].alias_id);assert.equal(rows[3].alias_id,null)
 assert.deepEqual(sql.prepare('SELECT name FROM arcade_aliases ORDER BY name COLLATE BINARY').all().map(r=>r.name),['DuukaSmash','Duukasmash'])
 const db={prepare(query){const s=sql.prepare(query),bind=(...args)=>({bind,async first(){return s.get(...args)},async run(){return {success:true,meta:{changes:s.run(...args).changes}}}});return bind()}}
 for(const name of ['DuukaSmash','Duukasmash']){
  const entry=await score(name,90),request=await options(db,entry)
  assert.equal(request.kind,'authenticate');assert.equal(request.options.allowCredentials[0].id,a.id)
  assert.equal(await authorize(db,entry,a.proof(request)),true)
 }
 assert.equal((await options(db,await score('Unsigned'))).kind,'register')
})
