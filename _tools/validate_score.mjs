// Browser, Worker and Actions share one wire format. No platform-specific imports.
export function canonical(value) {
  if (Array.isArray(value)) return '[' + value.map(canonical).join(',') + ']'
  if (value && typeof value === 'object')
    return '{' + Object.keys(value).sort().map(k => JSON.stringify(k) + ':' + canonical(value[k])).join(',') + '}'
  return JSON.stringify(value)
}

export async function integrityHash({integrityHash: _ignored, ...payload}) {
  const bytes = new TextEncoder().encode(canonical(payload))
  const digest = await crypto.subtle.digest('SHA-256', bytes)
  return Array.from(new Uint8Array(digest), b => b.toString(16).padStart(2, '0')).join('')
}

const summary = ['kills', 'wavesLasted', 'totalTimeSeconds']
const counters = [...summary, 'headshots', 'briefcasesExtracted', 'stepsTaken', 'hitsTaken',
  'damageDealt', 'healsUsed', 'ammoPickedUp', 'shotsFired', 'shotsHit', 'xpEarned']
const weapons = ['M4', 'Glock', 'Knife']

function check(condition, field) {
  if (!condition) throw new Error('Invalid score ' + field)
}

function fields(obj, keys) {
  check(obj && typeof obj === 'object' && !Array.isArray(obj) &&
    Object.keys(obj).length === keys.length && keys.every(k => Object.hasOwn(obj, k)), 'schema')
}

function count(n) {
  check(Number.isSafeInteger(n) && n >= 0 && n <= 1_000_000_000, 'counter')
}

// Exact Unicode scalar sequence, not a case-folded or normalized identifier.
// Joiners, combining marks, emoji modifiers and variation selectors are valid.
// Controls, lone surrogates, explicit bidi overrides and blank-only names are not.
export function validName(name) {
  return typeof name==='string' && [...name].length<=48 &&
    /[\p{L}\p{N}\p{S}\p{P}]/u.test(name.replace(/[\p{Default_Ignorable_Code_Point}\u2800]/gu,'')) &&
    !/[\p{Cc}\p{Cs}\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]/u.test(name)
}
export async function validate(entry, rules='5') {
  fields(entry, [...summary, 'name', 'stats', 'timestamp', 'integrityHash'])
  const {name, stats: s, timestamp} = entry
  const legacyName=typeof name==='string' && name.length>0 && [...name].length<=48 &&
    name===name.trim().normalize('NFC') && !/[\p{Cc}\p{Cs}\u2028-\u202e\u2066-\u2069]/u.test(name)
  check(rules==='legacy'?legacyName:validName(name)||legacyName,'name')
  check(typeof timestamp === 'string' && /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{3}Z$/.test(timestamp) &&
    Number.isFinite(Date.parse(timestamp)) && new Date(timestamp).toISOString() === timestamp, 'timestamp')
  fields(s, [...counters, 'accuracyPct', 'weaponUsage'])
  for (const key of counters) count(s[key])
  check(summary.every(k => entry[k] === s[k]), 'summary')
  check(s.wavesLasted === 1 + Math.floor(s.briefcasesExtracted / 3), 'wave')
  check(s.shotsHit <= s.shotsFired && s.accuracyPct ===
    (s.shotsFired ? Math.round(s.shotsHit * 10000 / s.shotsFired) / 100 : 0), 'accuracy')
  // Current horde bounds: waves 1–5 grow by three, 6–14 by six,
  // and wave 15 onward caps at 80. Historical v4 runs remain valid.
  const a = Math.min(s.wavesLasted, 5), b = Math.max(0, Math.min(s.wavesLasted, 14) - 5)
  const maxKills = a * (20 + 3 * (a - 1)) / 2 + b * (56 + 6 * (b - 1)) / 2 + Math.max(0, s.wavesLasted - 14) * 80
  const n=Math.min(s.wavesLasted,19)
  const oldMax=n*(20+3*(n-1))/2+(s.wavesLasted-n)*64
  check(rules==='5'||rules==='legacy','game version')
  check(s.kills <= (rules==='legacy'?oldMax:maxKills), 'horde')
  check(s.totalTimeSeconds >= (s.wavesLasted - 1) * 3, 'wave countdown')
  check(s.healsUsed <= 2 + 3 * s.wavesLasted, 'medkit supply')
  fields(s.weaponUsage, weapons)
  for (const weapon of weapons) {
    const w = s.weaponUsage[weapon]
    fields(w, ['shots', 'kills'])
    count(w.shots)
    count(w.kills)
    check(w.kills <= w.shots, 'weapon kills')
  }
  const {M4, Glock, Knife} = s.weaponUsage
  const gunKills = M4.kills + Glock.kills
  check(M4.shots + Glock.shots === s.shotsFired && gunKills <= s.shotsHit &&
    gunKills + Knife.kills === s.kills && s.headshots <= gunKills, 'weapon totals')
  const hitXP = s.xpEarned - 50 * s.kills
  check(hitXP % 5 === 0 && hitXP >= 10 * (s.shotsHit + Knife.kills) + 15 * s.headshots &&
    hitXP <= 25 * s.shotsHit + 10 * Knife.shots, 'combat XP')
  check(typeof entry.integrityHash === 'string' && /^[a-f0-9]{64}$/.test(entry.integrityHash) &&
    entry.integrityHash === await integrityHash(entry), 'hash')
  return true
}

export function compare(a, b) {
  return b.wavesLasted - a.wavesLasted || b.kills - a.kills || a.totalTimeSeconds - b.totalTimeSeconds
}

// Never overwrite malformed history. A retry of the same hashed payload is a no-op.
export async function appendScore(entries, entry) {
  await validate(entry)
  check(Array.isArray(entries), 'board')
  const seen = new Set()
  for (const old of entries) {
    await validate(old)
    check(!seen.has(old.integrityHash), 'duplicate in history')
    seen.add(old.integrityHash)
  }
  if (seen.has(entry.integrityHash)) return false
  entries.push(entry)
  entries.sort(compare)
  return true
}
