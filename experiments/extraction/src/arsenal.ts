// Original screen-space props. Dimensions are chosen for the independent
// 58-degree viewmodel camera. No gameplay collision or ballistics live here.
import * as T from 'three'
import {Shape, PI, paint} from './graphics.ts'
import type {V} from './graphics.ts'
import {weapons} from './sim.ts'
import type {Game} from './sim.ts'

const rubber=0x111820, enamel=0x242e39, steel=0x3b4855, edge=0x758693
const bronze=0x726552, leather=0x534c42, lining=0x272c2b, amber=0xe58b37

// A bank of chamfered cross-sections. Vertex shading also gives the
// software renderer highlights on the narrow faces around each edge.
function shell(s:Shape,x:number,y:number,z:number,w:number,h:number,d:number,b:number,tint:number) {
 const X=w/2,Y=h/2,D=d/2
 const c=Math.min(b,X*.86,Y*.86),lip=Math.min(c*.25,d*.14)
 const profile=(a:number,b:number,r:number,q:number):V[]=>[
  [x-a+r,y-b,q],[x+a-r,y-b,q],[x+a,y-b+r,q],[x+a,y+b-r,q],
  [x+a-r,y+b,q],[x-a+r,y+b,q],[x-a,y+b-r,q],[x-a,y-b+r,q]
 ]
 const A=profile(X,Y,c,z-D),B=profile(X,Y,c,z+D-lip)
 const C=profile(X-lip,Y-lip,c-lip,z+D)
 const light=[.28,.39,.48,.88,1.34,2.05,.88,.5]
 for(let k=0;k<8;k++){
  const j=(k+1)%8
  s.face(A[k],A[j],B[j],B[k],tint,undefined,light[k])
  s.face(B[k],B[j],C[j],C[k],tint,undefined,light[k]*1.33)
  if(k>0&&k<7){
   s.face(C[0],C[k],C[j],C[j],tint,undefined,.82)
   s.face(A[0],A[j],A[k],A[k],tint,undefined,.54)
  }
 }
}

// Sweep a hollow profile along the camera axis, preserving a clear centre.
function band(s:Shape,x:number,y:number,z:number,inner:number,outer:number,
              d:number,ink:number,sides=24,ridges=false){
 const p=(i:number,r:number,q:number):V=>{
  const a=2*PI*i/sides
  return [x+Math.cos(a)*r,y+Math.sin(a)*r,q]
 }
 for(let i=0;i<sides;i++){
  const k=i+1,a=(i+.5)*2*PI/sides,z0=z-d/2,z1=z+d/2
  const l=.39+1.13*Math.max(0,Math.sin(a-.58))+(ridges&&i%2?.47:0)
  const A=p(i,outer,z0),B=p(k,outer,z0),C=p(k,outer,z1),D=p(i,outer,z1)
  const E=p(i,inner,z1),F=p(k,inner,z1),G=p(k,inner,z0),H=p(i,inner,z0)
  s.face(A,B,C,D,ink,undefined,l)
  s.face(D,C,F,E,ink,undefined,.65+l*.37)
  if(inner>0)s.face(E,F,G,H,ink,undefined,.34+(1.58-l)*.33)
  s.face(H,G,B,A,ink,undefined,.46)
 }
}

function fastener(s:Shape,x:number,y:number,z:number,r:number){
 band(s,x,y,z,0,r,.003,0x0d1014,10)
 band(s,x,y,z+.002,r*.48,r*.84,.003,edge,6)
}

// Foreshortened jacket and glove run from a fitted cuff into the palm.
// The visible seams and knuckle pads are separate from the sleeve.
function glove(s:Shape,x:number,y:number,z:number,side:number,reach:number){
 const sleeve=(t:number,i:number,r:number):V=>{
  const a=2*PI*i/12
  return [x+side*t*reach*.38+Math.cos(a)*r,y-.045-t*reach*.62+Math.sin(a)*r,z+t*reach]
 }
 const rings=[[0,.045,lining],[.17,.053,lining],[.21,.06,rubber],[.25,.062,steel],
  [.32,.063,rubber],[.34,.078,leather],[.45,.071,lining],[.52,.084,0x46483d],
  [.57,.076,0x313733],[.69,.092,0x46483d],[.78,.087,lining],[1,.103,0x46483d]]
 for(let j=1;j<rings.length;j++){
  const [u,r]=rings[j-1],[v,R,color]=rings[j]
  for(let i=0;i<12;i++)s.face(sleeve(u,i,r),sleeve(u,i+1,r),sleeve(v,i+1,R),sleeve(v,i,R),color,undefined,.47+.8*Math.max(0,Math.sin(i*.5236-.4)))
 }
 s.oval(x,y,z,.123,.12,.163,lining,10,6)
 for(let j=0;j<4;j++){
  const q=z+.033-j*.025
  s.oval(x+side*.044,y+.014-j*.005,q,.055,.075,.037,leather,8,4)
  s.oval(x+side*.062,y+.013-j*.004,q,.027,.051,.03,lining,6,4)
  s.oval(x+side*.012,y+.045-j*.006,q,.078,.036,.031,0x3e3c34,6,4)
 }
 s.oval(x-side*.027,y+.042,z+.036,.06,.066,.103,leather,9,5)
 s.box(x+side*.066,y-.069,z+reach*.27,.018,.027,.041,steel)
 s.box(x+side*.076,y-.069,z+reach*.27,.005,.009,.022,amber)
}

function carbine(scene:T.Scene){
 const s=new Shape()
 // Faceted body, upper spine and weathered ribbing.
 shell(s,0,-.019,-.446,.093,.117,.407,.021,enamel)
 shell(s,0,-.056,-.484,.104,.065,.249,.011,0x303841)
 shell(s,0,-.019,-.236,.081,.095,.193,.018,rubber)
 band(s,0,-.012,-.319,0,.052,.034,steel,16,true)
 shell(s,0,-.15,-.57,.08,.20,.123,.01,rubber)
 for(let i=0;i<4;i++)s.box(-.041,-.147,-.521-i*.029,.009,.164,.011,enamel)
 for(const side of [-1,1]){
  const x=side*.049
  shell(s,x,-.006,-.481,.013,.041,.177,.005,rubber)
  shell(s,x+side*.005,-.005,-.47,.015,.026,.112,.006,steel)
  shell(s,side*.056,-.036,-.39,.03,.021,.096,.008,enamel)
  for(let j=0;j<4;j++)s.box(side*.055,-.065,-.43-j*.041,.008,.014,.006,edge)
  shell(s,side*.041,.011,-.308,.065,.023,.048,.009,steel)
  for(let i=0;i<4;i++)s.box(side*(.045+i*.007),.012,-.282,.003,.016,.009,rubber)
 }
 shell(s,0,.014,-.771,.084,.085,.327,.02,bronze)
 for(let j=0;j<7;j++){
  const z=-.645-j*.042
  for(const k of [-1,1]){
   shell(s,.042*k,.02,z,.006,.018,.032,.002,rubber)
   s.box(.042*k,-.011,z,.006,.007,.031,enamel)
  }
 }
 shell(s,0,.042,-.596,.063,.022,.638,.007,enamel)
 for(let i=0;i<33;i++){
  const z=-.295-i*.019
  shell(s,0,.053,z,.074,.017,.011,.005,i%3===0?0x424953:0x333d48)
 }
 band(s,0,.012,-.974,0,.024,.132,rubber,12)
 band(s,0,.012,-1.034,0,.031,.024,bronze,16,true)
 band(s,0,.012,-1.095,0,.029,.102,enamel,16)
 for(let i=0;i<3;i++)band(s,0,.012,-1.077-i*.028,.026,.031,.01,steel,12)
 // Raised optic, a stack of real annuli. Aiming through the ring is
 // independent of alpha, transparency sorting, post effects or clipping.
 shell(s,0,.07,-.479,.124,.042,.15,.011,rubber)
 shell(s,0,.089,-.479,.097,.036,.124,.014,bronze)
 const cy=.144
 band(s,0,cy,-.497,.052,.067,.083,0x323c47,32)
 band(s,0,cy,-.54,.052,.068,.013,bronze,32)
 band(s,0,cy,-.449,.051,.069,.027,rubber,48,true)
 band(s,0,cy,-.434,.053,.067,.005,steel,36)
 band(s,0,cy,-.431,.055,.063,.004,0x18232c,32)
 band(s,0,cy,-.429,.053,.055,.003,0x676059,32)
 band(s,0,cy,-.435,.05,.053,.011,rubber,32)
 band(s,0,cy,-.446,.049,.051,.004,0x184354,32)
 for(const k of [-1,1]){
  shell(s,k*.065,cy-.015,-.493,.027,.053,.063,.008,steel)
  fastener(s,.045*k,.071,-.401,.009)
  fastener(s,.063*k,cy-.017,-.459,.007)
 }
 s.tube(0,.211,-.493,.025,.016,rubber,.025,20)
 s.tube(0,.22,-.493,.025,.004,steel,.024,20)
 s.box(0,.211,-.466,.006,.011,.003,amber)
 const knob=new Shape()
 band(knob,0,0,0,0,.026,.024,rubber,32,true)
 band(knob,0,0,.013,0,.022,.006,0x414950,16)
 band(knob,0,0,.017,.006,.015,.003,steel,12)
 for(let j=0;j<6;j++)s.box(-.063,.074,-.504+.012*j,.005,.018,.005,steel)
 // Thin wear accents and an in-world inventory decal.
 s.box(-.064,.069,-.528,.005,.02,.024,amber)
 if(typeof document!=='undefined'){
  const tag=paint(256,64,c=>{
   c.fillStyle='#1c2329';c.fillRect(0,0,256,64)
   c.fillStyle='#c8c6ae';c.font='bold 39px monospace';c.fillText('EX / 04',9,47)
   for(let i=0;i<16;i++)c.fillRect(184+i*4,12,i%3===0?3:1,39)
  })
  s.panel(0,.071,-.4025,.061,.015,0xffffff,tag)
 }
 glove(s,-.042,-.04,-.799,-1,.59)
 glove(s,.012,-.132,-.413,1,.31)
 const body=s.build(scene)
 knob.build(body,-.082,cy,-.499,-PI/2)
 return body
}

function sidearm(scene:T.Scene){
 const base=new Shape(),slide=new Shape()
 shell(base,0,-.044,-.406,.077,.067,.254,.017,rubber)
 shell(base,0,-.127,-.344,.071,.18,.096,.012,lining)
 for(let k=0;k<5;k++)base.box(0,-.069,-.458-k*.014,.082,.008,.008,steel)
 glove(base,.017,-.112,-.341,1,.348)
 glove(base,-.033,-.111,-.388,-1,.382)
 const body=base.build(scene)
 shell(slide,0,.012,-.422,.074,.064,.289,.009,steel)
 shell(slide,0,.014,-.279,.056,.043,.012,.009,enamel)
 shell(slide,0,.012,-.272,.044,.032,.005,.005,rubber)
 shell(slide,0,.046,-.426,.055,.006,.068,.002,rubber)
 shell(slide,0,.048,-.425,.04,.003,.059,.001,0x62686e)
 for(const k of [-1,1]){
  for(let j=0;j<9;j++)slide.box(k*.037,.012,-.303-j*.007,.004,.044,.003,rubber)
  for(let j=0;j<5;j++)slide.box(k*.037,.015,-.497-j*.009,.004,.042,.005,enamel)
  shell(slide,k*.021,.054,-.303,.021,.022,.036,.004,rubber)
  slide.oval(k*.017,.057,-.284,.006,.006,.002,0xe1f4db,8,4)
 }
 shell(slide,0,.054,-.542,.01,.022,.021,.002,rubber)
 slide.oval(0,.057,-.531,.006,.009,.002,0xffab38,8,4)
 return {body,moving:slide.build(body)}
}

function blade(scene:T.Group){
 const s=new Shape()
 s.tube(0,-.08,-.401,.036,.214,rubber,.035,10,1.25)
 for(let i=0;i<8;i++)s.tube(0,-.163+i*.023,-.401,.038,.009,lining,.038,10,1.24)
 shell(s,0,.027,-.405,.045,.024,.156,.008,steel)
 const outline:V[]=[[0,.042,-.45],[0,.199,-.451],[0,.243,-.438],[0,.309,-.416],[0,.202,-.37],[0,.041,-.367]]
 for(const side of [-1,1]){
  const lo:V=[side*.011,.041,-.398],hi:V=[side*.009,.2,-.401]
  s.face(outline[0],outline[1],hi,lo,0x576671)
  s.face(outline[1],outline[2],hi,hi,0x91a0ac)
  s.face(outline[2],outline[3],hi,hi,0xbac8d1)
  s.face(outline[3],outline[4],hi,hi,0x798992)
  s.face(hi,outline[4],outline[5],lo,0x263440)
  s.face([side*.003,.041,-.44],[side*.003,.197,-.441],outline[1],outline[0],0xc8dee2)
 }
 for(let j=0;j<5;j++)s.box(0,.056+j*.012,-.367,.006,.006,.013,steel)
 glove(s,.012,-.067,-.401,1,.345)
 return s.build(scene)
}

// The two-case carry uses the same amber stripe and steel straps as the
// street pickup. The wrist is the pivot so the cases swing with the step.
function carryCase(scene:T.Scene,side:number){
 const s=new Shape(),stripe=0xffc141
 shell(s,0,-.271,0,.19,.326,.538,.024,enamel)
 shell(s,0,-.144,0,.194,.026,.541,.006,stripe)
 shell(s,0,-.107,0,.008,.006,.528,.002,rubber)
 for(const end of [-1,1]){
  shell(s,0,-.254,end*.195,.21,.321,.035,.012,steel)
  shell(s,0,-.094,end*.195,.082,.015,.025,.005,rubber)
  shell(s,0,-.055,end*.112,.036,.108,.022,.006,steel)
  shell(s,0,-.102,end*.112,.08,.016,.048,.006,bronze)
  shell(s,0,-.091,end*.112,.049,.01,.038,.004,edge)
 }
 shell(s,0,-.003,0,.045,.036,.245,.011,steel)
 glove(s,.017*side,.008,.009,side,.376)
 return s.build(scene)
}

export function arsenal(scene:T.Scene){
 const rifle=carbine(scene),pistol=sidearm(scene),knife=new T.Group()
 scene.add(knife)
 blade(knife).position.set(0,.06,.401)
 const props=[rifle,pistol.body,knife]
 const left=carryCase(scene,-1),right=carryCase(scene,1)
 left.visible=right.visible=false
 return (g:Game)=>{
  const i=g.slot,a=g.aim,hip=1-a,t=g.walk,phase=g.clock,step=g.pace*hip
  const slash=Math.sin(PI*g.slash/.32),load=Math.sin(PI*g.load/(weapons[i].load||1))
  const kick=g.recoil*(1-a*.75),breath=Math.sin(phase*2.5)*.002*hip
  const bob=Math.sin(t)*step*.011,heave=Math.cos(2*t)*step*.006
  const pulse=g.flash/.065
  pistol.moving.position.z=i===1?.046*Math.sin(pulse*PI):0
  const carrying=g.handsFull
  for(let j=0;j<3;j++)props[j].visible=!carrying&&j===i
  left.visible=right.visible=carrying
  if(carrying){
   const aspect=typeof window==='undefined'?16/9:window.innerWidth/window.innerHeight
   const spread=Math.min(.37,aspect*.22)
   const turn=Math.min(.22,Math.max(0,(aspect-.48)*.33))
   for(let side=-1;side<=1;side+=2){
    const hand=side<0?left:right
    hand.scale.setScalar(Math.min(1,aspect*1.45))
    hand.position.set(side*spread+bob,-.246+heave+breath+side*bob,-.632-side*bob*3)
    hand.rotation.set(.033+side*bob*2,turn*side+bob,-side*.07)
   }
   return
  }
  const prop=props[i]
  if(i===2){
   prop.position.set(.205+bob-.154*slash,-.211+heave+breath+.180*slash,-.535-.132*slash)
   prop.rotation.set(.064+.88*slash,.51-.654*slash,.354+slash*1.185)
  }else{
   const long=i===0
   prop.position.set((long?.302:.177)*hip+bob-.055*load,
    -(long?.248:.167)*hip-(long?.144:.057)*a+heave+breath-.115*load,
    (long?-.154:-.131)-a*.061+kick*.56)
   prop.rotation.set((long?.105:.151)*hip+kick*1.36-.38*load,
    (long?.233:.182)*hip-g.offset+.36*load,
    (long?-.095:-.136)*hip+.48*load+bob*1.6+kick*.3,'YXZ')
  }
 }
}
