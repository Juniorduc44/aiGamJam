import * as T from 'three'
import {Shape,PI} from './graphics.ts'
import {clamp} from './layout.ts'
import type {Enemy,Game} from './sim.ts'
import {weapons} from './sim.ts'
export function infected(style:number){
 const root=new T.Group(),upper=new T.Group()
 upper.position.y=.92;root.add(upper)
 const skin=[0x879087,0x868879,0x9d9280,0x87918c][style%4],rot=0x3a1619
 const shirt=[0x414c54,0x694440,0x323d30,0x715e46][style%4],pant=0x222a34
 const s=new Shape()
 s.tube(0,.263,0,.178,.565,shirt,.259,9,.66)
 s.tube(0,.04,0,.18,.14,pant,.178,9,.78)
 s.tube(0,.54,0,.082,.21,skin,.075)
 for(let j=0;j<5;j++)s.box(.018,.125+j*.08,.15,.028,.024,.017,0xa8a4a1)
 for(let j=0;j<7;j++)s.box(-.149+.036*j,.476-.021*j,.144,.041,.035+.049*(j%3),.034,rot)
 s.box(.133,.361,.139,.113,.113,.044,0x273134)
 s.build(upper)
 const h=new Shape()
 h.oval(0,.053,0,.282,.312,.276,skin,10,7)
 h.oval(0,.133,-.029,.285,.173,.24,0x262326)
 h.oval(0,-.063,.033,.237,.151,.188,skin)
 h.oval(0,-.067,.124,.125,.072,.026,0x280f12)
 h.box(0,-.05,.133,.076,.014,.012,0xc8b698)
 h.oval(0,-.002,.131,.052,.078,.055,skin)
 h.box(.074,-.055,.111,.034,.12,.018,rot)
 for(const k of [-1,1]){
  h.oval(.055*k,.049,.119,.102,.068,.039,0x251b1b)
  h.oval(.055*k,.046,.14,.044,.023,.013,0xffac55)
  h.box(.055*k,.045,.148,.012,.014,.008,0xfffacc)
  h.oval(.133*k,.007,0,.042,.073,.036,skin)
 }
 const head=h.build(upper,0,.681,.081)
 const limbs=[-1,1].map(side=>{
  const leg=new Shape();leg.tube(0,-.206,0,.077,.447,pant,.109,7)
  const thigh=leg.build(root,side*.103,.916,0)
  const shin=new Shape();shin.tube(0,-.196,0,.06,.415,pant,.082,7);shin.box(0,-.397,.04,.153,.137,.278,0x161820)
  const foot=shin.build(thigh,0,-.417,0)
  const sleeve=new Shape();sleeve.oval(0,-.098,0,.187,.312,.2,shirt);sleeve.tube(0,-.245,0,.066,.183,shirt,.096,7)
  const arm=sleeve.build(upper,side*.244,.465,0)
  const hand=new Shape();hand.tube(0,-.148,0,.038,.31,skin,.072,7)
  hand.tube(0,-.139,0,.058,.042,rot,.061,7);hand.oval(0,-.345,.012,.092,.143,.092,skin,6,3)
  for(let j=0;j<4;j++)hand.box(j*.02-.03,-.424,.03,.015,.082,.024,skin)
  const elbow=hand.build(arm,0,-.338,0)
  return {side,arm,elbow,foot,thigh}
 })
 return {root,update(a:Enemy){
  const fall=clamp(a.dead*2.3,0,1),v=a.phase,bob=Math.sin(v),attack=Math.sin(PI*a.attack/.3)
  root.position.set(a.x,-fall*.75-Math.max(0,a.dead-2)*.62,a.z)
  root.rotation.set(-fall*1.49,a.dir,.05*bob,'YXZ')
  upper.position.y=.912+.035*Math.cos(2*v);upper.rotation.set(.22+.058*bob+attack*.26-a.pain*3,.13*bob,.067*Math.sin(v*.5))
  head.rotation.set(-.25+.075*Math.sin(v*1.9),.18*Math.cos(v*.81),.17*Math.sin(v*.61+style)+a.pain*2)
  for(const {side,arm,elbow,foot,thigh} of limbs){
   const f=side*bob;thigh.rotation.x=f*.48-.15;foot.rotation.x=Math.max(0,side*Math.cos(v))*.78
   arm.rotation.set(-.86-side*.34-f*.32-attack*.87,0,side*(.17+f*.16));elbow.rotation.x=-.37+.19*f
  }
 }}
}
export function props(){
 const templates:Record<string,T.Group>={}
 for(const type of ['case','ammo','heal']){
  const s=new Shape(),isCase=type==='case',med=type==='heal',w=isCase?.77:.53,h=isCase?.49:.33
  const ink=isCase?0xffc141:med?0x6affc9:0x77caff
  s.box(0,h/2,0,w,h,.31,med?0x264239:0x202932)
  s.box(0,h-.06,0,w+.012,.04,.326,ink)
  for(const j of [-1,1]){
   s.box(j*w*.36,h/2,0,.049,h+.028,.337,0x59636b);s.box(j*.096,h+.04,0,.042,.095,.055,0x343b43)
  }
  s.box(0,h+.09,0,.225,.04,.055,0x50565a)
  if(med){s.box(0,.14,0,.046,.153,.335,ink);s.box(0,.14,0,.152,.044,.338,ink)}
  else for(let i=-1;i<=1;i++)s.box(i*.063,.13,0,.036,.108,.332,ink)
  templates[type]=s.build(new T.Group())
 }
 return templates
}
function arm(s:Shape,side:number,x:number,y:number,z:number){
 s.oval(x,y,z,.112,.119,.182,0x353835)
 for(let j=0;j<4;j++)s.oval(x-side*.039,y+.021-j*.022,z-.017,.042,.028,.096,0x171c22,7,4)
 s.oval(x,y-.105,z+.095,.126,.202,.278,0x41463f)
 for(let j=0;j<4;j++)s.oval(x,y-.057-j*.027,z+.061+j*.039,.141,.116,.102,j%2?0x272d30:0x353a38,8,4)
}
export function arsenal(scene:T.Scene){
 const metal=0x303944,black=0x13181f,edge=0x53606a
 const list=[0,1,2].map(slot=>{
  const s=new Shape()
  if(slot===0){
   s.box(0,-.035,-.419,.081,.117,.37,metal)
   s.box(0,-.054,-.214,.095,.129,.192,black)
   s.box(0,-.035,-.701,.077,.093,.335,0x4b473e)
   s.box(0,-.038,-.951,.026,.034,.206,black)
   s.box(0,-.038,-1.052,.048,.045,.101,metal)
   s.box(0,-.153,-.537,.079,.176,.126,black)
   for(let i=0;i<32;i++)s.box(0,.021,-.231-i*.019,.093,.018,.011,i%5===0?edge:0x292f34)
   for(let i=0;i<12;i++)s.box(0,-.032,-.604-i*.021,.089,.059,.012,black)
   s.box(0,.049,-.391,.1,.033,.15,black)
   s.box(0,.13,-.393,.137,.016,.097,metal)
   for(const k of [-1,1]){
    s.box(.06*k,.095,-.393,.018,.081,.103,black)
    s.box(.06*k,.095,-.34,.014,.077,.007,metal)
    s.box(.068*k,.054,-.388,.037,.048,.046,edge)
    s.box(.054*k,-.018,-.443,.013,.056,.128,black)
    s.box(.046*k,-.03,-.262,.026,.013,.047,edge)
   }
   s.box(0,.063,-.827,.014,.085,.019,metal);s.box(0,.106,-.827,.005,.012,.008,0xff572e)
   s.box(0,-.007,-.189,.062,.032,.065,edge)
   arm(s,-1,-.035,-.099,-.72);arm(s,1,.01,-.161,-.35)
  }else if(slot===1){
   s.box(0,-.017,-.407,.057,.073,.261,black)
   s.box(0,.016,-.413,.062,.053,.276,metal)
   s.box(0,.044,-.412,.054,.006,.266,edge)
   s.box(0,.047,-.421,.035,.005,.063,black)
   s.box(0,-.008,-.272,.052,.038,.01,0x20242a)
   s.box(0,-.105,-.329,.057,.162,.086,black)
   for(let i=0;i<8;i++)s.box(0,.017,-.295-i*.006,.065,.049,.003,black)
   for(let k of [-1,1]){
    s.box(.019*k,.054,-.297,.017,.018,.026,black)
    s.box(.017*k,.055,-.281,.006,.006,.004,0xe7ebbf)
   }
   s.box(0,.055,-.528,.009,.017,.017,black)
   s.box(0,.058,-.514,.005,.007,.006,0xffbc59)
   arm(s,1,.009,-.093,-.318);arm(s,-1,-.023,-.117,-.351)
  }else{
   s.box(0,-.09,-.35,.057,.192,.061,0x1c2429)
   for(let i=0;i<10;i++)s.box(0,-.18+i*.018,-.35,.062,.008,.066,edge)
   s.box(0,.021,-.35,.028,.019,.138,metal)
   for(const k of [-1,1]){
    s.face([0,.03,-.391],[.01*k,.03,-.345],[.008*k,.209,-.356],[0,.298,-.402],0x626e79)
    s.face([.01*k,.03,-.345],[0,.03,-.308],[0,.215,-.327],[.008*k,.209,-.356],0x343e47)
    s.face([0,.215,-.327],[.008*k,.209,-.356],[0,.298,-.402],[0,.298,-.402],0xb4bec0)
   }
   arm(s,1,.004,-.09,-.357)
  }
  return s.build(scene)
 })
 return (g:Game)=>{
  const i=g.slot,a=g.aim,t=g.walk,free=1-a,k=Math.sin(PI*g.slash/.32),reload=Math.sin(PI*g.load/(weapons[i].load||1))
  list.forEach((o,j)=>o.visible=i===j)
  const o=list[i],bob=g.pace*Math.sin(t)*.009*free
  o.position.set((i===0?.159:.128)*free+bob-k*.37, -(i===0?.176:.133)*free-(i===0?.101:.058)*a+Math.sin(t*2)*g.pace*.006-.13*reload+k*.035,i===0?-.11-a*.051+g.recoil:-.087-.044*a+g.recoil)
  o.rotation.set(.048*free+g.recoil*1.36-.5*reload-k*.96,(.133*free-g.offset)+.45*reload,.035*free+.53*reload+k*1.21+(i===2?.36:0))
 }
}
