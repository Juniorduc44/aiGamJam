import './board.css'
import type {Score,Source} from './scores.ts'
import {categories} from './categories.mjs'
import {validate} from './validate_score.mjs'
import {clock} from './stats.ts'

type Entry={score:Score,source:Source}

function node<K extends keyof HTMLElementTagNameMap>(tag:K,style='',text?:string|number){
 const el=document.createElement(tag)
 if(style)el.className=style
 if(text!==undefined)el.textContent=String(text)
 return el
}

function panel(title:string,goBack:()=>void){
 const root=node('main','arcade'),head=node('header'),bar=node('div','arc-bar')
 const heading=node('h2','',title),back=node('button','arc-back','← Back')
 heading.tabIndex=-1
 root.setAttribute('aria-label',title)
 back.type='button';back.onclick=goBack
 bar.append(node('i','stripes'),node('span','','Extraction / London'))
 head.append(bar,heading,back)
 root.append(head)
 return {root,heading}
}

function label(name:string){
 const text=node('bdi','arc-name',name)
 text.dir='auto'
 text.title=[...name].map(c=>'U+'+c.codePointAt(0)!.toString(16).toUpperCase().padStart(4,'0')).join(' ')
 return text
}

function badge(source:Entry['source']){
 return node('span','arc-source arc-'+source.toLowerCase(),source)
}

type MetricItem=[string,string|number,string]
type Rank={rank:number,value:number}
type CategoryRow=Rank&{score:Score}
function formatMetric(metric:string,value:number){
 return metric==='totalTimeSeconds'?clock(value):metric==='accuracyPct'?value+'%':String(value)
}
function statLink(metric:string,value:string|number,open:(metric:string)=>void){
 const button=node('button','arc-stat',value)
 button.type='button';button.onclick=()=>open(metric)
 const rank=node('span','arc-stat-rank','—')
 rank.dataset.metric=metric
 button.append(rank);button.setAttribute('aria-label',categories[metric].label+' leaderboard')
 return button
}
function metrics(title:string,items:MetricItem[],open:(metric:string)=>void){
 const section=node('section'),values=node('dl')
 for(const [key,value,metric] of items){
  const pair=node('div')
  const dd=node('dd');dd.append(statLink(metric,value,open));pair.append(node('dt','',key),dd)
  values.append(pair)
 }
 section.append(node('h3','',title),values)
 return section
}

function table(title:string,columns:string[]){
 const el=node('table'),row=el.createTHead().insertRow()
 el.setAttribute('aria-label',title)
 for(const text of columns){
  const head=node('th','',text)
  head.scope='col'
  row.append(head)
 }
 el.createTBody()
 return el
}

async function achievement(metric:string,row:CategoryRow){
 const canvas=document.createElement('canvas');canvas.width=1200;canvas.height=630
 const ctx=canvas.getContext('2d');if(!ctx)throw Error()
 ctx.fillStyle='#06101a';ctx.fillRect(0,0,1200,630)
 ctx.fillStyle='#ff8955';ctx.fillRect(64,62,112,9);ctx.font='bold 32px sans-serif';ctx.fillText('EXTRACTION / LONDON',64,130)
 ctx.fillStyle=row.rank===1?'#ffd477':'#7ef2de';ctx.font='bold 105px sans-serif';ctx.fillText('#'+row.rank,64,260)
 ctx.font='bold 56px sans-serif';ctx.fillText(row.score.name,64,344,1072)
 ctx.fillStyle='#e0eef9';ctx.font='38px sans-serif';ctx.fillText(categories[metric].label+' · '+formatMetric(metric,row.value),64,424,1072)
 ctx.font='24px sans-serif';ctx.fillStyle='#b8ccdc';ctx.fillText('Run: '+row.score.timestamp.slice(0,10),64,500)
 ctx.fillText(location.origin,64,570,1072)
 const blob=await new Promise<Blob>((resolve,reject)=>canvas.toBlob(b=>b?resolve(b):reject(Error()),'image/png'))
 return new File([blob],'extraction-'+metric+'-rank-'+row.rank+'.png',{type:'image/png'})
}
function download(file:File){
 const href=URL.createObjectURL(file),a=node('a');a.href=href;a.download=file.name;a.click();setTimeout(()=>URL.revokeObjectURL(href),30000)
}
function shareControls(metric:string,row:CategoryRow){
 const actions=node('div','arc-share'),png=node('button','','PNG'),share=node('button','','Share'),copy=node('button','','Copy link'),status=node('span','arc-share-status')
 status.setAttribute('role','status')
 // Pre-render the file so a native share can use the click's activation immediately.
 let file:File|undefined
 png.disabled=share.disabled=true
 void achievement(metric,row).then(f=>{file=f;png.disabled=false;share.disabled=false}).catch(()=>{status.textContent='Image unavailable'})
 png.onclick=()=>{if(file)download(file)}
 share.onclick=()=>{
  if(!file)return
  const data={files:[file],title:'EXTRACTION · '+categories[metric].label,text:row.score.name+' #'+row.rank,url:location.origin}
  if(navigator.canShare?.(data))void navigator.share(data).catch(e=>{if(e?.name!=='AbortError')status.textContent='Sharing unavailable; download PNG instead.'})
  else{download(file);status.textContent='PNG download requested. Share it from your device.'}
 }
 copy.onclick=()=>{if(!navigator.clipboard){status.textContent='Game link: '+location.origin;return};void navigator.clipboard.writeText(location.origin).then(()=>status.textContent='Game link copied.').catch(()=>status.textContent='Copy unavailable: '+location.origin)}
 actions.append(share,png,copy,status)
 return actions
}
function category(metric:string,back:()=>void){
 const {root,heading}=panel(categories[metric].label,back)
 const note=node('p','arc-info',metric==='accuracyPct'?'Minimum 10 firearm shots · highest personal best first':'Highest personal best first · ties by earliest stored run')
 const scroll=node('div','arc-scroll'),loading=node('p','arc-empty','Loading category…')
 scroll.append(loading);root.append(note,scroll)
 void fetch('/data/category.json?metric='+encodeURIComponent(metric),{signal:AbortSignal.timeout(8000)})
 .then(async r=>{if(!r.ok)throw Error();return await r.json() as CategoryRow[]})
 .then(async rows=>{
  const tableEl=table(categories[metric].label,['Rank','Name','Personal best','Share']);tableEl.className='arc-ranks'
  for(const record of rows){
   try{await validate(record.score)}catch{continue}
   if(!Number.isSafeInteger(record.rank)||record.rank<1||!Number.isFinite(record.value))continue
   const row=tableEl.tBodies[0].insertRow()
   if(record.rank===1)row.classList.add('arc-leader')
   row.append(node('td','','#'+record.rank))
   const cell=row.insertCell();cell.append(label(record.score.name))
   row.append(node('td','',formatMetric(metric,record.value)))
   const actions=row.insertCell(),open=node('button','arc-category-share','Share')
   open.onclick=()=>{actions.replaceChildren(shareControls(metric,record))}
   actions.append(open)
  }
  scroll.replaceChildren(tableEl)
  if(!tableEl.tBodies[0].rows.length)scroll.append(node('p','arc-empty','No qualifying global runs yet.'))
 }).catch(()=>loading.textContent='Category unavailable. Return to overall standings.')
 return {root,heading}
}

function inspect(entry:Entry,rank:string,back:()=>void,open:(metric:string)=>void){
 const {score,source}=entry,s=score.stats
 const {root,heading}=panel('Player stats',back)
 const scroll=node('div','arc-scroll arc-report')
 scroll.tabIndex=0
 const player=node('div','arc-player')
 player.append(node('strong','',rank),label(score.name),badge(source))
 const cols=node('div','arc-cols')
 cols.append(metrics('Field record',[
  ['Kills',score.kills,'kills'],['Headshots',s.headshots,'headshots'],['Waves lasted',score.wavesLasted,'wavesLasted'],
  ['Total time',clock(score.totalTimeSeconds),'totalTimeSeconds'],['Briefcases extracted',s.briefcasesExtracted,'briefcasesExtracted'],
  ['Steps taken',s.stepsTaken,'stepsTaken'],['Total XP',s.xpEarned,'xpEarned']
 ],open),metrics('Combat',[
  ['Shots hit',s.shotsHit,'shotsHit'],['Shots fired',s.shotsFired,'shotsFired'],['Accuracy',s.accuracyPct+'%','accuracyPct'],
  ['Damage dealt',s.damageDealt,'damageDealt'],['Hits taken',s.hitsTaken,'hitsTaken'],
  ['Heals used',s.healsUsed,'healsUsed'],['Ammo picked up',s.ammoPickedUp,'ammoPickedUp']
 ],open))
 const weapons=table('Weapon breakdown',['Weapon','Shots / slashes','Kills'])
 for(const key of ['M4','Glock','Knife'] as const){
  const {shots,kills}=s.weaponUsage[key]
  const row=weapons.tBodies[0].insertRow()
  const prefix=key.toLowerCase(),a=node('td'),b=node('td');a.append(statLink(prefix+'Shots',shots,open));b.append(statLink(prefix+'Kills',kills,open));row.append(node('td','',key),a,b)
 }
 const meta=node('footer')
 const stamp=node('time','',score.timestamp)
 stamp.dateTime=score.timestamp
 const hash=node('span','', 'SHA-256 · '+score.integrityHash.slice(0,16)+'…')
 hash.title=score.integrityHash
 meta.append(stamp,hash)
 const note=node('p','arc-rank-note',source==='Global'||source==='Published'?'Stats shown from this run; badges show this alias’s best rank in each category.':'Local run · no global rank')
 scroll.append(player,note,cols,weapons,meta)
 if(source==='Global'||source==='Published')void fetch('/data/ranks.json?name='+encodeURIComponent(score.name),{signal:AbortSignal.timeout(8000)})
  .then(async r=>{if(!r.ok)throw Error();return await r.json() as Record<string,Rank|null>})
  .then(ranks=>{
   for(const badge of scroll.querySelectorAll<HTMLElement>('[data-metric]')){
    const metric=badge.dataset.metric!,entry=ranks[metric]
    if(entry&&Number.isSafeInteger(entry.rank)&&entry.rank>0){
     badge.textContent='#'+entry.rank;badge.title='Personal best: '+formatMetric(metric,entry.value)
     badge.classList.toggle('arc-gold',entry.rank===1)
    }else badge.textContent='—'
   }
  }).catch(()=>{note.textContent='Category ranks unavailable · displayed run stats are unchanged.'})
 root.append(scroll)
 return {root,heading}
}

export function showBoard(host:HTMLElement,entries:Entry[],close:()=>void,status:string,manage?:()=>void):()=>void{
 const {root,heading}=panel('Leaderboard',close)
 const info=node('div','arc-info')
 info.append(node('span','',status))
 if(entries.length)info.append(node('span','','Select a name for player stats'))
 const select=node('select','arc-category-select')
 const prompt=node('option','','Choose category');prompt.value='';select.append(prompt)
 for(const [metric,definition] of Object.entries(categories)){
  const option=node('option','',definition.label);option.value=metric;select.append(option)
 }
 select.setAttribute('aria-label','Choose leaderboard category')
 info.append(select)
 if(manage){const aliases=node('button','arc-back','Manage aliases');aliases.onclick=manage;info.append(aliases)}
 const scroll=node('div','arc-scroll')
 const ranks=table('Arcade standings',['Rank','Name','Kills','Waves lasted','Total time'])
 ranks.className='arc-ranks'
 scroll.append(ranks)
 let restore:(()=>void)|undefined
 function back(){
  if(restore)restore()
  else close()
 }
 let globalRank=0,privateRank=0,publishedRank=0
 const ordered=[...entries.filter(e=>e.source==='Global'),...entries.filter(e=>e.source==='Published'),...entries.filter(e=>e.source!=='Global'&&e.source!=='Published')]
 ordered.forEach(entry=>{
  if(entry.source==='Published')publishedRank++
  const place=entry.source==='Global'?'#'+(++globalRank):entry.source==='Published'?'—':'L'+(++privateRank)
  const {score,source}=entry,row=ranks.tBodies[0].insertRow()
  if(source==='Published'&&publishedRank===1||privateRank===1&&source!=='Global'&&source!=='Published'){
   const divider=ranks.tBodies[0].insertRow(row.sectionRowIndex).insertCell()
   divider.colSpan=5;divider.className='arc-divider'
   divider.textContent=source==='Published'?'Published runs · not overall personal best':'This browser · Unranked runs'
  }
  const open=node('button','arc-open')
  open.type='button'
  open.append(label(score.name),badge(source))
  open.onclick=()=>{
   const {scrollTop,scrollLeft}=scroll
   restore=()=>{
    restore=undefined
    host.replaceChildren(root)
    open.focus({preventScroll:true})
    scroll.scrollTop=scrollTop;scroll.scrollLeft=scrollLeft
   }
   const detail=inspect(entry,place,back,metric=>{
    const previous=restore
    restore=()=>{restore=previous;host.replaceChildren(detail.root);detail.heading.focus({preventScroll:true})}
    const selected=category(metric,back);host.replaceChildren(selected.root);selected.heading.focus({preventScroll:true})
   })
   host.replaceChildren(detail.root)
   detail.heading.focus({preventScroll:true})
  }
  if(place==='#1')row.classList.add('arc-leader')
  row.insertCell().textContent=place
  row.insertCell().append(open)
  row.append(node('td','',score.kills),node('td','',score.wavesLasted),
   node('td','',clock(score.totalTimeSeconds)))
 })
 select.onchange=()=>{
  const metric=select.value;select.value=''
  if(!Object.hasOwn(categories,metric))return
  restore=()=>{restore=undefined;host.replaceChildren(root);select.focus()}
  const selected=category(metric,back);host.replaceChildren(selected.root);selected.heading.focus({preventScroll:true})
 }
 if(!entries.length)scroll.append(node('p','arc-empty','No runs recorded yet.'))
 root.append(info,scroll)
 host.replaceChildren(root)
 heading.focus({preventScroll:true})
 return back
}
