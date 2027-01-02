import {admin} from './admin.mjs'
import {authorize,options,expectedOrigin,playerKey,nameHash,findAlias} from './passkeys.mjs'
import {categoryBoard,personalRanks} from './categories.mjs'
import {categories} from '../src/categories.mjs'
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
 const {pathname,origin,searchParams}=new URL(request.url)
 try{
  if(pathname==='/admin/records')return admin(request,env)
  if(pathname==='/data/category.json'&&request.method==='GET'){
   const metric=searchParams.get('metric')
   if(!metric||!Object.hasOwn(categories,metric))return json({error:'Invalid category'},400)
   return json(await categoryBoard(env.DB,metric))
  }
  if(pathname==='/data/run-status.json'&&request.method==='GET'){
   const name=searchParams.get('name')||''
   try{playerKey(name)}catch{return json({error:'Invalid name'},400)}
   const {results}=await env.DB.prepare('SELECT s.hash FROM scores s JOIN arcade_aliases a ON a.alias_id=s.alias_id WHERE a.name=? COLLATE BINARY ORDER BY s.created DESC,s.hash LIMIT 250').bind(name).all()
   return json(results.map(r=>r.hash))
  }
  if(pathname==='/data/ranks.json'&&request.method==='GET'){
   const name=searchParams.get('name')||''
   let key
   try{if([...name].length>48)throw Error();key=playerKey(name)}catch{return json({error:'Invalid name'},400)}
   return json(await personalRanks(env.DB,key))
  }
  if(pathname==='/data/leaderboard.json'&&request.method==='GET'){
   const {results}=await env.DB.prepare( `WITH best AS (
    SELECT hash, waves, kills, seconds, created,
      ROW_NUMBER() OVER (PARTITION BY alias_id ORDER BY waves DESC, kills DESC, seconds, created, hash) AS pos
    FROM scores WHERE alias_id IS NOT NULL
   )
   SELECT s.payload FROM best b JOIN scores s ON s.hash=b.hash WHERE b.pos=1
   ORDER BY b.waves DESC, b.kills DESC, b.seconds, b.created, b.hash LIMIT 1000`).all()
   return json(results.map(r=>JSON.parse(r.payload)))
  }
  if(!['/challenge','/submit','/account/challenge','/account/confirm'].includes(pathname)||request.method!=='POST')return json({error:'No route'},404)
  const source=request.headers.get('Origin')
  if(source!==expectedOrigin||origin!==expectedOrigin)return json({error:'Origin'},403)
  if(request.headers.get('Content-Type')?.split(';')[0].toLowerCase()!=='application/json')return json({error:'JSON required'},415)
  if(limited(request.headers.get('CF-Connecting-IP')))return json({error:'Try again later'},429)
  if(Number(request.headers.get('Content-Length'))>8192||!request.body)return json({error:'Invalid size'},413)
  let score,proof,ownerName
  const account=pathname.startsWith('/account/')
  const version=request.headers.get('X-Extraction-Version')
  if(!account&&version!==null&&version!=='5')return json({error:'Unsupported game version'},400)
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
   if(account){
    const name=body.name
    playerKey(name)
    // Domain-separated challenge binding: account proof can never authorize a run.
    score={name,integrityHash:'account:'+playerKey(name)}
    proof=body.proof
    ownerName=body.ownerName
   }else{
    score=pathname==='/challenge'?(body.score??body):body.score
    ownerName=body.ownerName
    if(pathname==='/submit')proof=body.proof
    await validate(score,version==='5'?'5':'legacy')
    playerKey(score.name)
   }
  }catch{return json({error:'Invalid run'},400)}
  const bound=!account&&version==='5'?{...score,integrityHash:'v5:'+score.integrityHash}:score
  if(pathname.endsWith('/challenge')){
   try{return json(await options(env.DB,bound,ownerName))}
   catch{return json({error:'Name unavailable or existing name not found'},409)}
  }
  const key=playerKey(score.name)
  const epochs=account?null:await env.DB.prepare("SELECT COALESCE((SELECT revision FROM reset_epochs WHERE scope='all'),0) AS global_revision, COALESCE((SELECT revision FROM reset_epochs WHERE scope=?),0) AS player_revision").bind('player:'+key).first()
  try{
   if(!await verify(env.DB,bound,proof))throw Error()
  }catch{return json({error:'Passkey required for that name'},403)}
  const alias=await findAlias(env.DB,key)
  if(!alias)return json({error:'Name not confirmed'},409)
  if(account)return json({name:score.name,confirmed:true})
  const {integrityHash:hash,kills,wavesLasted,totalTimeSeconds}=score
  const result=await env.DB.prepare("INSERT INTO scores (hash,payload,waves,kills,seconds,created,player_key,game_version,alias_id) SELECT ?,?,?,?,?,?,?,?,? WHERE EXISTS (SELECT 1 FROM arcade_aliases WHERE alias_id=? AND user_id=?) AND NOT EXISTS (SELECT 1 FROM reserved_names WHERE name_hash=?) AND COALESCE((SELECT revision FROM reset_epochs WHERE scope='all'),0)=? AND COALESCE((SELECT revision FROM reset_epochs WHERE scope=?),0)=? ON CONFLICT(hash) DO NOTHING")
   .bind(hash,JSON.stringify(score),wavesLasted,kills,totalTimeSeconds,Date.now(),alias.player_key,version,alias.alias_id,alias.alias_id,alias.user_id,await nameHash(key),epochs.global_revision,'player:'+key,epochs.player_revision).run()
  if(result.success===false)throw Error('Write failed')
  if(!result.meta?.changes){
   const prev=await env.DB.prepare('SELECT alias_id FROM scores WHERE hash=?').bind(hash).first()
   if(prev?.alias_id!==alias.alias_id)return json({error:'Score not eligible; start a new submission'},409)
  }
  if(ctx&&env.GITHUB_TOKEN&&result.meta?.changes)ctx.waitUntil(mirror(score,env))
  return json({stored:hash})
 }catch{return json({error:'Global storage unavailable'},503)}
}
}
export const handle=createHandler(authorize)
