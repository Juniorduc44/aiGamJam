const key='extraction.sight.v1'
const styles=['Classic Cross','T-Shape','Circle','Dot Only']
const defaults={visible:true,style:styles[0],dot:true,opacity:100,line:'#ffffff',center:'#ffcc58'}
const valid=(o:typeof defaults)=>o&&styles.includes(o.style)&&typeof o.visible==='boolean'&&typeof o.dot==='boolean'&&
 Number.isInteger(o.opacity)&&o.opacity>=0&&o.opacity<=100&&[o.line,o.center].every(v=>typeof v==='string'&&/^#[0-9a-f]{6}$/i.test(v))
const prefs={...defaults}
try{const p=JSON.parse(localStorage.getItem(key)||'null');if(valid(p)){const {visible,style,dot,opacity,line,center}=p;Object.assign(prefs,{visible,style,dot,opacity,line,center})}}catch{}
export function sight(){
 const {visible,style,dot,opacity,line,center}=prefs
 const shape=style===styles[3]?'':style===styles[2]?'<circle cx="20" cy="20" r="9"/>':'<path d="M20 25V33 M7 20H15 M25 20H33 '+(style===styles[0]?'M20 7V15':'')+'"/>'
 return '<svg width="40" height="40" viewBox="0 0 40 40" style="opacity:'+(visible?opacity/100:0)+'"><g stroke="'+line+'" fill="none" stroke-width="2">'+shape+'</g>'+(dot?'<circle fill="'+center+'" cx="20" cy="20" r="1.8"/>':'')+'</svg>'
}
export function studio(root:HTMLElement,cross:HTMLElement){
 root.innerHTML='<div class="preview" role="img" aria-label="Crosshair preview"></div><div class="settings">'+
 '<label>Show crosshair<input name="visible" type="checkbox"></label><label>Center dot<input name="dot" type="checkbox"></label>'+
 '<label>Style<select name="style">'+styles.map(v=>'<option>'+v+'</option>').join('')+'</select></label>'+
 '<label>Opacity <output></output><input name="opacity" type="range" min="0" max="100"></label>'+
 '<label>Crosshair color<input name="line" type="color"></label><label>Dot color<input name="center" type="color"></label></div>'+
 '<button type="button" class="reset-crosshair">Reset crosshair</button>'
 const fields=root.querySelectorAll<HTMLInputElement|HTMLSelectElement>('input,select')
 function refresh(){
  cross.innerHTML=root.querySelector('.preview')!.innerHTML=sight()
  root.querySelector('output')!.textContent=prefs.opacity+'%'
 }
 function sync(){
  for(const c of fields){
   const value=prefs[c.name as keyof typeof defaults]
   if('checked' in c&&c.type==='checkbox')c.checked=!!value
   else c.value=String(value)
  }
  refresh()
 }
 function save(){
  try{localStorage.setItem(key,JSON.stringify(prefs))}catch{}
 }
 for(const c of fields){
  c.oninput=()=>{
   const value='checked' in c&&c.type==='checkbox'?c.checked:c.type==='range'?Number(c.value):c.value
   const next={...prefs,[c.name]:value}
   if(!valid(next))return
   Object.assign(prefs,next)
   refresh()
   save()
  }
 }
 root.querySelector<HTMLButtonElement>('.reset-crosshair')!.onclick=()=>{
  Object.assign(prefs,defaults)
  sync()
  save()
 }
 sync()
}
