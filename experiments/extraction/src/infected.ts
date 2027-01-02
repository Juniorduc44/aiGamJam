import * as T from 'three'
import {Shape, PI} from './graphics.ts'
import type {V} from './graphics.ts'
import type {Enemy} from './sim.ts'
import {clamp} from './layout.ts'

// Curves are sampled at the authoritative simulation pose, so the reflection,
// a second draw while paused and the primary render all see the same joints.
// Ankle controls are forward reach, lift (metres) and boot pitch (radians).
const stride=new T.VectorKeyframeTrack('ankle.position',
 [0,.073,.25,.45,.52,.635,.775,.91,1],
 [1,0,-.07, .72,0,0, .04,0,0, -.76,0,0, -.96,.021,.13,
  -.84,.108,.38, .018,.142,.24, .884,.064,-.105, 1,0,-.07]
).InterpolantFactoryMethodSmooth()
// Wind-up, contact and recoil. First coordinate weights the striking arm,
// second rolls the shoulders, third opens the jaw.
const swing=new T.VectorKeyframeTrack('strike.position',
 [0,.125,.235,.30,.351,.51,.585],
 [0,0,0, -.37,-.22,.47, .54,.24,.85, 1,.51,1, .81,.42,.81, .14,.02,.25, 0,0,0]
).InterpolantFactoryMethodSmooth()
const variants=[
 // jacket, lining, trousers, skin, hair
 [0x38606a,0x213b41,0x242b36,0xa7a797,0x252520],
 [0x9f4633,0x632f26,0x313b46,0x908570,0x332921],
 [0x373e3c,0x25292d,0x212937,0x88968c,0x43372b],
 [0x78644a,0x463729,0x242625,0xa69782,0x56483b],
]
const gore=0x642328,scar=0x8f352c,dark=0x211921,leather=0x191d22
const mix=(a:number,b:number,f:number)=>a+(b-a)*f
const smooth=(x:number)=>{const t=clamp(x,0,1);return t*t*(3-2*t)}

// Contour stack around the vertical axis. Depth and centre vary independently
// to shape a bent spine, the jawline, the calf muscle and the shoe toe.
type Row=[y:number,rx:number,rz:number,cz:number,color:number]
function shell(s:Shape,rows:Row[],n=8){
 const ring=([y,x,z,d]:Row):V[]=>Array.from({length:n},(_,i)=>{
  const a=2*PI*i/n
  return [x*Math.sin(a),y,d+z*Math.cos(a)]
 })
 let prev=ring(rows[0])
 for(let j=1;j<rows.length;j++){
  const next=ring(rows[j])
  for(let i=0;i<n;i++){
   const k=(i+1)%n,c=rows[j][4]
   const value=.9+.29*Math.cos((i+.5)*2*PI/n+.77)
   s.face(prev[i],prev[k],next[k],next[i],c,undefined,value)
   if(j===1||j===rows.length-1){
    const low=j===1,r=low?prev:next,p=low?rows[0]:rows[j]
    const centre:V=[0,p[0],p[3]]
    s.face(r[low?k:i],r[low?i:k],centre,centre,c,undefined,low?.5:1.36)
   }
  }
  prev=next
 }
}
function joint(parent:T.Group,name:string,x:number,y:number,z:number){
 const g=new T.Group()
 g.name=name;g.position.set(x,y,z);parent.add(g)
 return g
}
function rig(index:number){
 const [coat,trim,pants,skin,hair]=variants[index]
 const root=new T.Group()
 const spine=joint(root,'spine',0,0,0)
 const chest=new Shape(),cloth=new Shape(),highVis=index===1
 shell(chest,[
  [-.052,.172,.115,0,pants],[.067,.19,.133,0,pants],[.104,.181,.124,0,leather],
  [.155,.199,.13,0,trim],[.285,.172,.115,-.008,coat],[.46,.221,.142,-.01,coat],
  [.528,.233,.115,-.009,highVis?0xbdb597:coat],[.585,.128,.092,.004,coat]
 ],10)
 shell(chest,[[.515,.091,.084,.01,trim],[.58,.089,.081,.021,trim],[.699,.072,.075,.076,skin]],8)
 for(const side of [-1,1]){
  // Raised lapels, a torn waist hem and a folded lower pocket.
  chest.face([side*.009,.276,.115],[side*.087,.45,.141],[side*.123,.583,.075],[side*.055,.563,.104],trim)
  chest.face([0,.391,.141],[side*.076,.545,.116],[side*.111,.584,.055],[0,.553,.104],0xb8b1a0)
  chest.face([side*.16,.165,.076],[side*.135,.009,.085],[side*.083,.11,.138],[side*.045,.156,.14],coat)
  cloth.face([side*.091,.277,.103],[side*.166,.257,.047],[side*.156,.238,.054],[side*.089,.254,.108],trim)
  if(highVis)chest.face([side*.095,.119,.119],[side*.14,.108,.089],[side*.18,.524,.075],[side*.136,.54,.102],0xe9ae58)
 }
 chest.box(0,.083,.127,.064,.036,.011,0x665f4d)
 chest.face([-.045,.551,.126],[.047,.551,.126],[.033,.387,.148],[-.02,.352,.133],index===2?0xd3c7ae:dark)
 if(index===2){
  chest.face([-.016,.522,.144],[.013,.522,.144],[.052,.269,.159],[-.012,.241,.17],0x612731)
 }else{
  for(let j=0;j<4;j++)cloth.box(0,.187+.046*j,.135,.012,.013,.008,0xa39986)
 }
 for(let j=0;j<6;j++){
  const x=.031+j*.023,y=.478-.015*j,z=.147-.011*j,drop=.055+.041*(j*7%3)
  chest.face([x-.023,y,z],[x+.017,y+.016,z-.012],[x-.006,y-drop,z-.009],[x-.013,y-drop*.49,z],j%2?scar:gore)
 }
 chest.build(spine)
 cloth.build(spine).name='detail'
 const head=joint(spine,'head',0,.732,.082)
 const skull=new Shape(),facial=new Shape()
 shell(skull,[
  [-.057,.083,.091,.002,skin],[-.034,.098,.104,.023,skin],[.003,.129,.121,.006,skin],
  [.052,.127,.119,0,skin],[.111,.121,.124,-.006,skin],[.152,.081,.099,-.018,index===1?skin:hair],
  [.17,.044,.055,-.029,index===1?skin:hair]
 ],10)
 skull.oval(0,.073,-.074,.255,.228,.173,hair,8,4)
 if(index===3){
  skull.tube(0,.137,-.013,.149,.088,0x473d38,.094,10,1.02)
  skull.tube(0,.105,-.009,.146,.023,trim,.146,10)
 }
 for(const side of [-1,1]){
  const a=side
  // Recessed, oblique sockets and a pronounced brow broken at the bridge.
  skull.face([a*.007,.044,.132],[a*.101,.073,.096],[a*.097,.017,.1],[a*.023,.003,.133],dark)
  skull.face([a*.007,.044,.135],[a*.109,.072,.095],[a*.109,.091,.086],[a*.009,.072,.127],0x6a6c5a)
  skull.face([a*.025,.005,.135],[a*.105,.019,.097],[a*.114,-.003,.074],[a*.073,-.034,.102],skin)
  skull.face([a*.032,.034,.136],[a*.076,.046,.12],[a*.066,.029,.123],[a*.038,.024,.136],0xffb54f)
  facial.oval(a*.05,.035,.133,.014,.015,.009,0xfff8ac,5,3)
  facial.oval(a*.125,.009,-.003,.036,.071,.051,skin,6,3)
  facial.face([a*.061,.019,.123],[a*.078,.018,.115],[a*.059,-.038,.123],[a*.048,-.056,.121],gore)
 }
 skull.face([0,.052,.131],[-.024,-.007,.133],[0,-.016,.164],[.024,-.007,.133],skin)
 skull.oval(0,-.059,.106,.132,.097,.059,0x2d0c10,7,4)
 skull.box(0,-.039,.136,.078,.013,.009,0xbeb393)
 for(let i=0;i<5;i++)facial.box(-.036+i*.018,-.042,.14,.013,.018+(i%3)*.006,.006,0xdbd2b6)
 skull.build(head)
 facial.build(head).name='detail'
 const jaw=joint(head,'jaw',0,-.036,.035)
 const chin=new Shape()
 shell(chin,[[-.098,.041,.052,.011,gore],[-.079,.074,.073,.017,skin],[-.051,.087,.078,.008,gore]],7)
 chin.box(0,-.05,.087,.085,.013,.01,0xcac2a2)
 chin.build(jaw)

 for(const side of [-1,1]){
  const hip=joint(root,'hip'+side,.1*side,0,0)
  const knee=joint(hip,'knee'+side,0,-.411,0)
  const ankle=joint(knee,'ankle'+side,0,-.411,0)
  const thigh=new Shape(),shin=new Shape(),boot=new Shape()
  shell(thigh,[[-.461,.064,.075,.002,pants],[-.361,.077,.093,.005,pants],[-.195,.09,.112,.011,pants],[.05,.093,.112,0,pants]],7)
  shell(shin,[[-.37,.067,.075,-.002,pants],[-.323,.078,.078,-.007,leather],[-.158,.079,.101,-.025,pants],[.025,.074,.081,.004,pants]],7)
  shin.face([-.051,-.112,.041],[.028,-.147,.069],[.052,-.068,.067],[-.035,-.055,.07],side===1?trim:gore)
  shell(boot,[[-.09,.075,.151,.058,leather],[-.062,.077,.153,.06,0x0d121a],[-.03,.075,.141,.05,leather],[.02,.063,.083,0,leather],[.091,.069,.076,-.005,leather]],8)
  thigh.build(hip);shin.build(knee);boot.build(ankle)

  const shoulder=joint(spine,'arm'+side,.219*side,.516,0)
  const elbow=joint(shoulder,'elbow'+side,0,-.312,0)
  const wrist=joint(elbow,'wrist'+side,0,-.276,0)
  const sleeve=new Shape(),forearm=new Shape(),palm=new Shape(),fingers=new Shape()
  const torn=side===(index%2===0?-1:1)
  shell(sleeve,[[-.351,.058,.062,0,trim],[-.271,.072,.067,.003,trim],[-.221,.077,.076,.01,highVis?0xcdb993:coat],[-.082,.083,.101,0,coat],[.025,.087,.097,-.008,coat],[.06,.045,.05,-.008,coat]],7)
  shell(forearm,[[-.29,.041,.038,.019,skin],[-.216,.045,.047,.01,torn?skin:trim],[-.107,.062,.067,0,torn?skin:coat],[-.079,.066,.066,0,torn?gore:trim],[.04,.064,.067,0,trim]],7)
  forearm.face([-.056,-.055,.028],[.032,-.052,.068],[.013,-.173,.058],[-.019,-.117,.066],torn?coat:gore)
  shell(palm,[[-.116,.048,.027,.012,skin],[-.064,.049,.035,.009,skin],[.009,.033,.034,.014,skin]],6)
  for(let j=0;j<4;j++){
   const x=(j-1.5)*.024,reach=.174+(j===1?.021:j===2?.009:0)
   palm.face([x-.011,-.108,.036],[x+.011,-.108,.038],[x*1.34+.01,-reach,.019],[x*1.34-.009,-reach,.019],skin)
   fingers.face([x-.011,-.108,.036],[x*1.34-.009,-reach,.019],[x*1.34,-reach,.004],[x,-.107,-.012],0x746d5e)
   fingers.face([x*1.34-.009,-reach,.02],[x*1.34+.009,-reach,.02],[x*1.25+.007,-reach-.023,-.012],[x*1.25-.005,-reach-.02,-.012],j%2?gore:skin)
  }
  palm.oval(-.05*side,-.085,.011,.038,.083,.034,skin,5,3)
  sleeve.build(shoulder);forearm.build(elbow);palm.build(wrist);fingers.build(wrist).name='detail'
 }
 return root
}

// Instances own their bone matrices, sharing immutable vertex buffers per outfit.
const templates:T.Group[]=[]
export function infected(style:number){
 const index=style%variants.length
 const root=(templates[index]??=rig(index)).clone()
 const find=(name:string)=>root.getObjectByName(name)!
 const spine=find('spine'),head=find('head'),jaw=find('jaw')
 const detail=root.getObjectsByProperty('name','detail')
 const bootTransform=new T.Matrix4()
 const limbs=[-1,1].map(side=>({
  side,hip:find('hip'+side),knee:find('knee'+side),ankle:find('ankle'+side),
  arm:find('arm'+side),elbow:find('elbow'+side),wrist:find('wrist'+side)
 }))
 return {root,update(a:Enemy,distance=0){
  const phase=a.phase,cycle=phase/(2*PI)%1
  const fall=smooth(a.dead/.59),alive=1-fall
  const pain=clamp(a.pain/.145,0,1)*alive
  const age=a.attack>0?.3-a.attack:a.cool>.665?1.25-a.cool:0
  const hit=swing.evaluate(age)
  const attack=hit[0]*alive,twist=hit[1]*alive,shout=hit[2]*alive
  const lean=Math.sin(phase),step=Math.sin(phase*2),offset=style*.73
  const walk=clamp((distance-.76)*3,.11,1)*(1-.75*shout)
  const pelvis=.832+.036*lean*lean*walk-.035*shout
  const drop=Math.max(0,a.dead-2.25)*.59
  root.position.set(a.x,mix(pelvis,.143,fall)-drop,a.z)
  root.rotation.set(-fall*PI*.5,a.dir,(style%2?1:-1)*fall*.11,'YXZ')
  for(const obj of detail)obj.visible=distance<8
  spine.position.x=.029*step*alive
  spine.rotation.set(mix(.181+.056*step+.088*attack-.3*pain,.026,fall),
    (.125*Math.cos(phase)+twist*(style%2?-1:1))*alive,.064*Math.sin(phase+offset)*alive)
  head.rotation.set(-.144+.053*Math.sin(phase*1.5)-.247*pain+.13*fall,
    -.099*Math.cos(phase)+.68*twist*(style%2?1:-1)+.115*Math.sin(phase*.8+offset)+fall*.33,
    .142*Math.sin(.61*phase+offset)+.205*pain)
  jaw.rotation.x=-.13-.066*Math.sin(phase*2.6)-.39*shout-.08*pain
  let groundCorrection=0
  if(fall>0 && fall<1)root.updateMatrix()
  for(const {side,hip,knee,ankle,arm,elbow,wrist} of limbs){
   const foot=stride.evaluate((cycle+(side===1?.5:0))%1)
   const reach=foot[0]*walk*clamp(a.speed*PI/(.88+3.8*a.speed)*.5,.22,.347)
   const down=pelvis-.093-Math.max(0,foot[1])*walk
   // Two-link IK keeps the stance boot on the ground through the pelvis rise.
   const bend=Math.acos(clamp(Math.hypot(reach,down)/.822,0,1))
   const pitch=-Math.atan2(reach,down)-bend
   hip.rotation.set(mix(pitch,-.19,fall),0,.055*side)
   knee.rotation.x=mix(2*bend,.265,fall)
   ankle.rotation.x=mix(foot[2]-pitch-2*bend,.21,fall)
   // Support the falling body on the lower boot until its back touches down.
   // The root is at the hips, so rotating it without this offset buries the legs.
   if(fall>0 && fall<1){
    hip.updateMatrix();knee.updateMatrix();ankle.updateMatrix()
    const m=bootTransform.multiplyMatrices(root.matrix,hip.matrix).multiply(knee.matrix).multiply(ankle.matrix).elements
    const soleY=m[13]-.09*m[5]+.058*m[9]-Math.hypot(.075*m[1],.151*m[9])
    groundCorrection=Math.max(groundCorrection,-soleY)
   }
   const striking=side===(style%2?1:-1)
   const rest=-.59+side*(.30+.23*Math.cos(phase))
   const swingX=mix(rest,-1.87,attack*(striking?1:.61))+.36*pain
   arm.rotation.set(mix(swingX,.04,fall),-side*(.11+.14*twist),side*mix(.219+.07*lean,.66,fall))
   elbow.rotation.x=mix(-.45+.114*side*step,-.06,attack+fall)
   wrist.rotation.set(.164+.122*Math.cos(phase+side)-.47*attack,.26*side,.13*side)
  }
  root.position.y+=groundCorrection
 }}
}
