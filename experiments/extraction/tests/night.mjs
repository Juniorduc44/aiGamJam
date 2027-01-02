import test from 'node:test'
import assert from 'node:assert/strict'
import * as T from 'three'
import {Night} from '../src/night.ts'
import {Game} from '../src/sim.ts'
import {rng} from '../src/layout.ts'

// Exercise the installed Three.js shader template and the real road setup.
// No DOM, renderer or WebGL context is needed for these contract checks.
function street(){
 const base=new T.Texture()
 base.colorSpace=T.SRGBColorSpace
 const road=new T.Group(),mesh=new T.Mesh()
 mesh.userData.surface={wet:true,tex:base}
 road.add(mesh)
 const night=new Night(new T.Scene(),new T.Scene(),road)
 const shader={...T.ShaderLib.standard,uniforms:T.UniformsUtils.clone(T.ShaderLib.standard.uniforms)}
 mesh.material.onBeforeCompile(shader)
 return {base,material:mesh.material,night,shader}
}

test('standard material keeps the roughness and output stages around wet street shading',()=>{
 const {material,base,shader}=street()
 assert.ok(material.isMeshStandardMaterial)
 assert.equal(material.map,base)
 assert.equal(material.normalMap.colorSpace,T.NoColorSpace)
 assert.equal(material.normalMap.wrapS,T.RepeatWrapping)
 assert.equal(material.normalMap.wrapT,T.RepeatWrapping)
 const src=shader.fragmentShader
 const ordered=['#include <roughnessmap_fragment>','float puddle','roughnessFactor = mix',
  'texture2D(streetReflection','outgoingLight = mix','#include <opaque_fragment>']
 let previous=-1
 for(const marker of ordered){
  const at=src.indexOf(marker)
  assert.ok(at>previous,'missing or misplaced shader stage '+marker)
  previous=at
 }
 assert.match(src,/texture2D\(normalMap,\s*vNormalMapUv\)/)
 assert.match(src,/gl_FragCoord\.xy\s*\/\s*viewportSize/)
 assert.match(src,/sin\([^;]*stormClock/)
})

test('existing shader bindings follow viewport and scaled mirror resizes',()=>{
 const {shader,night}=street()
 const {streetReflection,viewportSize,stormClock}=shader.uniforms
 assert.equal(stormClock,night.clock)
 for(const [w,h] of [[2560,1440],[1,1],[801,603]]){
  night.resize(w,h)
  assert.equal(streetReflection.value,night.mirror.texture)
  assert.deepEqual(viewportSize.value.toArray(),[w,h])
  assert.equal(night.mirror.width,Math.max(1,Math.round(w*.52)))
  assert.equal(night.mirror.height,Math.max(1,Math.round(h*.52)))
 }
})

function frame(night,cam,time,pulse){
 night.update(cam,time,pulse)
 return [night.clock.value,...night.pools.map(l=>[...l.position.toArray(),l.intensity]),
  ...[night.world,night.hands].map(r=>[...r.flash.position.toArray(),r.flash.intensity,r.rim.intensity])]
}

test('paused storm and flash replay exactly, with world and weapon poses in their own spaces',()=>{
 const night=new Night(new T.Scene(),new T.Scene(),new T.Group())
 const cam=new T.PerspectiveCamera(),game=new Game(rng(391))
 cam.position.set(1,1.65,-4)
 cam.rotation.set(.15,.72,.03)
 const render=()=>frame(night,cam,game.clock,game.flash/.065)
 game.resume();game.attack();game.advance(.01)
 const lit=render(),hand=night.hands.flash.position.clone()
 assert.ok(night.world.flash.intensity>0&&night.hands.flash.intensity>0)
 const relative=cam.worldToLocal(night.world.flash.position.clone())
 assert.ok(relative.distanceTo(new T.Vector3(0,-.12,-1.06))<1e-6)
 game.pause();game.advance(90)
 assert.deepEqual(render(),lit)
 cam.rotation.y+=.9
 assert.notDeepEqual(render(),lit)
 assert.ok(cam.worldToLocal(night.world.flash.position.clone()).distanceTo(relative)<1e-6)
 assert.deepEqual(night.hands.flash.position,hand)
 game.resume();game.advance(.1);render()
 assert.equal(night.clock.value,game.clock)
 assert.equal(night.hands.flash.intensity,0)
 assert.equal(night.world.flash.intensity,0)
})

test('equidistant lamp selection at the fourth light is independent of the approach',()=>{
 const night=new Night(new T.Scene(),new T.Scene(),new T.Group()),cam=new T.PerspectiveCamera()
 function approach(z){
  cam.position.set(0,1.65,z);frame(night,cam,1,0)
  cam.position.z=3
  return frame(night,cam,2,0)
 }
 assert.deepEqual(approach(-6),approach(12))
})
