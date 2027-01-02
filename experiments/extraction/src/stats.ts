import type {Game,Event} from './sim.ts'

const names=['M4','Glock','Knife'] as const
const usage=()=>({shots:0,kills:0})
export const xp=(e:Event)=>(e.crit?25:10)+(e.kill?50:0)
export const clock=(s:number)=>[Math.floor(s/60),Math.floor(s%60)].map(n=>String(n).padStart(2,'0')).join(':')

export class Run {
 headshots=0;briefcasesExtracted=0;hitsTaken=0;damageDealt=0;healsUsed=0
 ammoPickedUp=0;shotsFired=0;shotsHit=0;xpEarned=0
 weaponUsage={M4:usage(),Glock:usage(),Knife:usage()}

 // Count confirmed actions from the simulation. Input presses can miss cooldowns,
 // and event.weapon is still correct if the player swapped before the next frame.
 on(e:Event){
  switch(e.type){
   case 'extract':this.briefcasesExtracted++;return
   case 'hurt':this.hitsTaken++;return
   case 'heal':this.healsUsed++;return
   case 'pickup':this.ammoPickedUp+=e.value??0;return
  }
  if(e.weapon===undefined)return
  const w=this.weaponUsage[names[e.weapon]]
  if(e.type==='attack'){
   w.shots++ // Knife usage records swings separately from firearm accuracy.
   if(e.weapon!==2)this.shotsFired++
  }else if(e.type==='hit'){
   if(e.weapon!==2)this.shotsHit++
   if(e.kill){w.kills++;if(e.crit)this.headshots++}
   this.damageDealt+=e.value! // Actual HP removed, capped before emitting hit.
   this.xpEarned+=xp(e)
  }
 }

 read(g:Game){
  const {M4,Glock,Knife}=this.weaponUsage
  return {
   kills:g.kills,headshots:this.headshots,wavesLasted:g.wave,totalTimeSeconds:Math.floor(g.time),
   briefcasesExtracted:this.briefcasesExtracted,stepsTaken:Math.floor(g.steps),
   hitsTaken:this.hitsTaken,damageDealt:this.damageDealt,healsUsed:this.healsUsed,ammoPickedUp:this.ammoPickedUp,
   shotsFired:this.shotsFired,shotsHit:this.shotsHit,
   accuracyPct:this.shotsFired?Math.round(this.shotsHit*10000/this.shotsFired)/100:0,
   xpEarned:this.xpEarned,weaponUsage:{M4:{...M4},Glock:{...Glock},Knife:{...Knife}}
  }
 }
}
export type Stats=ReturnType<Run['read']>
