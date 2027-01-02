import type {Mode} from './sim.ts'
export function escapeAction(mode:Mode,shown:boolean){
 if(mode==='title')return shown?'return':'settings'
 if(mode==='active')return 'pause'
 if(mode==='paused')return 'resume'
 return 'ignore'
}
export const defaults={sensitivity:100,volume:100}
export function parsePreferences(raw:string|null){
 const result={...defaults}
 try{
  const data=JSON.parse(raw??'{}')
  if(Number.isInteger(data?.sensitivity)&&data.sensitivity>=10&&data.sensitivity<=300)result.sensitivity=data.sensitivity
  if(Number.isInteger(data?.volume)&&data.volume>=0&&data.volume<=100)result.volume=data.volume
 }catch{}
 return result
}
export function preferences(){
 const key='extraction.controls.v1'
 let prefs={...defaults}
 try{prefs=parsePreferences(localStorage.getItem(key))}catch{}
 return {prefs,save(){try{localStorage.setItem(key,JSON.stringify(prefs));return true}catch{return false}}}
}
