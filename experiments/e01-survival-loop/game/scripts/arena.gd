extends Node3D
const Menu = preload("res://scripts/menu.gd")

const PlayerScript = preload("res://scripts/player.gd")
const ChaserScript = preload("res://scripts/chaser.gd")
const CELL_POSITIONS: Array[Vector3] = [Vector3(-13, 0, -9), Vector3(13, 0, -13), Vector3(12, 0, 12)]
const SPAWN_POSITIONS: Array[Vector3] = [Vector3(-18, 0, -17), Vector3(17, 0, -19), Vector3(-19, 0, 19), Vector3(18, 0, 19), Vector3(0, 0, -20), Vector3(-20, 0, 2)]
const EXIT_POS := Vector3(-13, 0, 12)
const Senses = preload("res://scripts/senses.gd")
var sunlight: DirectionalLight3D
var step_distance := 0.0
var player: CharacterBody3D
var cells: Array[Node3D] = []
var enemies: Node3D
var exit_marker: Node3D
var exit_material: StandardMaterial3D
var controls := preload("res://scripts/controls.gd").new()
var status := "menu"
var elapsed := 0.0
var spawn_timer := 0.0
var spawn_index := 0
var recovered := 0
var shot_count := 0
var result_text := ""
var hud: Control
var stats: Label
var objective: Label
var hint: Label
var notice: Label
var reticle: Label
var overlay: Menu
var overview: Control
var menu_stats: Label
const CRATES := [Vector3(-7,0,-3),Vector3(5,0,-8),Vector3(0,0,-15),Vector3(7,0,4),Vector3(-7,0,7)]
var menu_title: Label
var menu_description: Label
var menu_button: Button
var view_button: Button
var notice_left := 0.0
var feedback_left := 0.0

var report

func attach_report():
    report = preload("res://scripts/report.gd").new()
    add_child(report)

func _ready() -> void:
    _inputs()
    _build_world()
    player = PlayerScript.new()
    player.position = Vector3(0, 0.08, 8)
    add_child(player)
    player.changed.connect(_update_hud)
    player.defeated.connect(func(): finish(false, "Overrun"))
    player.fired.connect(_shot_feedback)
    enemies = Node3D.new()
    add_child(enemies)
    _build_ui()
    attach_report()
    _show_menu("Dead Signal", "Recover all three signal cells before time runs out. Each pickup restores health and ammo. Reach the extraction ring to escape.", "Begin run")
    _update_hud()

func _inputs() -> void:
    add_child(controls)
    if not InputMap.has_action("fire"):
        InputMap.add_action("fire")
        var ev := InputEventMouseButton.new()
        ev.button_index = MOUSE_BUTTON_LEFT
        InputMap.action_add_event("fire", ev)

func _mat(color: Color, glow := false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.85
    if glow:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = 0.7
    return m

func _mesh_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, glow := false) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    node.mesh = box
    node.material_override = _mat(color, glow)
    node.position = pos
    parent.add_child(node)
    return node

func _solid(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var b := StaticBody3D.new()
    b.position = pos
    b.collision_layer = 1
    b.collision_mask = 0
    add_child(b)
    _mesh_box(b, Vector3.ZERO, size, color)
    var c := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    c.shape = box
    b.add_child(c)
    return b

func _label3d(parent: Node3D, msg: String, pos: Vector3, color: Color) -> Label3D:
    var node := Label3D.new()
    node.text = msg
    node.position = pos
    node.pixel_size = 0.009
    node.font_size = 46
    node.modulate = color
    node.outline_size = 9
    node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    parent.add_child(node)
    return node

func _build_world() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("#1e3944")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#c1dde3")
    env.ambient_light_energy = 0.85
    world.environment = env
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -32, 0)
    sun.light_color = Color("#ffdfab")
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)
    sunlight = sun
    _solid(Vector3(0, -0.18, 0), Vector3(46, 0.35, 46), Color("#40514e"))
    for v in [-22.5, 22.5]:
        _solid(Vector3(v, 1.05, 0), Vector3(0.45, 2.1, 45), Color("#29424a"))
        _solid(Vector3(0, 1.05, v), Vector3(45, 2.1, 0.45), Color("#29424a"))
        _mesh_box(self, Vector3(v * 0.96, 0.01, 0), Vector3(0.13, 0.025, 43), Color("#c5a563"))
        _mesh_box(self, Vector3(0, 0.01, v * 0.96), Vector3(43, 0.025, 0.13), Color("#c5a563"))
    for x in range(-20, 21, 4):
        _mesh_box(self, Vector3(x, 0.008, 0), Vector3(0.035, 0.016, 43), Color("#516664"))
        _mesh_box(self, Vector3(0, 0.008, x), Vector3(43, 0.016, 0.035), Color("#516664"))
    for pos in CRATES:
        var crate := _solid(pos + Vector3.UP * 0.7, Vector3(2.7, 1.4, 2.1), Color("#6e7d72"))
        _mesh_box(crate, Vector3(0, 0.64, 0), Vector3(2.8, 0.1, 2.15), Color("#d6ad63"))
        _mesh_box(crate, Vector3(0, 0, -1.07), Vector3(2.3, 0.13, 0.09), Color("#3f514b"))
    for p in [Vector3(-17, 0, 0), Vector3(17, 0, 0), Vector3(0, 0, -18)]:
        _solid(p + Vector3.UP * 1.75, Vector3(0.55, 3.5, 0.55), Color("#314854"))
        _mesh_box(self, p + Vector3.UP * 3.45, Vector3(1.0, 0.22, 0.95), Color("#a9d8d9"), true)
    exit_marker = Node3D.new()
    exit_marker.position = EXIT_POS
    add_child(exit_marker)
    var ring := MeshInstance3D.new()
    var mesh := TorusMesh.new()
    mesh.inner_radius = 1.5
    mesh.outer_radius = 1.78
    ring.mesh = mesh
    exit_material = _mat(Color("#4a6163"), true)
    ring.material_override = exit_material
    ring.position.y = 0.08
    exit_marker.add_child(ring)
    _label3d(exit_marker, "EXTRACTION", Vector3(0, 2.2, 0), Color("#b4e4d9"))

func _make_cells() -> void:
    for n in cells:
        if is_instance_valid(n):
            n.queue_free()
    cells.clear()
    for i in CELL_POSITIONS.size():
        var marker := Node3D.new()
        marker.position = CELL_POSITIONS[i]
        add_child(marker)
        _mesh_box(marker, Vector3(0, 0.62, 0), Vector3(0.52, 0.92, 0.52), Color("#68f0cf"), true)
        _mesh_box(marker, Vector3(0, 0.14, 0), Vector3(1.1, 0.18, 1.1), Color("#1c6c68"))
        _label3d(marker, "CELL " + str(i + 1), Vector3(0, 2.25, 0), Color("#8bffdd"))
        cells.append(marker)

func begin_run() -> void:
    for enemy in enemies.get_children():
        enemies.remove_child(enemy)
        enemy.queue_free()
    recovered = 0
    step_distance = 0
    elapsed = 0
    spawn_timer = 1.5
    spawn_index = 0
    shot_count = 0
    result_text = ""
    notice_left = 0
    feedback_left = 0
    notice.text = ""
    exit_material.albedo_color = Color("#4a6163")
    exit_material.emission = Color("#4a6163")
    _make_cells()
    player.reset_player()
    player.active = true
    status = "running"
    overlay.hide()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _spawn_enemy()
    _spawn_enemy()
    _update_hud()

func _spawn_enemy() -> void:
    var enemy = ChaserScript.new()
    var candidate := SPAWN_POSITIONS[spawn_index % SPAWN_POSITIONS.size()]
    spawn_index += 1
    for i in SPAWN_POSITIONS.size():
        if candidate.distance_to(player.position) >= 7.0:
            break
        candidate = SPAWN_POSITIONS[(spawn_index + i) % SPAWN_POSITIONS.size()]
    enemy.position = candidate + Vector3.UP * 0.08
    enemy.target = player
    enemy.rotation.y = atan2(candidate.x,candidate.z)
    enemies.add_child(enemy)

func collect_cell(index: int) -> bool:
    if status != "running" or index < 0 or index >= cells.size() or not is_instance_valid(cells[index]):
        return false
    var cell := cells[index]
    if cell.is_queued_for_deletion():
        return false
    if player.position.distance_to(cell.position) > 1.55:
        return false
    cell.queue_free()
    cells[index] = null
    recovered += 1
    report.record("pickup",{"cell":index+1,"total":recovered})
    player.supply(18, 15)
    _set_notice("SIGNAL CELL RECOVERED  +18 AMMO  +15 HEALTH")
    if recovered >= 3:
        exit_material.albedo_color = Color("#62f1c8")
        exit_material.emission = Color("#62f1c8")
        _set_notice("EXTRACTION OPEN — REACH THE GREEN RING")
    _update_hud()
    return true

func _physics_process(delta: float) -> void:
    if status != "running":
        return
    elapsed += delta
    if player.is_on_floor():
        step_distance += Senses.horizontal(player.get_position_delta()).length()
        if step_distance >= Senses.STRIDE:
            step_distance = fmod(step_distance,Senses.STRIDE)
            broadcast(Senses.step_radius(player),"steps")
    spawn_timer -= delta
    if spawn_timer <= 0:
        if enemies.get_child_count() < 16:
            _spawn_enemy()
        spawn_timer = maxf(2.0, 6.0 - recovered * 0.8 - elapsed * 0.023)
    for i in cells.size():
        if is_instance_valid(cells[i]) and player.position.distance_to(cells[i].position) < 1.4:
            collect_cell(i)
    if recovered == 3 and player.position.distance_to(EXIT_POS) < 1.65:
        finish(true, "Extracted")
    elif elapsed >= 150:
        finish(false, "Signal window expired")

func _process(delta: float) -> void:
    if not is_instance_valid(stats):
        return
    if status == "running":
        notice_left = maxf(0, notice_left - delta)
        feedback_left = maxf(0, feedback_left - delta)
        if notice_left <= 0:
            notice.text = ""
        reticle.modulate = Color("#f7c66c") if feedback_left > 0 else Color("#dcfff5")
        _update_hud()

func broadcast(radius: float, reason: String):
    for enemy in enemies.get_children():
        if enemy.alive and enemy.senses.hear(enemy,player.position,radius,reason):
            report.record("sound_contact",{"id":str(enemy.get_instance_id()),"reason":reason,"radius":enemy.senses.heard_radius,"state":enemy.senses.state})

func _shot_feedback() -> void:
    broadcast(Senses.NOISE.pistol,"shot")
    shot_count += 1
    report.record("shot",{"shot":shot_count,"hit":player.last_contact,"kills":player.kills,"ammo":player.ammo})
    feedback_left = 0.10

func _set_notice(message: String) -> void:
    notice.text = message
    notice_left = 2.4

func finish(won: bool, reason: String) -> void:
    if status != "running":
        return
    status = "won" if won else "lost"
    player.active = false
    for e in enemies.get_children():
        e.running = false
    var accuracy_info := "Eliminations   %d      Shots fired   %d" % [player.kills,shot_count]
    result_text = reason + "  |  " + str(recovered) + "/3 cells  |  " + str(int(elapsed)) + "s  |  " + accuracy_info
    var summary := "Time to extract   %.1f s" % elapsed if won else reason
    _show_menu("Extraction complete" if won else "Run ended",summary+"\n"+accuracy_info,"Try again")

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_cancel"):
        if status == "running":
            status = "paused"
            player.active = false
            for e in enemies.get_children():
                e.running = false
            _show_menu("Run paused", "Head to the extraction ring." if recovered == 3 else "Collect the remaining signal cells. The timer stops while you’re paused.", "Resume   ·   Esc")
        elif status == "paused":
            _resume()

func _resume() -> void:
    status = "running"
    player.active = true
    for e in enemies.get_children():
        e.running = true
    overlay.hide()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _show_menu(title: String, description: String, button: String) -> void:
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    menu_title.text = title
    menu_description.text = description
    menu_stats.text = "%d / 3   CELLS           %03d s   LEFT           %d   HP" % [recovered,maxi(0,150-int(elapsed)),player.health]
    overview.queue_redraw()
    menu_button.text = button
    view_button.text = "Camera     /     Third person" if player.third_person else "Camera     /     First person"
    view_button.visible = status != "paused"
    overlay.show()
    menu_button.grab_focus()

func _font(label: Label, size: int, color: Color) -> void:
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    label.add_theme_color_override("font_outline_color", Color("#0b1d24"))
    label.add_theme_constant_override("outline_size", 4)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud = Control.new()
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(hud)
    var header := ColorRect.new()
    header.color = Color(0.025, 0.075, 0.09, 0.84)
    header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
    header.offset_bottom = 99
    header.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(header)
    stats = Label.new()
    stats.position = Vector2(26, 11)
    _font(stats, 26, Color("#e4f6ef"))
    hud.add_child(stats)
    objective = Label.new()
    objective.position = Vector2(26, 50)
    _font(objective, 20, Color("#8df4ce"))
    hud.add_child(objective)
    hint = Label.new()
    hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    hint.offset_top = -44
    hint.offset_left = 22
    _font(hint, 16, Color("#c4dbdb"))
    hud.add_child(hint)
    reticle = Label.new()
    reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    reticle.offset_left = -16
    reticle.offset_right = 16
    reticle.offset_top = -16
    reticle.offset_bottom = 16
    reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    reticle.text = "+"
    _font(reticle, 28, Color("#dcfff5"))
    hud.add_child(reticle)
    notice = Label.new()
    notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
    notice.offset_left = -560
    notice.offset_right = 560
    notice.offset_top = -126
    notice.offset_bottom = -68
    notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _font(notice, 22, Color("#ffe3a2"))
    hud.add_child(notice)
    overlay = Menu.new()
    hud.add_child(overlay)
    menu_title = overlay.heading("EXTRACTION","")
    menu_title.add_theme_font_size_override("font_size",48)
    menu_description = overlay.caption("",72,166,22,Menu.MUTED)
    menu_description.size = Vector2(536,128)
    menu_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    menu_stats = overlay.caption("",72,302,18,Menu.GOLD)
    menu_button = overlay.button("",72,370,526,64,func():
        if status == "paused":
            _resume()
        else:
            begin_run(),true)
    view_button = overlay.button("",72,452,526,50,func():
        player.set_view(not player.third_person)
        view_button.text = "Camera     /     Third person" if player.third_person else "Camera     /     First person")
    controls.add_opener(overlay,72,520,526)
    overlay.card(672,48,536,522)
    overlay.caption("AREA MAP",700,69,16,Menu.MINT)
    overlay.caption("NORTH   ↑",1096,69,15,Menu.MUTED)
    var viewport_frame := Control.new()
    overlay.add_child(viewport_frame)
    viewport_frame.position = Vector2(748,115)
    viewport_frame.size = Vector2(384,384)
    viewport_frame.clip_contents = true
    overview = Control.new()
    viewport_frame.add_child(overview)
    overview.position = viewport_frame.size/2
    overview.draw.connect(_draw_map)
    overlay.caption("●  You",756,524,17)
    overlay.caption("◆  Signal cell",884,524,17,Menu.MINT)
    overlay.caption("◎  Exit",1060,524,17,Menu.GOLD)
    overlay.caption("QUICK CONTROLS",72,614,15,Menu.MINT)
    controls.bind_hint(overlay.caption("",72,648,18,Menu.MUTED),
        "WASD   Move      Shift   Sprint      Space   Jump      Q   Dash      LMB   Fire      R   Reload      V   View      Esc   Pause")

func map_point(pos: Vector3) -> Vector2:
    return Vector2(pos.x,pos.z)*8.5

func _draw_map():
    var bounds := Rect2(-191,-191,382,382)
    overview.draw_rect(bounds,Menu.INK)
    for i in range(-5,6):
        overview.draw_line(Vector2(i*34,-191),Vector2(i*34,191),Color("#193441"))
        overview.draw_line(Vector2(-191,i*34),Vector2(191,i*34),Color("#193441"))
    overview.draw_rect(bounds,Color("#527383"),false,2)
    for pos in CRATES:
        overview.draw_rect(Rect2(map_point(pos)-Vector2(11.5,9),Vector2(23,18)),Color("#516877"))
    for i in CELL_POSITIONS.size():
        if status != "menu" and not is_instance_valid(cells[i]):
            continue
        var at := map_point(CELL_POSITIONS[i])
        overview.draw_circle(at,18,Color("#183e40"))
        overview.draw_colored_polygon([at+Vector2.UP*9,at+Vector2.RIGHT*9,at+Vector2.DOWN*9,at+Vector2.LEFT*9],Menu.MINT)
    overview.draw_circle(map_point(EXIT_POS),14,Menu.GOLD,false,3,true)
    overview.draw_circle(map_point(EXIT_POS),8,Menu.GOLD,false,1,true)
    var here := map_point(player.position)
    var forward := Vector2.UP.rotated(-player.rotation.y)
    overview.draw_colored_polygon([here,here+forward.rotated(-.56)*55,here+forward.rotated(.56)*55],Color("#edf6fa28"))
    overview.draw_circle(here,7,Menu.TEXT,true,-1,true)

func _update_hud() -> void:
    if not is_instance_valid(stats):
        return
    stats.text = "HP  %03d       AMMO  %02d / %03d       CELLS  %d/3       %03ds       KILLS  %d" % [player.health, player.ammo, player.reserve, recovered, maxi(0, 150 - int(elapsed)), player.kills]
    var target := EXIT_POS
    var best := INF
    var name := "EXTRACT"
    if recovered < 3:
        for i in cells.size():
            if is_instance_valid(cells[i]):
                var dist := player.position.distance_to(cells[i].position)
                if dist < best:
                    best = dist
                    target = cells[i].position
                    name = "CELL " + str(i+1)
        if cells.is_empty():
            target = CELL_POSITIONS[0]
            name = "CELL 1"
    var direction := target - player.position
    var local_direction := player.transform.basis.inverse() * direction
    var bearing := "AHEAD" if local_direction.z < -absf(local_direction.x) else "BEHIND" if local_direction.z > absf(local_direction.x) else "RIGHT" if local_direction.x > 0 else "LEFT"
    objective.text = name + "  ·  " + str(int(direction.length())) + " m  " + bearing
    hint.text = controls.hints(("RELOADING  " if player.reload_left > 0 else "") + ("DASH READY" if player.dash_cooldown <= 0 else "DASH %.1fs" % player.dash_cooldown) + "    |    V  " + ("FIRST PERSON" if player.third_person else "THIRD PERSON") + "    |    SHIFT  Sprint    Q  Dash    R  Reload")
