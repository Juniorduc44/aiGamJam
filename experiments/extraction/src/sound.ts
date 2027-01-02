import type {Camera} from 'three'
import type {Event} from './sim.ts'
const fullVolume=.48
export class AudioBus{
 ctx?:AudioContext; noise?:AudioBuffer; master?:GainNode
 private frozen=false
 private level=fullVolume
 // Title settings must not unlock audio, and pause settings must not resume it.
 setVolume(percent:number){
  if(!Number.isFinite(percent))return
  this.level=fullVolume*(Math.min(100,Math.max(0,percent))/100)
  if(this.master)this.master.gain.value=this.level
 }
 start(){
  this.frozen=false
  if(!window.AudioContext)return
  if(!this.ctx){
   const c=this.ctx=new window.AudioContext()
   this.master=c.createGain();this.master.gain.value=this.level
   const comp=c.createDynamicsCompressor();this.master.connect(comp);comp.connect(c.destination)
   const b=this.noise=c.createBuffer(1,c.sampleRate*3,c.sampleRate),v=b.getChannelData(0)
   for(let j=0;j<v.length;j++)v[j]=Math.random()*2-1
   const rain=c.createBufferSource();rain.buffer=b;rain.loop=true
   const filter=c.createBiquadFilter();filter.type='highpass';filter.frequency.value=1900
   const g=c.createGain();g.gain.value=.053;rain.connect(filter);filter.connect(g);g.connect(this.master);rain.start()
  }
  void this.ctx.resume().catch(()=>{})
 }
 freeze(){
  this.frozen=true
  if(this.ctx)void this.ctx.suspend().catch(()=>{})
 }
 // A single listener shares the context and pause clock with the synthesized
 // effects. Our unscaled FPS camera looks along local -Z with local +Y up.
 listen(camera:Camera){
  const listener=this.ctx?.listener
  if(!listener||this.frozen)return
  const m=camera.matrixWorld.elements
  if(listener.positionX){
   listener.positionX.value=m[12];listener.positionY.value=m[13];listener.positionZ.value=m[14]
   listener.forwardX.value=-m[8];listener.forwardY.value=-m[9];listener.forwardZ.value=-m[10]
   listener.upX.value=m[4];listener.upY.value=m[5];listener.upZ.value=m[6]
  }else{
   listener.setPosition(m[12],m[13],m[14])
   listener.setOrientation(-m[8],-m[9],-m[10],m[4],m[5],m[6])
  }
 }
 // An impact and a bark are one-shots at their emission point. The pan and
 // inverse-distance gain follow the player's movement until the sample ends.
 private emitter(e:Event){
  const c=this.ctx
  if(!c?.createPanner||!this.master||e.x===undefined||e.y===undefined||e.z===undefined)return
  const source=c.createPanner(),close=e.type==='growl'
  source.panningModel=close?'HRTF':'equalpower'
  source.distanceModel='inverse'
  source.refDistance=close?.8:2.2
  source.rolloffFactor=close?1.25:.8
  if(source.positionX){
   source.positionX.value=e.x;source.positionY.value=e.y;source.positionZ.value=e.z
  }else source.setPosition(e.x,e.y,e.z)
  source.connect(this.master)
  return source
 }
 tone(hz:number,end:number,life:number,level:number,noise=false,delay=0,emitter?:PannerNode){
  const c=this.ctx;if(!c||!this.noise||!this.master||this.frozen)return
  const time=c.currentTime+delay,g=c.createGain()
  let freq:AudioParam,voice:AudioScheduledSourceNode
  if(noise){
   const src=c.createBufferSource();voice=src;src.buffer=this.noise
   const f=c.createBiquadFilter();f.type='lowpass';freq=f.frequency;src.connect(f);f.connect(g)
   src.start(time,Math.random());src.stop(time+life)
  }else{
   const src=c.createOscillator();voice=src;src.type='triangle';freq=src.frequency;src.connect(g);src.start(time);src.stop(time+life)
  }
  freq.setValueAtTime(hz,time);freq.exponentialRampToValueAtTime(end,time+life)
  g.gain.setValueAtTime(.0001,time);g.gain.exponentialRampToValueAtTime(level,time+.003)
  g.gain.exponentialRampToValueAtTime(.0001,time+life);g.connect(emitter??this.master)
  return voice
 }
 play(e:Event){
  if(this.frozen)return
  const t=e.type
  if(t==='attack'){
   if(e.weapon===2){this.tone(6100,140,.28,.48,true);return}
   this.tone(15000,340,.28,.96,true);this.tone(e.weapon===0?185:225,38,.31,.85)
   this.tone(2900,140,.52,.33,true,.068);this.tone(6500,490,.075,.41,true,.055)
  }else if(t==='hurt'){this.tone(270,42,.49,.69);this.tone(2200,230,.31,.66,true)}
  else if(t==='growl'||t==='hit'){
   const out=this.emitter(e)
   let tail:AudioScheduledSourceNode|undefined
   if(t==='growl'){
    this.tone(470,180,.5,.55,true,0,out)
    tail=this.tone(136,61,.58,.28,false,0,out)
   }else{
    // The confirmation tick stays centered even when the impact is far away.
    this.tone(e.crit?2980:2080,e.crit?1960:1160,.045,.27)
    this.tone(175,66,.088,.21,false,0,out)
    tail=this.tone(e.crit?4800:2400,320,.122,.31,true,0,out)
   }
   // Disconnect on the last voice's audio-clock completion, even across pause.
   if(out&&tail)tail.onended=()=>out.disconnect()
  }
  else if(t==='switch'||t==='load'){this.tone(6300,1250,.155,.31,true);this.tone(2300,600,.13,.46,true,.11)}
  else if(t==='step'){this.tone(720,60,.24,.33,true);this.tone(6700,900,.13,.061,true)}
  else if(['pickup','ready','extract','heal'].includes(t)){this.tone(480,520,.22,.27);this.tone(790,810,.34,.21,false,.109)}
  else if(t==='dead')this.tone(140,32,1.3,.6)
 }
}
