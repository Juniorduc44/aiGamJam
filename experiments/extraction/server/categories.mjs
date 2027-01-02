import {categories} from '../src/categories.mjs'
export function categoryQuery(metric,single=false){
 if(!Object.hasOwn(categories,metric))throw Error('Invalid category')
 const {path,minShots}=categories[metric]
 const value="CAST(json_extract(payload,'$.stats."+path+"') AS REAL)"
 const eligibility=minShots?" AND json_extract(payload,'$.stats.shotsFired') >= "+minShots:''
 return `WITH eligible AS (
  SELECT hash, alias_id, payload, created, ${value} AS value
  FROM scores WHERE alias_id IS NOT NULL${eligibility}
 ), personal AS (
  SELECT *, ROW_NUMBER() OVER(PARTITION BY alias_id ORDER BY value DESC, created, hash) AS pick
  FROM eligible WHERE value IS NOT NULL
 ), ranked AS (
  SELECT alias_id,payload,value,ROW_NUMBER() OVER(ORDER BY value DESC,created,hash) AS rank
  FROM personal WHERE pick=1
 )
 SELECT payload,value,rank FROM ranked ${single?'WHERE alias_id=(SELECT alias_id FROM arcade_aliases WHERE name=? COLLATE BINARY)':'ORDER BY rank LIMIT 1000'}`
}
export async function categoryBoard(db,metric){
 const {results}=await db.prepare(categoryQuery(metric)).all()
 return results.map(r=>({score:JSON.parse(r.payload),value:r.value,rank:r.rank}))
}
export async function personalRanks(db,key){
 const pairs=await Promise.all(Object.keys(categories).map(async metric=>{
  const row=await db.prepare(categoryQuery(metric,true)).bind(key).first()
  return [metric,row?{value:row.value,rank:row.rank}:null]
 }))
 return Object.fromEntries(pairs)
}
