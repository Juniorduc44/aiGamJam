import test from 'node:test'
import assert from 'node:assert/strict'
import { Box3, Vector3 } from 'three'
import { infected } from '../src/infected.ts'

const walker = { id:0, x:0, z:0, hp:96, dir:0, speed:1.2, phase:.73, attack:0, cool:.12, pain:0, dead:0 }
function pose(actor, data, distance=6){
 actor.update(data,distance)
 actor.root.updateMatrixWorld()
}
function position(actor,name){
 return actor.root.getObjectByName(name).getWorldPosition(new Vector3())
}
function matrices(actor){
 const values=[]
 actor.root.traverse(obj=>values.push(...obj.matrixWorld.elements))
 return values
}

test('the same simulation sample reproduces every joint even after another actor, hit and fall',()=>{
 const a=infected(0),b=infected(4)
 pose(a,walker)
 const start=matrices(a)
 pose(b,{...walker,phase:4.35,attack:.17})
 assert.deepEqual(matrices(a),start)
 pose(a,{...walker,dead:.265,pain:.12,phase:4.35})
 assert.notDeepEqual(matrices(a),start)
 pose(a,walker)
 assert.deepEqual(matrices(a),start)
 const geometry=actor=>actor.root.getObjectByProperty('isMesh',true).geometry
 assert.equal(geometry(a),geometry(b))
 assert.notEqual(a.root.getObjectByName('head'),b.root.getObjectByName('head'))
})

test('all four rigs plant a boot, keep the skull at headshot height and stay grounded through collapse',()=>{
 for(let i=0;i<4;i++){
  const actor=infected(i)
  for(let k=0;k<24;k++){
   pose(actor,{...walker,phase:k*Math.PI/12,speed:4.6})
   const head=position(actor,'head')
   assert.ok(Math.hypot(head.x,head.y-1.59)<.197)
   const low=new Box3().setFromObject(actor.root,true).min.y
   assert.ok(Math.abs(low)<.015,'stance boot sole exceeds 15 mm tolerance')
  }
  for(let k=1;k<=12;k++){
   pose(actor,{...walker,pain:.145,dead:.05*k})
   const bounds=new Box3().setFromObject(actor.root,true)
   assert.ok(bounds.min.y>-.02,'boot clipped through floor')
   if(k===12)assert.ok(bounds.max.y<.5)
  }
 }
})

test('a mirrored swipe reaches forward at impact, with equal strike reach in both detail modes',()=>{
 for(let i=0;i<4;i++){
  const actor=infected(i), wrist=i%2?'wrist1':'wrist-1'
  const strike={...walker,cool:.95,attack:0}
  pose(actor,{...walker,cool:1.145,attack:.195},1)
  const woundUp=position(actor,wrist)
  pose(actor,strike,3)
  const reached=position(actor,wrist)
  assert.ok(reached.z-woundUp.z>.2)
  assert.ok(Math.abs(reached.x)<.16)
  pose(actor,strike,9)
  assert.deepEqual(position(actor,wrist),reached)
 }
})
