import {playerKey,nameHash,expectedOrigin,findAlias} from './passkeys.mjs'
const json=(data,status=200)=>Response.json(data,{status,headers:{'Cache-Control':'no-store'}})
async function authorized(request,env){
 const secret=env.EXTRACTION_ADMIN_TOKEN
 if(typeof secret!=='string'||secret.length<32)return false
 const auth=request.headers.get('Authorization')||''
 if(!auth.startsWith('Bearer ')||auth.length>1024)return false
 const digest=async value=>new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(value)))
 const [a,b]=await Promise.all([digest(secret),digest(auth.slice(7))])
 let diff=0;for(let i=0;i<a.length;i++)diff|=a[i]^b[i]
 return diff===0
}
export async function admin(request,env){
 if(request.method!=='POST')return json({error:'No route'},404)
 if(new URL(request.url).origin!==expectedOrigin||
  (request.headers.has('Origin')&&request.headers.get('Origin')!==expectedOrigin))return json({error:'Origin'},403)
 if(!await authorized(request,env))return json({error:'Owner authorization required'},403)
 if(request.headers.get('Content-Type')?.split(';')[0].toLowerCase()!=='application/json')return json({error:'JSON required'},415)
 try{
  if(!request.body||Number(request.headers.get('Content-Length'))>2048)return json({error:'Invalid size'},413)
  const reader=request.body.getReader(),buffer=new Uint8Array(2048)
  let n=0;for(;;){
   const {value,done}=await reader.read();if(done)break
   if(n+value.length>buffer.length){void reader.cancel();return json({error:'Too large'},413)}
   buffer.set(value,n);n+=value.length
  }
  const {action,name,confirm}=JSON.parse(new TextDecoder('utf-8',{fatal:true}).decode(buffer.subarray(0,n)))
  if(!['reset_all_scores','reset_player_scores','delete_account'].includes(action))return json({error:'Invalid action'},400)
  let key=null,target=null,alias=null
  if(action==='reset_all_scores'){
   if(confirm!=='RESET ALL SCORES')return json({error:'Confirmation required'},400)
  }else{
   if(typeof name!=='string'||!name||[...name].length>48)return json({error:'Invalid name'},400)
   key=playerKey(name);target=await nameHash(key)
   const phrase=(action==='delete_account'?'DELETE ACCOUNT ':'RESET SCORES ')+key
   if(confirm!==phrase)return json({error:'Confirmation required',confirmation:phrase},400)
   alias=await findAlias(env.DB,key)
   if(!alias)return json({error:'No such alias'},404)
  }
  const db=env.DB,statements=[]
  if(action==='reset_all_scores'){
   statements.push(db.prepare('DELETE FROM scores'),db.prepare("DELETE FROM challenges WHERE score_hash NOT LIKE 'account:%'"))
  }else{
   statements.push(db.prepare('DELETE FROM scores WHERE alias_id=?').bind(alias.alias_id))
   statements.push(action==='delete_account'?db.prepare('DELETE FROM challenges WHERE player_key=?').bind(key):db.prepare("DELETE FROM challenges WHERE player_key=? AND score_hash NOT LIKE 'account:%'").bind(key))
   if(action==='delete_account'){
    statements.push(db.prepare('INSERT INTO reserved_names(name_hash) VALUES (?) ON CONFLICT(name_hash) DO NOTHING').bind(target))
    statements.push(db.prepare('DELETE FROM arcade_aliases WHERE alias_id=?').bind(alias.alias_id))
    statements.push(db.prepare('DELETE FROM players WHERE user_id=? AND NOT EXISTS (SELECT 1 FROM arcade_aliases WHERE user_id=?)').bind(alias.user_id,alias.user_id))
   }
  }
  statements.push(db.prepare('INSERT INTO reset_epochs(scope,revision) VALUES (?,1) ON CONFLICT(scope) DO UPDATE SET revision=revision+1').bind(key===null?'all':'player:'+key))
  const audit=crypto.randomUUID()
  statements.push(db.prepare('INSERT INTO admin_audit(id,action,target_hash,created) VALUES (?,?,?,?)').bind(audit,action,target,Date.now()))
  // D1 batch is transactional; no operation survives if audit write fails.
  const result=await db.batch(statements)
  if(result.some(row=>row.success===false))throw Error()
  return json({audit,action,scoresRemoved:result[0].meta?.changes??0})
 }catch{return json({error:'Administration failed'},503)}
}
