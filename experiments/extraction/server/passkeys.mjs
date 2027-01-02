// This authorizes a single ranked write. Site access and local saves stay public.
import {
 generateRegistrationOptions,generateAuthenticationOptions,
 verifyRegistrationResponse,verifyAuthenticationResponse
} from '@simplewebauthn/server'
import {isoBase64URL} from '@simplewebauthn/server/helpers'

const rpID='extraction-london.goofypond65536.chatgpt.site'
export const expectedOrigin='https://'+rpID
const timeout=120000
export function playerKey(name){
 const key=name.normalize('NFKC').replace(/\p{Default_Ignorable_Code_Point}/gu,'')
  .trim().replace(/\s+/gu,' ').toUpperCase().toLowerCase().normalize('NFC')
 if(!key || !/[\p{L}\p{N}\p{S}\p{P}]/u.test(key))throw Error('No visible name')
 return key
}
export async function nameHash(key){const hash=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(key));return Array.from(new Uint8Array(hash),b=>b.toString(16).padStart(2,'0')).join('')}
const reserved=async(db,key)=>!!await db.prepare('SELECT name_hash FROM reserved_names WHERE name_hash=?').bind(await nameHash(key)).first()
const find=(db,key)=>db.prepare('SELECT * FROM players WHERE player_key=?').bind(key).first()

export async function options(db,score){
 const key=playerKey(score.name),player=await find(db,key)
 if(!player&&await reserved(db,key))throw Error('Name unavailable')
 const kind=player?'authenticate':'register'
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
  // A concurrent winner owns the name. Never replace their key on conflict.
  const write=await db.prepare('INSERT INTO players (player_key,user_id,credential,public_key,counter) SELECT ?,?,?,?,? WHERE NOT EXISTS (SELECT 1 FROM reserved_names WHERE name_hash=?)')
   .bind(key,row.user_id,id,isoBase64URL.fromBuffer(publicKey),counter,await nameHash(key)).run()
  if(write.meta?.changes!==1)throw Error('Name unavailable')
 }else{
  const player=await find(db,key)
  if(row.kind!=='authenticate'||!player||row.user_id!==player.user_id||response.id!==player.credential||
    (response.response?.userHandle&&response.response.userHandle!==player.user_id))throw Error('Wrong player')
  const credential={id:player.credential,publicKey:isoBase64URL.toBuffer(player.public_key),counter:player.counter}
  const {verified,authenticationInfo}=await verifyAuthenticationResponse({...args,credential})
  if(!verified||!authenticationInfo?.userVerified)throw Error('No verified authentication')
  const next=authenticationInfo.newCounter
  if(next>0){
   const write=await db.prepare('UPDATE players SET counter=? WHERE player_key=? AND counter=?')
    .bind(next,key,player.counter).run()
   if(write.meta?.changes!==1)throw Error('Retry with a fresh challenge')
  }
 }
 return true
}
