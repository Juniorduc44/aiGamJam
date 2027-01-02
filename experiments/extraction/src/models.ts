import * as T from 'three'
import {Shape} from './graphics.ts'
export {infected} from './infected.ts'
export {arsenal} from './arsenal.ts'
export function props(){
 const templates:Record<string,T.Group>={}
 for(const type of ['case','ammo','heal','shield']){
  const s=new Shape(),isCase=type==='case',med=type==='heal',shield=type==='shield',w=isCase?.77:.53,h=isCase?.49:.33
  const ink=isCase?0xffc141:med?0x6affc9:shield?0xc5aeff:0x77caff
  s.box(0,h/2,0,w,h,.31,med?0x264239:0x202932)
  s.box(0,h-.06,0,w+.012,.04,.326,ink)
  for(const j of [-1,1]){
   s.box(j*w*.36,h/2,0,.049,h+.028,.337,0x59636b);s.box(j*.096,h+.04,0,.042,.095,.055,0x343b43)
  }
  s.box(0,h+.09,0,.225,.04,.055,0x50565a)
  if(shield){s.box(0,.18,.17,.24,.18,.035,ink);s.box(0,.095,.17,.12,.035,.035,ink)}
  else if(med){s.box(0,.14,0,.046,.153,.335,ink);s.box(0,.14,0,.152,.044,.338,ink)}
  else for(let i=-1;i<=1;i++)s.box(i*.063,.13,0,.036,.108,.332,ink)
  templates[type]=s.build(new T.Group())
 }
 return templates
}
