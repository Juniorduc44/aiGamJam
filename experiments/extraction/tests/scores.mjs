import test from 'node:test'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {DatabaseSync} from 'node:sqlite'
import {Run} from '../src/stats.ts'
import {scoreFor} from '../src/scores.ts'
import {integrityHash} from '../src/validate_score.mjs'
import {createHandler,handle as protectedHandler} from '../server/handler.mjs'

// The persistence suite isolates the write path. Production verification has separate integration tests.
const testVerify=async(db,score)=>{
 if(db.raw.prepare('SELECT 1 FROM arcade_aliases WHERE name=?').get(score.name))return true
 const {nameHash}=await import('../server/passkeys.mjs')
 if(db.raw.prepare('SELECT 1 FROM reserved_names WHERE name_hash=?').get(await nameHash(score.name)))return true
 fixturePlayer(db,score.name)
 return true
}
const handle=createHandler(testVerify)
const origin='https://extraction-london.goofypond65536.chatgpt.site'
const timestamp='2027-01-02T11:28:00.000Z'
const migration=['0000_scores','0001_handles','0002_version_admin','0003_exact_aliases'].map(n=>readFileSync(new URL('../drizzle/'+n+'.sql',import.meta.url),'utf8')).join('\n')

// Use the actual migration and SQLite statements. Adapt only the D1 result shape.
function database(t,initial=migration){
 const db=new DatabaseSync(':memory:')
 t.after(()=>db.close())
 db.exec(initial)
 return {raw:db,async batch(stmts){
  db.exec('BEGIN');try{const results=[];for(const stmt of stmts)results.push(await stmt.run());db.exec('COMMIT');return results}catch(e){db.exec('ROLLBACK');throw e}
 },prepare(sql){
  const statement=db.prepare(sql)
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

function site(t){
 const env={DB:database(t)}
 const state={endpoint:'/submit',offline:false,posts:0,queued:false}
 for(const key of ['document','localStorage']){
  const prior=Object.getOwnPropertyDescriptor(globalThis,key)
  t.after(()=>{if(prior)Object.defineProperty(globalThis,key,prior);else delete globalThis[key]})
 }
 globalThis.document={querySelector:selector=>selector==='meta[name="score-api"]'&&state.endpoint?{content:state.endpoint}:null}
 t.mock.method(globalThis,'fetch',async (url,init)=>{
  if(state.offline)throw new TypeError('Offline')
  const request=new Request(new URL(url,origin),init)
  if(request.method==='POST'){
   request.headers.set('Origin',origin)
   state.posts++
   if(state.queued)return Response.json({stored:(await request.json()).integrityHash},{status:202})
  }
  return handle(request,env)
 })
 return state
}

// Each navigation gets fresh module maps. Supply the same storage to model
// refreshing one browser, or omit it to open another device on the same server.
async function client(store=new Map()){
 Object.defineProperty(globalThis,'localStorage',{configurable:true,value:{
  getItem:key=>store.get(key)??null,
  setItem:(key,value)=>store.set(key,value)
 }})
 return import('../src/scores.ts?browser='+crypto.randomUUID())
}

function stats(wave=1,kills=1,time=90){
 const run=new Run()
 for(let i=0;i<kills;i++){
  run.on({type:'attack',weapon:0})
  run.on({type:'hit',weapon:0,kill:true,crit:true,value:96})
 }
 for(let i=1;i<wave;i++)for(let j=0;j<3;j++)run.on({type:'extract'})
 return run.read({wave,kills,time,steps:30})
}

const post=score=>fetch(origin+'/submit',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({score})})
const list=async()=>(await fetch(origin+'/data/leaderboard.json')).json()

test('global saves survive independent browsers, deduplicate exact retries and rank by waves, kills, then fastest time',async t=>{
 site(t)
 const a=await client()
 const first=await a.scoreFor("  雨☔ 東京 한글 Алиса ليلى O'Neil e\u0301  ",stats(2,3,70),timestamp)
 assert.equal(first.name,"  雨☔ 東京 한글 Алиса ليلى O'Neil e\u0301  ")
 assert.equal(await a.submit(first,true),'Global')
 assert.equal(await a.submit(first,true),'Global')
 assert.deepEqual(await list(),[first])
 const b=await client()
 assert.deepEqual(await b.standings(),{entries:[{score:first,source:'Global'}],available:true})
 const fast=await b.scoreFor(first.name,stats(2,3,60),timestamp)
 const many=await b.scoreFor('Harbour',stats(2,4,150),timestamp)
 const top=await b.scoreFor('Fog',stats(3,0,300),timestamp)
 for(const entry of [top,fast,many])assert.equal(await b.submit(entry,true),'Global')
 const sorted=[top,many,fast]
 assert.deepEqual(await list(),sorted)
 assert.deepEqual((await b.standings()).entries,sorted.map(score=>({score,source:'Global'})))
})

test('one global position per exact alias; case and width variants are separate, published weaker runs are not local',async t=>{
 site(t)
 const a=await client()
 const first=await a.scoreFor('Player One',stats(1,3,70),timestamp)
 const lower=await a.scoreFor('Player One',stats(1,2,60),timestamp)
 const variant=await a.scoreFor('PLAYER   ONE',stats(1,1,60),timestamp)
 const best=await a.scoreFor('Ｐlayer one',stats(2,0,75),timestamp)
 for(const score of [first,lower,variant,best,first])assert.equal(await a.submit(score,true),'Global')
 assert.deepEqual(await list(),[best,first,variant])
 assert.deepEqual((await a.standings()).entries.map(e=>e.source),['Global','Global','Published','Global'])
 const visitor=await client()
 assert.deepEqual((await visitor.standings()).entries,[best,first,variant].map(score=>({score,source:'Global'})))
})

test('changed payloads, invalid counters with recomputed digests and inconsistent totals are rejected without writes',async t=>{
 site(t)
 const a=await client()
 const score=await a.scoreFor('Rain',stats(),timestamp)
 await assert.rejects(a.scoreFor('  ',stats(),timestamp))
 await assert.rejects(a.scoreFor('Rain',stats(1,11,60),timestamp),/horde/)
 await assert.rejects(a.scoreFor('Rain',stats(3,0,5),timestamp),/countdown/)
 await assert.rejects(a.scoreFor('A\u202eB',stats(),timestamp))
 const bad={...score,name:'Changed'}
 await assert.rejects(a.submit(bad,true))
 assert.equal((await post(bad)).ok,false)
 for(const patch of [{shotsHit:2},{stepsTaken:-1},{xpEarned:999999},{healsUsed:6},{kills:10},{extra:1}]){
  const invalid={...score,stats:{...score.stats,...patch}}
  invalid.integrityHash=await integrityHash(invalid)
  const r=await post(invalid)
  assert.ok(r.status>=400&&r.status<500)
 }
 assert.deepEqual(await list(),[])
 assert.deepEqual((await a.standings()).entries,[])
})

test('local-only scores stay private, survive reload and merge with global entries after connectivity returns',async t=>{
 const state=site(t),store=new Map()
 const a=await client(store)
 const local=await a.scoreFor('Private',stats(),timestamp)
 assert.equal(await a.submit(local,false),'Local')
 state.endpoint=''
 assert.equal(a.hasServer(),false)
 assert.equal(await a.submit(local,true),'Local')
 assert.equal(state.posts,0)
 state.endpoint='/submit'
 state.offline=true
 const waiting=await a.scoreFor('Waiting',stats(2),timestamp)
 assert.equal(await a.submit(waiting,true),'Local')
 const b=await client(store)
 assert.deepEqual(await b.standings(),{entries:[waiting,local].map(score=>({score,source:'Local'})),available:false})
 state.offline=false
 assert.deepEqual(await list(),[])
 assert.equal(await b.submit(waiting,true),'Global')
 assert.deepEqual((await b.standings()).entries,[{score:waiting,source:'Global'},{score:local,source:'Local'}])
 const visitor=await client()
 assert.deepEqual((await visitor.standings()).entries,[{score:waiting,source:'Global'}])
})

test('a browser with blocked storage keeps a session score and a queued relay response never claims a global save',async t=>{
 const state=site(t)
 state.queued=true
 const a=await client({get(){throw Error('blocked')},set(){throw Error('blocked')}})
 const score=await a.scoreFor('Solo',stats(),timestamp)
 assert.equal(await a.submit(score,true),'Session')
 assert.deepEqual((await a.standings()).entries,[{score,source:'Session'}])
 const b=await client()
 assert.deepEqual((await b.standings()).entries,[])
})

test('only newly persisted scores enqueue a mirror dispatch, without sending credentials back to the client',async t=>{
 const env={DB:database(t),GITHUB_TOKEN:'simulated-token'}
 const jobs=[],ctx={waitUntil:job=>jobs.push(job)}
 const score=await scoreFor('Moon',stats(),timestamp)
 const outbound=t.mock.method(globalThis,'fetch',async()=>new Response(null,{status:204}))
 for(let i=0;i<2;i++){
  const req=new Request(origin+'/submit',{method:'POST',headers:{'Content-Type':'application/json',Origin:origin},body:JSON.stringify({score})})
  const response=await handle(req,env,ctx)
  assert.deepEqual(await response.json(),{stored:score.integrityHash})
 }
 await Promise.all(jobs)
 assert.equal(outbound.mock.callCount(),1)
 const [url,init]=outbound.mock.calls[0].arguments
 assert.equal(new URL(url).hostname,'api.github.com')
 assert.equal(init.headers.Authorization,'Bearer '+env.GITHUB_TOKEN)
 assert.deepEqual(JSON.parse(init.body),{event_type:'submit_score',client_payload:{entry:score}})
})

test('real public routes require a fresh passkey and never inherit names from unsigned history',async t=>{
 const env={DB:database(t)},score=await scoreFor('Moon',stats(),timestamp)
 const post=(path,data,source=origin)=>protectedHandler(new Request(origin+path,{method:'POST',headers:{'Content-Type':'application/json',Origin:source},body:JSON.stringify(data)}),env)
 await env.DB.prepare('INSERT INTO scores (hash,payload,waves,kills,seconds,created) VALUES (?,?,?,?,?,?)').bind(score.integrityHash,JSON.stringify(score),1,1,90,1).run()
 assert.equal((await post('/challenge',score,'https://wrong.test')).status,403)
 const issued=await (await post('/challenge',score)).json()
 assert.equal(issued.kind,'register')
 assert.equal((await post('/submit',score)).status,400)
 assert.equal((await post('/submit',{score})).status,403)
 assert.equal((await post('/submit',{score,proof:{challenge:issued.options.challenge,response:{}}})).status,403)
 assert.deepEqual(await (await protectedHandler(new Request(origin+'/data/leaderboard.json'),env)).json(),[])
 assert.equal((await env.DB.prepare('SELECT count(*) AS n FROM players').first()).n,0)
 assert.equal((await env.DB.prepare('SELECT count(*) AS n FROM scores').first()).n,1)
})

test('independent categories use each player’s best eligible run, stable ties, and public rank lookup',async t=>{
 site(t)
 const a=await client()
 const highWave=await a.scoreFor('Alpha',stats(4,1,200),timestamp)
 const highKills=await a.scoreFor('Alpha',stats(2,9,80),timestamp)
 const competitor=await a.scoreFor('Beta',stats(2,4,100),timestamp)
 for(const entry of [highWave,highKills,competitor])assert.equal(await a.submit(entry,true),'Global')
 const read=async path=>(await fetch(origin+path)).json()
 const kills=await read('/data/category.json?metric=kills')
 assert.deepEqual(kills.map(r=>[r.score.name,r.value,r.rank]),[['Alpha',9,1],['Beta',4,2]])
 const waves=await read('/data/category.json?metric=wavesLasted')
 assert.equal(waves[0].score.integrityHash,highWave.integrityHash)
 const personal=await read('/data/ranks.json?name=Alpha')
 assert.deepEqual(personal.kills,{value:9,rank:1})
 assert.deepEqual(personal.wavesLasted,{value:4,rank:1})
 assert.equal(personal.accuracyPct,null) // fewer than ten firearm shots
 assert.deepEqual(await read('/data/category.json?metric=accuracyPct'),[])
 assert.equal((await fetch(origin+'/data/category.json?metric=invalid')).status,400)
})

test('account challenge does not create a score or reserve a name, account confirmation stays separate',async t=>{
 const env={DB:database(t)}
 const ask=(path,body,handler=protectedHandler)=>handler(new Request(origin+path,{method:'POST',headers:{Origin:origin,'Content-Type':'application/json'},body:JSON.stringify(body)}),env)
 const challenge=await ask('/account/challenge',{name:'Unclaimed'})
 assert.equal(challenge.status,200)
 const {kind,options}=await challenge.json()
 assert.equal(kind,'register')
 assert.equal(await env.DB.prepare('SELECT COUNT(*) AS n FROM players').first('n'),0)
 const record=await env.DB.prepare('SELECT score_hash FROM challenges WHERE nonce=?').bind(options.challenge).first()
 assert.equal(record.score_hash,'account:Unclaimed')
 assert.equal((await ask('/account/confirm',{name:'Unclaimed',proof:{challenge:options.challenge,response:{}}})).status,403)
 assert.equal((await ask('/account/challenge',{name:'\ninvalid'})).status,400)
 const verified=await ask('/account/confirm',{name:'Name',proof:{}},handle)
 assert.deepEqual(await verified.json(),{name:'Name',confirmed:true})
 assert.equal(await env.DB.prepare('SELECT COUNT(*) AS n FROM scores').first('n'),0)
})

const ownerToken='fixture_admin_token_not_a_production_secret_1234'
function adminCall(env,body,token=ownerToken){
 return protectedHandler(new Request(origin+'/admin/records',{method:'POST',headers:{Authorization:'Bearer '+token,'Content-Type':'application/json'},body:JSON.stringify(body)}),env)
}
function fixturePlayer(db,name){
 db.raw.prepare('INSERT INTO players(player_key,user_id,credential,public_key,counter) VALUES (?,?,?,?,?)').run(name,'id-'+name,'key-'+name,'fixture',0)
 if(db.raw.prepare("SELECT 1 FROM sqlite_master WHERE name='arcade_aliases'").get())db.raw.prepare('INSERT INTO arcade_aliases(alias_id,name,user_id) VALUES (?,?,?)').run('alias-'+name,name,'id-'+name)
}
function directSubmit(env,score,version,handler=handle){
 const headers={'Origin':origin,'Content-Type':'application/json'}
 if(version)headers['X-Extraction-Version']=version
 return handler(new Request(origin+'/submit',{method:'POST',headers,body:JSON.stringify({score})}),env)
}

test('additive migration preserves historical bytes and credentials; old writes still work and versioned writes persist metadata',async t=>{
 const old=['0000_scores','0001_handles'].map(n=>readFileSync(new URL('../drizzle/'+n+'.sql',import.meta.url),'utf8')).join('\n')
 const db=database(t,old),env={DB:db}
 const before=await scoreFor('Legacy',stats(1,1),timestamp)
 fixturePlayer(db,'legacy')
 db.raw.prepare('INSERT INTO scores(hash,payload,waves,kills,seconds,created,player_key) VALUES (?,?,?,?,?,?,?)').run(before.integrityHash,JSON.stringify(before),1,1,90,1,'legacy')
 const player=db.raw.prepare('SELECT * FROM players').get()
 for(const file of ['0002_version_admin','0003_exact_aliases'])db.raw.exec(readFileSync(new URL('../drizzle/'+file+'.sql',import.meta.url),'utf8'))
 assert.deepEqual(db.raw.prepare('SELECT * FROM players').get(),player)
 assert.equal(db.raw.prepare('SELECT payload FROM scores').get().payload,JSON.stringify(before))
 assert.equal(db.raw.prepare('SELECT game_version FROM scores').get().game_version,null)
 const newScore=await scoreFor('New',stats(15,600,200),timestamp)
 assert.equal((await directSubmit(env,newScore,null)).status,400) // beyond legacy maximum
 assert.equal((await directSubmit(env,newScore,'unknown')).status,400)
 assert.equal((await directSubmit(env,newScore,'5')).status,200)
 const oldScore=await scoreFor('Old write',stats(2,5,90),timestamp)
 assert.equal((await directSubmit(env,oldScore,null)).status,200)
 assert.equal(db.raw.prepare('SELECT game_version FROM scores WHERE hash=?').get(newScore.integrityHash).game_version,'5')
 assert.equal(db.raw.prepare('SELECT game_version FROM scores WHERE hash=?').get(oldScore.integrityHash).game_version,null)
 const feed=await protectedHandler(new Request(origin+'/data/leaderboard.json'),env)
 const entries=await feed.json()
 assert.equal(entries.length,3);assert.equal(entries[0].integrityHash,newScore.integrityHash)
 // A prior worker's original INSERT and SELECT shapes still work after migration.
 const rollback=await scoreFor(before.name,stats(1,0,1),timestamp)
 db.raw.prepare('INSERT INTO scores(hash,payload,waves,kills,seconds,created,player_key) VALUES (?,?,?,?,?,?,?)').run(rollback.integrityHash,JSON.stringify(rollback),1,0,1,1,'legacy')
 assert.ok(db.raw.prepare('SELECT alias_id FROM scores WHERE hash=?').get(rollback.integrityHash).alias_id)
 assert.equal(db.raw.prepare('SELECT game_version FROM scores WHERE hash=?').get(rollback.integrityHash).game_version,null)
})

test('owner-only reset and delete require exact confirmation and leave auditable, atomic state',async t=>{
 const db=database(t),env={DB:db,EXTRACTION_ADMIN_TOKEN:ownerToken}
 fixturePlayer(db,'alpha');fixturePlayer(db,'beta')
 for(const name of ['alpha','beta'])assert.equal((await directSubmit(env,await scoreFor(name,stats(1,2),timestamp),'5')).status,200)
 const n=table=>db.raw.prepare('SELECT COUNT(*) AS n FROM '+table).get().n
 assert.equal((await adminCall(env,{action:'reset_all_scores',confirm:'RESET ALL SCORES'},'wrong')).status,403)
 assert.equal((await adminCall({DB:db},{action:'reset_all_scores',confirm:'RESET ALL SCORES'})).status,403)
 assert.equal((await adminCall(env,{action:'reset_all_scores',confirm:'yes'})).status,400)
 assert.equal(n('scores'),2);assert.equal(n('admin_audit'),0)
 const reset=await adminCall(env,{action:'reset_player_scores',name:'alpha',confirm:'RESET SCORES alpha'})
 assert.equal(reset.status,200);assert.equal((await reset.json()).scoresRemoved,1)
 assert.equal(n('players'),2);assert.equal(n('scores'),1);assert.equal(n('admin_audit'),1)
 const all=await adminCall(env,{action:'reset_all_scores',confirm:'RESET ALL SCORES'})
 assert.equal(all.status,200);assert.equal(n('scores'),0);assert.equal(n('players'),2)
 assert.equal((await directSubmit(env,await scoreFor('alpha',stats(1,2,100),timestamp),'5')).status,200)
 const del=await adminCall(env,{action:'delete_account',name:'alpha',confirm:'DELETE ACCOUNT alpha'})
 assert.equal(del.status,200);assert.equal(n('players'),1);assert.equal(n('scores'),0);assert.equal(n('reserved_names'),1);assert.equal(n('admin_audit'),3)
 assert.equal(db.raw.prepare('SELECT player_key FROM players').get().player_key,'beta')
 assert.equal((await directSubmit(env,await scoreFor('alpha',stats(1,3),timestamp),'5')).status,409)
 const challenge=new Request(origin+'/account/challenge',{method:'POST',headers:{Origin:origin,'Content-Type':'application/json'},body:JSON.stringify({name:'alpha'})})
 assert.notEqual((await protectedHandler(challenge,env)).status,200)
})

test('admin audit failure rolls back deletions, reset epochs prevent previously verified writes from resurrecting scores',async t=>{
 const db=database(t),env={DB:db,EXTRACTION_ADMIN_TOKEN:ownerToken}
 fixturePlayer(db,'alpha')
 const score=await scoreFor('alpha',stats(1,2),timestamp)
 assert.equal((await directSubmit(env,score,'5')).status,200)
 db.raw.exec("CREATE TRIGGER audit_failure BEFORE INSERT ON admin_audit BEGIN SELECT RAISE(ABORT,'fixture'); END")
 const reset={action:'reset_all_scores',confirm:'RESET ALL SCORES'}
 assert.equal((await adminCall(env,reset)).status,503)
 assert.equal(db.raw.prepare('SELECT COUNT(*) AS n FROM scores').get().n,1)
 db.raw.exec('DROP TRIGGER audit_failure')
 const raced=createHandler(async()=>{assert.equal((await adminCall(env,reset)).status,200);return true})
 assert.equal((await directSubmit(env,await scoreFor('alpha',stats(1,3),timestamp),'5',raced)).status,409)
 assert.equal(db.raw.prepare('SELECT COUNT(*) AS n FROM scores').get().n,0)
})

test('migration splits an actual legacy pattern without losing hashes, scores, or account ownership; stale worker writes are fenced',async t=>{
 const db=database(t,['0000_scores','0001_handles','0002_version_admin'].map(n=>readFileSync(new URL('../drizzle/'+n+'.sql',import.meta.url),'utf8')).join('\n')),env={DB:db}
 fixturePlayer(db,'duukasmash')
 const entries=[
  await scoreFor('DuukaSmash',stats(3,37,1024),timestamp),
  await scoreFor('DuukaSmash',stats(1,2,11),timestamp),
  await scoreFor('Duukasmash',stats(1,4,12),timestamp)
 ]
 const legacyInsert=db.raw.prepare('INSERT INTO scores(hash,payload,waves,kills,seconds,created,player_key) VALUES (?,?,?,?,?,?,?)')
 for(const [i,s] of entries.entries())legacyInsert.run(s.integrityHash,JSON.stringify(s),s.wavesLasted,s.kills,s.totalTimeSeconds,i,'duukasmash')
 const before=db.raw.prepare('SELECT * FROM players').get()
 db.raw.exec('BEGIN');db.raw.exec(readFileSync(new URL('../drizzle/0003_exact_aliases.sql',import.meta.url),'utf8'));db.raw.exec('COMMIT')
 assert.deepEqual(db.raw.prepare('SELECT * FROM players').get(),before)
 const get=async path=>(await protectedHandler(new Request(origin+path),env)).json()
 assert.deepEqual(await get('/data/leaderboard.json'),[entries[0],entries[2]])
 const ranks=await get('/data/category.json?metric=kills')
 assert.deepEqual(ranks.map(r=>[r.score.name,r.rank,r.value]),[['DuukaSmash',1,37],['Duukasmash',2,4]])
 assert.deepEqual((await get('/data/run-status.json?name=DuukaSmash')).sort(),entries.slice(0,2).map(e=>e.integrityHash).sort())
 assert.equal((await get('/data/ranks.json?name=Duukasmash')).kills.value,4)
 assert.equal((await get('/data/ranks.json?name=DUUKASMASH')).kills,null)
 const stale=await scoreFor('DuukaSmash',stats(1,1,15),timestamp)
 legacyInsert.run(stale.integrityHash,JSON.stringify(stale),1,1,15,9,'duukasmash')
 assert.ok(db.raw.prepare('SELECT alias_id FROM scores WHERE hash=?').get(stale.integrityHash).alias_id)
 fixturePlayer(db,'other')
 const conflict=await scoreFor('DuukaSmash',stats(1,1,16),timestamp)
 assert.throws(()=>legacyInsert.run(conflict.integrityHash,JSON.stringify(conflict),1,1,16,10,'other'),/no matching exact-name owner/)
 assert.equal(db.raw.prepare('SELECT COUNT(*) AS n FROM scores').get().n,4)
})

test('owner deletion targets one exact alias, preserves siblings sharing the account, and does not coalesce case variants',async t=>{
 const db=database(t),env={DB:db,EXTRACTION_ADMIN_TOKEN:ownerToken}
 fixturePlayer(db,'Exact')
 db.raw.prepare('INSERT INTO arcade_aliases(alias_id,name,user_id) VALUES (?,?,?)').run('sibling','exact','id-Exact')
 for(const name of ['Exact','exact'])assert.equal((await directSubmit(env,await scoreFor(name,stats(1,2),timestamp),'5')).status,200)
 assert.equal((await adminCall(env,{action:'delete_account',name:'EXACT',confirm:'DELETE ACCOUNT EXACT'})).status,404)
 assert.equal((await adminCall(env,{action:'delete_account',name:'Exact',confirm:'DELETE ACCOUNT Exact'})).status,200)
 assert.equal(db.raw.prepare('SELECT COUNT(*) AS n FROM players').get().n,1)
 assert.equal(db.raw.prepare('SELECT name FROM arcade_aliases').get().name,'exact')
 assert.equal(db.raw.prepare('SELECT COUNT(*) AS n FROM scores').get().n,1)
 assert.equal((await directSubmit(env,await scoreFor('exact',stats(1,3),timestamp),'5')).status,200)
 assert.equal((await directSubmit(env,await scoreFor('Exact',stats(1,3),timestamp),'5')).status,409)
})
