// Disposable browser QA only. Never deploy this fixture. Run after client + worker builds.
import {createServer} from 'node:http'
import {DatabaseSync} from 'node:sqlite'
import {readFileSync,readdirSync} from 'node:fs'
import worker from '../dist/server/index.js'
import {Run} from '../src/stats.ts'
import {scoreFor} from '../src/scores.ts'
const sql=new DatabaseSync(':memory:')
for(const file of readdirSync(new URL('../drizzle/',import.meta.url)).filter(f=>f.endsWith('.sql')).sort()){
 sql.exec(readFileSync(new URL('../drizzle/'+file,import.meta.url),'utf8'))
}
for(const [name,kills,wave,time] of [['Fixture Alpha',9,2,80],['Fixture Beta',4,3,110]]){
 const run=new Run()
 for(let i=0;i<kills;i++){run.on({type:'attack',weapon:0});run.on({type:'hit',weapon:0,kill:true,crit:true,value:96})}
 for(let i=1;i<wave;i++)for(let j=0;j<3;j++)run.on({type:'extract'})
 const entry=await scoreFor(name,run.read({wave,kills,time,steps:30}),'2027-01-02T00:00:00.000Z')
 sql.prepare('INSERT INTO players(player_key,user_id,credential,public_key,counter) VALUES (?,?,?,?,0)').run(name,name,'fixture-'+name,'fixture')
 sql.prepare('INSERT INTO arcade_aliases(alias_id,name,user_id) VALUES (?,?,?)').run(name,name,name)
 sql.prepare('INSERT INTO scores(hash,payload,waves,kills,seconds,created,player_key,game_version,alias_id) VALUES (?,?,?,?,?,?,?,?,?)').run(entry.integrityHash,JSON.stringify(entry),wave,kills,time,1,name,'5',name)
}
const DB={prepare(query){const s=sql.prepare(query),bind=(...args)=>({bind,async first(){return s.get(...args)},async all(){return {results:s.all(...args)}},async run(){return {success:true,meta:{changes:s.run(...args).changes}}}});return bind()}}
const flag=process.argv.indexOf('--port'),port=flag>=0?Number(process.argv[flag+1]):3000
createServer(async(req,res)=>{
 if(req.method!=='GET'&&req.method!=='HEAD'){res.writeHead(403);return res.end('Read-only fixture')}
 try{const r=await worker.fetch(new Request('http://127.0.0.1:'+port+req.url,{method:req.method}),{DB});res.writeHead(r.status,Object.fromEntries(r.headers));res.end(Buffer.from(await r.arrayBuffer()))}catch{res.writeHead(500);res.end('Preview error')}
}).listen(port,'127.0.0.1')
