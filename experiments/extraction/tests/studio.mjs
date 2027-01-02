import test from 'node:test'
import assert from 'node:assert/strict'

// Small DOM-shaped fixtures exercise the actual studio handlers without WebGL.
function panel(studio){
 const fields={
  visible:{type:'checkbox',checked:false},dot:{type:'checkbox',checked:false},
  style:{type:'select-one'},line:{type:'color'},center:{type:'color'},opacity:{type:'range'}
 }
 for(const [name,field] of Object.entries(fields))field.name=name
 const nodes={'.preview':{},output:{},'.reset-crosshair':{}}
 const root={querySelector:s=>nodes[s],querySelectorAll:()=>Object.values(fields)},cross={}
 studio(root,cross)
 function change(name,value){
  const field=fields[name]
  field[field.type==='checkbox'?'checked':'value']=value
  field.oninput()
  assert.equal(nodes['.preview'].innerHTML,cross.innerHTML)
 }
 return {cross,fields,change,reset:nodes['.reset-crosshair'].onclick,output:nodes.output}
}

test('crosshair preview follows settings, persists on reload, and resets every control',async t=>{
 const previous=Object.getOwnPropertyDescriptor(globalThis,'localStorage')
 t.after(()=>{
  if(previous)Object.defineProperty(globalThis,'localStorage',previous)
  else delete globalThis.localStorage
 })
 const saved=new Map()
 Object.defineProperty(globalThis,'localStorage',{configurable:true,value:{
  getItem:key=>saved.get(key),setItem:(key,value)=>saved.set(key,value)
 }})
 const {studio,sight}=await import('../src/studio.ts?first')
 const initial=sight()
 const {cross,fields,change,reset,output}=panel(studio)
 assert.match(initial,/M20 7V15/)
 change('style','T-Shape')
 assert.doesNotMatch(sight(),/M20 7V15/)
 change('style','Circle')
 assert.match(sight(),/r="9"/)
 change('style','Dot Only')
 assert.doesNotMatch(sight(),/<path|r="9"/)
 change('dot',false)
 assert.doesNotMatch(sight(),/<circle/)
 change('dot',true)
 change('style','Classic Cross')
 change('line','#aabbcc')
 change('center','#010203')
 change('opacity','42')
 assert.match(sight(),/stroke="#aabbcc"/)
 assert.match(sight(),/fill="#010203"/)
 assert.match(sight(),/opacity:0.42/)
 assert.equal(output.textContent,'42%')
 change('visible',false)
 assert.match(sight(),/opacity:0"/)
 change('visible',true)
 assert.equal((await import('../src/studio.ts?reload')).sight(),sight())
 reset()
 assert.equal(cross.innerHTML,initial)
 assert.equal(fields.opacity.value,'100')
 assert.equal(fields.line.value,'#ffffff')
 assert.equal(fields.center.value,'#ffcc58')
 assert.equal((await import('../src/studio.ts?reset')).sight(),initial)
 const [key,data]=saved.entries().next().value
 saved.set(key,JSON.stringify({...JSON.parse(data),line:'" onload="undesired'}))
 assert.equal((await import('../src/studio.ts?invalid')).sight(),initial)
})
