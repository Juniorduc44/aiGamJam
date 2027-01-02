import * as T from 'three'
import {Display,light,PI} from './graphics.ts'
import {arsenal,infected,props} from './models.ts'
import {district} from './london.ts'
import {exit,clamp,stop,dist,rng} from './layout.ts'
import type {Game,Item,Event} from './sim.ts'
import type {C} from './graphics.ts'
const v=new T.Vector3(),r=rng(338)
type Particle={x:number,y:number,z:number,vx:number,vy:number,vz:number,t:number,kind:string}
export class World{
 cam=new T.PerspectiveCamera(68,1,.055,108);gunCam=new T.PerspectiveCamera(58,1,.021,4)
 display:Display; map=district();arms=new T.Scene();pose=arsenal(this.arms)
 actors:ReturnType<typeof infected>[]=[];templates=props();items=new Map<Item,T.Group>()
 rain=Array.from({length:530},()=>[r(),r(),r()]);sparks:Particle[]=[]
 fx:C;tracer?:{x:number,y:number,z:number,t:number};lastTime=0;last?:Game
 constructor(){
  this.display=new Display(document.querySelector('#world')!)
  this.fx=document.querySelector<HTMLCanvasElement>('#fx')!.getContext('2d')!
  this.resize()
 }
 resize(){
  this.display.resize()
  const k=Math.min(devicePixelRatio,1.6),c=this.fx
  c.canvas.width=innerWidth*k;c.canvas.height=innerHeight*k;c.setTransform(k,0,0,k,0,0)
  for(const cam of [this.cam,this.gunCam]){cam.aspect=innerWidth/innerHeight;cam.updateProjectionMatrix()}
 }
 screen(x:number,y:number,z:number){
  v.set(x,y,z).project(this.cam)
  return v.z>1||v.z<0?null:{x:(1+v.x)*innerWidth/2,y:(1-v.y)*innerHeight/2}
 }
 event(e:Event,g:Game){
  if(e.type!=='attack'&&e.type!=='hit')return
  const shot=e.type==='attack'
  if(shot&&e.weapon===2)return
  if(shot){
   this.tracer={x:e.x!,y:e.y!,z:e.z!,t:g.clock}
   const a=g.yaw
   this.sparks.push({kind:'shell',t:.57,x:g.p.x+Math.sin(a)*.48+Math.cos(a)*.12,y:g.height-.11,z:g.p.z-Math.cos(a)*.48+Math.sin(a)*.12,vx:Math.cos(a)*1.6,vy:1.31,vz:Math.sin(a)*1.6})
  }
  for(let i=0;i<(shot?5:12);i++)this.sparks.push({x:e.x!,y:e.y!,z:e.z!,kind:shot?'spark':'red',t:.22+Math.random()*.2,vx:(Math.random()-.5)*2,vy:Math.random()*2,vz:(Math.random()-.5)*2})
 }
 draw(g:Game,titleTime:number){
  const {scene,road,lamps}=this.map,c=this.fx,w=innerWidth,h=innerHeight,menu=g.mode==='title'
  const time=menu?titleTime:g.clock
  if(this.last!==g){this.last=g;this.lastTime=0;this.sparks=[];this.tracer=undefined}
  const dt=g.clock-this.lastTime;this.lastTime=g.clock
  this.cam.position.set(g.p.x,g.height,g.p.z)
  this.cam.rotation.set(menu?.039:g.pitch+g.recoil,menu?.138:-g.yaw,.003*g.pace*Math.cos(g.walk),'YXZ')
  this.cam.fov=menu?72:68-16*g.aim;this.cam.updateProjectionMatrix()
  for(const [o,b] of this.items)if(!g.items.includes(o)){scene.remove(b);this.items.delete(o)}
  for(const o of g.items){
   if(!this.items.has(o)){const p=this.templates[o.type].clone();scene.add(p);this.items.set(o,p)}
   const b=this.items.get(o)!;b.position.set(o.x,.06+Math.sin(o.z+time*2)*.02,o.z);b.rotation.y=o.z*3
  }
  for(let i=0;i<Math.max(this.actors.length,g.enemies.length);i++){
   const a=g.enemies[i]
   if(!this.actors[i]){this.actors[i]=infected(i);scene.add(this.actors[i].root)}
   const obj=this.actors[i];obj.root.visible=!!a&&a.dead<3.2
   if(obj.root.visible)obj.update(a,dist(a,g.p))
  }
  this.pose(g)
  this.display.render(scene,this.cam,road,this.arms,this.gunCam,!menu,time,g.flash/.065)
  c.clearRect(0,0,w,h);c.save();c.globalCompositeOperation='lighter'
  const glow=(x:number,y:number,z:number,ink:string,radius:number,ground:boolean)=>{
   const p=this.screen(x,y,z);if(!p||p.x< -100||p.x>w+100)return
   const d=Math.max(1,Math.hypot(x-g.p.x,z-g.p.z))
   if(stop(g.p,x-g.p.x,z-g.p.z,1,0,g.height,y-g.height)<.925)return
   c.globalAlpha=Math.min(.63,9/d)
   const size=Math.min(h*.33,h*radius/d)
   light(c,p.x,p.y,size,ink,ground?.285:1.1)
   if(!ground){
    light(c,p.x,p.y,size*.71,ink,.037)
    const reflection=this.screen(x,-y,z)
    if(reflection){c.globalAlpha*=.44;light(c,reflection.x,reflection.y,size*.23,ink,4)}
   }
  }
  for(const a of lamps)glow(a.p.x,a.p.y,a.p.z,a.tone,a.r,a.ground)
  for(const o of g.items){
   const ink=o.type==='case'?'#ffb013':o.type==='heal'?'#28ffbf':o.type==='shield'?'#c5aeff':'#55acff'
   glow(o.x,.16,o.z,ink,1.1,true)
  }
  if(g.flash>0){
   const t=g.flash/.065,x=w*.5+(g.slot===0?.03:.1)*h*(1-g.aim),y=h*(.59-(g.slot===0?.005:.04)*g.aim)
   c.globalAlpha=t;light(c,x,y,h*.24,'#ff8733');light(c,x,y,h*.067,'#fff4cc')
   light(c,x,.86*h,.34*h,'#a25219',.52)
   c.fillStyle='#fff8cc';c.beginPath()
   for(let j=0;j<16;j++){
    const a=j*PI/8+g.time*11,l=h*(j%2?.009:.032+r()*.042)
    c.lineTo(x+Math.cos(a)*l,y+Math.sin(a)*l)
   }
   c.fill()
   if(this.tracer&&g.clock-this.tracer.t<.04){
    const p=this.screen(this.tracer.x,this.tracer.y,this.tracer.z)
    if(p){c.beginPath();c.moveTo(x,y);c.lineTo(p.x,p.y);c.strokeStyle='#ffdb8a';c.lineWidth=1.7;c.stroke()}
   }
  }
  c.restore()
  for(const a of this.sparks){
   a.t-=dt;a.x+=a.vx*dt;a.y+=a.vy*dt;a.z+=a.vz*dt;a.vy-=9*dt
   const p=this.screen(a.x,a.y,a.z)
   if(!p)continue
   c.save();c.translate(p.x,p.y);c.rotate(a.t*27);c.fillStyle=a.kind==='red'?'#9a2421':a.kind==='shell'?'#eec166':'#ffcc79'
   const l=a.kind==='shell'?h*.022:clamp(39/dist(a,g.p),1,8);c.fillRect(-l/2,-l/5,l,l*.42);c.restore()
  }
  this.sparks=this.sparks.filter(x=>x.t>0&&x.y>0)
  c.beginPath();c.strokeStyle='#c6e8ff40';c.lineWidth=.88
  for(const [u,b,l] of this.rain){
   const x=((u+time*.086*l)%1)*w,y=((b+time*(.63+l*.84))%1)*h
   c.moveTo(x,y);c.lineTo(x+1.55*l,y+3+14*l*l)
  }
  c.stroke()
  const shade=c.createRadialGradient(w/2,h/2,h*.18,w/2,h/2,Math.hypot(w,h)*.54)
  shade.addColorStop(0,'#01081600');shade.addColorStop(1,g.hurt>0?'#af100daf':'#000612b8');c.fillStyle=shade;c.fillRect(0,0,w,h)
  if(menu)return
  for(const o of g.items.filter(i=>i.type==='case'&&!g.handsFull))this.marker(g,o.x,o.z,o.label,'#ffcf68')
  if(g.carry||dist(g.p,exit)<8)this.marker(g,exit.x,exit.z,'EX','#63f8d7')
 }
 marker(g:Game,x:number,z:number,id:string,color:string){
  const c=this.fx,w=innerWidth,h=innerHeight,d=dist(g.p,{x,z})
  if(d<1.8)return
  const p=this.screen(x,1.37,z),rel=Math.atan2(x-g.p.x,g.p.z-z)-g.yaw
  const edge=!p||p.x<36||p.x>w-36||p.y<145||p.y>h-130
  const X=edge?clamp(w*.5+Math.sin(rel)*w*.61,36,w-36):p.x
  const Y=edge?h*.51-Math.cos(rel)*h*.245:p.y-40
  c.save();c.translate(X,Y);c.fillStyle='#06111ce8';c.strokeStyle=color;c.lineWidth=1.6
  c.rotate(PI/4);c.fillRect(-11,-11,22,22);c.strokeRect(-11,-11,22,22);c.rotate(-PI/4)
  c.font='bold 12px monospace';c.textAlign='center';c.fillStyle=color;c.fillText(id,0,4)
  c.shadowColor='black';c.shadowBlur=5;c.fillText(Math.round(d)+'m',0,31)
  if(!edge){c.beginPath();c.moveTo(0,35);c.lineTo(0,34+Math.min(120,h*.51/d));c.stroke()}
  c.restore()
 }
}
