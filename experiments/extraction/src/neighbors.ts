import {X,Z} from './layout.ts'
import type {Point} from './layout.ts'

// One-metre cells exceed the .69 m separation range. The blank border
// lets us visit all eight neighbours even at the edges of the district.
const stride=2*X+2
const key=(p:Point)=>(Math.floor(p.z)+Z+1)*stride+Math.floor(p.x)+X+1
const offsets=[-stride-1,-stride,-stride+1,-1,0,1,stride-1,stride,stride+1]

export class Neighborhood<T extends Point & {hp:number}>{
 private buckets:T[][]=Array.from({length:stride*(2*Z+2)},()=>[])
 private occupied:T[][]=[]
 private results:T[]=[]
 private add(a:T){
  const cell=this.buckets[key(a)]
  if(!cell.length)this.occupied.push(cell)
  cell.push(a)
 }
 reset(actors:T[]){
  for(const cell of this.occupied)cell.length=0
  this.occupied.length=0
  for(const a of actors)if(a.hp>0)this.add(a)
 }
 // Maintain membership immediately because actors move sequentially.
 move(a:T,fromX:number,fromZ:number){
  const previous=key({x:fromX,z:fromZ})
  if(previous===key(a))return
  const cell=this.buckets[previous]
  cell.splice(cell.indexOf(a),1)
  this.add(a)
 }
 // Borrowed buffer, valid until the next call. The caller checks exact range.
 near(a:T){
  const center=key(a),out=this.results
  out.length=0
  for(const offset of offsets){
   for(const other of this.buckets[center+offset])if(other!==a)out.push(other)
  }
  return out
 }
}
