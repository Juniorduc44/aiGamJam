// Pass an active game with one input queued. snapshot() must return a plain,
// comparable subset of gameplay state, including pending actions and time.
// pose() returns the numeric components of the camera and audio listener.
import assert from 'node:assert/strict'
export function checkFirstFrame({advance, snapshot, pose}) {
  const before = structuredClone(snapshot())
  const finite = () => {
    const values = Array.from(pose())
    assert.ok(values.length > 0 && values.every(Number.isFinite), 'Invalid pose')
  }
  finite()
  for (const elapsed of [0, -1, Number.NaN, Infinity]) {
    advance(elapsed)
    assert.deepEqual(snapshot(), before, 'Invalid step advanced simulation or consumed input')
    finite()
  }
  advance(1 / 60)
  finite()
  assert.notDeepEqual(snapshot(), before, 'Simulation failed to resume')
}
