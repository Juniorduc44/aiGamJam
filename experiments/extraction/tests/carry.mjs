import {test} from 'node:test'
import assert from 'node:assert/strict'
import {Game} from '../src/sim.ts'
import {exit,rng} from '../src/layout.ts'
import {Run} from '../src/stats.ts'
function setup(){
 const g=new Game(rng(42));g.resume()
 const [a,b,c]=g.items
 const at=p=>{g.p={x:p.x,z:p.z};g.interact()}
 return {g,at,a,b,c}
}
test('two cases stow any weapon, prevent a third pickup, cancel reload and drop without a free shot',()=>{
 for(let slot=0;slot<3;slot++){
  const {g,at,a,b,c}=setup()
  at(a);g.switchTo(slot);g.attack();g.reload();g.fire=g.tapped=g.ads=true
  const mag=[...g.mag],ammo=[...g.ammo],shots=g.events.filter(e=>e.type==='attack').length
  at(b);assert.equal(g.carry,'AB');assert.ok(g.handsFull)
  assert.equal(g.load,0);assert.ok(!g.tapped&&!g.ads&&!g.fire)
  at(c);assert.ok(g.items.includes(c));assert.equal(g.carry,'AB')
  g.switchTo((slot+1)%3);g.attack();g.reload();assert.equal(g.load,0);g.advance(.4)
  assert.equal(g.slot,slot);assert.deepEqual(g.mag,mag);assert.deepEqual(g.ammo,ammo)
  assert.equal(shots,g.events.filter(e=>e.type==='attack').length)
  g.pause();g.dropSecond();assert.ok(g.handsFull);g.resume()
  g.dropSecond();assert.equal(g.carry,'A');assert.equal(g.nearby().label,'B')
  g.attack();assert.equal(g.events.filter(e=>e.type==='attack').length,shots+1)
  g.interact();assert.equal(g.carry,'AB')
 }
})
test('either order of a double and single delivery counts all three cases once',()=>{
 for(const twoFirst of [true,false]){
  const run=new Run(),{g,at,a,b,c}=setup()
  at(a);if(twoFirst)at(b);at(exit)
  assert.equal(g.secured,twoFirst?2:1);assert.equal(g.handsFull,false)
  if(!twoFirst)at(b);at(c);at(exit)
  assert.equal(g.delay,3);assert.equal(g.wave,2);assert.equal(g.carry,'')
  for(const event of g.events)run.on(event)
  assert.equal(run.briefcasesExtracted,3)
 }
})
