import test from 'node:test'
import assert from 'node:assert/strict'
import {Game,weapons,hordeSize,zombieHealth} from '../src/sim.ts'
import {rng} from '../src/layout.ts'

test('rifle outpowers pistol, either headshot remains lethal at all late waves',()=>{
 assert.equal(weapons[0].dmg,52); assert.equal(weapons[1].dmg,38)
 assert.equal(Math.ceil(zombieHealth(1)/weapons[0].dmg),2)
 assert.equal(Math.ceil(zombieHealth(1)/weapons[1].dmg),3)
 for(const wave of [1,5,8,10,15,100]){
  assert.ok(zombieHealth(wave)<=weapons[1].dmg*4)
  for(const slot of [0,1]){
   const g=new Game(rng(2027));g.resume();g.slot=slot;g.yaw=0;g.pitch=0;g.p={x:0,z:15.7}
   g.enemies=[{...g.enemies[0],x:0,z:14.7,hp:zombieHealth(wave)}]
   g.seed=()=>.5;g.attack();assert.equal(g.kills,1);assert.equal(g.events.at(-1).crit,true)
  }
 }
 assert.equal(zombieHealth(5),152);assert.equal(hordeSize(10),52);assert.equal(hordeSize(15),80)
})

test('each direction takes 5 plate points, no overflow; unarmored hits take 9 health',()=>{
 const g=new Game(rng(2027));g.resume();g.shields=[25,25,25,25]
 const points=[[0,-1],[0,1],[-1,0],[1,0]].map(([x,z])=>({x:g.p.x+x,z:g.p.z+z}))
 for(let i=0;i<4;i++){
  for(let j=0;j<5;j++){g.hitFrom(points[i]);assert.equal(g.hp,100);assert.equal(g.shields[i],20-j*5)}
 }
 g.hitFrom(points[0]);assert.equal(g.hp,91)
 g.yaw=Math.PI/2;g.shields=[25,0,0,0];g.hitFrom(points[3]);assert.equal(g.shields[0],20);assert.equal(g.hp,91)
})

test('one walk-over pickup repairs the most damaged plate or fills one empty slot; full armor leaves pickup',()=>{
 const g=new Game(rng(2027));g.resume();g.enemies=[]
 const pickup=()=>{g.items=[{...g.p,type:'shield',label:''}];g.advance(.02)}
 g.shields=[20,0,10,10];pickup();assert.deepEqual(g.shields,[20,0,25,10]);assert.equal(g.items.length,0)
 pickup();assert.deepEqual(g.shields,[20,0,25,25])
 pickup();assert.deepEqual(g.shields,[25,0,25,25])
 pickup();assert.deepEqual(g.shields,[25,25,25,25])
 pickup();assert.equal(g.items.length,1)
 g.shields=[0,0,0,0];g.interact();assert.equal(g.items.length,1)
 g.pause();g.advance(1);assert.equal(g.items.length,1)
})

test('two shield pickups start on wave three, none before, shield points persist between waves',()=>{
 const g=new Game(rng(2027));g.shields=[10,0,0,0]
 for(let wave=1;wave<=16;wave++){
  g.wave=wave;g.spawnWave()
  assert.equal(g.items.filter(i=>i.type==='shield').length,wave<3?0:2)
  assert.deepEqual(g.shields,[10,0,0,0])
 }
})

test('current cumulative horde limit accepts legitimate late-wave kills and rejects excess',async()=>{
 const {Run}=await import('../src/stats.ts')
 const {integrityHash,validate}=await import('../src/validate_score.mjs')
 const wave=15,kills=Array.from({length:wave},(_,i)=>hordeSize(i+1)).reduce((a,b)=>a+b,0)
 const make=async kills=>{
  const run=new Run()
  for(let i=0;i<kills;i++){run.on({type:'attack',weapon:0});run.on({type:'hit',weapon:0,kill:true,crit:true,value:152})}
  for(let i=0;i<(wave-1)*3;i++)run.on({type:'extract'})
  const stats=run.read({wave,kills,time:1000,steps:100})
  const entry={name:'Horde',stats,kills,wavesLasted:wave,totalTimeSeconds:1000,timestamp:'2027-01-02T00:00:00.000Z'}
  return {...entry,integrityHash:await integrityHash(entry)}
 }
 assert.equal(await validate(await make(kills)),true)
 await assert.rejects(validate(await make(kills+1)),/horde/)
})
