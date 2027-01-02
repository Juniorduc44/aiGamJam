import test from 'node:test'
import assert from 'node:assert/strict'
import {PerspectiveCamera, Vector3} from 'three'
import {AudioBus} from '../src/sound.ts'
import {Game} from '../src/sim.ts'
import {rng} from '../src/layout.ts'

// Routing and timing only. The mock never outputs audio or simulates HRTF.
const param=()=>({value:0,setValueAtTime(){},exponentialRampToValueAtTime(){}})
const node=()=>({connect(to){this.destination=to},disconnect(){this.destination=null}})
const axes=key=>Object.fromEntries([...'XYZ'].map(axis=>[key+axis,param()]))
const read=(n,key)=>new Vector3(...[...'XYZ'].map(axis=>n[key+axis].value))
class Context {
 sampleRate=32
 currentTime=18
 destination=node()
 listener={...axes('position'),...axes('forward'),...axes('up')}
 voices=[]
 panners=[]
 createGain(){return {...node(),gain:param()}}
 createBuffer(){return {getChannelData:()=>new Float32Array(96)}}
 createDynamicsCompressor(){return node()}
 createBiquadFilter(){return {...node(),frequency:param()}}
 createBufferSource(){
  const src={...node(),frequency:param(),start(t){this.startTime=t},stop(t){this.stopTime=t}}
  this.voices.push(src)
  return src
 }
 createOscillator(){return this.createBufferSource()}
 createPanner(){
  const p={...node(),...axes('position')}
  this.panners.push(p)
  return p
 }
 async resume(){this.running=true}
 async suspend(){this.running=false}
}
function setup(t,deploy=true){
 const previous=globalThis.window
 globalThis.window={AudioContext:Context}
 t.after(()=>{if(previous===undefined)delete globalThis.window;else globalThis.window=previous})
 const bus=new AudioBus()
 if(deploy)bus.start()
 return bus
}

test('the listener follows the camera and pause freezes both pose and emitters',t=>{
 const bus=setup(t),c=bus.ctx,cam=new PerspectiveCamera()
 cam.position.set(3,1.58,-7)
 cam.rotation.set(.43,-Math.PI/2,.09,'YXZ')
 cam.updateMatrixWorld()
 bus.listen(cam)
 assert.deepEqual(read(c.listener,'position'),cam.position)
 assert.ok(read(c.listener,'forward').distanceTo(cam.getWorldDirection(new Vector3()))<1e-6)
 assert.ok(read(c.listener,'up').distanceTo(cam.up.clone().applyQuaternion(cam.quaternion))<1e-6)
 bus.freeze()
 cam.position.x=6
 cam.updateMatrixWorld()
 bus.listen(cam)
 bus.play({type:'hit',x:5,y:1,z:0})
 assert.equal(c.running,false)
 assert.equal(c.listener.positionX.value,3)
 assert.equal(c.voices.length,1) // persistent rain only
 bus.start()
 bus.listen(cam)
 assert.equal(c,bus.ctx)
 assert.ok(c.running)
 assert.equal(c.listener.positionX.value,6)
 assert.equal(c.voices.length,1)
})

test('a real growl and impact are placed in map coordinates, and local cues bypass the panner',t=>{
 const g=new Game(rng(138))
 g.resume()
 const a={...g.enemies[0],x:0,z:g.p.z-1.05,cool:0}
 g.enemies=[a]
 g.advance(.01)
 g.attack()
 const bus=setup(t),c=bus.ctx
 const growl=g.events.find(e=>e.type==='growl')
 const hit=g.events.find(e=>e.type==='hit')
 assert.ok(growl&&hit)
 assert.deepEqual([growl.x,growl.y,growl.z],[a.x,1.54,a.z])
 for(const e of [growl,hit]){
  bus.play(e)
  const p=c.panners.at(-1)
  assert.deepEqual(read(p,'position').toArray(),[e.x,e.y,e.z])
  assert.equal(p.destination,bus.master)
  assert.equal(p.distanceModel,'inverse')
  assert.ok(p.rolloffFactor>0&&p.refDistance>0)
  assert.equal(p.panningModel,e.type==='growl'?'HRTF':'equalpower')
  const [short,tail]=c.voices.slice(-2)
  assert.ok(short.stopTime<tail.stopTime)
  tail.onended()
  assert.equal(p.destination,null)
 }
 bus.play({type:'heal'})
 bus.play({type:'step'})
 assert.equal(c.panners.length,2)
 // Older or restricted audio contexts can still play the centered fallback.
 c.createPanner=undefined
 bus.play(growl)
 assert.equal(c.voices.at(-1).destination.destination,bus.master)
})


test('title volume applies on deploy and paused adjustments keep the same suspended context',t=>{
 const bus=setup(t,false)
 bus.setVolume(25)
 assert.equal(bus.ctx,undefined)
 bus.start()
 const ctx=bus.ctx
 assert.equal(bus.master.gain.value,.12)
 bus.setVolume(50)
 assert.equal(bus.master.gain.value,.24)
 bus.freeze()
 bus.setVolume(0)
 assert.equal(bus.master.gain.value,0)
 assert.equal(ctx.running,false)
 bus.start()
 assert.equal(ctx,bus.ctx)
 assert.equal(bus.master.gain.value,0)
 assert.equal(ctx.voices.length,1)
})

test('full volume preserves the original mix and input is bounded',t=>{
 const bus=setup(t)
 assert.equal(bus.master.gain.value,.48)
 for(const [percent,level] of [[-5,0],[120,.48],[0,0],[NaN,0],[100,.48]]){
  bus.setVolume(percent)
  assert.equal(bus.master.gain.value,level)
 }
})
