import type {Event} from './sim.ts'
export class AudioBus{
 ctx?:AudioContext; noise?:AudioBuffer; master?:GainNode
 start(){
  if(!window.AudioContext)return
  if(!this.ctx){
   const c=this.ctx=new AudioContext()
   this.master=c.createGain();this.master.gain.value=.48
   const comp=c.createDynamicsCompressor();this.master.connect(comp);comp.connect(c.destination)
   const b=this.noise=c.createBuffer(1,c.sampleRate*3,c.sampleRate),v=b.getChannelData(0)
   for(let j=0;j<v.length;j++)v[j]=Math.random()*2-1
   const rain=c.createBufferSource();rain.buffer=b;rain.loop=true
   const filter=c.createBiquadFilter();filter.type='highpass';filter.frequency.value=1900
   const g=c.createGain();g.gain.value=.053;rain.connect(filter);filter.connect(g);g.connect(this.master);rain.start()
  }
  void this.ctx.resume().catch(()=>{})
 }
 freeze(){if(this.ctx)void this.ctx.suspend().catch(()=>{})}
 tone(hz:number,end:number,life:number,level:number,noise=false,delay=0){
  const c=this.ctx;if(!c||!this.noise||!this.master)return
  const time=c.currentTime+delay,g=c.createGain()
  let freq:AudioParam
  if(noise){
   const src=c.createBufferSource();src.buffer=this.noise
   const f=c.createBiquadFilter();f.type='lowpass';freq=f.frequency;src.connect(f);f.connect(g)
   src.start(time,Math.random());src.stop(time+life)
  }else{
   const src=c.createOscillator();src.type='triangle';freq=src.frequency;src.connect(g);src.start(time);src.stop(time+life)
  }
  freq.setValueAtTime(hz,time);freq.exponentialRampToValueAtTime(end,time+life)
  g.gain.setValueAtTime(.0001,time);g.gain.exponentialRampToValueAtTime(level,time+.003)
  g.gain.exponentialRampToValueAtTime(.0001,time+life);g.connect(this.master)
 }
 play(e:Event){
  const t=e.type
  if(t==='attack'){
   if(e.weapon===2){this.tone(6100,140,.28,.48,true);return}
   this.tone(15000,340,.28,.96,true);this.tone(e.weapon===0?185:225,38,.31,.85)
   this.tone(2900,140,.52,.33,true,.068);this.tone(6500,490,.075,.41,true,.055)
  }else if(t==='hurt'){this.tone(270,42,.49,.69);this.tone(2200,230,.31,.66,true)}
  else if(t==='growl'){this.tone(136,61,.58,.23);this.tone(430,180,.5,.46,true)}
  else if(t==='switch'||t==='load'){this.tone(6300,1250,.155,.31,true);this.tone(2300,600,.13,.46,true,.11)}
  else if(t==='step'){this.tone(720,60,.24,.33,true);this.tone(6700,900,.13,.061,true)}
  else if(['pickup','ready','extract','heal'].includes(t)){this.tone(480,520,.22,.27);this.tone(790,810,.34,.21,false,.109)}
  else if(t==='dead')this.tone(140,32,1.3,.6)
 }
}
