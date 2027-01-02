import {Night} from './night.ts'
import * as T from 'three'
import {clamp} from './layout.ts'
export type C=CanvasRenderingContext2D
export type Surface={tex:T.CanvasTexture,pixels:Uint8ClampedArray,w:number,h:number,wet:boolean}
export function paint(w:number,h:number,fn:(c:C)=>void,wet=false):Surface{
 const cv=document.createElement('canvas');cv.width=w;cv.height=h
 const c=cv.getContext('2d',{willReadFrequently:true})!
 fn(c)
 const tex=new T.CanvasTexture(cv);tex.colorSpace=T.SRGBColorSpace;tex.anisotropy=4
 return {tex,pixels:c.getImageData(0,0,w,h).data,w,h,wet}
}
export type V=[number,number,number]
const col=new T.Color()
class Batch{
 p:number[]=[];c:number[]=[];uv:number[]=[];idx:number[]=[]
}
export const PI=Math.PI
export class Shape{
 parts=new Map<Surface|undefined,Batch>()
 face(a:V,b:V,c:V,d:V,color:number,tex?:Surface,light=1){
  let batch=this.parts.get(tex)
  if(!batch){batch=new Batch();this.parts.set(tex,batch)}
  col.setHex(color).multiplyScalar(light)
  const i=batch.p.length/3
  batch.p.push(...a,...b,...c,...d)
  for(let k=0;k<4;k++)batch.c.push(col.r,col.g,col.b)
  batch.uv.push(0,0,1,0,1,1,0,1);batch.idx.push(i,i+1,i+2,i,i+2,i+3)
 }
 box(x:number,y:number,z:number,w:number,h:number,d:number,color:number,tex?:Surface){
  const a=x-w/2,b=x+w/2,l=y-h/2,u=y+h/2,f=z+d/2,n=z-d/2
  this.face([a,l,f],[b,l,f],[b,u,f],[a,u,f],color,tex)
  this.face([b,l,n],[a,l,n],[a,u,n],[b,u,n],color,tex,.8)
  this.face([b,l,f],[b,l,n],[b,u,n],[b,u,f],color,tex,.64)
  this.face([a,l,n],[a,l,f],[a,u,f],[a,u,n],color,tex,.78)
  this.face([a,u,f],[b,u,f],[b,u,n],[a,u,n],color,undefined,1.45)
  this.face([a,l,n],[b,l,n],[b,l,f],[a,l,f],color,undefined,.36)
 }
 panel(x:number,y:number,z:number,w:number,h:number,color:number,tex?:Surface){
  this.face([x-w/2,y-h/2,z],[x+w/2,y-h/2,z],[x+w/2,y+h/2,z],[x-w/2,y+h/2,z],color,tex)
 }
 tube(x:number,y:number,z:number,r:number,h:number,color:number,top=r,sides=9,depth=1){
  const point=(i:number,up:boolean):V=>[x+Math.sin(i*2*PI/sides)*(up?top:r),y+(up?.5:-.5)*h,z+Math.cos(i*2*PI/sides)*(up?top:r)*depth]
  for(let i=0;i<sides;i++){
   const a=point(i,false),b=point(i+1,false),c=point(i+1,true),d=point(i,true)
   this.face(a,b,c,d,color,undefined,.84+.45*Math.cos((i+.5)*2*PI/sides+1))
   this.face(d,c,[x,y+h/2,z],[x,y+h/2,z],color,undefined,1.35)
   this.face(b,a,[x,y-h/2,z],[x,y-h/2,z],color,undefined,.46)
  }
 }
 oval(x:number,y:number,z:number,w:number,h:number,d:number,color:number,n=8,rows=5){
  const p=(i:number,j:number):V=>{
   const a=i*2*PI/n,b=j*PI/rows-PI/2
   return [x+Math.sin(a)*w*Math.cos(b)/2,y+h*Math.sin(b)/2,z+Math.cos(a)*d*Math.cos(b)/2]
  }
  for(let j=0;j<rows;j++)for(let i=0;i<n;i++)this.face(p(i,j),p(i+1,j),p(i+1,j+1),p(i,j+1),color,undefined,.24+1.05*(j+.5)/rows+.19*Math.cos((i+.5)*2*PI/n+.67))
 }
 build(parent:T.Object3D,x=0,y=0,z=0,angle=0){
  const group=new T.Group();group.position.set(x,y,z);group.rotation.y=angle;parent.add(group)
  for(const [tex,buf] of this.parts){
   const geom=new T.BufferGeometry()
   geom.setAttribute('position',new T.Float32BufferAttribute(buf.p,3))
   geom.setAttribute('color',new T.Float32BufferAttribute(buf.c,3))
   geom.setAttribute('uv',new T.Float32BufferAttribute(buf.uv,2));geom.setIndex(buf.idx)
   geom.computeBoundingSphere();geom.computeVertexNormals()
   // Preserve baked light on painted windows and signage. Bare geometry
   // receives direct light, including the gameplay flash.
   const mat=tex?new T.MeshBasicMaterial({vertexColors:true,side:T.DoubleSide,map:tex.tex,transparent:tex.wet,forceSinglePass:true})
    :new T.MeshStandardMaterial({vertexColors:true,side:T.DoubleSide,roughness:.72,metalness:.06})
   const mesh=new T.Mesh(geom,mat);mesh.userData.surface=tex
   group.add(mesh)
  }
  return group
 }
}
export const fogColor=0x426580
export const fogDensity=.041
export function light(c:C,x:number,y:number,r:number,tone:string,scale=1){
 c.save();c.translate(x,y);c.scale(1,scale);const gradient=c.createRadialGradient(0,0,0,0,0,r)
 gradient.addColorStop(0,tone);gradient.addColorStop(.32,tone+'77');gradient.addColorStop(1,tone+'00')
 c.fillStyle=gradient;c.fillRect(-r,-r,r*2,r*2);c.restore()
}

// The compatibility renderer consumes the very same indexed meshes and camera
// as the WebGL path. Clip the near plane before perspective division.
type Vertex={x:number,y:number,z:number,u:number,v:number}
const vertex=():Vertex=>({x:0,y:0,z:0,u:0,v:0})
const pool:Vertex[]=[],cut=[vertex(),vertex()]
const linearTable=new Float32Array(4097)
for(let i=0;i<=4096;i++)linearTable[i]=255*(i/4096<.0031308?12.92*i/4096:1.055*Math.pow(i/4096,1/2.4)-.055)
const gamma=(f:number)=>linearTable[Math.min(4096,Math.round(f*4096))]
const vp=new T.Matrix4(),model=new T.Matrix4(),frustum=new T.Frustum()
export class Raster{
 pulse=0;time=0;reflected=new Uint8ClampedArray(0)
 w=1;h=1;ctx:C;frame!:ImageData;z!:Float32Array;dst!:Uint8ClampedArray;focal=1
 constructor(canvas:HTMLCanvasElement){this.ctx=canvas.getContext('2d',{alpha:false})!}
 resize(w:number,h:number){
  this.w=this.ctx.canvas.width=w;this.h=this.ctx.canvas.height=h;this.frame=this.ctx.createImageData(w,h);this.z=new Float32Array(w*h);this.dst=this.frame.data;this.reflected=new Uint8ClampedArray(this.dst.length)
 }
 begin(){new Uint32Array(this.dst.buffer).fill(0xff806542)}
 pass(scene:T.Scene,cam:T.PerspectiveCamera,gun=false){
  this.z.fill(0);cam.updateMatrixWorld();scene.updateMatrixWorld()
  vp.multiplyMatrices(cam.projectionMatrix,cam.matrixWorldInverse);frustum.setFromProjectionMatrix(vp)
  this.focal=cam.projectionMatrix.elements[5]*this.h*.5
  scene.traverseVisible(obj=>{
   if(!(obj instanceof T.Mesh)||!frustum.intersectsObject(obj))return
   const geo=obj.geometry as T.BufferGeometry,tex=obj.userData.surface as Surface|undefined
   const xyz=geo.attributes.position.array,uv=geo.attributes.uv.array,ind=geo.index!.array,colors=geo.attributes.color.array
   const m=model.multiplyMatrices(cam.matrixWorldInverse,obj.matrixWorld).elements
   const near=cam.near
   const normals=geo.attributes.normal.array
   const shot=this.pulse*(gun?1.15:Math.max(0,1-Math.abs(m[14])/8))
   const red=1+shot,green=1+shot*.43,navy=1+shot*.07
   for(let i=0,j=0;i<xyz.length;i+=3,j++){
    const a=pool[j]??(pool[j]=vertex()),x=xyz[i],y=xyz[i+1],z=xyz[i+2]
    a.x=m[0]*x+m[4]*y+m[8]*z+m[12];a.y=m[1]*x+m[5]*y+m[9]*z+m[13];a.z=-(m[2]*x+m[6]*y+m[10]*z+m[14])
    a.u=uv[j*2];a.v=1-uv[j*2+1]
   }
   const clip=(a:Vertex,b:Vertex,o:Vertex)=>{
    const t=(near-a.z)/(b.z-a.z);o.x=a.x+(b.x-a.x)*t;o.y=a.y+(b.y-a.y)*t;o.z=near
    o.u=a.u+(b.u-a.u)*t;o.v=a.v+(b.v-a.v)*t;return o
   }
   for(let i=0;i<ind.length;i+=3){
    let a=pool[ind[i]],b=pool[ind[i+1]],c=pool[ind[i+2]]
    if(a.z<near&&b.z<near&&c.z<near)continue
    const j=ind[i]*3
    // Approximate the viewmodel's directional key when hardware shading is absent.
    let shine=0
    if(gun&&!tex){
     const nx=normals[j],ny=normals[j+1],nz=normals[j+2]
     const up=m[1]*nx+m[5]*ny+m[9]*nz
     const left=-(m[0]*nx+m[4]*ny+m[8]*nz)
     const facing=m[2]*nx+m[6]*ny+m[10]*nz
     const highlight=Math.max(0,.73*up+.48*left+.48*facing)
     shine=highlight**8*47+Math.max(0,up)*6
    }
    const r=red*gamma(colors[j])+shine*.8,g=green*gamma(colors[j+1])+shine*.9,blue=navy*gamma(colors[j+2])+shine
    if(a.z>=near&&b.z>=near&&c.z>=near){this.tri(a,b,c,r,g,blue,tex,gun);continue}
    if(a.z<near){if(b.z>=near){const t=b;b=a;a=t}else{const t=c;c=a;a=t}}
    if(b.z<near&&c.z<near){this.tri(a,clip(a,b,cut[0]),clip(a,c,cut[1]),r,g,blue,tex,gun);continue}
    if(b.z<near){const t=b;b=c;c=t}
    const x=clip(a,c,cut[0]),y=clip(b,c,cut[1])
    this.tri(a,b,x,r,g,blue,tex,gun);this.tri(b,y,x,r,g,blue,tex,gun)
   }
  })
 }
 tri(a:Vertex,b:Vertex,c:Vertex,r:number,g:number,bl:number,tex:Surface|undefined,gun:boolean){
  const w=this.w,h=this.h,k=this.focal,az=1/a.z,bz=1/b.z,cz=1/c.z
  const ax=w*.5+k*a.x*az,ay=h*.5-k*a.y*az,bx=w*.5+k*b.x*bz,by=h*.5-k*b.y*bz,cx=w*.5+k*c.x*cz,cy=h*.5-k*c.y*cz
  const x0=Math.max(0,Math.ceil(Math.min(ax,bx,cx))),x1=Math.min(w-1,Math.floor(Math.max(ax,bx,cx)))
  const y0=Math.max(0,Math.ceil(Math.min(ay,by,cy))),y1=Math.min(h-1,Math.floor(Math.max(ay,by,cy)))
  if(x1<x0||y1<y0)return
  const det=(by-cy)*(ax-cx)+(cx-bx)*(ay-cy)
  if(Math.abs(det)<.002)return
  const ua=(by-cy)/det,va=(cx-bx)/det,ub=(cy-ay)/det,vb=(ax-cx)/det
  const dst=this.dst,depth=this.z,far=gun?0:fogDensity*fogDensity
  const au=a.u*az,bu=b.u*bz,cu=c.u*cz,av=a.v*az,bv=b.v*bz,cv=c.v*cz
  for(let y=y0;y<=y1;y++){
   let p=(x0-cx)*ua+(y-cy)*va,q=(x0-cx)*ub+(y-cy)*vb
   for(let x=x0,j=y*w+x0;x<=x1;x++,j++,p+=ua,q+=ub){
    const l=1-p-q
    if(p<-.000001||q<-.000001||l<-.000001)continue
    const z=az*p+bz*q+cz*l
    if(depth[j]>=z)continue
    depth[j]=z
    let R=r,G=g,B=bl,alpha=1
    if(tex){
     const u=clamp(((au*p+bu*q+cu*l)*tex.w/z)|0,0,tex.w-1),v=clamp(((av*p+bv*q+cv*l)*tex.h/z)|0,0,tex.h-1)
     const idx=(v*tex.w+u)*4,t=tex.pixels;R*=t[idx]/255;G*=t[idx+1]/255;B*=t[idx+2]/255
     if(tex.wet)alpha=t[idx+3]/255
    }
    const f=1/(1+far/(z*z)*1.4),n=j*4
    let refl=n
    if(alpha<1){
     const drift=(5*Math.sin(y*.56+this.time*4+x*.07)+3*Math.cos(x*.21+y*1.7))*(1-alpha)
     refl=clamp(n+Math.round(drift)*w*4,0,dst.length-4)
     alpha=Math.min(.97,alpha+.04)
    }
    dst[n]=alpha*(66+(R-66)*f)+(1-alpha)*this.reflected[refl]
    dst[n+1]=alpha*(101+(G-101)*f)+(1-alpha)*this.reflected[refl+1]
    dst[n+2]=alpha*(128+(B-128)*f)+(1-alpha)*this.reflected[refl+2]
   }
  }
 }
 finish(){this.ctx.putImageData(this.frame,0,0)}
}

export class Display{
 night?:Night;gl?:T.WebGLRenderer;soft?:Raster;canvas:HTMLCanvasElement
 constructor(el:HTMLCanvasElement){
  this.canvas=el
  const gl=el.getContext('webgl2',{antialias:true,powerPreference:'high-performance',alpha:false})
  if(gl){
   this.gl=new T.WebGLRenderer({canvas:el,context:gl,antialias:true,alpha:false})
   this.gl.autoClear=false;this.gl.setClearColor(fogColor)
  }else this.soft=new Raster(el)
 }
 resize(){
  const scale=Math.min(window.devicePixelRatio||1,Math.sqrt((this.gl?3840000:615000)/(innerWidth*innerHeight)))
  const w=Math.round(innerWidth*scale),h=Math.round(innerHeight*scale)
  this.gl?.setSize(w,h,false);this.night?.resize(w,h);this.soft?.resize(w,h)
 }
 render(scene:T.Scene,cam:T.PerspectiveCamera,road:T.Group,arms:T.Scene,gunCam:T.PerspectiveCamera,playing:boolean,time:number,pulse:number){
  const gl=this.gl,soft=this.soft
  if(gl){
   if(!this.night){
    this.night=new Night(scene,arms,road)
    this.night.resize(this.canvas.width,this.canvas.height)
   }
   this.night.update(cam,time,pulse)
   gl.setRenderTarget(this.night.mirror);gl.clear()
  }
  if(soft){soft.time=time;soft.pulse=pulse;soft.begin()}
  const pass=(s:T.Scene,c:T.PerspectiveCamera,gun=false)=>{gl?.clearDepth();gl?.render(s,c);soft?.pass(s,c,gun)}
  // Mirror only the world. The road samples that pass, avoiding feedback.
  scene.scale.y=-1;road.visible=false
  try{pass(scene,cam)}finally{scene.scale.y=1;road.visible=true;gl?.setRenderTarget(null)}
  if(soft)soft.reflected.set(soft.dst)
  gl?.clear();pass(scene,cam)
  if(playing)pass(arms,gunCam,true)
  soft?.finish()
 }
}
