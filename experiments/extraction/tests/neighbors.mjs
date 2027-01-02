import test from 'node:test'
import assert from 'node:assert/strict'
import {Neighborhood} from '../src/neighbors.ts'
import {dist,rng,inside,slide} from '../src/layout.ts'

test('moving actors retain every nearby contact, including across cell edges', t=>{
 const seed=rng(511),grid=new Neighborhood()
 const actors=[]
 while(actors.length<64){
  const x=seed()*10-5,z=seed()*10-5
  if(inside(x,z,.29))actors.push({x,z,id:actors.length,hp:1})
 }
 let queries=0,full=0,filtered=0,contacts=0
 for(let frame=0;frame<60;frame++){
  grid.reset(actors)
  for(const a of actors){
   const {x,z}=a
   slide(a,seed()*.14-.07,seed()*.14-.07,.29)
   grid.move(a,x,z)
   const candidates=grid.near(a)
   const contactsOf=list=>list.filter(b=>a!==b&&dist(a,b)<.69).map(b=>b.id).sort((u,v)=>u-v)
   const expected=contactsOf(actors)
   assert.deepEqual(contactsOf(candidates),expected)
   queries++;full+=actors.length-1;filtered+=candidates.length;contacts+=expected.length
  }
 }
 assert.ok(contacts>0&&filtered<full)
 t.diagnostic(JSON.stringify({queries,full,filtered,contacts}))
})

test('corner cells, dead actors, cell crossings and a fresh wave',()=>{
 const grid=new Neighborhood()
 const a={x:-15.51,z:-21.5,hp:1},b={x:-15.01,z:-21.5,hp:1},c={...a,hp:0}
 grid.reset([a,b,c])
 assert.deepEqual(grid.near(a),[b])
 b.x=-14.99;grid.move(b,-15.01,b.z)
 assert.deepEqual(grid.near(a),[b])
 grid.reset([a]);assert.deepEqual(grid.near(a),[])
})
