import test from 'node:test'
import assert from 'node:assert/strict'
import {preferences,parsePreferences,escapeAction} from '../src/preferences.ts'
import {Game} from '../src/sim.ts'
test('Escape at title opens and dismisses settings without deployment',()=>{
 const g=new Game(()=>.31)
 assert.equal(escapeAction(g.mode,false),'settings')
 g.advance(1)
 assert.equal(escapeAction(g.mode,true),'return')
 assert.deepEqual([g.mode,g.clock,g.time,g.hp],['title',0,0,100])
})
test('Escape pauses and resumes active runs and never pauses transitions',()=>{
 assert.equal(escapeAction('active',false),'pause')
 assert.equal(escapeAction('paused',true),'resume')
 for(const mode of ['countdown','dead'])for(const shown of [false,true])assert.equal(escapeAction(mode,shown),'ignore')
})
test('preferences survive a reload, including mute, and survive blocked storage in memory',()=>{
 const data=new Map()
 try{
  globalThis.localStorage={getItem:k=>data.get(k),setItem:(k,v)=>data.set(k,v)}
  const a=preferences();Object.assign(a.prefs,{volume:0,sensitivity:145});assert.equal(a.save(),true)
  assert.deepEqual(preferences().prefs,{volume:0,sensitivity:145})
  globalThis.localStorage={getItem(){throw Error()},setItem(){throw Error()}}
  const b=preferences();b.prefs.volume=25;assert.equal(b.save(),false);assert.equal(b.prefs.volume,25)
 }finally{delete globalThis.localStorage}
})
test('invalid saved settings fall back to safe values',()=>{
 for(const v of ['{','null','{"volume":101,"sensitivity":0}','{"volume":"1","sensitivity":-8}'])
  assert.deepEqual(parsePreferences(v),{volume:100,sensitivity:100})
})
