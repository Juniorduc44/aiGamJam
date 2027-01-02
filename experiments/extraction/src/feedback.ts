import type {Game,Event} from './sim.ts'
import type {World} from './world.ts'
import {xp} from './stats.ts'

type Popup={e:Event,time:number}
const life=.92
export class Feedback{
 hits:Popup[]=[]
 draw(g:Game,world:World){
  if(!this.hits.length)return
  this.hits=this.hits.filter(p=>p.time<=g.clock&&g.clock-p.time<life)
  if(!this.hits.length)return
  const c=world.fx,x=innerWidth/2+g.offset*innerHeight*.74,y=innerHeight/2
  c.save()
  c.shadowColor='#030c12';c.shadowBlur=4;c.lineWidth=2;c.textAlign='left'
  // Reproject each impact every frame. During a burst, move older labels above
  // newer ones in the same screen column, leaving the reticle unobstructed.
  const rows:{x:number,top:number,bottom:number}[]=[]
  for(let rank=0;rank<this.hits.length;rank++){
   const {time,e}=this.hits[this.hits.length-1-rank]
   const t=g.clock-time,ink=e.crit?'#ffc25d':'#fff'
   if(rank===0&&t<.16){
    c.globalAlpha=Math.min(1,(.16-t)*14);c.strokeStyle=e.crit?'#ff5335':'#fff'
    c.beginPath()
    for(const u of [-1,1])for(const v of [-1,1]){
     c.moveTo(x+u*(6+t*24),y+v*(6+t*24));c.lineTo(x+u*13,y+v*13)
    }
    c.stroke()
   }
   c.globalAlpha=Math.min(1,(life-t)*2.3)
   const screen=world.screen(e.x!,e.y!,e.z!)
   if(screen){
    const left=screen.x+25,height=e.kill?40:19
    let base=screen.y-24-t*88
    for(const row of rows){
     if(Math.abs(row.x-left)<88&&base>row.top-4&&base-height<row.bottom+4)base=row.top-4
    }
    rows.push({x:left,top:base-height,bottom:base})
    rows.sort((a,b)=>b.bottom-a.bottom)
    c.font='800 20px "Barlow Condensed",sans-serif'
    c.fillStyle=ink
    c.fillText(e.crit?'+25 CRIT':'+10 XP',left,base)
    if(e.kill){c.fillStyle='#ff8955';c.fillText('+50 KILL',left,base-21)}
   }
   if(rank<4){
    c.font='500 12px "IBM Plex Mono",monospace'
    c.globalAlpha*=.82-rank*.14;c.fillStyle=e.kill?'#ffaf74':ink
    c.fillText('+'+xp(e)+' XP',x+42,y+30+rank*17+t*9)
   }
  }
  c.restore()
 }
}
