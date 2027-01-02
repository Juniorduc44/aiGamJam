import {test} from 'node:test'
import assert from 'node:assert/strict'
import {createHash} from 'node:crypto'
import {canonical, integrityHash, validate, appendScore, validName} from './validate_score.mjs'
import proxy from '../workers/leaderboard-proxy.js'
import {expectedOrigin} from '../experiments/extraction/server/passkeys.mjs'

async function score(name = '東京 👩🏽‍🚀 한글 Ж العربية', wavesLasted = 2, kills = 2, totalTimeSeconds = 75) {
  const summary = {kills, wavesLasted, totalTimeSeconds}
  const s = {...summary, headshots: 0, briefcasesExtracted: (wavesLasted - 1) * 3, stepsTaken: 48,
    hitsTaken: 6, damageDealt: kills * 96, healsUsed: 0, ammoPickedUp: 77,
    shotsFired: 3, shotsHit: 2, accuracyPct: 66.67, xpEarned: 20 + kills * 50,
    weaponUsage: {M4: {shots: 2, kills}, Glock: {shots: 1, kills: 0}, Knife: {shots: 1, kills: 0}}}
  const row = {name, ...summary, stats: s, timestamp: '2026-12-16T10:23:01.007Z'}
  return {...row, integrityHash: await integrityHash(row)}
}

test('recursive canonical JSON hashes as UTF-8, independent of key insertion order', async () => {
  const source = {z: 0, a: [{y: '👩🏽‍🚀', b: 3}, 8]}
  const serialized = '{"a":[{"b":3,"y":"👩🏽‍🚀"},8],"z":0}'
  assert.equal(canonical(source), serialized)
  assert.equal(await integrityHash(source), createHash('sha256').update(serialized).digest('hex'))
  const row = await score()
  assert.equal(await validate(Object.fromEntries(Object.entries(row).reverse())), true)
  await assert.rejects(validate({...row, name: 'Other'}), /hash/)
  await assert.rejects(validate({...row, integrityHash: row.integrityHash.toUpperCase()}), /hash/)
})

test('exact Unicode names accept 48 scalar values and reject controls and blank-only new names', async () => {
 for(const name of ['🥇'.repeat(48),' Alice','Alice ','e\u0301','é','漢字','لَيْلَى','<script>','👩🏽‍🚀']) {
  assert.equal(validName(name),true)
  assert.equal(await validate(await score(name)),true)
 }
 for (const name of ['', '  ', '\u200b', 'a\nb', 'a\u202eb', 'a\ud800b', '🥇'.repeat(49)]) assert.equal(validName(name),false)
 for (const name of ['', 'a\nb', 'a\u202eb', 'a\ud800b', '🥇'.repeat(49)]) await assert.rejects(validate(await score(name)),/name/)
})

test('structural and numeric checks reject self-hashed invalid results', async () => {
  const mutate = [
    r => { r.user = 'extra' }, r => { delete r.stats.xpEarned }, r => { r.kills++ },
    r => { r.stats.damageDealt = 1.2 }, r => { r.stats.healsUsed = -1 },
    r => { r.stats.stepsTaken = Number.MAX_SAFE_INTEGER + 1 }, r => { r.stats.hitsTaken = '6' },
    r => { r.stats.shotsHit = 4 }, r => { r.stats.accuracyPct = 66.6667 },
    r => { r.stats.headshots = 3 }, r => { r.stats.weaponUsage.Knife.kills = 1 },
    r => { r.stats.weaponUsage.Glock.foo = 1 }, r => { r.stats.weaponUsage.M4.shots++ },
    r => { r.stats.briefcasesExtracted = 1 }, r => { r.timestamp = '2026-12-17' },
    r => { r.timestamp = '2026-02-30T00:00:00.000Z' },
  ]
  for (const change of mutate) {
    const row = await score()
    change(row)
    row.integrityHash = await integrityHash(row)
    await assert.rejects(validate(row), /Invalid score/, String(change))
  }
})

test('knife-only runs count slashes and kills separately from firearm accuracy', async () => {
  const row = await score('Knife', 1, 1)
  Object.assign(row.stats, {shotsFired: 0, shotsHit: 0, accuracyPct: 0, xpEarned: 60,
    weaponUsage: {M4: {shots: 0, kills: 0}, Glock: {shots: 0, kills: 0}, Knife: {shots: 2, kills: 1}}})
  row.integrityHash = await integrityHash(row)
  assert.equal(await validate(row), true)
})

test('concurrent submissions reapply to fresh history, deduplicate retries and rank waves, kills, time', async () => {
  const old = [await score('Slow'), await score('Fewer', 2, 1, 41)]
  const fast = await score('Fast', 2, 2, 60)
  const higher = await score('Higher', 3, 1, 100)
  const first = structuredClone(old)
  await appendScore(first, higher)
  const retry = structuredClone(first)
  assert.equal(await appendScore(retry, fast), true)
  assert.equal(await appendScore(retry, structuredClone(fast)), false)
  assert.deepEqual(retry.map(x => x.name), ['Higher', 'Fast', 'Slow', 'Fewer'])
  await assert.rejects(appendScore([...retry, fast], higher), /duplicate/)
  const malformed = [{...higher, kills: 12}]
  await assert.rejects(appendScore(malformed, fast), /summary/)
  assert.equal(malformed.length, 1)
})

test('a token-only deployment cannot accept public writes or dispatch to GitHub', async t => {
  const env = {ALLOWED_ORIGIN: 'https://game.example', GITHUB_TOKEN: 'fixture', GITHUB_REPOSITORY: 'example/game'}
  const outbound = t.mock.method(globalThis, 'fetch', async () => new Response(null, {status: 204}))
  const request = new Request('https://relay.example/submit', {
    method: 'POST', headers: {'Content-Type': 'application/json', Origin: env.ALLOWED_ORIGIN},
    body: JSON.stringify(await score()),
  })
  const result = await proxy.fetch(request, env)
  assert.equal(result.status, 503)
  assert.equal(await result.text(), '')
  assert.equal(outbound.mock.callCount(), 0)
})

test('a valid score alone cannot publish or trigger the mirror through the optional API', async t => {
  const origin = expectedOrigin
  const outbound = t.mock.method(globalThis, 'fetch', async () => new Response(null, {status: 204}))
  const jobs = []
  const ctx = {waitUntil: job => jobs.push(job)}
  const writes = []
  const DB = {prepare(sql) {
    return {
      bind() { return this },
      async first() { return null },
      async run() { writes.push(sql); return {success: true, meta: {changes: 1}} },
    }
  }}
  const env = {DB, GITHUB_TOKEN: 'fixture'}
  const entry = await score()
  const submissions = [
    [entry, 400],
    [{score: entry}, 403],
    [{score: entry, proof: {challenge: 'no-such-challenge', response: {}}}, 403],
  ]
  for (const [body, status] of submissions) {
    const request = new Request(origin + '/submit', {
      method: 'POST', headers: {'Content-Type': 'application/json', Origin: origin},
      body: JSON.stringify(body),
    })
    const response = await proxy.fetch(request, env, ctx)
    assert.equal(response.status, status)
  }
  assert.deepEqual(writes, [])
  assert.equal(jobs.length, 0)
  assert.equal(outbound.mock.callCount(), 0)
})
