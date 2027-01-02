extends "res://scripts/player.gd"

var body
var presses := 0
var shots := 0
var contacts := 0
var history: Array[Dictionary] = []
var last := "Aim at the chest or either leg"
var model_id := "dead-signal/range/pistol/v1".sha256_text()
var copies := []
var slot := 0
var standing_shape: CapsuleShape3D
var crawl_box := BoxShape3D.new()
var pending := false
var art := "TRAINER"
var fallback_slide: Node3D
var imported: Node3D
var visual := preload("res://range/presentation.gd").new()

func _ready():
    super()
    standing_shape = movement_shape.shape
    crawl_box.size = Vector3(.86,.54,2.06)
    for i in 2:
        copies.append({"id":(model_id + Crypto.new().generate_random_bytes(32).hex_encode()).sha256_text(),"mag":12})
    for child in model.get_children():
        child.hide()
    body = preload("res://range/body.gd").new()
    model.add_child(body)
    body.rotation.y = PI
    body.build("player")
    regions.clear()
    for key in body.parts:
        var zone = body.parts[key]
        region(key,zone,zone.get_child(0).shape.size)
    var path := OS.get_environment("GLOCK_GLB")
    if not path.is_empty():
        art = "LOAD FAILED / TRAINER"
        if FileAccess.file_exists(path) and path.get_extension().to_lower() == "glb":
            load_visual(path)
    if not art.begins_with("LOCAL GLB"):
        fallback_slide = preload("res://range/training_pistol.gd").build(self)
    add_child(visual)
    visual.bind(self,imported)

# Local visual preview only. No model bytes are saved into the project.
func load_visual(path: String):
    var doc := GLTFDocument.new()
    var data := GLTFState.new()
    if doc.append_from_file(path,data) != OK:
        return
    var scene := doc.generate_scene(data)
    if not scene is Node3D:
        if scene:
            scene.free()
        return
    var mount := Node3D.new()
    weapon.add_child(mount)
    mount.add_child(scene)
    var bounds := AABB()
    var count := 0
    var meshes := scene.find_children("*","MeshInstance3D",true,false)
    if scene is MeshInstance3D:
        meshes.append(scene)
    for mesh in meshes:
        var label := str(mesh.name).to_lower()
        if "editable" in label or "outline" in label or "control" in label:
            mesh.hide()
            continue
        if not mesh.mesh:
            continue
        var box: AABB = (mount.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
        bounds = box if count == 0 else bounds.merge(box)
        count += 1
    if count == 0 or bounds.size.x < .00001 or not bounds.is_finite():
        mount.free()
        return
    for child in weapon.get_children():
        if child is MeshInstance3D:
            child.hide()
    var scale_factor := .43 / bounds.size.x
    scene.position -= bounds.get_center()
    mount.scale = Vector3.ONE*scale_factor
    mount.rotation.y = PI/2
    mount.position = Vector3(-.07,.012,.08)
    imported = scene
    art = "LOCAL GLB / Glock / %d meshes" % count

func swap():
    if reload_left > 0:
        get_parent().report.record("reload_cancelled",{"reason":"swap"})
        reload_left = 0
    copies[slot].mag = ammo
    slot = 1-slot
    get_parent().report.audio.cue("draw")
    ammo = copies[slot].mag
    visual.clear_motion()
    last = "Pistol "+str(slot+1)+"  /  "+copies[slot].id.left(8)
    pending = false

func begin_reload() -> bool:
    if not super():
        get_parent().report.record("reload",{"rejected":"busy" if reload_left>0 else "full" if ammo==12 else "no reserve"})
        return false
    get_parent().report.record("reload_start")
    get_parent().report.audio.cue("mag")
    visual.seated = false
    reload_left = 1.35
    last = "Reloading"
    return true

func finish_reload():
    var before := ammo
    super()
    copies[slot].mag = ammo
    get_parent().report.record("reload_finish",{"loaded":ammo-before,"item":copies[slot].id,
        "before":before,"after":ammo,"reserve":reserve})
    if before==0:
        visual.release_time = 0
        get_parent().report.audio.cue("lock")
    last = "Loaded %d rounds" % (ammo-before)

func _unhandled_input(event):
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT:
        visual.aiming = active and event.pressed
    if active and event.is_action_pressed("dash"):
        var allow := free_to_move() and dash_cooldown<=0
        var warnings := []
        for actor in get_parent().subjects:
            if actor.state=="windup":
                warnings.append(actor.strike_id)
        get_parent().report.record("dash",{"allowed":allow,"warnings":warnings,"cooldown":dash_cooldown,"pose":pose()})
        if not allow:
            last = "Dash needs standing, grounded and ready"
            return
    var old_yaw := yaw
    var old_view := third_person
    super(event)
    if third_person!=old_view:
        get_parent().report.record("view",{"before":3 if old_view else 1,"after":3 if third_person else 1})
    if prone and yaw != old_yaw:
        var angle := yaw-old_yaw
        var count := ceili(absf(angle)/.025)
        for i in range(1,count+1):
            if not fits_flat(old_yaw+angle*i/count):
                yaw = old_yaw
                rotation.y = yaw
                last = "Turn blocked   /   Move away from the wall"
                if get_parent().crawl:
                    get_parent().crawl.note = last
                break
    if active and event.is_action_pressed("fire"):
        pending = true

func _physics_process(dt):
    if not active:
        pending = false
        return
    if Input.is_action_just_pressed("jump"):
        get_parent().report.record("jump",{"allowed":jump_requested() and is_on_floor(),"pose":pose()})
    var start := position
    super(dt)
    if pending:
        try_fire()
    if third_person:
        shoulder_clearance()
    var dist := Vector2(position.x-start.x,position.z-start.z).length()
    body.animate(dist,dt)
    if prone:
        body.crawl_pose(dist)
    elif crouched:
        body.bend_knees()
    visual.update_pose(dt)

func try_fire() -> bool:
    # The shared controller also polls held fire. Only consume a fresh press.
    if not pending or not active:
        return false
    pending = false
    presses += 1
    var info := {"press":presses, "source":body.actor_id, "model":model_id, "item":copies[slot].id,
        "view":3 if third_person else 1, "tick":Engine.get_physics_frames(), "drill":get_parent().drill_id}
    history.append(info)
    if reload_left > 0 or shot_left > 0 or ammo == 0:
        last = "Reloading" if reload_left > 0 else "Cooldown" if shot_left > 0 else "Empty  /  R to reload"
        info.rejected = last
        get_parent().report.record("rejected",info)
        if ammo==0 and reload_left<=0 and shot_left<=0:
            visual.dry_time = 0
            get_parent().report.audio.cue("dry")
        return false
    ammo -= 1
    copies[slot].mag = ammo
    shot_left = .23
    visual.cycle_time = 0
    shots += 1
    info.attack = body.actor_id+"-"+str(shots)
    var from := camera.global_position
    var hit := trace(from,from-camera.global_basis.z*55)
    var aim: Vector3 = hit.get("position",from-camera.global_basis.z*55)
    var eye := global_position+Vector3.UP*shot_height()
    hit = trace(eye,aim+(aim-eye).normalized()*.03)
    last = "Miss"
    if hit and hit.collider.has_meta("subject"):
        var subject = hit.collider.get_meta("subject")
        contacts += 1
        info.lane = subject.lane
        info.kind = subject.kind
        info.target_state = subject.state
        info.hp_before = subject.hp
        info.merge(subject.impact(hit.collider))
        info.event = info.attack+"-impact"
        info.distance = eye.distance_to(hit.position)
        if info.kill:
            kills += 1
        last = "%s  /  %s   %.2f HP dealt   %.2f left%s" % [info.lane+" "+info.victim.left(4),info.region,info.damage,info.remaining,"   KILL" if info.kill else ""]
    elif hit:
        last = "Surface hit"
        var course = get_parent().course
        info.lip = course!=null and hit.collider==course.lip
    info.result = last
    info.stance = "prone" if prone else "crouched" if crouched else "standing"
    info.ammo_before = ammo+1
    info.ammo_after = ammo
    info.aimed = visual.blend>.95
    info.locked = ammo==0
    info.origin = get_parent().report.point(eye)
    info.aim = get_parent().report.point(aim)
    get_parent().report.record("shot",info)
    fired.emit()
    return true

func trace(start: Vector3, end: Vector3) -> Dictionary:
    return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(start,end,1|8))

func shot_height() -> float:
    if prone:
        return .30
    return .86 if crouched else 1.43

func apply_pose(low: bool):
    if prone:
        prone = false
        movement_shape.shape = standing_shape
        model.transform = Transform3D.IDENTITY
        body.animate(0,0)
    crouched = low
    dash_left = 0
    movement_shape.shape.height = 1.40 if low else 1.75
    movement_shape.position.y = movement_shape.shape.height / 2
    body.set_low(low)
    set_view(third_person)

func can_rise(to_crouch := false) -> bool:
    # Reserve the visible head height plus 2 cm. Lift the bottom off the floor.
    var test := PhysicsShapeQueryParameters3D.new()
    var cap := CapsuleShape3D.new()
    cap.radius = standing_shape.radius
    cap.height = 1.40 if to_crouch else 1.89
    test.shape = cap
    test.transform = Transform3D(Basis.IDENTITY,global_position+Vector3.UP*(cap.height/2+.02))
    test.collision_mask = 1
    return get_world_3d().direct_space_state.intersect_shape(test,1).is_empty()

func pose() -> Dictionary:
    return {"prone":prone,"low":crouched,"view":3 if third_person else 1,"feet":position.y,
        "x":position.x,"z":position.z,"height":.54 if prone else movement_shape.shape.height,
        "eye":pivot.position.y,"camera_y":camera.global_position.y,
        "shot_y":shot_height(),"yaw":yaw,"ammo":ammo}

# A spring arm only sweeps backward. Keep its shoulder pivot out of nearby walls.
func shoulder_clearance():
    var base := global_position+Vector3.UP*pivot.position.y
    var offset := .24 if prone else .38
    var query := PhysicsRayQueryParameters3D.create(base,base+global_basis.x*(offset+.13),1)
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    pivot.position.x = maxf(0,base.distance_to(hit.position)-.13) if hit else offset

func free_to_move() -> bool:
    return is_on_floor() and not prone and not crouched and dash_left<=0

func accelerate(direction: Vector3, speed: float, delta: float):
    var horizontal := Vector2(velocity.x,velocity.z).move_toward(Vector2(direction.x,direction.z)*speed,delta*42)
    velocity.x = horizontal.x
    velocity.z = horizontal.y

func fast() -> bool:
    return super() and free_to_move()

func jump_requested() -> bool:
    return super() and free_to_move()

func request_pose(key: int):
    var before := pose()
    var flat := key==KEY_Z and not prone
    var low := key==KEY_C and not crouched
    var allowed := is_on_floor() and dash_left<=0 and (fits_flat(yaw) if flat else can_rise(low))
    if allowed:
        if flat:
            lie_down()
        else:
            apply_pose(low)
    last = ("Prone" if prone else "Crouched" if crouched else "Standing") if allowed else "Blocked   /   Check space, ground and dash"
    get_parent().report.record("posture",{"allowed":allowed,"before":before,"after":pose()})

# Pause forward travel at the two measurements so a held W cannot skip a prompt.
func guide_stop() -> bool:
    var lane = get_parent().lane
    return lane != null and lane.step in [4,5,15,17] and Input.is_action_pressed("move_forward")

func fits_flat(angle: float) -> bool:
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = crawl_box
    query.collision_mask = 1
    query.transform = Transform3D(Basis(Vector3.UP,angle),global_position+Vector3.UP*.28)
    return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func lie_down():
    apply_pose(false)
    prone = true
    movement_shape.shape = crawl_box
    movement_shape.position.y = .27
    model.rotation.x = -PI/2
    model.position = Vector3(0,.265,.94)
    body.crawl_pose(0)
    set_view(third_person)

func set_view(third: bool) -> void:
    super(third)
    # Leave space to read a close low warning from the prone body.
    if prone and not third:
        pivot.position.z = -.18
    if body:
        show_body()
        weapon.visible = true
        var mount: Node3D = self if third else camera
        if weapon.get_parent()!=mount:
            weapon.reparent(mount,false)
        weapon.transform = Transform3D(Basis.IDENTITY,Vector3(.27,-.26,-.58))

func show_body():
    for zone in body.parts.values():
        zone.get_child(1).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if third_person else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
