import './board.css'
import type {Score} from './scores.ts'
import {clock} from './stats.ts'

type Entry={score:Score,source:'Local'|'Global'|'Session'}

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
 return text
}

function badge(source:Entry['source']){
 return node('span','arc-source arc-'+source.toLowerCase(),source)
}

function metrics(title:string,items:[string,string|number][]){
 const section=node('section'),values=node('dl')
 for(const [key,value] of items){
  const pair=node('div')
  pair.append(node('dt','',key),node('dd','',value))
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

function inspect(entry:Entry,rank:string,back:()=>void){
 const {score,source}=entry,s=score.stats
 const {root,heading}=panel('Player stats',back)
 const scroll=node('div','arc-scroll arc-report')
 scroll.tabIndex=0
 const player=node('div','arc-player')
 player.append(node('strong','',rank),label(score.name),badge(source))
 const cols=node('div','arc-cols')
 cols.append(metrics('Field record',[
  ['Kills',score.kills],['Headshots',s.headshots],['Waves lasted',score.wavesLasted],
  ['Total time',clock(score.totalTimeSeconds)],['Briefcases extracted',s.briefcasesExtracted],
  ['Steps taken',s.stepsTaken],['Total XP',s.xpEarned]
 ]),metrics('Combat',[
  ['Shots hit / fired',s.shotsHit+' / '+s.shotsFired],['Accuracy',s.accuracyPct+'%'],
  ['Damage dealt',s.damageDealt],['Hits taken',s.hitsTaken],
  ['Heals used',s.healsUsed],['Ammo picked up',s.ammoPickedUp]
 ]))
 const weapons=table('Weapon breakdown',['Weapon','Shots / slashes','Kills'])
 for(const key of ['M4','Glock','Knife'] as const){
  const {shots,kills}=s.weaponUsage[key]
  const row=weapons.tBodies[0].insertRow()
  row.append(node('td','',key),node('td','',shots),node('td','',kills))
 }
 const meta=node('footer')
 const stamp=node('time','',score.timestamp)
 stamp.dateTime=score.timestamp
 const hash=node('span','', 'SHA-256 · '+score.integrityHash.slice(0,16)+'…')
 hash.title=score.integrityHash
 meta.append(stamp,hash)
 scroll.append(player,cols,weapons,meta)
 root.append(scroll)
 return {root,heading}
}

export function showBoard(host:HTMLElement,entries:Entry[],close:()=>void,status:string):()=>void{
 const {root,heading}=panel('Leaderboard',close)
 const info=node('div','arc-info')
 info.append(node('span','',status))
 if(entries.length)info.append(node('span','','Select a name for player stats'))
 const scroll=node('div','arc-scroll')
 const ranks=table('Arcade standings',['Rank','Name','Kills','Waves lasted','Total time'])
 ranks.className='arc-ranks'
 scroll.append(ranks)
 let restore:(()=>void)|undefined
 function back(){
  if(restore)restore()
  else close()
 }
 let globalRank=0,privateRank=0
 const ordered=[...entries.filter(e=>e.source==='Global'),...entries.filter(e=>e.source!=='Global')]
 ordered.forEach(entry=>{
  const place=entry.source==='Global'?'#'+(++globalRank):'L'+(++privateRank)
  const {score,source}=entry,row=ranks.tBodies[0].insertRow()
  if(privateRank===1&&source!=='Global'){
   const divider=ranks.tBodies[0].insertRow(row.sectionRowIndex).insertCell()
   divider.colSpan=5;divider.className='arc-divider'
   divider.textContent='This browser · Unranked runs'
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
   const detail=inspect(entry,place,back)
   host.replaceChildren(detail.root)
   detail.heading.focus({preventScroll:true})
  }
  if(place==='#1')row.classList.add('arc-leader')
  row.insertCell().textContent=place
  row.insertCell().append(open)
  row.append(node('td','',score.kills),node('td','',score.wavesLasted),
   node('td','',clock(score.totalTimeSeconds)))
 })
 if(!entries.length)scroll.append(node('p','arc-empty','No runs recorded yet.'))
 root.append(info,scroll)
 host.replaceChildren(root)
 heading.focus({preventScroll:true})
 return back
}
