import './style.css'
import {Game,weapons} from './sim.ts'
import {World} from './world.ts'
import {AudioBus} from './sound.ts'
import {dist,exit,clamp} from './layout.ts'
import {interfaceFor} from './ui.ts'
const el=(id:string)=>document.getElementById(id)!
const overlay=el('overlay'),screen=el('scene'),hud=el('hud')
const world=new World(),audio=new AudioBus()
let game=new Game(),last=performance.now(),note='',until=0,step=0,free=false,dirty=true
function lock(){
 free=false
 try{
  if(!screen.requestPointerLock){free=true;return}
  const p=screen.requestPointerLock()
  if(p)p.catch(()=>free=true)
 }catch{free=true}
}
function unlock(){if(document.pointerLockElement)document.exitPointerLock()}
function play(fresh=false){
 if(fresh){game=new Game();step=until=0;ui.reset()}
 game.resume();overlay.replaceChildren();hud.hidden=false
 last=performance.now();dirty=true;audio.start();lock()
}
const ui=interfaceFor({el,game:()=>game,play,world,audio,title})
function title(){
 if(game.mode==='dead'){
  game=new Game();step=until=0;dirty=true;audio.freeze();ui.reset()
  screen.classList.remove('ads')
 }
 overlay.innerHTML='<div class="curtain"><main class="title"><div class="eyebrow"><i class="stripes"></i> LONDON &nbsp; / &nbsp; QUARANTINE ZONE</div><h1>EXTRACTION</h1><p>Recover <strong>three cases</strong>. Return them to the green extraction zone. Carry two at once and you’ll have to stow your weapon. Survive the next wave.<br><strong>One life.</strong></p><div class="actions"><button id="deploy" class="primary">DEPLOY <kbd>ENTER</kbd></button><button id="settings">Settings <kbd>ESC</kbd></button><button id="standings">Leaderboard</button></div><div class="controls"><span><kbd>WASD</kbd> Move</span><span><kbd>SHIFT</kbd> Sprint</span><span><kbd>E</kbd> Interact</span></div></main><div class="corner">WESTMINSTER &nbsp; / &nbsp; 02:17 GMT</div></div>'
 el('deploy').onclick=()=>play()
 el('settings').onclick=ui.menu
 el('standings').onclick=ui.board
}
function pause(){
 if(!game.pause())return
 audio.freeze();unlock();hud.hidden=true;ui.menu();dirty=true
}
function action(e:KeyboardEvent){
 if(e.isComposing||e.keyCode===229)return
 const code=e.code
 if(game.mode==='title'&&code==='Enter'&&!!overlay.querySelector('#deploy')&&e.target===document.body){play();return}
 if(code==='Escape'&&!e.repeat){
  e.preventDefault()
  if(game.mode==='active')pause()
  else if(game.mode!=='countdown')ui.back()
  return
 }
 if(game.mode!=='active')return
 if(['Space','ArrowDown','ArrowUp','ArrowLeft','ArrowRight'].includes(code))e.preventDefault()
 game.down.add(code)
 if(e.repeat)return
 if(code==='KeyR')game.reload()
 if(code==='KeyE')game.interact()
 if(code==='KeyG')game.dropSecond()
 if(code==='KeyF')game.heal()
 if(code==='Space'&&!game.handsFull)game.tapped=true
 if(['Digit1','Digit2','Digit3'].includes(code))game.switchTo(Number(code.slice(-1))-1)
}
window.addEventListener('keydown',action)
window.addEventListener('keyup',e=>game.down.delete(e.code))
document.addEventListener('pointerlockchange',()=>{
 if(document.pointerLockElement===screen)free=false
 else if(game.mode==='active')pause()
 else free=true
})
document.addEventListener('pointerlockerror',()=>{free=true})
window.addEventListener('blur',pause)
document.addEventListener('visibilitychange',()=>{if(document.hidden)pause()})
document.addEventListener('mousemove',e=>{
 if(game.mode!=='active'||(!document.pointerLockElement&&!free))return
 const dx=clamp(e.movementX,-200,200)*ui.sensitivity()*.00208*(1-game.aim*.48)
 game.yaw+=dx;game.pitch=clamp(game.pitch-e.movementY*ui.sensitivity()*.00208*(1-game.aim*.48),-1.31,1.36);game.lag=clamp(game.lag-dx*.44,-.069,.069)
})
screen.oncontextmenu=e=>e.preventDefault()
screen.onmousedown=e=>{
 if(game.mode!=='active')return
 if(!document.pointerLockElement)lock()
 if(game.handsFull)return
 if(e.button===0)game.fire=game.tapped=true
 if(e.button===2)game.ads=true
}
window.addEventListener('mouseup',e=>{if(e.button===0)game.fire=false;if(e.button===2)game.ads=false})
window.addEventListener('resize',()=>{world.resize();dirty=true})
function update(){
 const g=game,w=weapons[g.slot],o=g.nearby()
 const set=(id:string,html:string)=>{const t=el(id);if(t.dataset.html!==html){t.innerHTML=html;t.dataset.html=html}}
 set('waveText','WAVE '+String(g.wave).padStart(2,'0'))
 const tally=g.waveKills,total=g.enemies.length,clear=total>0&&tally===total
 set('waveTally',tally+' / '+total+(clear?' · CLEAR':' DOWN'))
 el('waveFill').style.width=(100*tally/Math.max(1,total))+'%'
 el('waveProgress').classList.toggle('cleared',clear)
 set('elapsed',String(Math.floor(g.time/60)).padStart(2,'0')+':'+String(Math.floor(g.time%60)).padStart(2,'0'))
 const labels=g.carry.split('').join(' + ')
 el('cross').hidden=g.handsFull
 set('mission',g.carry?'CARRYING '+labels+' &nbsp; / &nbsp; <b>EXTRACTION</b>':'CASES &nbsp; <b>'+g.secured+' / 3</b>')
 set('kills',String(g.kills).padStart(2,'0'))
 set('hp','<span style="color:#7ef2de">+</span> '+g.hp)
 el('life').style.width=g.hp+'%';el('energy').style.width=g.stamina+'%'
 set('shieldHUD',g.shields.map((hp,i)=>`<span class="shieldSlot" title="${['Front','Back','Left','Right'][i]} shield: ${hp}/25"><i style="--charge:${hp/25*100}%"></i><small>${['F','B','L','R'][i]}</small></span>`).join(''))
 set('kits','<kbd>F</kbd> &nbsp; MEDKITS '+g.meds+' / '+g.medCapacity+'<div class="kitXp">'+g.combatXp+' XP &nbsp; · &nbsp; '+(g.nextMedXp-g.combatXp)+' TO +1 SLOT</div>')
 set('gun',g.handsFull?'<small>HANDS FULL &nbsp; / &nbsp; 2 CASES</small><br><kbd>G</kbd> DROP '+g.carry[1]+' &nbsp; · &nbsp; DRAW '+w.name:'<small>'+w.type+' &nbsp; / &nbsp; 0'+(g.slot+1)+'</small> &nbsp; <b>'+w.name+'</b><br>'+(g.slot===2?'':('<strong>'+String(g.mag[g.slot]).padStart(2,'0')+'</strong><em> / '+g.ammo[g.slot]+'</em>')))
 set('prompt',g.delay?'':g.carry&&dist(g.p,exit)<2.4?'<kbd>E</kbd> &nbsp; EXTRACT '+labels:o?'<kbd>E</kbd> &nbsp; '+(o.type==='case'?'TAKE CASE '+o.label+(g.carry?' · STOW WEAPON':''):o.type==='heal'?'TAKE MEDKIT':'TAKE AMMO'):g.handsFull?'':g.load?'RELOADING':g.slot!==2&&!g.mag[g.slot]?g.ammo[g.slot]?'<kbd>R</kbd> RELOAD':'OUT OF AMMO':'')
 set('wait',g.delay?'WAVE '+g.wave+' &nbsp; / &nbsp; '+Math.ceil(g.delay)+'<small>AREA SECURED &nbsp; · &nbsp; STAND BY</small>':'')
 set('notice',until>g.time&&!g.delay?note:'')
 set('override',free&&!document.pointerLockElement?'Mouse free &nbsp; · &nbsp; Click to capture &nbsp; / &nbsp; Arrow keys to look':'')
 screen.classList.toggle('ads',g.aim>.69);el('cross').style.marginLeft=(g.offset*innerHeight*.74)+'px'
 ui.frame()
}
function tick(now:number){
 const delta=Math.max(0,(now-last)/1000);last=now
 const g=game
 if(g.mode==='active'||g.mode==='countdown')g.advance(g.mode==='countdown'?delta:Math.min(delta,.14))
 if(g.mode!=='paused'){
  for(const e of g.events){
   audio.play(e);world.event(e,g);ui.event(e)
   if(e.msg){note=e.msg;until=g.time+1.65}
   if(e.type==='dead'){hud.hidden=true;unlock();ui.death();dirty=true}
   if(e.type==='ready'&&(!document.hasFocus()||document.hidden))pause()
  }
  g.events.length=0
  if(Math.floor(g.steps)>step){step=Math.floor(g.steps);audio.play({type:'step'})}
 }
 if(dirty||g.mode==='active'||g.mode==='countdown'||(g.mode==='title'&&!!overlay.querySelector('#deploy'))){
  world.draw(g,now/1000)
  if(g.mode==='active'||g.mode==='countdown')audio.listen(world.cam)
  if(!hud.hidden)update()
  dirty=false
 }
 requestAnimationFrame(tick)
}
title();requestAnimationFrame(tick)
