import {xp} from './stats.ts'
import {Neighborhood} from './neighbors.ts'
import {Field, inside, exit, cases, stop, slide, dist, clamp} from './layout.ts'
import type {Point} from './layout.ts'
export const weapons=[
 {name:'M4',type:'AUTO',mag:30,reserve:150,delay:.095,dmg:52,load:1.54},
 {name:'Glock',type:'SEMI',mag:17,reserve:85,delay:.145,dmg:38,load:1.04},
 {name:'Knife',type:'MELEE',mag:0,reserve:0,delay:.36,dmg:110,load:0}
]
export const shieldDirections=['Front','Back','Left','Right'] as const
export const maxShield=25
export const zombieHealth=(wave:number)=>Math.min(152,96+14*(wave-1))
export const hordeSize=(wave:number)=>Math.min(80,10+3*(wave-1)+3*Math.max(0,wave-5))
export type Enemy=Point&{hp:number,dir:number,speed:number,phase:number,attack:number,cool:number,pain:number,id:number,dead:number}
export type Item=Point&{type:'ammo'|'heal'|'case'|'shield',label:string}
export type Event={type:string,x?:number,z?:number,y?:number,value?:number,weapon?:number,crit?:boolean,kill?:boolean,msg?:string}
export type Mode='title'|'active'|'paused'|'countdown'|'dead'
export class Game{
 private grid=new Neighborhood<Enemy>()
 mode:Mode='title'
 p={x:0,z:15.7};yaw=0;pitch=-.04;hp=100;meds=2;stamina=100
 shields=[0,0,0,0]
 wave=1;secured=0;carry='';time=0;delay=0;clock=0;steps=0;walk=0;pace=0;hurt=0;inv=0
 slot=0;mag=weapons.map(w=>w.mag);ammo=weapons.map(w=>w.reserve);cool=[0,0,0];load=0;aim=0;recoil=0;flash=0;slash=0;lag=0
 down=new Set<string>();fire=false;tapped=false;ads=false
 items:Item[]=[];enemies:Enemy[]=[];field=new Field();events:Event[]=[]
 seed:()=>number; prev=[-1,-1,-1]; kills=0; serial=0
 constructor(random=Math.random){this.seed=random;this.spawnWave()}
 combatXp=0
 medCapacity=5
 // Cumulative thresholds 1000, 2500, 4500, 7000... keep scaling with a larger horde.
 get nextMedXp(){const tier=this.medCapacity-4;return 250*tier*(tier+3)}
 private waveStartKills=0
 get waveKills(){return this.kills-this.waveStartKills}
 spawnWave(){
  this.waveStartKills=this.kills
  const pick=this.seed
  this.items=cases.map((zone,i)=>{
   const opts=zone.map((_,j)=>j).filter(j=>j!==this.prev[i]);this.prev[i]=opts[Math.floor(pick()*opts.length)]
   const [x,z]=zone[this.prev[i]];return {x,z,type:'case',label:'ABC'[i]}
  })
  for(let i=0;i<9+(this.wave>=3?2:0);i++){
   for(let n=0;n<150;n++){
    const x=pick()*29-14.5,z=pick()*41-20.5,p={x,z}
    if(!inside(x,z,.7)||dist(p,exit)<3||this.items.some(o=>dist(o,p)<2.6))continue
    this.items.push({x,z,type:i>=9?'shield':i%3===0?'heal':'ammo',label:''});break
   }
  }
  this.enemies=[]
  const total=hordeSize(this.wave)
  for(let i=0;i<total;i++){
   for(let n=0;n<160;n++){
    let x=pick()*30-15,z=pick()*42-21
    if(this.wave===1&&i<3){[x,z]=[[-1.1,6.2],[1.75,2.2],[-4,3.6]][i]}
    if(!inside(x,z,.5)||dist({x,z},this.p)<8||this.enemies.some(o=>dist(o,{x,z})<1))continue
    this.enemies.push({x,z,hp:zombieHealth(this.wave),dir:Math.atan2(this.p.x-x,this.p.z-z),speed:Math.min(4.6,.81+pick()*.61+.17*(this.wave-1)),phase:pick()*6.28,attack:0,cool:.3,pain:0,id:this.serial++,dead:0})
    break
   }
  }
 }
 resetInput(){this.down.clear();this.ads=this.fire=this.tapped=false}
 pause(){
  if(this.mode!=='active')return false
  this.resetInput();this.mode='paused';return true
 }
 resume(){if(this.mode==='paused'||this.mode==='title')this.mode='active'}
 notice(msg:string){this.events.push({type:'notice',msg})}
 get handsFull(){return this.carry.length>=2}
 private holster(){
  this.fire=this.tapped=this.ads=false
  this.load=this.aim=this.flash=this.recoil=this.slash=this.lag=0
 }
 dropSecond(){
  if(this.mode!=='active'||!this.handsFull)return
  const label=this.carry.slice(-1)
  this.carry=this.carry.slice(0,-1)
  this.items.unshift({x:this.p.x,z:this.p.z,type:'case',label})
  this.holster()
  this.events.push({type:'switch'})
  this.notice('DROPPED '+label+'   /   '+weapons[this.slot].name+' READY')
 }
 switchTo(slot:number){
  if(this.handsFull||this.mode!=='active'||slot<0||slot>2||slot===this.slot)return
  this.slot=slot;this.load=this.aim=this.recoil=this.slash=this.flash=0;this.events.push({type:'switch'})
 }
 reload(){
  if(this.handsFull||this.mode!=='active'||this.load||!this.ammo[this.slot]||this.mag[this.slot]===weapons[this.slot].mag)return
  this.load=weapons[this.slot].load;this.events.push({type:'load'})
 }
 nearby(){
  return this.items.find(o=>o.type!=='shield'&&dist(this.p,o)<1.95&&stop(this.p,o.x-this.p.x,o.z-this.p.z,1)>=1&&
    (o.type==='case'?!this.handsFull:o.type==='heal'?this.meds<this.medCapacity:true))
 }
 interact(){
  if(this.mode!=='active')return
  if(this.carry && dist(this.p,exit)<2.4){
   const delivered=this.carry.length
   for(let i=0;i<delivered;i++)this.events.push({type:'extract'})
   if(this.handsFull)this.holster()
   this.carry='';this.secured+=delivered
   this.notice(delivered===2?'TWO CASES SECURED':'CASE SECURED')
   if(this.secured===3){
    this.mode='countdown';this.delay=3;this.wave++;this.resetInput()
    this.load=this.flash=this.recoil=this.slash=this.aim=0;this.secured=0
    this.spawnWave()
   }
   return
  }
  const o=this.nearby();if(!o)return
  this.items.splice(this.items.indexOf(o),1)
  if(o.type==='case'){
   this.carry+=o.label
   if(this.handsFull)this.holster()
   this.notice(this.handsFull?'HANDS FULL   /   WEAPON STOWED':'CASE '+o.label+'   /   RETURN OR TAKE A SECOND')
  }
  if(o.type==='heal'){this.meds++;this.notice('+1 MEDKIT')}
  if(o.type==='ammo'){this.ammo[0]+=60;this.ammo[1]+=17;this.notice('+77 ROUNDS')}
  this.events.push({type:'pickup',value:o.type==='ammo'?77:0})
 }
 collectShield(){
  // Repair one equipped plate first; most damaged wins, ties follow HUD order.
  let slot=-1
  for(let i=0;i<4;i++)if(this.shields[i]>0&&this.shields[i]<maxShield&&(slot<0||this.shields[i]<this.shields[slot]))slot=i
  if(slot<0)slot=this.shields.indexOf(0)
  if(slot<0)return false
  this.shields[slot]=maxShield
  this.notice(shieldDirections[slot].toUpperCase()+' SHIELD RESTORED')
  this.events.push({type:'pickup',value:0})
  return true
 }
 hitFrom(attacker:Point){
  const dx=attacker.x-this.p.x,dz=attacker.z-this.p.z
  const f=dx*Math.sin(this.yaw)-dz*Math.cos(this.yaw),r=dx*Math.cos(this.yaw)+dz*Math.sin(this.yaw)
  const slot=Math.abs(f)>=Math.abs(r)?(f>=0?0:1):(r>=0?3:2)
  if(this.shields[slot]>0)this.shields[slot]=Math.max(0,this.shields[slot]-5)
  else this.hp=Math.max(0,this.hp-9)
  this.hurt=.45;this.inv=.53;this.events.push({type:'hurt'})
  if(!this.hp){this.mode='dead';this.resetInput();this.events.push({type:'dead'})}
 }
 heal(){
  if(this.mode!=='active'||this.meds===0||this.hp===100)return
  this.meds--;this.hp=Math.min(100,this.hp+45);this.events.push({type:'heal'});this.notice('TREATED')
 }
 get offset(){return !this.handsFull&&this.slot===1?(this.lag+.009*Math.sin(this.clock*2.35))*(1-this.aim):0}
 get height(){return 1.58+.025*this.pace*Math.sin(this.walk*2)}
 attack(){
  const i=this.slot,w=weapons[i],knife=i===2
  if(this.handsFull||this.mode!=='active'||this.cool[i]>0||this.load)return
  if(!knife&&!this.mag[i]){this.reload();return}
  if(!knife){this.mag[i]--;this.flash=.065}else this.slash=.32
  this.cool[i]=w.delay
  const yaw=this.yaw+this.offset+(this.seed()-.5)*(.012+this.pace*.022)*(1-this.aim*.94)
  const dx=Math.sin(yaw),dz=-Math.cos(yaw),slope=Math.tan(this.pitch+this.recoil)
  const ground=slope<0?-this.height/slope:80
  let len=stop(this.p,dx,dz,Math.min(ground,knife?2.05:70),0,this.height,slope)
  let target:Enemy|undefined,crit=false
  for(const a of this.enemies){
   if(a.hp<=0)continue
   const x=a.x-this.p.x,z=a.z-this.p.z,forward=x*dx+z*dz,side=Math.abs(x*dz-z*dx)
   if(forward<=0||forward>len+.23)continue
   const h=this.height+forward*slope
   const head=!knife && Math.hypot(side,h-1.59)<.197
   if(!head && (side>(knife?.58:.32)||h<.02||h>1.63))continue
   if(forward>len&&!knife)continue
   if(knife&&stop(this.p,x,z,1,.03)<1)continue
   target=a;crit=head;len=forward
  }
  const hit={x:this.p.x+dx*len,z:this.p.z+dz*len,y:this.height+len*slope}
  this.events.push({type:'attack',weapon:i,...hit})
  if(target){
   const v=Math.min(target.hp,crit?w.dmg*4:w.dmg)
   target.hp-=v;target.pain=.145
   if(target.hp<=0)this.kills++
   const hitEvent={type:'hit',weapon:i,...hit,value:v,crit,kill:target.hp===0}
   this.events.push(hitEvent)
   this.combatXp+=xp(hitEvent)
   if(this.combatXp>=this.nextMedXp){
    this.medCapacity++
    this.notice('MEDKIT CAPACITY +1   /   '+this.medCapacity+' SLOTS')
   }
  }
  if(!knife)this.recoil=Math.min(.065,this.recoil+(.021+i*.018)*(1-.45*this.aim))
 }
 advance(dt:number){
  // A frame queued before Deploy or Resume can arrive with no elapsed time.
  if(!Number.isFinite(dt)||dt<=0)return
  if(this.mode==='countdown'){
   const elapsed=Math.min(dt,this.delay)
   this.delay-=elapsed;this.time+=elapsed;this.clock+=elapsed
   if(this.delay<=1e-7){this.delay=0;this.mode='active';this.events.push({type:'ready'})}
   return
  }
  if(this.mode!=='active')return
  const count=Math.max(1,Math.ceil(dt*90))
  for(let j=0;j<count&&this.mode==='active';j++)this.step(dt/count)
 }
 step(dt:number){
  this.clock+=dt;this.time+=dt
  const k=(s:string)=>Number(this.down.has(s)),x=k('KeyD')-k('KeyA'),z=k('KeyW')-k('KeyS')
  this.yaw+=(k('ArrowRight')-k('ArrowLeft'))*dt*2
  this.pitch=clamp(this.pitch+(k('ArrowUp')-k('ArrowDown'))*dt*1.45,-1.31,1.36)
  const sprint=(k('ShiftLeft')||k('ShiftRight'))&&this.stamina>1&&(x||z)&&!this.ads
  this.stamina=clamp(this.stamina+(sprint?-19:10)*dt,0,100)
  const v=dt*(sprint?6.5:this.ads?2.25:4.1)/Math.max(1,Math.hypot(x,z)),s=Math.sin(this.yaw),c=Math.cos(this.yaw)
  const before={...this.p}
  slide(this.p,(x*c+z*s)*v,(x*s-z*c)*v)
  for(const e of this.enemies){
   const d=dist(e,this.p)
   if(e.hp>0&&d<.61&&d>0)slide(this.p,(this.p.x-e.x)*(.61-d)/d,(this.p.z-e.z)*(.61-d)/d)
  }
  for(const o of this.items.filter(o=>o.type==='shield'&&dist(this.p,o)<.85&&stop(this.p,o.x-this.p.x,o.z-this.p.z,1)>=1)){
   if(this.collectShield())this.items.splice(this.items.indexOf(o),1)
  }
  const moved=dist(before,this.p)
  if(x||z)this.steps+=moved/.76
  this.walk+=moved*Math.PI/.76;this.pace+=(Math.min(1,moved/dt/4)-this.pace)*dt*12
  this.aim+=((!this.handsFull&&this.ads&&!this.load&&this.slot<2?1:0)-this.aim)*dt*19
  this.recoil*=Math.exp(-13*dt);this.lag*=Math.exp(-8*dt)
  this.inv=Math.max(0,this.inv-dt);this.hurt=Math.max(0,this.hurt-dt)
  this.flash=Math.max(0,this.flash-dt);this.slash=Math.max(0,this.slash-dt)
  for(let i=0;i<3;i++)this.cool[i]=Math.max(0,this.cool[i]-dt)
  if(this.load>0 && (this.load=Math.max(0,this.load-dt))===0){
   const i=this.slot,n=Math.min(weapons[i].mag-this.mag[i],this.ammo[i]);this.mag[i]+=n;this.ammo[i]-=n;this.events.push({type:'switch'})
  }
  if(this.tapped||(this.fire&&this.slot!==1))this.attack()
  this.tapped=false
  this.field.update(this.p)
  this.grid.reset(this.enemies)
  for(const a of this.enemies){
   if(a.hp<=0){a.dead+=dt;continue}
   a.cool-=dt;a.pain=Math.max(0,a.pain-dt)
   const d=dist(a,this.p),goal=this.field.goal(a,this.p),angle=Math.atan2(goal.x-a.x,goal.z-a.z)
   a.dir+=Math.atan2(Math.sin(angle-a.dir),Math.cos(angle-a.dir))*dt*10
   const speed=a.speed*(a.pain?.25:a.attack>0?.2:d<.86&&goal===this.p?0:1)
   let vx=Math.sin(angle)*speed,vz=Math.cos(angle)*speed
   for(const b of this.grid.near(a)){
    const l=dist(a,b)||.001
    if(l<.69){vx+=(a.x-b.x)*(.69-l)*5/l;vz+=(a.z-b.z)*(.69-l)*5/l}
   }
   const oldX=a.x,oldZ=a.z
   slide(a,vx*dt,vz*dt,.29);this.grid.move(a,oldX,oldZ);a.phase+=dt*(.88+speed*3.8)
   const clear=()=>stop(a,this.p.x-a.x,this.p.z-a.z,1,.01)>=1
   if(a.attack>0){
    a.attack=Math.max(0,a.attack-dt)
    if(!a.attack&&d<1.5&&!this.inv&&clear()){
     this.hitFrom(a)
     if(!this.hp)break
    }
   }else if(d<1.26&&a.cool<=0&&clear()){a.attack=.3;a.cool=1.25;this.events.push({type:'growl',x:a.x,y:1.54,z:a.z})}
  }
 }
}
