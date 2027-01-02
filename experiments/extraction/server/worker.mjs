import {handle} from './handler.mjs'
const files=__GAME_FILES__
export default {
 async fetch(request,env,ctx){
  let path=new URL(request.url).pathname
  if(path==='/admin/records'||path==='/challenge'||path==='/submit'||path==='/account/challenge'||path==='/account/confirm'||path==='/data/leaderboard.json'||path==='/data/category.json'||path==='/data/ranks.json'||path==='/data/run-status.json')return handle(request,env,ctx)
  if(path.endsWith('/'))path+='index.html'
  if(!Object.hasOwn(files,path)||!['GET','HEAD'].includes(request.method))return new Response('Not found',{status:404})
  const [type,b64]=files[path]
  const bytes=request.method==='HEAD'?null:Uint8Array.from(atob(b64),c=>c.charCodeAt(0))
  return new Response(bytes,{headers:{'Content-Type':type,'Cache-Control':path.includes('/assets/')?'public, max-age=31536000, immutable':'no-cache','X-Content-Type-Options':'nosniff'}})
 }
}
