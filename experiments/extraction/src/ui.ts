import type {Game,Event} from './sim.ts'
import type {World} from './world.ts'
import type {AudioBus} from './sound.ts'
export type Hooks={el:(id:string)=>HTMLElement,game:()=>Game,play:(fresh?:boolean)=>void,world:World,audio:AudioBus}
export function interfaceFor({el,game,play}:Hooks){
 const overlay=el('overlay')
 el('cross').innerHTML='<svg viewBox="0 0 40 40" stroke="white" stroke-width="2"><path d="M20 7V15 M20 25V33 M7 20H15 M25 20H33"/><circle cx="20" cy="20" r=".7"/></svg>'
 function menu(){
  overlay.innerHTML='<div class="curtain backdrop"><main class="sheet"><div class="eyebrow">EXTRACTION &nbsp; / &nbsp; LONDON</div><h2>PAUSED</h2><p>WASD move · Shift sprint · Mouse aim · Left fire · Right focus<br>1 M4 · 2 Glock · 3 Knife · E interact or extract · R reload · F heal</p><div class="actions"><button id="go" class="primary">Resume</button></div></main></div>'
  el('go').onclick=()=>play()
 }
 function death(){
  overlay.innerHTML='<div class="curtain backdrop"><main class="sheet"><div class="eyebrow">Signal lost</div><h2>RUN OVER</h2><p>Wave '+game().wave+' · '+game().kills+' kills</p><div class="actions"><button class="primary" id="again">Deploy again</button></div></main></div>'
  el('again').onclick=()=>play(true)
 }
 return {menu,death,back(){if(game().mode==='paused')play()},title(){},reset(){},frame(){},event(_e:Event){}}
}
