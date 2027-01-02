import test from 'node:test'
import assert from 'node:assert/strict'
import { Game } from '../src/sim.ts'
import { cases, dist, exit, inside, rng, stop } from '../src/layout.ts'

// Simulated seconds only. Each fixture uses the real controller, flow field,
// collision and attack logic, with seeded spawns replaced by the test positions.
function chase(player, starts, speed) {
  const game = new Game(rng(2027))
  game.resume()
  game.p = { ...player }
  game.enemies = starts.map((point, i) => ({
    ...game.enemies[i], ...point, speed: speed ?? game.enemies[i].speed
  }))
  checkBounds(game)
  return game
}

function checkBounds(game) {
  assert.ok(inside(game.p.x, game.p.z), 'player outside walkable space')
  for (const a of game.enemies) {
    assert.ok(inside(a.x, a.z, .29), 'infected ' + a.id + ' crossed a boundary')
  }
}

function visible(a, p) {
  return stop(a, p.x - a.x, p.z - a.z, 1, .01) >= 1
}

function untilHit(game, seconds) {
  const a = game.enemies[0]
  for (let frame = 0; frame < 90 * seconds; frame++) {
    game.advance(1 / 90)
    checkBounds(game)
    if (game.hp < 100) {
      assert.ok(visible(a, game.p), 'attack through an obstacle')
      return
    }
  }
  assert.fail('No attack within ' + seconds + 's. Last position ' +
    JSON.stringify([a.x, a.z]) + ', player ' + JSON.stringify(game.p))
}

for (const sign of [1, -1]) {
  test('infected detours around the ' + (sign === 1 ? 'east' : 'west') + ' railing at close range', () => {
    const player = { x: sign * 6.58, z: sign * 9.5 }
    const start = { x: sign * 5.76, z: sign * 9.5 }
    const g = chase(player, [start])
    // Near enough to attack in open space, but separated by ironwork.
    assert.ok(dist(start, player) < .86 && !visible(start, player))
    g.advance(1)
    assert.equal(g.hp, 100, 'rail must prevent direct hits')
    untilHit(g, 19)
  })
}

test('all twelve case locations and extraction are mutually reachable by infected', () => {
  for (const [x, z] of cases.flat()) {
    const point = { x, z }
    for (const [target, start] of [[point, exit], [exit, point]]) {
      untilHit(chase(target, [start], 3), 25)
    }
  }
})

test('six infected track a moving player past the bus without piling into one point', () => {
  const starts = [-4.6, -5.6].flatMap(z => [3.3, 4.3, 5.3].map(x => ({ x, z })))
  const g = chase({ x: 4.3, z: 7.5 }, starts, 1.8)
  assert.ok(g.enemies.every(a => !visible(a, g.p)))
  const reached = new Set()
  g.down.add('KeyA')
  for (let frame = 0; frame < 90 * 16 && g.mode === 'active'; frame++) {
    if (frame === 108) { g.down.delete('KeyA'); g.down.add('KeyS') }
    if (frame === 198) {
      assert.ok(g.p.x < 0 && g.p.z > 11, 'player did not clear the bus and turn south')
      g.down.clear()
    }
    g.advance(1 / 90)
    checkBounds(g)
    for (const a of g.enemies) {
      if (frame > 198 && dist(a, g.p) < 2 && visible(a, g.p)) reached.add(a.id)
      for (const b of g.enemies) {
        if (a.id < b.id) assert.ok(dist(a, b) > .25, 'two infected collapsed together')
      }
    }
  }
  assert.equal(reached.size, starts.length, 'stragglers did not reach the new target')
  assert.ok(g.hp < 100)
})

test('80-infected stress fixture remains finite and inside collision bounds across twelve seeds',()=>{
 const timings=[]
 for(let seed=1;seed<=12;seed++){
  const g=new Game(rng(seed));g.wave=15;g.spawnWave();g.resume()
  // Keep the fixed target alive specifically to exercise the full crowd for ten simulated seconds.
  g.inv=1e6
  assert.equal(g.enemies.length,80)
  const start=performance.now()
  for(let frame=0;frame<900;frame++){
   g.advance(1/90)
   checkBounds(g)
   assert.ok(g.enemies.every(a=>Number.isFinite(a.x)&&Number.isFinite(a.z)))
  }
  timings.push(Math.round(performance.now()-start))
 }
 // Timing varies on hardware; test only correctness, not render FPS.
 console.log('80-infected simulation CPU ms for 10 simulated seconds:',timings.join(', '))
})
