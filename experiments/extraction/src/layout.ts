export type Point={x:number,z:number}
export type Solid=Point&{w:number,d:number,h:number,kind:string}
export const X=16,Z=22, exit={x:0,z:18.5}
export const solids:Solid[]=[]
function add(kind:string,x:number,z:number,w:number,d:number,h:number){solids.push({kind,x,z,w,d,h})}
for(const sign of [-1,1]){
  for(const n of [-1,1]) add('block',sign*9.5,10*n,5,13,12.5)
  for(const z of [-12,-6,6,12]) add('lamp',sign*6.17,z,.28,.28,4.6)
  for(const z of [-9,9]) if(sign*z>0) add('rail',sign*6.15,z,.18,4.3,1.17)
}
add('bus',4.28,1,2.65,8.4,4.1)
add('phone',-5.54,8.45,1.18,1.18,2.64)
add('phone',13.17,-7,1.18,1.18,2.64)
for(const [x,z] of [[-3.7,1],[1.9,-11],[-3.7,-14],[11.4,18.9],[-11,-19.3],[-13.1,4],[1.6,21.25],[-2.95,20.2]])add('crate',x,z,2,1.3,1.12)
for(const [x,z] of [[-1.5,-6],[2.8,10],[-10.7,.1],[12.4,-18.6]])add('barrier',x,z,2.6,.67,.88)
export const dist=(a:Point,b:Point)=>Math.hypot(a.x-b.x,a.z-b.z)
export const clamp=(n:number,l:number,h:number)=>Math.min(h,Math.max(l,n))
export function inside(x:number,z:number,r=.33){
 return Math.abs(x)<=X-r && Math.abs(z)<=Z-r && !solids.some(b=>Math.abs(x-b.x)<b.w/2+r&&Math.abs(z-b.z)<b.d/2+r)
}
export function slide(p:Point,x:number,z:number,r=.33){
 if(inside(p.x+x,p.z,r))p.x+=x
 if(inside(p.x,p.z+z,r))p.z+=z
}
// Ray/slab clipping. For steering, expand rectangles by the actor radius.
export function stop(p:Point,dx:number,dz:number,len:number,pad=0,y=0,slope=0){
 const ix=1/(dx||1e-10),iz=1/(dz||1e-10)
 for(const o of solids){
  const a=(o.x-o.w/2-pad-p.x)*ix,b=(o.x+o.w/2+pad-p.x)*ix
  const c=(o.z-o.d/2-pad-p.z)*iz,d=(o.z+o.d/2+pad-p.z)*iz
  const near=Math.max(0,Math.min(a,b),Math.min(c,d)),far=Math.min(len,Math.max(a,b),Math.max(c,d))
  if(near>far)continue
  if(y+near*slope<=o.h)len=near
  else if(slope<0 && y+far*slope<=o.h)len=(o.h-y)/slope
 }
 return len
}
const width=X*4+1, count=width*(Z*4+1)
const cell=(i:number)=>({x:(i%width)/2-X,z:Math.floor(i/width)/2-Z})
const coords=Array.from({length:count},(_,i)=>cell(i))
// A narrow but passable lane can fall between half-metre samples. Try
// quarter-cell offsets within the same grid cell, then validate every edge.
for(const p of coords){
 if(inside(p.x,p.z,.32))continue
 for(const offset of [.125,-.125]){
  if(inside(p.x+offset,p.z,.32)){p.x+=offset;break}
 }
}
// Keep the last sample at each end of a passage aligned with the lane.
// A diagonal straight from its center to a regular node can clip the end post.
for(let i=width;i<count-width;i++){
 const p=coords[i]
 if(p.x!==cell(i).x||!inside(p.x,p.z,.32))continue
 for(const q of [coords[i-width],coords[i+width]]){
  if(p.x!==q.x && inside(q.x,p.z,.32)&&stop(p,q.x-p.x,q.z-p.z,1,.295)<1){
   p.x=q.x
   break
  }
 }
}
const open=coords.map(p=>inside(p.x,p.z,.32))
const adj=coords.map((p,i)=>open[i]?[i-1,i+1,i-width,i+width].filter(j=>open[j]&&stop(p,coords[j].x-p.x,coords[j].z-p.z,1,.295)>=1):[])
function nearest(p:Point){
 let i=Math.round((p.z+Z)*2)*width+Math.round((p.x+X)*2)
 if(open[i])return i
 let min=Infinity,b=i
 for(let z=-2;z<=2;z++)for(let x=-2;x<=2;x++){
  const j=i+z*width+x
  if(open[j] && dist(p,coords[j])<min){min=dist(p,coords[j]);b=j}
 }
 return b
}
export class Field{
 next=new Int32Array(count); queue=new Int32Array(count);last=-1
 update(target:Point){
  const end=nearest(target)
  if(this.last===end)return
  this.last=end;this.next.fill(-1);this.next[end]=end;this.queue[0]=end
  let tail=1
  for(let n=0;n<tail;n++){
   const k=this.queue[n]
   for(const j of adj[k])if(this.next[j]<0){this.next[j]=k;this.queue[tail++]=j}
  }
 }
 goal(a:Point,p:Point){
  const d=dist(a,p)||.001
  if(stop(a,(p.x-a.x)/d,(p.z-a.z)/d,d,.295)>=d)return p
  let i=nearest(a),g=coords[i]
  for(let j=0;j<7;j++){
   const k=this.next[i];if(k<0||i===k)break
   const b=coords[k],l=dist(a,b)||.001
   if(stop(a,(b.x-a.x)/l,(b.z-a.z)/l,l,.295)<l)break
   g=b;i=k
  }
  return g
 }
}
export const cases=[
 [[-14,13],[-14,-10],[-10,-2.3],[-9,19.65]],
 [[-3.8,-18],[.1,-10],[4,-16],[-4,-4]],
 [[14,-13],[14,10],[9,1],[8,18.4]]
]
export function rng(seed:number){return ()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}}
