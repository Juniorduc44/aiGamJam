extends SceneTree
# External E01 replay. Run outside the shipped game folder on a graphical display.
# The game owns physics, damage, inventory, spawns, collection, timer and results.
var arena
var player
var folder := OS.get_environment("E01_FRAMES")
var evade := "--evade" in OS.get_cmdline_user_args()
var failed := false

func _initialize() -> void:
    if DisplayServer.get_name() == "headless" or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder):
        printerr("A display and an existing absolute E01_FRAMES directory are required.")
        quit(2)
        return
    call_deferred("replay")

func frames(count := 1) -> void:
    for step in count:
        await RenderingServer.frame_post_draw

func capture(label: String) -> void:
    var path := folder.path_join(label + ".png")
    var image := root.get_texture().get_image()
    if FileAccess.file_exists(path) or image == null or image.is_empty() or image.save_png(path) != OK:
        failed = true
        printerr("Cannot save a fresh image at ", path)
    else:
        print(label, " ", arena.status, " cells=", arena.recovered, " time=", arena.elapsed, " kills=", player.kills, " shots=", arena.shot_count)

func face(target: Vector3, tilt: float) -> void:
    var offset: Vector3 = target - player.global_position
    var angle := atan2(-offset.x, -offset.z)
    var motion := InputEventMouseMotion.new()
    motion.relative = Vector2(wrapf(player.yaw - angle, -PI, PI), player.pitch - tilt) / player.mouse_sensitivity
    player._unhandled_input(motion)

func travel(target: Vector3, third: bool, slope: float, label := "", at_distance := 0.0) -> void:
    player.set_view(third)
    face(target, slope)
    await frames(2)
    Input.action_press("move_forward")
    Input.action_press("sprint")
    var pending := not evade and label != ""
    for step in 100:
        var gap: float = player.position.distance_to(target)
        if gap < 1.23 or arena.status != "running":
            break
        face(target, slope)
        await frames()
        if pending and gap < at_distance:
            capture(label)
            pending = false
    Input.action_release("move_forward")
    Input.action_release("sprint")
    if pending:
        failed = true
        printerr("Missed capture ", label)
    await frames(5)

func engage() -> void:
    player.set_view(false)
    for i in 3:
        var closest = null
        for enemy in arena.enemies.get_children():
            if enemy.alive and (closest == null or enemy.position.distance_to(player.position) < closest.position.distance_to(player.position)):
                closest = enemy
        if closest == null:
            break
        var offset: Vector3 = closest.position + Vector3.UP * 1.05 - player.position
        face(closest.position, atan2(offset.y - 1.53, Vector2(offset.x, offset.z).length()))
        await frames(2)
        if i < 2:
            Input.action_press("fire")
            await frames()
            Input.action_release("fire")
            if i == 0:
                capture("first-person")
            await frames(4)

func replay() -> void:
    arena = load("res://main.tscn").instantiate()
    root.add_child(arena)
    player = arena.player
    await frames(4)
    arena.begin_run()
    await frames(4)
    await travel(arena.CELL_POSITIONS[2], false, -0.16, "first-cell", 6.0)
    player.set_view(true)
    face(arena.CELL_POSITIONS[1], -0.25)
    await frames(3)
    await travel(arena.CELL_POSITIONS[1], true, -0.31, "intercept", 9.0)
    if not evade:
        await engage()
    await travel(arena.CELL_POSITIONS[0], false, -0.17)
    await travel(arena.EXIT_POS, true, -0.315, "extraction", 4.0)
    await frames(4)
    capture("evade-result" if evade else "combat-result")
    var expected_shots := 0 if evade else 2
    var expected_kills := 0 if evade else 1
    var ok: bool = arena.status == "won" and arena.recovered == 3 and arena.shot_count == expected_shots and player.kills == expected_kills
    if not ok:
        printerr("Unexpected E01 result. Review before publishing.")
    # Fixed-step replays can finish before the audio thread releases a shot.
    for speaker in arena.report.audio.voices:
        speaker.stop()
        speaker.stream = null
    arena.queue_free()
    await process_frame
    var deadline := Time.get_ticks_msec()+200
    while Time.get_ticks_msec()<deadline:
        await process_frame
    quit(0 if ok and not failed else 1)
