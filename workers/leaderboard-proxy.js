// Optional same-origin API entry. The game server owns passkeys, writes and mirroring.
// A standalone deployment with only a GitHub token must never accept a submission.
import {handle} from '../experiments/extraction/server/handler.mjs'

export default {
  fetch(request, env, ctx) {
    if (!env.DB) return new Response(null, {status: 503})
    return handle(request, env, ctx)
  },
}
