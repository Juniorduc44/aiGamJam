// Sample the game's own completed render submissions after warm-up.
// Call rendered() once per displayed frame, never once per pass or physics tick.
// The intervals include stalls and measure host timing. GPU completion is unmeasured.
export function beginFrames(phase, doc = globalThis.document) {
  const view = doc?.defaultView
  if (!view?.performance?.now || typeof phase !== 'string' || !phase.trim()) {
    throw new TypeError('Expected a browser document and named game phase')
  }
  const foreground = () => doc.visibilityState === 'visible' && doc.hasFocus()
  if (!foreground()) throw new Error('Start in a visible, focused document')

  const intervals = []
  let previous, width, height, stopped
  const lost = event => interrupt(event.type)
  const listeners = [[doc, 'visibilitychange'], [view, 'pagehide'], [view, 'blur']]
  for (const [target, name] of listeners) target.addEventListener(name, lost)

  // Call this on game events that can start and end between renders:
  // pause, change of phase, drawing-buffer resize or context loss.
  function interrupt(reason) {
    if (!stopped) {
      stopped = String(reason || 'interrupted')
      for (const [target, name] of listeners) target.removeEventListener(name, lost)
    }
    return false
  }

  function rendered(currentPhase, w, h) {
    if (stopped) return false
    const now = view.performance.now()
    if (!foreground()) return interrupt('left foreground')
    if (phase !== currentPhase) return interrupt('phase changed')
    if (!Number.isSafeInteger(w) || !Number.isSafeInteger(h) || w < 1 || h < 1) {
      return interrupt('invalid drawing-buffer dimensions')
    }
    if (!Number.isFinite(now) || now < 0 || (previous !== undefined && now <= previous)) {
      return interrupt('invalid or non-increasing timer')
    }
    if (previous === undefined) {
      width = w
      height = h
    } else {
      if (w !== width || h !== height) return interrupt('resolution changed')
      intervals.push(now - previous)
    }
    previous = now
    return true
  }

  function finish() {
    if (stopped) throw new Error('Capture unavailable: ' + stopped)
    interrupt('already finished')
    if (!foreground()) throw new Error('Capture ended outside foreground')
    if (!intervals.length) throw new Error('At least two rendered frames are required')
    return {width, height, foreground: true, fixed_resolution: true, frames_ms: intervals}
  }

  return {rendered, interrupt, finish}
}
