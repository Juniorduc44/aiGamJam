import type {Stats} from './stats.ts'
import {validate,integrityHash,compare,validName} from './validate_score.mjs'
export const gameVersion='5'
export type Score={name:string,kills:number,wavesLasted:number,totalTimeSeconds:number,stats:Stats,timestamp:string,integrityHash:string}
export type Source='Global'|'Published'|'Local'|'Session'
const storage='extraction.arcade.v1'
const memory=new Map<string,Score>()
const url=()=>document.querySelector<HTMLMetaElement>('meta[name="score-api"]')?.content
export function hasServer(){return !!url()}
export async function scoreFor(name:string,stats:Stats,timestamp=new Date().toISOString()){
 const {kills,wavesLasted,totalTimeSeconds}=stats
 if(!validName(name))throw Error('Invalid arcade name')
 const payload={name,kills,wavesLasted,totalTimeSeconds,stats,timestamp}
 const entry={...payload,integrityHash:await integrityHash(payload)}
 await validate(entry)
 return entry
}
function local():Score[]{
 try{
  const rows=JSON.parse(localStorage.getItem(storage)||'[]')
  return Array.isArray(rows)?rows.slice(0,250):[]
 }catch{return []}
}
export async function submit(score:Score,publish:boolean,proof?:unknown):Promise<Source>{
 await validate(score)
 let source:Source='Session'
 memory.set(score.integrityHash,score)
 try{
  localStorage.setItem(storage,JSON.stringify([score,...local().filter(s=>s?.integrityHash!==score.integrityHash)].slice(0,250)))
  source='Local'
 }catch{}
 const api=url()
 if(publish&&api)try{
  const r=await fetch(api,{method:'POST',headers:{'Content-Type':'application/json','X-Extraction-Version':gameVersion},body:JSON.stringify({score,proof}),signal:AbortSignal.timeout(6000)})
  if(r.ok&&r.status!==202&&(await r.json()).stored===score.integrityHash){
   return 'Global'
  }
 }catch{}
 return source
}
export async function standings(){
 const items=new Map<string,{score:Score,source:Source}>()
 async function include(rows:Score[],source:Source){
  for(const score of rows){
   try{await validate(score);items.set(score.integrityHash,{score,source})}catch{}
  }
 }
 const feed=document.querySelector<HTMLMetaElement>('meta[name="score-feed"]')?.content||'./data/leaderboard.json'
 const globals=fetch(feed+'?v='+Date.now(),{cache:'no-store',signal:AbortSignal.timeout(5000)})
  .then(async r=>{if(!r.ok)throw Error();const rows=await r.json();return Array.isArray(rows)?rows:null}).catch(()=>null)
 await include(Array.from(memory.values()),'Session')
 await include(local(),'Local')
 const rows=await globals
 // Only the current server ranking can award a global position.
 if(rows){
  await include(rows,'Global')
  // Never send private local hashes or names. Check only names already
  // public on the overall board, and compare their public run IDs locally.
  if(hasServer()){
   const publicNames=new Set(rows.map(score=>score.name))
   const names=[...new Set([...items.values()].filter(item=>item.source!=='Global'&&publicNames.has(item.score.name)).map(item=>item.score.name))]
   await Promise.all(names.map(async name=>{
    try{
     const res=await fetch('/data/run-status.json?name='+encodeURIComponent(name),{signal:AbortSignal.timeout(5000),cache:'no-store'})
     if(!res.ok)return
     const confirmed=await res.json()
     if(Array.isArray(confirmed))for(const hash of confirmed){const item=items.get(hash);if(item&&item.source!=='Global'&&item.score.name===name)item.source='Published'}
    }catch{}
   }))
  }
 }
 return {entries:Array.from(items.values()).sort((a,b)=>compare(a.score,b.score)),available:!!rows}
}
