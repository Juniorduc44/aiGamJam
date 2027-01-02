extends SceneTree

var failures: Array[String] = []
var passed := 0

func _initialize() -> void:
    call_deferred("run_tests")

func check(condition: bool, label: String) -> void:
    if condition:
        passed += 1
        print("PASS: ", label)
    else:
        failures.append(label)
        printerr("FAIL: ", label)

func ticks(n: int) -> void:
    for i in n:
        await physics_frame

func run_tests() -> void:
    var arena = load("res://main.tscn").instantiate()
    root.add_child(arena)
    await process_frame
    check(arena.status == "menu", "initial menu")
    arena.begin_run()
    await ticks(5)
    var p = arena.player
    check(arena.status == "running" and arena.enemies.get_child_count() == 2, "start run spawns two threats")
    var chaser = arena.enemies.get_child(0)
    check(chaser.senses.state=="quiet","out of sight spawn stays quiet")
    chaser.position = Vector3(0,.01,-2)
    chaser.rotation.y = PI
    var chase_start: float = chaser.position.distance_to(arena.player.position)
    await ticks(30)
    check(chaser.position.distance_to(arena.player.position) < chase_start, "threat actually pursues player")
    var saved = p.position
    p.set_view(true)
    await ticks(2)
    check(p.third_person and p.model.visible and p.arm.spring_length > 3, "third-person camera set")
    p.set_view(false)
    check(not p.third_person and p.model.get_child(0).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY and p.position.distance_to(saved) < 0.2, "first-person view preserves player position")
    Input.action_press("move_forward")
    await ticks(25)
    Input.action_release("move_forward")
    await ticks(5)
    check(p.position.z < saved.z - 0.35, "forward movement through physics")
    var before_jump: float = p.position.y
    Input.action_press("jump")
    await ticks(8)
    Input.action_release("jump")
    check(p.position.y > before_jump + 0.1, "jump moves vertically")
    await ticks(60)
    check(is_equal_approx(p.health,100), "no immediate contact damage")
    # isolate a target directly ahead; actual physics ray is exercised, not a mocked hit.
    for e in arena.enemies.get_children():
        e.running = false
        e.position = Vector3(20, 0.08, 20)
    var target = arena.enemies.get_child(0)
    p.position = Vector3(0, 0.08, 8)
    p.rotation.y = 0
    p.pivot.rotation.x = 0
    target.position = Vector3(0, 0.08, 4)
    await ticks(5)
    p.shot_left = 0
    check(p.try_fire() and p.ammo == 11, "shot consumes ammo")
    check(target.hp == 34, "actual hitscan damages target")
    p.shot_left = 0
    p.try_fire()
    await ticks(3)
    check(p.kills == 1, "second shot eliminates threat")
    var other = arena.enemies.get_child(0)
    other.position = Vector3(0, 0.08, 4)
    var blocker = arena._solid(Vector3(0, 0.9, 6), Vector3(2, 1.8, 0.5), Color.BLACK)
    await ticks(4)
    p.shot_left = 0
    p.try_fire()
    check(other.hp == 68, "cover blocks shot")
    blocker.queue_free()
    await ticks(3)
    p.set_view(true)
    p.pivot.rotation.x = -0.12
    await ticks(4)
    p.shot_left = 0
    p.try_fire()
    check(other.hp == 34, "shoulder-view hitscan damages target")
    p.set_view(false)
    check(p.begin_reload(), "reload starts")
    p.finish_reload()
    check(p.ammo == 12 and p.reserve == 68, "reload conserves ammunition")
    # Collection requires proximity; duplicate collection disallowed.
    check(not arena.collect_cell(0), "cannot collect at a distance")
    p.position = arena.CELL_POSITIONS[0] + Vector3.UP * 0.08
    check(arena.collect_cell(0) and arena.recovered == 1 and p.reserve == 86, "cell recovery supplies ammo")
    check(not arena.collect_cell(0), "cell cannot be collected twice")
    p.position = arena.CELL_POSITIONS[1] + Vector3.UP * 0.08
    arena.collect_cell(1)
    p.position = arena.CELL_POSITIONS[2] + Vector3.UP * 0.08
    arena.collect_cell(2)
    check(arena.recovered == 3, "all cells unlock extraction")
    p.position = arena.EXIT_POS + Vector3.UP * 0.08
    await ticks(3)
    check(arena.status == "won", "extraction ends run")
    arena.begin_run()
    await ticks(3)
    check(arena.status == "running" and arena.recovered == 0 and p.health == 100 and p.ammo == 12, "restart resets state")
    # Verify terminal loss state without waiting through a full run.
    p.last_hit = 0
    p.damage(150)
    check(arena.status == "lost" and not p.active, "player defeat ends run")
    arena.begin_run()
    await ticks(2)
    arena.elapsed = 150
    await ticks(2)
    check(arena.status == "lost", "time limit ends run")
    print("SMOKE RESULT: ", passed, " PASS / ", failures.size(), " FAIL")
    quit(0 if failures.is_empty() else 1)
