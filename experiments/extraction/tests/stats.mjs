import test from 'node:test'
import assert from 'node:assert/strict'
import {Game} from '../src/sim.ts'
import {rng,exit} from '../src/layout.ts'
import {Run,clock} from '../src/stats.ts'
import {Feedback} from '../src/feedback.ts'
import {AudioBus} from '../src/sound.ts'

const start=()=>{
 const g=new Game(rng(34)),run=new Run()
 g.resume()
 const read=()=>{
  for(const e of g.events.splice(0))run.on(e)
  return run.read(g)
 }
 return {g,read}
}

test('actual damage, headshot kills, misses, instant swaps and knife swings yield a stable score snapshot',()=>{
 const {g,read}=start()
 const place=()=>{g.enemies=[{...g.enemies[0],x:0,z:g.p.z-1.05,hp:96}]}
 const blank=read()
 assert.equal(blank.accuracyPct,0)
 place()
 g.pitch=-.4;g.attack();g.attack() // second press on cooldown
 g.switchTo(1);g.attack() // same target, 52 + 38
 g.switchTo(2);g.attack() // only 6 HP left
 const first=read()
 assert.equal(first.damageDealt,96)
 assert.equal(first.xpEarned,80)
 assert.equal(first.accuracyPct,100)
 assert.equal(first.headshots,0)
 g.advance(.2);g.switchTo(0);g.attack() // miss
 place()
 g.pitch=-.04;g.switchTo(1);g.attack() // critical
 assert.deepEqual(read(),{
  kills:2,headshots:1,wavesLasted:1,totalTimeSeconds:0,stepsTaken:0,
  briefcasesExtracted:0,hitsTaken:0,damageDealt:192,healsUsed:0,ammoPickedUp:0,
  shotsFired:4,shotsHit:3,accuracyPct:75,xpEarned:155,
  weaponUsage:{M4:{shots:2,kills:0},Glock:{shots:2,kills:1},Knife:{shots:1,kills:1}}
 })
 assert.equal(blank.weaponUsage.M4.shots,0)
 assert.equal(first.weaponUsage.Glock.kills,0)
 assert.equal(new Run().xpEarned,0)
})

test('distance, pause, extracts, supplies, timed damage and healing use confirmed simulation events',()=>{
 const {g,read}=start(),a=g.enemies[0]
 g.enemies=[]
 g.down.add('KeyW');g.advance(.8);g.down.clear()
 const moved=read()
 assert.equal(moved.stepsTaken,Math.floor((15.7-g.p.z)/.76))
 assert.equal(moved.stepsTaken,4)
 g.pause();g.advance(120);g.attack();assert.deepEqual(read(),moved)
 g.resume();g.enemies=[{...a,x:0,z:g.p.z-.85,attack:.03}]
 g.advance(.3);g.heal();g.heal()
 for(const type of ['ammo','heal','case']){
  g.p={...g.items.find(i=>i.type===type)};g.interact()
 }
 g.p={...exit};g.interact()
 const stats=read()
 assert.equal(stats.stepsTaken,4)
 assert.equal(stats.ammoPickedUp,77)
 assert.equal(stats.hitsTaken,1)
 assert.equal(stats.healsUsed,1)
 assert.equal(stats.briefcasesExtracted,1)
 assert.equal(stats.totalTimeSeconds,1)
 assert.equal(clock(74.6),'01:14')
})

test('hitmarker and stacked world XP stay frozen on pause, ticker follows the reticle and fades with game time',t=>{
 globalThis.innerWidth=1280;globalThis.innerHeight=720
 t.after(()=>{delete globalThis.innerWidth;delete globalThis.innerHeight})
 const {g}=start(),feedback=new Feedback(),draws=[]
 const fx={
  save(){},restore(){},beginPath(){},moveTo(){},lineTo(){},
  stroke(){draws.push([this.strokeStyle])},
  fillText(text,x,y){draws.push([text,x,y])}
 }
 const world={fx,screen:(x,y,z)=>({x,y:y+z})}
 const draw=()=>{feedback.draw(g,world);return draws.splice(0)}
 const hit={type:'hit',weapon:0,x:590,y:350,z:10}
 feedback.hits.push({e:hit,time:0})
 const body=draw()
 assert.equal(body[0][0],'#fff')
 g.advance(.1)
 feedback.hits.push({e:{...hit,crit:true,kill:true},time:g.clock})
 const burst=draw()
 assert.deepEqual(burst.map(d=>d[0]),['#ff5335','+25 CRIT','+50 KILL','+75 XP','+10 XP','+10 XP'])
 assert.ok(burst[4][2]<burst[2][2]-18)
 assert.ok(burst[4][2]<body[1][2])
 assert.ok(burst[5][2]>burst[3][2])
 g.pause();g.advance(50)
 assert.deepEqual(draw(),burst)
 g.resume();g.advance(1)
 assert.deepEqual(draw(),[])
 assert.equal(feedback.hits.length,0)
})

test('each hit plays a centered confirmation tick distinct from the spatial impact, including critical hits',()=>{
 const audio=new AudioBus(),calls=[],out={}
 audio.emitter=()=>out
 audio.tone=(...args)=>{calls.push(args)}
 audio.play({type:'hit',crit:false})
 audio.play({type:'hit',crit:true})
 const ticks=calls.filter(args=>args[6]===undefined)
 assert.equal(ticks.length,2)
 assert.ok(ticks[1][0]>ticks[0][0])
 assert.ok(ticks.every(args=>args[2]<.06))
})
