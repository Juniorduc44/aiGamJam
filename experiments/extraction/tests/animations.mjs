import test from 'node:test'
import assert from 'node:assert/strict'
import {AnimationMixer} from 'three'
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js'
import {Game} from '../src/sim.ts'
import {rng} from '../src/layout.ts'

// Original, asset-free glTF fixture. One joint moves up a metre in one second.
// Keep this out of the runtime bundle until a real rig passes review.
async function loadFixture(){
 const data=new Float32Array([0,1, 0,0,0, 0,1,0])
 const spec={
  asset:{version:'2.0'},scene:0,scenes:[{nodes:[0]}],nodes:[{name:'Joint'}],
  buffers:[{byteLength:data.byteLength}],
  bufferViews:[{buffer:0,byteOffset:0,byteLength:8},{buffer:0,byteOffset:8,byteLength:24}],
  accessors:[{bufferView:0,componentType:5126,count:2,type:'SCALAR',min:[0],max:[1]},
   {bufferView:1,componentType:5126,count:2,type:'VEC3'}],
  animations:[{name:'Rise',samplers:[{input:0,output:1}],channels:[{sampler:0,target:{node:0,path:'translation'}}]}]
 }
 const encoded=JSON.stringify(spec)
 const json=new TextEncoder().encode(encoded.padEnd(Math.ceil(encoded.length/4)*4))
 const glb=new Uint8Array(28+json.length+data.byteLength)
 const header=new DataView(glb.buffer)
 ;[0x46546c67,2,glb.length,json.length,0x4e4f534a].forEach((v,i)=>header.setUint32(i*4,v,true))
 glb.set(json,20)
 header.setUint32(20+json.length,data.byteLength,true)
 header.setUint32(24+json.length,0x004e4942,true)
 glb.set(new Uint8Array(data.buffer),28+json.length)
 return new GLTFLoader().parseAsync(glb.buffer,'')
}

test('glTF playback under the simulation clock freezes with Escape and resumes in phase',async()=>{
 const {scene,animations}=await loadFixture()
 const joint=scene.getObjectByName('Joint')
 const mixer=new AnimationMixer(scene)
 mixer.clipAction(animations[0]).play()
 const g=new Game(rng(445))
 const tick=dt=>{const prior=g.clock;g.advance(dt);mixer.update(g.clock-prior)}
 g.resume();tick(.25)
 assert.ok(Math.abs(joint.position.y-.25)<1e-6)
 g.pause();tick(7.5)
 assert.ok(Math.abs(joint.position.y-.25)<1e-6)
 g.resume();tick(.25)
 assert.ok(Math.abs(joint.position.y-.5)<1e-6)
 mixer.stopAllAction();mixer.uncacheRoot(scene)
})
