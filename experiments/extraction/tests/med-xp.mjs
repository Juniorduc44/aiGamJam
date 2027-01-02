import test from 'node:test'
import assert from 'node:assert/strict'
import {Game} from '../src/sim.ts'
import {Run} from '../src/stats.ts'
import {rng,exit} from '../src/layout.ts'
const setup=()=>{const g=new Game(rng(625));g.resume();return g}
test('earned XP unlocks capacity without auto-granting kits, and persists through delivery',()=>{
 const g=setup(),run=new Run()
 assert.deepEqual([g.combatXp,g.meds,g.medCapacity,g.nextMedXp],[0,2,5,1000])
 g.meds=5
 const box=g.items.find(o=>o.type==='heal')
 g.p={x:box.x,z:box.z};g.interact();assert.ok(g.items.includes(box))
 g.p={x:0,z:15.7}
 const target=g.enemies[0]
 Object.assign(target,{x:0,z:14.7,hp:50000})
 g.pitch=-.36
 const fire=()=>{g.recoil=g.cool[0]=0;g.mag[0]=1;g.attack()}
 for(let i=0;i<99;i++)fire()
 assert.deepEqual([g.combatXp,g.medCapacity],[990,5])
 g.pause();fire();assert.equal(g.combatXp,990);g.resume()
 fire();assert.deepEqual([g.combatXp,g.medCapacity,g.meds,g.nextMedXp],[1000,6,5,2500])
 g.p={x:box.x,z:box.z};g.interact();assert.equal(g.meds,6)
 for(const item of g.items.filter(i=>i.type==='case')){
  g.p={...item};g.interact();g.p={...exit};g.interact()
 }
 g.advance(3);for(const e of g.events)run.on(e)
 assert.equal(g.combatXp,run.xpEarned)
 assert.deepEqual([g.wave,g.medCapacity,g.meds,g.combatXp],[2,6,6,1000])
 assert.equal(setup().medCapacity,5)
})
test('integer thresholds carry overflow credit and scale through the late game',()=>{
 const g=setup()
 for(const threshold of [1000,2500,4500,7000,10000,13500,17500,22000,27000,32500,38500]){
  assert.equal(g.nextMedXp,threshold)
  g.combatXp=threshold-5
  const cap=g.medCapacity
  Object.assign(g.enemies[0],{x:0,z:14.7,hp:1})
  g.pitch=g.cool[0]=g.recoil=0
  g.attack()
  assert.deepEqual([g.combatXp,g.medCapacity,g.meds],[threshold+70,cap+1,2])
 }
})
