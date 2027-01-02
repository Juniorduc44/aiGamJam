import {authorize,options,expectedOrigin,playerKey} from './passkeys.mjs'
import {validate} from '../src/validate_score.mjs'
const json=(data,status=200)=>Response.json(data,{status,headers:{'Cache-Control':'no-store'}})
const caps=new Map()
function limited(ip){
 if(!ip)return false
 const minute=Math.floor(Date.now()/60000)
 if(caps.size>=4096)caps.clear()
 const prev=caps.get(ip)
 const count=prev?.minute===minute?prev.count+1:1
 caps.set(ip,{minute,count})
 return count>12
}
async function mirror(entry,env){
 if(!env.GITHUB_TOKEN)return
 const r=await fetch('https://api.github.com/repos/Juniorduc44/aiGamJam/dispatches',{
  method:'POST',headers:{'Content-Type':'application/json',Authorization:'Bearer '+env.GITHUB_TOKEN,'User-Agent':'EXTRACTION-arcade'},
  body:JSON.stringify({event_type:'submit_score',client_payload:{entry}})
 })
 if(!r.ok)console.warn('Score mirror returned',r.status)
}
export function createHandler(verify){
return async function handle(request,env,ctx){
 const {pathname,origin}=new URL(request.url)
 try{
  if(pathname==='/data/leaderboard.json'&&request.method==='GET'){
   const {results}=await env.DB.prepare( `WITH best AS (
    SELECT hash, waves, kills, seconds, created,
      ROW_NUMBER() OVER (PARTITION BY player_key ORDER BY waves DESC, kills DESC, seconds, created, hash) AS pos
    FROM scores WHERE player_key IS NOT NULL
   )
   SELECT s.payload FROM best b JOIN scores s ON s.hash=b.hash WHERE b.pos=1
   ORDER BY b.waves DESC, b.kills DESC, b.seconds, b.created, b.hash LIMIT 1000`).all()
   return json(results.map(r=>JSON.parse(r.payload)))
  }
  if(!['/challenge','/submit'].includes(pathname)||request.method!=='POST')return json({error:'No route'},404)
  const source=request.headers.get('Origin')
  if(source!==expectedOrigin||origin!==expectedOrigin)return json({error:'Origin'},403)
  if(request.headers.get('Content-Type')?.split(';')[0].toLowerCase()!=='application/json')return json({error:'JSON required'},415)
  if(limited(request.headers.get('CF-Connecting-IP')))return json({error:'Try again later'},429)
  if(Number(request.headers.get('Content-Length'))>8192||!request.body)return json({error:'Invalid size'},413)
  let score,proof
  try{
   const reader=request.body.getReader(),buf=new Uint8Array(8192)
   let n=0
   for(;;){
    const {value,done}=await reader.read()
    if(done)break
    if(n+value.length>buf.length){void reader.cancel();return json({error:'Too large'},413)}
    buf.set(value,n);n+=value.length
   }
   const body=JSON.parse(new TextDecoder('utf-8',{fatal:true}).decode(buf.subarray(0,n)))
   score=pathname==='/challenge'?body:body.score
   if(pathname==='/submit')proof=body.proof
   await validate(score)
   playerKey(score.name)
  }catch{return json({error:'Invalid run'},400)}
  if(pathname==='/challenge')return json(await options(env.DB,score))
  try{
   if(!await verify(env.DB,score,proof))throw Error()
  }catch{return json({error:'Passkey required for that name'},403)}
  const {integrityHash:hash,kills,wavesLasted,totalTimeSeconds}=score
  const result=await env.DB.prepare('INSERT INTO scores (hash,payload,waves,kills,seconds,created,player_key) VALUES (?,?,?,?,?,?,?) ON CONFLICT(hash) DO NOTHING')
   .bind(hash,JSON.stringify(score),wavesLasted,kills,totalTimeSeconds,Date.now(),playerKey(score.name)).run()
  if(result.success===false)throw Error('Write failed')
  if(!result.meta?.changes){
   const prev=await env.DB.prepare('SELECT player_key FROM scores WHERE hash=?').bind(hash).first()
   if(prev?.player_key!==playerKey(score.name))return json({error:'Unranked legacy entry'},409)
  }
  if(ctx&&env.GITHUB_TOKEN&&result.meta?.changes)ctx.waitUntil(mirror(score,env))
  return json({stored:hash})
 }catch{return json({error:'Global storage unavailable'},503)}
}
}
export const handle=createHandler(authorize)
