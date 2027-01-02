import * as T from 'three'
import type {Surface} from './graphics.ts'
import {solids} from './layout.ts'

// Normal and roughness are data, not sRGB colours. Tight mortar joints
// disturb the reflection more than flat pools of standing water.
export function stoneMaps(size=256){
 const data=new Uint8Array(size*size*4)
 const height=(x:number,y:number)=>{
  const row=Math.floor(y/32),u=(x+16*(row&1)+256)%64,v=(y+256)%32
  const lip=Math.min(u,64-u,v,32-v)
  return Math.min(lip,3)*.6+.13*Math.sin(2*Math.PI*(x*17+y*9)/size)+.09*Math.sin(2*Math.PI*(x*37-y*41)/size)
 }
 for(let y=0;y<size;y++)for(let x=0;x<size;x++){
  const n=(y*size+x)*4
  data[n]=128+62*(height(x-1,y)-height(x+1,y))
  data[n+1]=128+62*(height(x,y-1)-height(x,y+1))
  data[n+2]=245;data[n+3]=255
 }
 const map=new T.DataTexture(data,size,size)
 map.wrapS=map.wrapT=T.RepeatWrapping
 map.repeat.set(16,22);map.generateMipmaps=true;map.minFilter=T.LinearMipmapLinearFilter
 map.magFilter=T.LinearFilter;map.anisotropy=4;map.needsUpdate=true
 return map
}

export function wetSurface(base:T.Texture,mirror:T.Texture,screen:T.Vector2,clock:{value:number}){
 const mat=new T.MeshStandardMaterial({map:base,normalMap:stoneMaps(),normalScale:new T.Vector2(.52,.52),
  roughness:.62,metalness:.09,side:T.DoubleSide,vertexColors:true})
 mat.onBeforeCompile=shader=>{
  shader.uniforms.streetReflection={value:mirror}
  shader.uniforms.viewportSize={value:screen}
  shader.uniforms.stormClock=clock
  shader.fragmentShader=`
   uniform sampler2D streetReflection;
   uniform vec2 viewportSize;
   uniform float stormClock;
  `+shader.fragmentShader
  .replace('#include <roughnessmap_fragment>',`
    #include <roughnessmap_fragment>
    float puddle = 1.0-smoothstep(.26, .96, diffuseColor.a);
    roughnessFactor = mix(.68, .16, puddle);
  `).replace('#include <opaque_fragment>',`
    vec2 pavementUV = gl_FragCoord.xy / viewportSize;
    vec2 perturbation = texture2D(normalMap,vNormalMapUv).rg - .5;
    float ring = sin(623.0*vMapUv.y+stormClock*4.0 + 3.0*sin(201.0*vMapUv.x));
    perturbation.y += .044*ring;
    vec2 offset = perturbation * vec2(.026,.085) * (1.0-.65*puddle);
    vec3 reflected = texture2D(streetReflection,clamp(pavementUV+offset,.002,.998)).rgb;
    float grazing = pow(1.0 - clamp(dot(normal,normalize(vViewPosition)),0.,1.),3.);
    outgoingLight = mix(outgoingLight, reflected, .05+.18*grazing+.44*puddle);
    #include <opaque_fragment>
  `)
 }
 return mat
}

function lightRig(scene:T.Scene,arms=false){
 const sky=new T.HemisphereLight(0xc4dfff,0x807d76,arms?1.67:1.97)
 const moon=new T.DirectionalLight(0xb2d6ff,arms?2.22:1.23)
 moon.position.set(-4,7,arms?-2:4)
 const rim=new T.DirectionalLight(0xffb56c,arms?1.85:.85)
 rim.position.set(4,3,-5)
 const flash=new T.PointLight(0xffb057,0,arms?1.65:9,2)
 scene.add(sky,moon,rim,flash)
 return {flash,rim}
}
export class Night {
 mirror=new T.WebGLRenderTarget(1,1,{depthBuffer:true,minFilter:T.LinearFilter,magFilter:T.LinearFilter})
 size=new T.Vector2(1,1);clock={value:0}
 lamps=solids.filter(p=>p.kind==='lamp')
 world:ReturnType<typeof lightRig>;hands:ReturnType<typeof lightRig>
 pools=Array.from({length:4},()=>new T.PointLight(0xffa251,0,10,2))
 constructor(scene:T.Scene,arms:T.Scene,road:T.Group){
  this.world=lightRig(scene);this.hands=lightRig(arms,true)
  scene.add(...this.pools)
  road.traverse(o=>{
   if(!(o instanceof T.Mesh))return
   const s=o.userData.surface as Surface
   if(s?.wet){o.material.dispose();o.material=wetSurface(s.tex,this.mirror.texture,this.size,this.clock)}
  })
  arms.traverse(o=>{
   if(o instanceof T.Mesh && o.material instanceof T.MeshStandardMaterial){
    o.material.roughness=.39;o.material.metalness=.38
   }
  })
 }
 resize(w:number,h:number){
  this.mirror.setSize(Math.max(1,Math.round(w*.52)),Math.max(1,Math.round(h*.52)));this.size.set(w,h)
 }
 update(cam:T.PerspectiveCamera,time:number,pulse:number){
  this.clock.value=time
  const {x,z}=cam.position
  const range=(p:{x:number,z:number})=>(p.x-x)**2+(p.z-z)**2
  this.lamps.sort((a,b)=>range(a)-range(b)||a.z-b.z||a.x-b.x)
  this.pools.forEach((l,i)=>{
   const p=this.lamps[i]
   l.position.set(p.x,3.74,p.z)
   l.intensity=30*Math.max(0,Math.min(1,(156-range(p))/70))*(1+.027*Math.sin(time*12+p.x))
  })
  this.hands.rim.intensity=.88+1.75*Math.exp(-range(this.lamps[0])*.04)
  this.hands.flash.position.set(0,.095,-.89);this.hands.flash.intensity=pulse*1.35
  this.world.flash.position.set(0,-.12,-1.06).applyQuaternion(cam.quaternion).add(cam.position)
  this.world.flash.intensity=88*pulse
 }
}
