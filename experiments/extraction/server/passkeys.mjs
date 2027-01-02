// A passkey authenticates an account, not a spelling. Each public alias has
// its own exact name and opaque ID, and can only be attached after verification.
import {
 generateRegistrationOptions,generateAuthenticationOptions,
 verifyRegistrationResponse,verifyAuthenticationResponse
} from '@simplewebauthn/server'
import {isoBase64URL} from '@simplewebauthn/server/helpers'
import {validName} from '../src/validate_score.mjs'

const rpID='extraction-london.goofypond65536.chatgpt.site'
export const expectedOrigin='https://'+rpID
const timeout=120000
export function playerKey(name){
 if(!validName(name))throw Error('Choose a visible arcade name')
 return name
}
export async function nameHash(key){const hash=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(key));return Array.from(new Uint8Array(hash),b=>b.toString(16).padStart(2,'0')).join('')}
const reserved=async(db,key)=>!!await db.prepare('SELECT name_hash FROM reserved_names WHERE name_hash=?').bind(await nameHash(key)).first()
export const findAlias=(db,key)=>db.prepare('SELECT a.alias_id,a.name,p.* FROM arcade_aliases a JOIN players p ON p.user_id=a.user_id WHERE a.name=? COLLATE BINARY').bind(key).first()
const account=(db,id)=>db.prepare('SELECT * FROM players WHERE user_id=?').bind(id).first()
const aliasId=()=>crypto.randomUUID().replaceAll('-','')

export async function options(db,score,ownerName=null){
 const key=playerKey(score.name),alias=await findAlias(db,key)
 let player=alias,kind=alias?'authenticate':'register'
 if(!alias&&await reserved(db,key))throw Error('Name unavailable')
 if(ownerName!==null&&ownerName!==undefined&&ownerName!==''){
  const owner=await findAlias(db,playerKey(ownerName))
  if(!owner||alias&&alias.user_id!==owner.user_id)throw Error('Existing arcade name does not own this alias')
  if(!alias){player=owner;kind='link'}
 }
 const options=player?
  await generateAuthenticationOptions({rpID,timeout,userVerification:'required',allowCredentials:[{id:player.credential}]}):
  await generateRegistrationOptions({rpID,rpName:'EXTRACTION',userName:score.name,timeout,attestationType:'none',
   authenticatorSelection:{residentKey:'preferred',userVerification:'required'}})
 await db.prepare('DELETE FROM challenges WHERE deadline<=?').bind(Date.now()).run()
 await db.prepare('INSERT INTO challenges (nonce,score_hash,player_key,kind,user_id,deadline) VALUES (?,?,?,?,?,?)')
  .bind(options.challenge,score.integrityHash,key,kind,player?player.user_id:options.user.id,Date.now()+timeout).run()
 return {kind,options}
}

export async function authorize(db,score,proof){
 if(typeof proof?.challenge!=='string'||proof.challenge.length>128)throw Error('Passkey required')
 const row=await db.prepare('DELETE FROM challenges WHERE nonce=? RETURNING *').bind(proof.challenge).first()
 const key=playerKey(score.name),response=proof.response
 if(!row||row.deadline<=Date.now()||row.player_key!==key||row.score_hash!==score.integrityHash||!response)
  throw Error('Invalid confirmation')
 const args={response,expectedChallenge:row.nonce,expectedOrigin,expectedRPID:rpID,requireUserVerification:true}
 if(row.kind==='register'){
  if(await reserved(db,key))throw Error('Name unavailable')
  const {verified,registrationInfo}=await verifyRegistrationResponse(args)
  if(!verified||!registrationInfo?.userVerified)throw Error('No verified registration')
  const {id,publicKey,counter}=registrationInfo.credential
  const hash=await nameHash(key),nowAlias=aliasId()
  // Atomic claim: a racing exact name cannot overwrite the winning account.
  const result=await db.batch([
   db.prepare('INSERT INTO players (player_key,user_id,credential,public_key,counter) SELECT ?,?,?,?,? WHERE NOT EXISTS (SELECT 1 FROM reserved_names WHERE name_hash=?)')
    .bind('account:'+row.user_id,row.user_id,id,isoBase64URL.fromBuffer(publicKey),counter,hash),
   db.prepare('INSERT INTO arcade_aliases(alias_id,name,user_id) SELECT ?,?,user_id FROM players WHERE user_id=? AND NOT EXISTS (SELECT 1 FROM reserved_names WHERE name_hash=?)')
    .bind(nowAlias,key,row.user_id,hash)
  ])
  if(result.some(r=>r.success===false||r.meta?.changes!==1))throw Error('Name unavailable')
 }else{
  const player=await account(db,row.user_id)
  const alias=row.kind==='authenticate'?await findAlias(db,key):null
  if(!['authenticate','link'].includes(row.kind)||!player||
    (row.kind==='authenticate'&&alias?.user_id!==player.user_id)||
    response.id!==player.credential||
    (response.response?.userHandle&&response.response.userHandle!==player.user_id))throw Error('Wrong player')
  const credential={id:player.credential,publicKey:isoBase64URL.toBuffer(player.public_key),counter:player.counter}
  const {verified,authenticationInfo}=await verifyAuthenticationResponse({...args,credential})
  if(!verified||!authenticationInfo?.userVerified)throw Error('No verified authentication')
  const next=authenticationInfo.newCounter
  if(next>0){
   const write=await db.prepare('UPDATE players SET counter=? WHERE user_id=? AND counter=?')
    .bind(next,player.user_id,player.counter).run()
   if(write.meta?.changes!==1)throw Error('Retry with a fresh challenge')
  }
  if(row.kind==='link'){
   const hash=await nameHash(key)
   const write=await db.prepare('INSERT INTO arcade_aliases(alias_id,name,user_id) SELECT ?,?,user_id FROM players WHERE user_id=? AND NOT EXISTS (SELECT 1 FROM reserved_names WHERE name_hash=?)')
    .bind(aliasId(),key,player.user_id,hash).run()
   if(write.meta?.changes!==1)throw Error('Name unavailable')
  }
 }
 const alias=await findAlias(db,key)
 if(!alias||alias.user_id!==row.user_id)throw Error('Name unavailable')
 return true
}
