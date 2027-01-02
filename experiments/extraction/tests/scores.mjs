import test from 'node:test'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {DatabaseSync} from 'node:sqlite'
import {Run} from '../src/stats.ts'
import {scoreFor} from '../src/scores.ts'
import {integrityHash} from '../src/validate_score.mjs'
import {createHandler,handle as protectedHandler} from '../server/handler.mjs'

// The persistence suite isolates the write path. Production verification has separate integration tests.
const handle=createHandler(async()=>true)
const origin='https://extraction-london.goofypond65536.chatgpt.site'
const timestamp='2027-01-02T11:28:00.000Z'
const migration=['0000_scores','0001_handles'].map(n=>readFileSync(new URL('../drizzle/'+n+'.sql',import.meta.url),'utf8')).join('\n')

// Use the actual migration and SQLite statements. Adapt only the D1 result shape.
function database(t){
 const db=new DatabaseSync(':memory:')
 t.after(()=>db.close())
 db.exec(migration)
 return {prepare(sql){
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
 assert.equal(first.name,"雨☔ 東京 한글 Алиса ليلى O'Neil é")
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

test('one global position per owner even with case variants, worse runs and stale local history',async t=>{
 site(t)
 const a=await client()
 const first=await a.scoreFor('Player One',stats(1,3,70),timestamp)
 const lower=await a.scoreFor('PLAYER   ONE',stats(1,2,60),timestamp)
 const best=await a.scoreFor('Ｐlayer one',stats(2,0,75),timestamp)
 for(const score of [first,lower,best,first])assert.equal(await a.submit(score,true),'Global')
 assert.deepEqual(await list(),[best])
 assert.deepEqual((await a.standings()).entries.map(e=>e.source),['Global','Local','Local'])
 const visitor=await client()
 assert.deepEqual((await visitor.standings()).entries,[{score:best,source:'Global'}])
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
 const highKills=await a.scoreFor('ALPHA',stats(2,9,80),timestamp)
 const competitor=await a.scoreFor('Beta',stats(2,4,100),timestamp)
 for(const entry of [highWave,highKills,competitor])assert.equal(await a.submit(entry,true),'Global')
 const read=async path=>(await fetch(origin+path)).json()
 const kills=await read('/data/category.json?metric=kills')
 assert.deepEqual(kills.map(r=>[r.score.name,r.value,r.rank]),[['ALPHA',9,1],['Beta',4,2]])
 const waves=await read('/data/category.json?metric=wavesLasted')
 assert.equal(waves[0].score.integrityHash,highWave.integrityHash)
 const personal=await read('/data/ranks.json?name=alpha')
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
 assert.equal(record.score_hash,'account:unclaimed')
 assert.equal((await ask('/account/confirm',{name:'Unclaimed',proof:{challenge:options.challenge,response:{}}})).status,403)
 assert.equal((await ask('/account/challenge',{name:'\ninvalid'})).status,400)
 const verified=await ask('/account/confirm',{name:'Name',proof:{}},handle)
 assert.deepEqual(await verified.json(),{name:'Name',confirmed:true})
 assert.equal(await env.DB.prepare('SELECT COUNT(*) AS n FROM scores').first('n'),0)
})
