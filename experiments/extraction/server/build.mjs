// Package a self-contained Worker without changing Vite's standalone static export.
import {readFileSync,writeFileSync,mkdirSync,readdirSync,statSync} from 'node:fs'
import {resolve} from 'node:path'
import {build} from 'vite'
const assets={}
function collect(dir){
 for(const f of readdirSync(dir)){
  const file=dir+'/'+f
  if(statSync(file).isDirectory()){collect(file);continue}
  const path=file.slice(4)
  if(!/^\/(round-1\/)?(assets\/[\w.-]+|index\.html|NOTICE\.txt)$/.test(path))continue
  const mime={js:'text/javascript',html:'text/html',css:'text/css',woff:'font/woff',woff2:'font/woff2',txt:'text/plain'}[f.split('.').pop()]
  let data=readFileSync(file)
  if(path==='/index.html')data=Buffer.from(data.toString().replace('<head>','<head><meta name="score-api" content="/submit"><meta name="score-proof" content="/challenge">'))
  assets[path]=[mime,data.toString('base64')]
 }
}
collect('dist')
if(!assets['/index.html'])throw Error('Game required')
const result=await build({configFile:false,build:{write:false,minify:false,target:'es2022',lib:{entry:resolve('server/worker.mjs'),formats:['es']}}})
const code=result[0].output[0].code
if(!code.includes('__GAME_FILES__'))throw Error('Asset slot missing')
mkdirSync('dist/server',{recursive:true})
writeFileSync('dist/server/index.js',code.replace('__GAME_FILES__',()=>JSON.stringify(assets)))
