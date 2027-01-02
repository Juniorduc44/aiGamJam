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
 assert.equal(g.delay,10);assert.equal(g.wave,2)
 assert.ok(g.enemies.length>count);assert.ok(g.enemies.every(e=>e.hp>96))
 before.forEach((v,i)=>assert.notDeepEqual(v,g.items[i]))
 assert.ok(!g.pause());const saved=JSON.stringify(g.enemies)
 g.advance(9.99);assert.equal(g.mode,'countdown');assert.equal(saved,JSON.stringify(g.enemies))
 g.advance(.01);assert.equal(g.mode,'active');assert.equal(g.time,10)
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
