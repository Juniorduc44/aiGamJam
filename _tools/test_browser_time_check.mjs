import {test} from 'node:test'
import assert from 'node:assert/strict'
import {checkFirstFrame} from './browser_time_check.mjs'
function fixture() {
  let time = 0
  return {advance(dt){if(Number.isFinite(dt) && dt > 0) time += dt},
          snapshot:()=>({time}),pose:()=>[time, 1, 0]}
}
test('invalid samples leave the simulation ready',()=>checkFirstFrame(fixture()))
test('zero-length velocity poisons a camera even when the clock holds',()=>{
  const game=fixture()
  let speed=0
  game.advance=dt=>{speed=0/dt}
  game.pose=()=>[speed]
  assert.throws(()=>checkFirstFrame(game),/Invalid pose/)
})
test('consuming input before a real tick fails',()=>{
  const game=fixture()
  let queued=true
  game.snapshot=()=>({queued})
  game.advance=()=>{queued=false}
  assert.throws(()=>checkFirstFrame(game),/consumed input/)
})
test('the next valid tick must run',()=>{
  assert.throws(()=>checkFirstFrame({...fixture(),advance(){}}),/failed to resume/)
})
