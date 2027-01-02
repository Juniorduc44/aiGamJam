import test from 'node:test'
import assert from 'node:assert/strict'
import {Game} from '../src/sim.ts'
import {rng,exit} from '../src/layout.ts'
import {Run} from '../src/stats.ts'

test('seeded waves grow through both caps, replacing enemies only after three deliveries',()=>{
 const g=new Game(rng(2027)),run=new Run()
 g.resume()
 for(let wave=1;wave<=26;wave++){
  const horde=g.enemies
  assert.equal(g.wave,wave)
  assert.equal(horde.length,Math.min(80,10+3*(wave-1)+3*Math.max(0,wave-5)))
  const min=.81+.17*(wave-1)
  for(const a of horde){
   assert.equal(a.hp,Math.min(152,96+14*(wave-1)))
   assert.ok(a.speed>=Math.min(min,4.6)&&a.speed<=Math.min(min+.61,4.6))
  }
  horde[0].hp=0
  const cases=g.items.filter(o=>o.type==='case')
  assert.equal(cases.length,3)
  for(const [i,box] of cases.entries()){
   g.p={...box};g.interact()
   assert.equal(g.carry,box.label)
   assert.equal(g.enemies,horde)
   g.p={...exit};g.interact()
   assert.equal(g.carry,'')
   if(i<2){
    assert.equal(g.mode,'active')
    assert.equal(g.secured,i+1)
    assert.equal(g.enemies,horde)
    assert.equal(g.enemies[0].hp,0)
   }
  }
  assert.notEqual(g.enemies,horde)
  assert.ok(g.enemies.every(a=>a.id>horde.at(-1).id))
  assert.equal(g.delay,3);g.advance(2.99)
  assert.equal(g.mode,'countdown');assert.equal(g.pause(),false)
  g.advance(.01);assert.equal(g.mode,'active')
  for(const e of g.events.splice(0))run.on(e)
  const stats=run.read(g)
  assert.equal(stats.wavesLasted,wave+1)
  assert.equal(stats.briefcasesExtracted,3*wave)
 }
})
