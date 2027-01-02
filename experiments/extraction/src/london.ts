import * as T from 'three'
import {Shape,paint,light,PI,fogColor,fogDensity} from './graphics.ts'
import type {C} from './graphics.ts'
import {solids,rng,exit} from './layout.ts'

export type Lamp={p:T.Vector3,tone:string,r:number,ground:boolean}
const rand=rng(153)
function letters(c:C,s:string,x:number,y:number,w:number,font:string,ink:string){
 c.fillStyle=ink;c.font=font;c.textAlign='center';c.textBaseline='middle';c.fillText(s,x,y,w)
}
function grain(c:C,strength:number){
 const {width:w,height:h}=c.canvas,a=c.getImageData(0,0,w,h),d=a.data
 for(let i=0;i<d.length;i+=4){
  const n=(rand()-.5)*strength;d[i]+=n;d[i+1]+=n;d[i+2]+=n
 }
 c.putImageData(a,0,0)
}
function label(text:string,bg:string,fg:string){
 return paint(512,96,c=>{
  c.fillStyle=bg;c.fillRect(0,0,512,96);c.strokeStyle=fg;c.lineWidth=2;c.strokeRect(5,5,502,86)
  letters(c,text,256,50,464,'bold 58px Georgia, serif',fg);grain(c,11)
 })
}
function brick(){
 return paint(768,768,c=>{
  c.fillStyle='#101820';c.fillRect(0,0,768,768)
  for(let y=0;y<768;y+=8)for(let x=-(y%16?11:0);x<768;x+=22){
   const v=.5+rand()*.65;c.fillStyle='rgb('+[63*v,46*v,44*v].join(',')+')';c.fillRect(x,y,21.5,7.4)
   c.fillStyle='#96909645';c.fillRect(x,y,21,.85)
  }
  const grad=c.createLinearGradient(0,0,0,768);grad.addColorStop(0,'#1c3b5777');grad.addColorStop(.53,'#13283b66');grad.addColorStop(1,'#090e19b6')
  c.fillStyle=grad;c.fillRect(0,0,768,768)
  c.globalCompositeOperation='lighter';light(c,149,670,175,'#ad571a');light(c,590,670,125,'#99541c')
  c.globalCompositeOperation='source-over';grain(c,15)
 })
}
function glass(lit:boolean){
 return paint(128,192,c=>{
  const grad=c.createLinearGradient(0,0,0,192)
  grad.addColorStop(0,lit?'#865131':'#0c1623');grad.addColorStop(.63,lit?'#ffce7b':'#244050');grad.addColorStop(1,lit?'#cf8045':'#0b121d')
  c.fillStyle=grad;c.fillRect(0,0,128,192)
  for(let i=0;i<18;i++){c.fillStyle='#0a152247';c.fillRect(rand()*128,0,rand()*4,192)}
  c.fillStyle='#0a141c';for(let x=0;x<=128;x+=64)c.fillRect(x-3,0,6,192)
  for(let y=0;y<=192;y+=64)c.fillRect(0,y-3,128,6)
  for(let i=0;i<9;i++)c.fillRect(rand()*128,163+rand()*28,rand()*27,40)
  grain(c,15)
 })
}
function street(lamps:Lamp[]){
 const tile=paint(512,512,c=>{
  c.fillStyle='#090f1a';c.fillRect(0,0,512,512)
  for(let y=0;y<512;y+=16)for(let x=-(y%32?16:0);x<512;x+=32){
   let v=rand()*16;c.fillStyle='rgb('+[15+v,23+v,31+v].join(',')+')'
   c.beginPath();c.roundRect(x,y,30.8,15,3);c.fill()
   c.fillStyle='#8fa2a84c';c.fillRect(x+3,y,25,1.1)
   c.fillStyle='#090e1899';c.fillRect(x+3,y+13,26,2)
  }
  grain(c,20)
 })
 return paint(2048,2816,c=>{
  const img=tile.tex.image as HTMLCanvasElement
  c.fillStyle=c.createPattern(img,'repeat')!;c.fillRect(0,0,2048,2816)
  c.save();c.translate(1024,1408);c.scale(64,64)
  for(const side of [-1,1]){
   c.fillStyle='#34404b';c.fillRect(side===1?5:-7,-22,2,44)
   c.fillStyle='#151e29';for(let i=-22;i<22;i+=.85)c.fillRect(side===1?5:-7,i,2,.036)
   c.fillRect(side*6,-22,.025,44)
   c.fillStyle='#68747a';c.fillRect(side*5,-22,.09,44)
   c.fillStyle='#aa8337';for(const dx of [4.71,4.86])c.fillRect(side*dx,-22,.045,44)
  }
  for(let i=0;i<630;i++){c.fillStyle='#080b1499';c.fillRect(rand()*32-16,rand()*44-22,rand()*.2,rand()*.09)}
  c.globalCompositeOperation='lighter'
  for(const a of lamps)light(c,a.p.x,a.p.z,a.r*1.45,a.tone)
  light(c,exit.x,exit.z,3.4,'#0b7e78')
  c.globalCompositeOperation='source-over'
  for(const b of solids){
   c.fillStyle='#03081296';c.shadowBlur=42;c.shadowColor='#030811'
   c.fillRect(b.x-b.w/2-.1,b.z-b.d/2-.1,b.w+.2,b.d+.2)
  }
  c.shadowBlur=0;c.strokeStyle='#82ffe3';c.lineWidth=.048
  c.beginPath();c.arc(0,exit.z,2.35,0,PI*2);c.stroke()
  c.setLineDash([.28,.23]);c.lineWidth=.16;c.beginPath();c.arc(0,exit.z,2.12,0,PI*2);c.stroke()
  c.restore()
  const image=c.getImageData(0,0,2048,2816),d=image.data
  for(let y=0;y<2816;y++){
   const wobble=2*Math.sin(y*.025)+Math.sin(y*.083)
   for(let x=0;x<2048;x++){
    const j=(y*2048+x)*4,m=Math.sin(x*.024+wobble)+Math.sin(y*.072+x*.01)+Math.cos((x+y)*.04)
    const t=rand();d[j+3]=Math.max(80,Math.min(250,176+29*m+70*(t-.4)))
    if(t>.987){d[j]+=34;d[j+1]+=40;d[j+2]+=50}
   }
  }
  c.putImageData(image,0,0)
 },true)
}
export function district(){
 const scene=new T.Scene(),lamps:Lamp[]=[]
 scene.fog=new T.FogExp2(fogColor,fogDensity)
 const lamp=(x:number,y:number,z:number,tone='#ff9a3b',r=2,ground=false)=>lamps.push({p:new T.Vector3(x,y,z),tone,r,ground})
 const wall=brick(),windows=[glass(false),glass(true)],grey=0x404956,iron=0x15212b
 const names=['THE BLACK HARE','MARLOW & SONS','KING’S HALL','MERCER BOOKS','BELL STREET','NIGHT PHARMACY','THE YORK','RAILWAY ARMS']
 const tones=[0x581b16,0x1a3d40,0x273540,0x224342,0x412737,0x215052,0x4b2627,0x314134]
 const fronts=names.map((s,i)=>label(s,i%2?'#152f31':'#401a16','#ffce84'))
 function shop(x:number,z:number,angle:number,w:number,n:number,levels:number){
  const s=new Shape(),h=levels*2.94+3.8,color=tones[n%8],m=Math.max(1,Math.floor(w/1.47))
  s.panel(0,h/2,0,w,h,0xffffff,wall)
  for(const y of [3.67,h-.35,h])s.box(0,y,.04,w+.02,.17,.32,grey)
  for(let j=0;j<levels;j++){
   const y=5.15+j*2.94
   for(let i=0;i<m;i++){
    const a=(i+.5)*w/m-w/2,lit=rand()<.24
    s.panel(a,y,.035,1.01,1.79,lit?0xfbdac1:0xcacccc,windows[+lit])
    s.box(a,y-.928,.119,1.23,.117,.22,0x50545b)
    s.box(a,y+.971,.07,1.21,.15,.15,0x45454a)
   }
  }
  s.box(0,1.67,.09,w,3.33,.17,color)
  s.box(0,3.13,.2,w-.05,.71,.19,iron)
  s.panel(0,3.12,.308,w-.18,.61,0xffffff,fronts[n%8])
  s.box(0,2.66,.2,w,.095,.54,grey)
  for(let i=0;i<m;i++){
   const a=(i+.5)*w/m-w/2
   s.panel(a,1.48,.188,w/m-.155,1.96,i===0?0x735b50:0xcba779,windows[1])
   s.box(a, .275,.17,w/m-.1,.36,.1,iron)
   if(i===0){s.box(a,.64,.213,w/m-.24,1.23,.06,color);s.box(a+.36,1.1,.26,.09,.07,.09,0xffbc62)}
  }
  for(const side of [-1,1]){
   const u=side*(w/2-.115)
   s.box(u,1.46,.24,.23,2.86,.285,color);s.box(u,1.45,.395,.064,2.42,.03,0x927249)
   s.box(u,2.58,.32,.36,.22,.39,0x594e42)
   s.box(u,h/2+1.9,.128,.095,h-3.6,.095,iron)
  }
  s.box(0,h+.71,-1.02,w,1.35,2.13,0x111d29)
  s.box(w*.27,h+1.25,-.75,.68,2.4,.73,0x2b2a31)
  for(const a of [.16,.39])s.tube(w*.27+a-.27,h+2.6,-.75,.087,.4,0x3d3537,.112,6)
  s.build(scene,x,0,z,angle)
 }
 for(const side of [-1,1]){
  for(const n of [-1,1]){
   for(const i of [-1,1]){
    shop(7*side,10*n+i*3.25,-side*PI/2,6.5,+(side===1)*4+ +(n===-1)*2+ +(i===-1),3+(i===n?1:0))
    shop(12*side,10*n+i*3.25,side*PI/2,6.5,4+ +(n>0),3)
   }
   for(const j of [-1,1])shop(9.5*side,10*n+6.5*j,j===1?0:PI,5,1+ +(side>0),3)
  }
  for(let j=0;j<7;j++)shop(16.37*side,-19.5+j*6.5,-side*PI/2,6.5,j%8,2+j%3)
  for(let i=0;i<5;i++)shop(-13+i*6.5,22.4*side,side>0?PI:0,6.5,i+1,i===2?1:2)
 }
 const stone=0x766352
 const clock=paint(256,256,c=>{
  c.fillStyle='#131b23';c.fillRect(0,0,256,256);c.fillStyle='#ffe1a2';c.beginPath();c.arc(128,128,121,0,PI*2);c.fill()
  c.translate(128,128);c.fillStyle='#252028'
  for(let j=0;j<60;j++){c.rotate(PI/30);c.fillRect(-2,-117,4,j%5===4?25:8)}
  c.rotate(-1.17);c.fillRect(-5,-71,10,81);c.rotate(2.2);c.fillRect(-3,-94,6,101)
 })
 const tower=new Shape()
 tower.box(0,8,0,4.5,16,4.5,stone)
 for(let j=-2;j<=2;j++)tower.box(j*.85,8,2.29,.12,16,.16,0xa4906d)
 for(const y of [10,12,16,21,21.4])tower.box(0,y,0,5,.34,5,stone)
 tower.box(0,18.5,0,4.51,4.65,4.51,0x38404a);tower.panel(0,18.5,2.28,4.1,4.1,0xffffff,clock)
 for(const i of [-1,1])tower.tube(i*2.2,20.8,2.16,.28,5.4,stone,.015)
 tower.tube(0,24,0,3.6,5.1,0x27303c,1.17,4);tower.box(0,27,0,1.4,1.7,1.4,stone);tower.tube(0,30.2,0,1.4,5.1,0x172531,.02,5)
 tower.build(scene,-1.6,-5,-25.2)
 lamp(-1.6,13.5,-22.8,'#e8a759',3)
 const tel=label('TELEPHONE','#ffe8bb','#211718'),line=label('15   TOWER HILL','#161c22','#ffc76f')
 for(const b of solids){
  const s=new Shape(),{x,z,kind}=b
  if(kind==='block')continue
  if(kind==='lamp'){
   s.tube(0,1.87,0,.095,3.76,iron,.055)
   for(const [y,r,h] of [[.42,.17,.84],[.9,.14,.14],[3.6,.16,.14],[4.36,.32,.1],[4.62,.046,.23]])s.tube(0,y,0,r,h,iron)
   s.tube(0,4.01,0,.15,.59,0xffe6a4,.253,6)
   s.tube(0,4.48,0,.31,.24,iron,.042,6)
   for(const a of [-1,1])s.box(.145*a,4,.105,.025,.63,.055,iron)
   lamp(x,4,z,'#ff9b39',2.15);lamp(x,4,z,'#ffc763',.83)
  }
  if(kind==='rail'){
   for(let i=-10;i<=10;i++){s.box(0,.58,i*.21,.04,1.16,.039,iron);s.tube(0,1.18,i*.21,.062,.16,iron,0,5)}
   for(const y of [.19,.98,1.1])s.box(0,y,0,.057,.055,4.28,iron)
  }
  if(kind==='bus'){
   const red=0xa01e1c
   s.box(0,2.12,0,2.65,3.77,8.4,red);s.box(0,4.02,0,2.65,.15,8.5,0x571b1b)
   for(let j of [-1,1]){
    for(let y of [1.53,3.13]){
     for(let k=-3;k<=3;k++)s.box(1.33*j,y,k*1.155,.04,1.01,1.05,0x0d1921)
     for(let k of [-1,1])s.box(k*.62,y,4.21*j,1.16,1.045,.06,0x101d23)
    }
    s.box(0,.32,4.225*j,2.72,.21,.16,0x1c2830)
    for(const a of [-1,1]){
     s.box(1.06*a,.76,j*4.225,.32,.17,.1,j===1?0xffba61:0xff4738)
     lamp(x+1.06*a,.76,z+j*4.3,j===1?'#ffb04c':'#eb2009',1.15)
     s.box(a*.86,1.54,j*4.26,.034,1.02,.055,0x465765)
     s.box(a*1.28,.54,2.74*j,.3,.94,.99,0x10141c)
    }
   }
   s.box(0,.76,4.238,1.36,.39,.074,iron)
   for(let i=0;i<4;i++)s.box(0,.625+i*.09,4.28,1.26,.021,.035,0x41505b)
   s.panel(0,2.33,4.257,2.21,.386,0xffffff,line)
   s.box(0,2.565,4.24,2.64,.047,.045,0xb4916a)
   for(let i=0;i<24;i++)s.panel(rand()*2.4-1.2,1.2+rand()*2.3,4.246,.008+rand()*.03,.04+rand()*.5,0x131822)
  }
  if(kind==='phone'){
   s.box(0,1.31,0,1.12,2.62,1.12,0x9f1118)
   s.box(0,2.62,0,1.23,.09,1.23,0xc92321);s.oval(0,2.65,0,1.22,.32,1.22,0xa81316)
   for(let i=0;i<4;i++){
    const side=new Shape();side.panel(0,2.39,.57,1.0,.202,0xffffff,tel)
    for(let j=-1;j<=1;j++)for(let k=0;k<7;k++)side.panel(.292*j,.43+k*.254,.572,.243,.214,k>4?0xad663f:0x341e24)
    side.box(-.462,1.12,.6,.043,.29,.048,0xdcb479)
    side.build(scene,x,0,z,i*PI/2)
   }
   lamp(x,2.46,z+.65,'#ff733c',.88)
  }
  if(kind==='crate'){
   s.box(0,.56,0,2,1.12,1.3,0x413733)
   for(const j of [-1,1])s.box(0,.56+j*.46,0,2.04,.125,1.36,0x685448)
   for(const i of [-1,0,1])s.box(.79*i,.56,0,.1,1.16,1.38,0x1c252a)
  }
  if(kind==='barrier'){
   s.box(0,.41,0,2.6,.82,.58,0x4c5459);s.box(0,.1,0,2.61,.2,.68,grey)
   for(let j=-4;j<=4;j++)s.box(j*.27,.64,0,.26,.24,.59,j%2?0x1e1c1b:0xe59a30)
  }
  s.build(scene,x,0,z)
 }
 for(const x of [-1.87,1.87]){
  const obj=new Shape();obj.tube(0,.26,0,.074,.52,0x5cffe8);obj.tube(0,.085,0,.145,.17,iron)
  obj.build(scene,x,0,exit.z);lamp(x,.4,exit.z,'#33ffdb',1.46,true)
 }
 const s=new Shape()
 s.face([-16.5,0,22.5],[16.5,0,22.5],[16.5,0,-22.5],[-16.5,0,-22.5],0xffffff,street(lamps))
 const road=s.build(scene)
 return {scene,road,lamps}
}
