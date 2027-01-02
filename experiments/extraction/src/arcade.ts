import {scoreFor,submit,standings,hasServer} from './scores.ts'
import {showBoard} from './board.ts'
import {startRegistration,startAuthentication} from '@simplewebauthn/browser'
import type {Stats} from './stats.ts'
import {clock} from './stats.ts'
export function arcade(host:HTMLElement){
 let onBack:(()=>void)|undefined
 let pass=0
 function exit(){if(!onBack)return false;onBack();return true}
 async function open(message=''){
  const token=++pass,prev=Array.from(host.childNodes),focus=document.activeElement as HTMLElement
  const close=()=>{
   pass++;onBack=undefined
   host.replaceChildren(...prev)
   focus?.focus?.({preventScroll:true})
  }
  onBack=close
  host.innerHTML='<div class="curtain backdrop"><main class="sheet"><h2>Leaderboard</h2><p>Loading standings…</p><button>← Back</button></main></div>'
  host.querySelector('button')!.onclick=close
  const {entries,available}=await standings()
  if(token!==pass)return
  onBack=showBoard(host,entries,close,message||(!available?'Global standings unavailable · Device results only':'Best run per name · Waves, kills, then fastest time'))
 }
 function death(stats:Stats,again:()=>void,title:()=>void){
  const ended=new Date().toISOString(),server=hasServer()
  host.innerHTML=`<div class="curtain backdrop"><main class="sheet end">
   <div class="eyebrow"><i class="stripes"></i> EXTRACTION &nbsp; / &nbsp; SIGNAL LOST</div>
   <h2>Run over</h2><p>Wave ${stats.wavesLasted} &nbsp; · &nbsp; ${stats.kills} kills &nbsp; · &nbsp; ${stats.briefcasesExtracted} cases &nbsp; · &nbsp; ${clock(stats.totalTimeSeconds)} &nbsp; · &nbsp; ${stats.xpEarned} XP</p>
   <form><label for="alias">Arcade name</label><input id="alias" type="text" autocomplete="off" dir="auto" required placeholder="Enter a name" spellcheck="false">
    <p id="scope">${server?'Global publishes your name and stats. Keep your passkey to reuse this name. Only your best run ranks. Local stays in this browser.':'Local saves are kept in this browser.'}</p>
    <div class="actions">${server?'<button type="submit" class="primary" value="global">Save global</button>':''}<button type="submit" value="local" class="${server?'':'primary'}">Save local</button></div>
   </form><p role="status" id="saved"></p>
   <div class="actions"><button id="rank">Leaderboard</button><button id="again">Deploy again</button><button id="lobby">Main menu</button></div>
   </main></div>`
  const form=host.querySelector('form')!,name=form.querySelector('input')!,status=host.querySelector<HTMLElement>('#saved')!
  try{name.value=localStorage.getItem('extraction.lastRankedName')||''}catch{}
  const btns=host.querySelectorAll('button')
  let composing=false,saving=false,done=false
  name.onkeydown=e=>{if(e.key==='Enter'&&(composing||e.isComposing||e.keyCode===229))e.stopPropagation()}
  name.addEventListener('compositionstart',()=>composing=true)
  name.addEventListener('compositionend',()=>composing=false)
  form.onsubmit=async e=>{
   e.preventDefault()
   if(composing||saving||done)return
   const clean=name.value.trim().normalize('NFC')
   if(!clean||[...clean].length>48||/[\p{Cc}\p{Cs}\u2028-\u202e\u2066-\u2069]/u.test(clean)){
    status.textContent='Use a name with 1 to 48 characters and no control codes.';return
   }
   const publish=(e.submitter as HTMLButtonElement|null)?.value==='global'
   saving=true;status.textContent='Saving…';btns.forEach(b=>b.disabled=true);name.readOnly=true
   try{
    const entry=await scoreFor(clean,stats,ended)
    let proof
    if(publish){
     const endpoint=document.querySelector<HTMLMetaElement>('meta[name="score-proof"]')?.content
     if(!endpoint||!window.isSecureContext||!window.PublicKeyCredential){
      status.textContent='Open the game in a browser with passkey support, or save locally.';return
     }
     status.textContent='Checking name…'
     try{
      const res=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(entry),signal:AbortSignal.timeout(8000)})
      if(!res.ok){
       status.textContent=res.status===400?'Choose a visible arcade name.':res.status===429?'Please wait a minute before trying again.':'Global unavailable. Retry or save locally.';return
      }
      const {kind,options}=await res.json()
      const register=kind==='register'
      status.textContent=register?'Create your passkey to claim this name.':'Name claimed. Use its passkey or pick another name.'
      const response=register?await startRegistration({optionsJSON:options}):await startAuthentication({optionsJSON:options})
      proof={challenge:options.challenge,response}
     }catch{
      status.textContent='Name unconfirmed. Use its passkey, choose another name, or save locally.';return
     }
    }
    const source=await submit(entry,publish,proof)
    if(publish&&source!=='Global'){
     status.textContent='Global save unconfirmed. '+(source==='Local'?'A local copy is safe. ':'A session copy is available. ')+'Retry or choose another name.';return
    }
    if(source==='Global')try{localStorage.setItem('extraction.lastRankedName',clean)}catch{}
    const message=source==='Global'?'Global · Saved · Your best run ranks':source==='Local'?(publish?'Global unconfirmed · Saved locally':'Local · Saved in this browser'):'Session only · Storage unavailable'
    done=true;form.hidden=true;status.textContent=message
    void open(message)
   }catch{status.textContent='Unable to verify this score. Check your name and try again.'}
   finally{saving=false;btns.forEach(b=>b.disabled=false);name.readOnly=false}
  }
  host.querySelector<HTMLButtonElement>('#rank')!.onclick=()=>void open()
  host.querySelector<HTMLButtonElement>('#again')!.onclick=again
  host.querySelector<HTMLButtonElement>('#lobby')!.onclick=title
  name.focus({preventScroll:true})
 }
 void standings()
 return {open,exit,death}
}
