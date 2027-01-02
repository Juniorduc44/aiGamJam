import test from 'node:test'
import assert from 'node:assert/strict'
import { Game } from '../src/sim.ts'
import { rng, exit, cases, inside } from '../src/layout.ts'
const start=()=>{const g=new Game(rng(2027));g.resume();return g}
test('case positions, pickups, three separate deliveries and unpausable intermission',()=>{
 const g=start()
 for (const [x,z] of cases.flat()) assert.ok(inside(x,z))
 const before=g.items.slice(0,3), count=g.enemies.length
 assert.equal(g.items.length,12)
 for(const item of before){
  g.p={...item};g.interact();assert.equal(g.carry,item.label)
  g.p={...exit};g.interact();assert.equal(g.carry,'')
 }
 assert.equal(g.delay,3);assert.equal(g.wave,2)
 assert.ok(g.enemies.length>count);assert.ok(g.enemies.every(e=>e.hp>96))
 before.forEach((v,i)=>assert.notDeepEqual(v,g.items[i]))
 assert.ok(!g.pause());const saved=JSON.stringify(g.enemies)
 g.advance(1);assert.equal(g.delay,2);assert.ok(!g.pause());g.advance(1);assert.equal(g.delay,1);assert.ok(!g.pause());g.advance(.99);assert.ok(!g.pause());assert.equal(g.mode,'countdown');assert.equal(saved,JSON.stringify(g.enemies))
 g.advance(.01);assert.equal(g.mode,'active');assert.equal(g.time,3);assert.ok(g.pause())
})
test('pause stops movement, attack, reload, AI, time and all effects',()=>{
 const g=start();g.attack();g.reload();g.advance(.1);g.down.add('KeyW');assert.ok(g.pause())
 const paused=JSON.stringify(g);g.advance(90);g.attack();g.heal();g.switchTo(2);g.interact()
 assert.equal(JSON.stringify(g),paused);g.resume();g.advance(2);assert.equal(g.mag[0],30)
})
test('instant swaps cancel reload without granting rounds',()=>{
 const g=start();g.attack();g.reload();g.switchTo(1);g.attack();g.switchTo(2);g.attack()
 assert.deepEqual(g.mag,[29,16,0]);assert.equal(g.load,0);assert.equal(g.slot,2)
 assert.equal(g.events.filter(e=>e.type==='attack').length,3)
})
test('one infected routes around a bus and ends the run once',()=>{
 const g=start();g.enemies=[{...g.enemies[0],x:4.3,z:-4.6}];g.p={x:4.3,z:7}
 for(let n=0;n<600&&g.mode==='active';n++){g.advance(.1);const a=g.enemies[0];assert.ok(inside(a.x,a.z,.29))}
 assert.equal(g.mode,'dead');const t=g.time;g.resume();g.advance(100)
 assert.equal(g.time,t);assert.equal(g.events.filter(e=>e.type==='dead').length,1)
})
test('ammo and medical supplies act only on interaction',()=>{
 const g=start();g.p={...g.items.find(i=>i.type==='ammo')};g.interact()
 assert.deepEqual(g.ammo,[210,102,0]);g.p={...g.items.find(i=>i.type==='heal')};g.interact();g.heal();assert.equal(g.meds,3)
 g.hp=35;g.heal();assert.equal(g.hp,80);assert.equal(g.meds,2)
})
test('wave HUD counts only confirmed kills, resets on extraction, retains run total',()=>{
 const g=start()
 assert.deepEqual([g.waveKills,g.kills,g.enemies.length],[0,0,10])
 const one=()=>{
  Object.assign(g.enemies.find(e=>e.hp>0),{x:g.p.x,z:g.p.z-1,hp:1})
  g.pitch=g.recoil=0;g.cool[0]=0;g.attack()
 }
 one();one();assert.deepEqual([g.waveKills,g.kills],[2,2])
 for(const item of g.items.slice(0,3)){
  g.p={...item};g.interact();g.p={...exit};g.interact()
 }
 assert.deepEqual([g.wave,g.waveKills,g.kills,g.enemies.length],[2,0,2,13])
 g.advance(3);one();assert.deepEqual([g.waveKills,g.kills],[1,3])
 const next=start();assert.deepEqual([next.waveKills,next.kills],[0,0])
})
test('medkits carry between waves up to five, then replenish only on a new life',()=>{
 const g=start()
 assert.equal(g.meds,2)
 for(const kit of g.items.filter(i=>i.type==='heal')){g.p={...kit};g.interact()}
 assert.equal(g.meds,5)
 for(const item of g.items.filter(i=>i.type==='case')){
  g.p={...item};g.interact();g.p={...exit};g.interact()
 }
 g.advance(3);assert.equal(g.wave,2);assert.equal(g.meds,5)
 const kit=g.items.find(i=>i.type==='heal')
 g.p={...kit};g.interact();assert.ok(g.items.includes(kit));assert.equal(g.meds,5)
 g.hp=35;g.heal();assert.equal(g.hp,80);assert.equal(g.meds,4)
 g.interact();assert.equal(g.meds,5);assert.equal(start().meds,2)
})
test('the last kill clears the wave without resetting the run or replacing the horde',()=>{
 const g=start()
 for(const e of g.enemies){
  Object.assign(e,{x:g.p.x,z:g.p.z-1,hp:1})
  g.pitch=g.recoil=0;g.cool[0]=0;g.attack()
 }
 g.advance(5)
 assert.equal(g.waveKills,g.enemies.length)
 assert.equal(g.kills,10);assert.equal(g.wave,1);assert.equal(g.mode,'active')
})

test('zero elapsed time on deploy or resume cannot poison the camera or consume input',()=>{
 const g=start()
 for(let i=0;i<2;i++){
  g.tapped=true;g.down.add('KeyW')
  const before=JSON.stringify(g)
  for(const dt of [0,-1,Number.NaN,Infinity])g.advance(dt)
  assert.equal(JSON.stringify(g),before)
  assert.ok([g.height,g.pace,g.yaw,g.pitch].every(Number.isFinite))
  g.advance(1/60)
  assert.ok(Number.isFinite(g.height)&&g.pace>0)
  assert.equal(g.tapped,false)
  g.pause();g.resume()
 }
})
