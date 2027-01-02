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
 return {prepare(query){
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

test('two devices racing to reserve the same handle keep one owner across case and width variants',{timeout:30000},async t=>{
 const firstDevice=await virtualDevice(t)
 if(!firstDevice)return
 const secondDevice=await virtualDevice(t)
 const db=database(t),owner=await score('Night 雨'),variant=await score('ＮＩＧＨＴ 雨')
 // Both registration prompts opened while the handle was still free.
 const a=await options(db,owner),b=await options(db,variant)
 assert.equal(a.kind,'register')
 assert.equal(b.kind,'register')
 const [first,second]=await Promise.all([firstDevice(a),secondDevice(b)])
 assert.notEqual(first.response.id,second.response.id)
 assert.equal(await authorize(db,owner,first),true)
 await assert.rejects(authorize(db,variant,second),/UNIQUE constraint failed: players.player_key|Name unavailable/)
 assert.equal(await db.prepare('SELECT COUNT(*) AS count FROM players').first('count'),1)
 const alias=await score('nIgHt 雨',47)
 for(const entry of [owner,alias,variant]){
  const retry=await options(db,entry)
  assert.equal(retry.kind,'authenticate')
  assert.deepEqual(retry.options.allowCredentials.map(c=>c.id),[first.response.id])
 }
 // A real assertion for the other test handle cannot authorize this run.
 const other=await score('Day 雨')
 assert.equal(await authorize(db,other,await secondDevice(await options(db,other))),true)
 const otherProof=await secondDevice(await options(db,other))
 const request=await options(db,alias)
 await assert.rejects(authorize(db,alias,{
  challenge:request.options.challenge,response:otherProof.response
 }),/Wrong player/)
 assert.equal(await authorize(db,alias,await firstDevice(await options(db,alias))),true)
})
