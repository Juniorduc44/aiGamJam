import {arcade} from './arcade.ts'
import {Run} from './stats.ts'
import {Feedback} from './feedback.ts'
import type {Game,Event} from './sim.ts'
import type {World} from './world.ts'
import type {AudioBus} from './sound.ts'
import {sight,studio} from './studio.ts'
import {preferences,escapeAction} from './preferences.ts'
export type Hooks={el:(id:string)=>HTMLElement,game:()=>Game,play:(fresh?:boolean)=>void,world:World,audio:AudioBus,title:()=>void}
const binds=[['WASD','Move'],['Shift','Sprint'],['Mouse','Look'],['Left click','Fire / slash'],['Right click','Aim down sights'],['1 / 2 / 3','M4 / Glock / Knife'],['R','Reload'],['E','Collect / extract'],['G','Drop second case'],['F','Use medkit'],['Esc','Settings / pause / return'],['Arrows','Look (alternate)'],['Space','Fire once']]
export function interfaceFor({el,game,play,audio,title,world}:Hooks){
 const overlay=el('overlay'),cross=el('cross')
 const board=arcade(overlay),fx=new Feedback()
 let stats=new Run()
 const {prefs,save}=preferences()
 audio.setVolume(prefs.volume)
 cross.innerHTML=sight()
 const route=()=>escapeAction(game().mode,!!overlay.querySelector('#options'))
 function back(){
  if(board.exit())return
  if(route()==='resume')play()
  else if(route()==='return'){title();el('deploy').focus({preventScroll:true})}
  else if(route()==='settings')menu()
 }
 function menu(){
  const before=game().mode==='title'
  if(!before&&game().mode!=='paused')return
  overlay.innerHTML=`<div class="curtain backdrop"><main id="options" class="sheet" aria-labelledby="panel-title">
    <header><div><div class="eyebrow"><i class="stripes"></i> EXTRACTION &nbsp; / &nbsp; ${before?'PRE-DEPLOYMENT':'FIELD MENU'}</div>
    <h2 id="panel-title" tabindex="-1">${before?'Settings':'Paused'}</h2></div>
    <div class="menu-actions"><button id="ranks">Leaderboard</button><button id="go" class="primary">${before?'Back':'Resume'} <kbd>ESC</kbd></button></div></header>
    <div class="columns"><section><h3>Crosshair Studio</h3><div id="studio"></div></section>
    <section class="right-col"><h3>Controls &amp; audio</h3>
    <div class="settings sliders">
     <label>Mouse sensitivity <output id="sensValue"></output><input aria-label="Mouse sensitivity" id="sens" type="range" min="10" max="300" step="5"></label>
     <label>Master volume <output id="volValue"></output><input aria-label="Master volume" id="vol" type="range" min="0" max="100"></label>
    </div>
    <h3>Key bindings</h3><div class="keys" tabindex="0" aria-label="Key bindings">${binds.map(([k,v])=>'<div><kbd>'+k+'</kbd>'+v+'</div>').join('')}</div>
    </section></div>
   </main></div>`
  el('go').onclick=back
  el('ranks').onclick=()=>void board.open()
  studio(el('studio'),cross)
  for(const [id,key] of [['sens','sensitivity'],['vol','volume']] as const){
   const slider=el(id) as HTMLInputElement
   const show=()=>{el(id+'Value').textContent=slider.value+'%';slider.setAttribute('aria-valuetext',slider.value+'%')}
   slider.value=String(prefs[key]);show()
   slider.oninput=()=>{
    prefs[key]=slider.valueAsNumber
    if(key==='volume')audio.setVolume(prefs.volume)
    save();show()
   }
  }
  el('panel-title').focus({preventScroll:true})
 }
 function death(){board.death(stats.read(game()),()=>play(true),title)}
 return {menu,death,back,board:()=>void board.open(),sensitivity:()=>prefs.sensitivity/100,
  reset(){stats=new Run();fx.hits=[]},
  frame(){fx.draw(game(),world)},
  event(e:Event){
   stats.on(e)
   if(e.type==='hit')fx.hits.push({e,time:game().clock})
  }}
}
