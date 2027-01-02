// Offline fixtures. Synthetic timestamps here never qualify as a measured run.
import {test} from 'node:test'
import assert from 'node:assert/strict'
import {getEventListeners} from 'node:events'
import {beginFrames} from './browser_frames.mjs'

function fixture() {
  let now = 0
  const view = Object.assign(new EventTarget(), {performance: {now: () => now}})
  const doc = Object.assign(new EventTarget(), {
    defaultView: view, visibilityState: 'visible', hasFocus: () => true
  })
  const sample = beginFrames('active', doc)
  const tick = (time, phase = 'active', width = 800, height = 600) => {
    now = time
    return sample.rendered(phase, width, height)
  }
  function detached() {
    for (const [target, type] of [[doc, 'visibilitychange'], [view, 'pagehide'], [view, 'blur']]) {
      assert.equal(getEventListeners(target, type).length, 0)
    }
  }
  return {doc, view, sample, tick, detached}
}

test('first render anchors the clock, consecutive intervals preserve stalls', () => {
  const {sample, tick, detached} = fixture()
  for (const t of [0, 11.25, 239.5, 256]) assert.equal(tick(t), true)
  assert.deepEqual(sample.finish(), {
    width: 800, height: 600, foreground: true, fixed_resolution: true,
    frames_ms: [11.25, 228.25, 16.5]
  })
  assert.equal(tick(300), false)
  assert.throws(sample.finish, /already finished/)
  detached()
})

test('hidden, blurred or navigated-away captures never resume silently', () => {
  for (const type of ['visibilitychange', 'blur', 'pagehide']) {
    const {doc, view, sample, tick, detached} = fixture()
    tick(1)
    tick(2)
    const target = type === 'visibilitychange' ? doc : view
    target.dispatchEvent(new Event(type))
    assert.equal(tick(3), false)
    assert.throws(sample.finish, new RegExp(type))
    detached()
  }
})

test('foreground is verified on start, render and finish', () => {
  const {doc, tick, sample} = fixture()
  doc.visibilityState = 'hidden'
  assert.throws(() => beginFrames('play', doc), /visible/)
  assert.equal(tick(42), false)
  assert.throws(sample.finish, /foreground/)
  const other = fixture()
  other.tick(0)
  other.tick(10)
  other.doc.hasFocus = () => false
  assert.throws(other.sample.finish, /foreground/)
  other.detached()
})

test('discard phase breaks, size changes, invalid buffers and timer anomalies', () => {
  for (const args of [[12, 'menu'], [12, 'active', 810], [12, 'active', 800, 720],
    [12, 'active', 0], [12, 'active', 80.5], [NaN], [Infinity], [5], [4]]) {
    const {tick, sample, detached} = fixture()
    tick(0)
    tick(5)
    assert.equal(tick(...args), false)
    assert.equal(tick(20), false)
    assert.throws(sample.finish, /unavailable/)
    detached()
  }
})

test('interruption between frames preserves the first cause', () => {
  const {sample, tick, detached} = fixture()
  tick(12)
  tick(23)
  sample.interrupt('pause')
  sample.interrupt('resume')
  assert.equal(tick(100), false)
  assert.throws(sample.finish, /pause/)
  detached()
})

test('empty or one-frame samples cannot create evidence', () => {
  for (const count of [0, 1]) {
    const {sample, tick, detached} = fixture()
    if (count) tick(1)
    assert.throws(sample.finish, /two rendered frames/)
    detached()
  }
})
