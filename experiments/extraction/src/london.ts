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
  c.fillStyle=bg;c.fillRect(0,0,512,96)
  wash(c,0,0,512,96,'#040c16ca','#00000000','#27160355')
  c.strokeStyle=fg;c.lineWidth=1.7;c.strokeRect(5,5,502,86);c.strokeRect(9,10,494,76)
  for(const x of [23,489]){c.fillStyle=fg;c.beginPath();c.arc(x,48,4,0,PI*2);c.fill()}
  letters(c,text,256,50,430,'bold 58px Georgia, serif',fg);grain(c,11)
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
  streak(c,0,0,768,768,5100)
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

// The bus, telephone castings and shop windows share baked surfaces. Rain,
// glass highlights and interior silhouettes cost no per-frame draw calls.
function wash(c:C,x:number,y:number,w:number,h:number,...colors:string[]){
 const g=c.createLinearGradient(x,y,x,y+h)
 colors.forEach((color,i)=>g.addColorStop(i/(colors.length-1),color))
 c.fillStyle=g;c.fillRect(x,y,w,h)
}
function trim(c:C,x:number,y:number,w:number,h:number,fill:string,stroke:string,r=0,width=2){
 c.beginPath();c.roundRect(x,y,w,h,r);c.fillStyle=fill;c.fill()
 c.strokeStyle=stroke;c.lineWidth=width;c.stroke()
}
function streak(c:C,x:number,y:number,w:number,h:number,count:number){
 for(let i=0;i<count;i++){
  const px=x+w*rand(),py=y+h*rand()
  c.fillStyle=i%3?'#93ced035':'#0a111a45'
  c.fillRect(px,py,.6+rand()*1.5,1+rand()**4*Math.min(56,y+h-py))
 }
}
function busEnd(front:boolean){
 return paint(512,768,c=>{
  wash(c,0,0,512,768,'#511925','#c7292a','#8e1521','#ac151f','#671522')
  for(const y of [39,386]){
   trim(c,12,y,488,245,'#0c1720','#44151b',27,7)
   c.save();c.beginPath();c.roundRect(22,y+11,468,222,19);c.clip()
   wash(c,20,y,472,246,'#06111b','#294450','#121c28','#0a1016')
   c.fillStyle='#040910';c.fillRect(20,y+190,472,55)
   for(let i=0;i<5;i++){
    const x=45+i*94
    trim(c,x,y+139,66,70,'#101823','#354047',11,3)
    c.fillStyle='#b17a44';c.fillRect(x+5,y+135,53,4)
    c.fillStyle='#fdb45766';c.fillRect(x-6,y+23,61,5)
    c.fillStyle='#d6b06755';c.fillRect(x-13,y+30,3,162)
   }
   for(const x of [95,345]){
    c.fillStyle='#93c4d21b'
    c.beginPath();c.moveTo(x,y);c.lineTo(x+54,y);c.lineTo(x-13,y+228);c.lineTo(x-56,y+228);c.fill()
   }
   light(c,71,y+88,100,'#eb9441',.76)
   light(c,441,y+84,60,'#b77537',.75)
   streak(c,20,y+8,472,220,540)
   c.fillStyle='#07121a';c.fillRect(252,y,9,240)
   if(y>350&&front){
    for(const x of [140,361]){
     c.strokeStyle='#06090c';c.lineWidth=6;c.beginPath();c.moveTo(x+38,y+237);c.lineTo(x-70,y+113)
     c.moveTo(x-77,y+49);c.lineTo(x-57,y+177);c.stroke()
    }
   }
   c.restore()
  }
  trim(c,19,293,474,85,'#11171a','#5f3227',6,4)
  c.shadowColor='#ffa12b';c.shadowBlur=8
  letters(c,'15',85,339,102,'bold 77px sans-serif','#fff0a5')
  letters(c,front?'TOWER HILL':'ALDWYCH',316,339,317,'bold 55px sans-serif','#ffc661')
  c.shadowBlur=0
  c.fillStyle='#14162b5a';for(let y=297;y<377;y+=4)c.fillRect(24,y,465,1)
  c.fillStyle='#b93b3c';c.fillRect(11,639,490,3)
  letters(c,'LT  624',130,667,88,'bold 16px sans-serif','#ecba9d')
  trim(c,164,657,184,68,'#121921','#39232b',6)
  c.fillStyle='#4e555c';for(let j=0;j<6;j++)c.fillRect(170,664+j*10,172,3)
  for(const x of [49,463]){
   trim(c,x-33,659,66,65,'#181f28','#4e1f22',12,3)
   trim(c,x-25,666,50,30,front?'#fff1ac':'#ff5639','#223643',6)
   trim(c,x-25,700,50,13,'#ed7e32','#262528',3)
  }
  trim(c,208,730,96,28,front?'#efdcc0':'#f5ba36','#2b161c',3)
  letters(c,'GN16 KXU',256,746,90,'bold 18px sans-serif','#262633')
  streak(c,0,0,512,768,1500);grain(c,12)
 })
}
function busSide(){
 return paint(1024,512,c=>{
  wash(c,0,0,1024,512,'#421726','#b71823','#881323','#c42b30','#521123')
  for(const y of [20,250])for(let x=12;x<1000;x+=143){
   trim(c,x,y,136,153,'#10202b','#240f1a',8,6)
   wash(c,x+5,y+7,126,136,'#0e1721','#2c4656','#14232c','#0a1117')
   c.fillStyle='#d5a45280';c.fillRect(x+23,y+32,90,4);c.fillRect(x+30,y+32,3,99)
   for(let i=0;i<2;i++)trim(c,x+22+57*i,y+97,39,44,'#0e1725','#061018',7)
   c.fillStyle='#07131d';c.fillRect(x,y+43,136,5)
   c.fillStyle='#60859a';c.fillRect(x+5,y+147,126,2)
   streak(c,x,y,135,145,113)
  }
  trim(c,100,181,824,62,'#142f36','#c19c67',3)
  letters(c,'M A R L O W    •    L O N D O N     1 8 9 2',512,214,790,'bold 35px Georgia,serif','#e0ce9a')
  c.fillStyle='#7c1721';for(let i=0;i<7;i++)c.fillRect(143*i,400,2,114)
  for(const x of [178,846]){
   c.fillStyle='#09131b';c.beginPath();c.arc(x,491,76,0,PI*2);c.fill()
  }
  streak(c,0,0,1024,512,2800);grain(c,13)
 })
}
function phoneFace(){
 return paint(320,768,c=>{
  wash(c,0,0,320,768,'#521526','#df3626','#942026','#841222','#390f1b')
  for(const x of [0,286]){
   trim(c,x,0,34,768,'#531321','#ad342a')
   wash(c,x+4,0,19,768,'#e04832','#981920','#440c19')
   c.fillStyle='#f9875140';c.fillRect(x+4,0,3,768)
  }
  trim(c,19,23,282,71,'#f8cd87','#691820',5,5)
  light(c,159,56,152,'#fff9cb',.26)
  letters(c,'TELEPHONE',160,61,264,'bold 40px Georgia,serif','#30171c')
  trim(c,29,113,262,602,'#681522','#b33226',4,5)
  for(let j=0;j<8;j++)for(let i=0;i<3;i++){
   const x=47+[0,53,186][i],y=132+64*j,w=i===1?120:40
   trim(c,x,y,w,54,'#101922','#340c13',2,3)
   wash(c,x+1,y+1,w-2,52,j<2?'#9e542d':'#1d2d37',j<2?'#543126':'#111626')
   c.fillStyle='#83d5ee33';c.fillRect(x+3,y+2,w*.15,51)
   c.fillStyle='#f69a6f88';c.fillRect(x,y+54,w,2)
   if(i===1&&j>=2&&j<6){
    c.fillStyle='#060e15';c.fillRect(x+20,y+1,76,52)
    c.fillStyle=j===2?'#70ae94':'#434446';c.fillRect(x+37,y+6,47,10)
    c.fillStyle='#806546';c.fillRect(x+27,y+3,6,48)
   }
   streak(c,x,y,w,53,29)
  }
  trim(c,43,650,234,49,'#70131a','#a72a1f',3)
  trim(c,51,656,218,36,'#841922','#44191a')
  streak(c,0,0,320,730,1100);grain(c,14)
 })
}
function displayWindow(style:number){
 return paint(256,320,c=>{
  const dark=style===2
  wash(c,0,0,256,320,'#231920',dark?'#314655':'#c47c43',dark?'#192630':'#fac477','#281c21')
  for(const x of [41,202]){
   c.fillStyle='#30242a';c.fillRect(x,0,3,44)
   c.beginPath();c.moveTo(x-26,62);c.lineTo(x,32);c.lineTo(x+26,62);c.fill()
   if(!dark)light(c,x,66,68,'#ffe297',.68)
  }
  for(let j=0;j<3;j++){
   const y=175+j*53
   c.fillStyle='#161924';c.fillRect(0,y,256,6)
   for(let x=8;x<246;x+=10+rand()*13){
    const h=16+rand()*26,w=8+rand()*7
    c.fillStyle=['#704026','#38302c','#34332c','#392327','#1c2530'][Math.floor(rand()*5)]
    c.fillRect(x,y-h,w,h)
    if(style!==1)c.fillRect(x+w*.25,y-h-7,w*.5,9)
    c.fillStyle='#ffc17955';c.fillRect(x+2,y-h+4,w-4,4)
   }
  }
  c.fillStyle='#5084ab32';c.beginPath();c.moveTo(88,0);c.lineTo(226,0);c.lineTo(53,320);c.lineTo(0,320);c.fill()
  c.fillStyle='#0a1421'
  for(const x of [0,84,170,251])c.fillRect(x,0,6,320)
  for(const y of [0,82,312])c.fillRect(0,y,256,7)
  streak(c,0,0,256,320,710);grain(c,16)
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
  c.save();c.translate(1024,1408);c.scale(2048/33,2816/45)
  for(const side of [-1,1]){
   c.fillStyle='#34404b';c.fillRect(side===1?5:-7,-22.5,2,45)
   c.fillStyle='#151e29';for(let i=-22;i<22;i+=.85)c.fillRect(side===1?5:-7,i,2,.036)
   c.fillRect(side*6,-22,.025,44)
   c.fillStyle='#68747a';c.fillRect(side*5,-22,.09,44)
   c.fillStyle='#aa8337';for(const dx of [4.71,4.86])c.fillRect(side*dx,-22,.045,44)
  }
  for(const side of [-1,1]){
   // Worn paint at the kerb and cast-iron trench grates.
   for(let z=-20;z<22;z+=6){
    const x=side*4.49
    c.fillStyle='#0a1019';c.fillRect(x-.145,z,.29,.49)
    c.fillStyle='#48545e'
    for(let row=0;row<8;row++)c.fillRect(x-.14,z+.06*row,.28,.022)
   }
   for(let i=0;i<350;i++){
    c.fillStyle=i%2?'#0c131acc':'#32384099'
    c.fillRect(side*(4.7+rand()*.18),rand()*44-22,.046,.063+rand()*.098)
   }
  }
  for(let j=0;j<26;j++){
   const x=rand()*8.6-4.3,z=rand()*44-22
   c.save();c.translate(x,z);c.rotate(rand()*PI)
   c.fillStyle='#8e836e99';c.fillRect(-.085,-.117,.17,.234)
   c.fillStyle='#151e2699';c.fillRect(-.07,-.096,.126,.06)
   for(let k=0;k<5;k++)c.fillRect(-.06,k*.018,.104,.008)
   c.restore()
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
 const displays=[displayWindow(0),displayWindow(1),displayWindow(2)]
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
   s.panel(a,1.48,.188,w/m-.155,1.96,i===0?0x8e7761:0xe3c7a4,displays[i===0?2:(i+n)%2])
   s.box(a, .275,.17,w/m-.1,.36,.1,iron)
   if(i>0)s.box(a-w/(2*m),1.48,.208,.073,2.28,.084,color)
   if(i===0){s.box(a,.64,.213,w/m-.24,1.23,.06,color);s.box(a+.36,1.1,.26,.09,.07,.09,0xffbc62)}
  }
  for(const side of [-1,1]){
   const u=side*(w/2-.115)
   s.box(u,1.46,.24,.23,2.86,.285,color);s.box(u,1.45,.395,.064,2.42,.03,0x927249)
   s.box(u,2.58,.32,.36,.22,.39,0x594e42)
   s.box(u,h/2+1.9,.128,.095,h-3.6,.095,iron)
  }
  s.box(0,3.49,.241,w+.027,.057,.29,0x6c5d46)
  s.box(0,2.752,.266,w,.053,.235,0x947550)
  s.box(0,.46,.233,w,.046,.148,0x3b3630)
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
  c.fillStyle='#171b20';c.fillRect(0,0,256,256)
  for(const x of [14,242])for(const y of [14,242])light(c,x,y,20,'#ad763b')
  c.translate(128,128);c.fillStyle='#ffe1a2';c.beginPath();c.arc(0,0,119,0,PI*2);c.fill()
  const numerals=['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI']
  for(const radius of [45,77,107,119,124]){
   c.beginPath();c.arc(0,0,radius,0,PI*2);c.strokeStyle=radius>118?'#be9350':'#574531';c.lineWidth=radius===119?5:2;c.stroke()
  }
  for(let j=0;j<60;j++){
   c.fillStyle='#49352e';c.fillRect(-1,-115,2,6)
   if(!(j%5)){
    letters(c,numerals[j/5],0,-90,42,'bold 23px Georgia,serif','#211b1c')
    c.fillStyle='#5a4439';c.fillRect(-1,-74,2,46)
   }
   c.rotate(PI/30)
  }
  // Match the start screen's 02:17.
  for(const [angle,len,w] of [[(2+17/60)*PI/6,72,11],[17*PI/30,100,7]]){
   c.save();c.rotate(angle);c.fillStyle='#151923';c.fillRect(-w/2,-len,w,len+20);c.restore()
  }
  c.fillStyle='#1e1921';c.beginPath();c.arc(0,0,10,0,PI*2);c.fill()
  grain(c,12)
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
 const kiosk=phoneFace(),ends=[busEnd(false),busEnd(true)],busWindows=busSide()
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
   const red=0x941625
   s.box(0,2.09,0,2.62,3.74,8.4,red)
   s.box(0,4.016,0,2.5,.125,8.34,0x531621)
   s.box(0,4.09,0,2.32,.061,8.19,0x333745)
   for(const j of [-1,1]){
    const end=new Shape()
    end.panel(0,2.08,4.212,2.59,3.74,0xffffff,ends[+(j===1)])
    end.box(0,.214,4.201,2.63,.104,.12,0x22262d)
    end.box(0,2.559,4.228,2.57,.034,.044,0x7a4336)
    end.box(0,.711,4.222,1.01,.327,.051,0x192026)
    for(let i=0;i<5;i++)end.box(0,.586+i*.061,4.255,.94,.017,.018,0x454955)
    for(const a of [-1,1]){
     end.box(1.045*a,.622,4.251,.26,.13,.066,j===1?0xffda97:0xff5038)
     end.box(1.17*a,3.99,4.18,.108,.064,.065,0xff692a)
     if(j===1){
      end.box(1.17*a,2.02,4.266,.239,.047,.11,0x191a22)
      end.box(1.23*a,1.87,4.312,.143,.33,.109,0x171d28)
     }
     lamp(x+1.045*a,.622,z+j*4.3,j===1?'#ffb04c':'#eb2009',1.15)
    }
    end.build(scene,x,0,z,j===1?0:PI)
    const flank=new Shape()
    flank.panel(0,2.08,1.316,8.37,3.74,0xe1e6ef,busWindows)
    flank.box(0,.31,1.32,8.32,.074,.026,0x22242b)
    for(const a of [-1,1]){
     const tire=new Shape()
     tire.tube(0,0,0,.496,.29,0x11151b,.496,14)
     tire.tube(0,.157,0,.312,.042,0x45505b,.307,12)
     tire.tube(0,.184,0,.219,.041,0x20262b,.199,10)
     tire.tube(0,.209,0,.104,.036,0x62564c,.105)
     tire.build(scene,x+j*1.197,.497,z+a*2.74).rotation.z=-j*PI/2
    }
    flank.build(scene,x,0,z,j*PI/2)
   }
  }
  if(kind==='phone'){
   s.box(0,1.31,0,1.12,2.62,1.12,0x82111a)
   s.box(0,.075,0,1.19,.147,1.19,0x291b22)
   s.box(0,2.59,0,1.22,.095,1.22,0x971d1e)
   s.oval(0,2.626,0,1.216,.253,1.216,0xac2423,12,6)
   for(let i=0;i<4;i++){
    const side=new Shape()
    side.panel(0,1.344,.566,1.115,2.41,0xffffff,kiosk)
    side.box(0,2.18,.587,1.145,.066,.067,0x8a1b19)
    for(const k of [-1,1])side.box(k*.524,1.31,.579,.068,2.45,.058,0x9d1b24)
    side.box(-.453,1.11,.621,.039,.328,.041,0xc18d56)
    for(const k of [-1,1])side.box(-.453,1.11+k*.147,.587,.047,.045,.112,0x755034)
    side.build(scene,x,0,z,i*PI/2)
   }
   lamp(x,2.36,z+.65,'#ff733c',.88)
  }
  if(kind==='crate'){
   s.box(0,.56,0,2,1.12,1.3,0x413733)
   for(const j of [-1,1])s.box(0,.56+j*.46,0,2.04,.125,1.36,0x685448)
   for(const i of [-1,0,1])s.box(.79*i,.56,0,.1,1.16,1.38,0x1c252a)
  }
  if(kind==='barrier'){
   s.box(0,.41,0,2.6,.82,.58,0x4c5459);s.box(0,.1,0,2.61,.2,.68,grey)
   for(let j=-4;j<=4;j++){
    const x=j*.27
    for(const k of [-1,1])s.face([x-.19,.508,k*.294],[x+.08,.508,k*.294],[x+.19,.762,k*.294],[x-.08,.762,k*.294],j%2?0x1e1c1b:0xe59a30)
   }
   for(const k of [-1,1])s.box(k*1.04,.29,0,.141,.054,.59,0x953225)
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
