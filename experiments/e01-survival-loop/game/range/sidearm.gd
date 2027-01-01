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
var pending := false
var art := "PROXY"
var slide: Node3D
var slide_home := Vector3.ZERO

func _ready():
    super()
    for i in 2:
        copies.append({"id":(model_id + Crypto.new().generate_random_bytes(32).hex_encode()).sha256_text(),"mag":12})
    for child in model.get_children():
        child.hide()
    body = preload("res://range/body.gd").new()
    model.add_child(body)
    body.rotation.y = PI
    body.build("player")
    var path := OS.get_environment("AVIGORA_GLB")
    if not path.is_empty():
        art = "LOAD FAILED / PROXY"
        if FileAccess.file_exists(path) and path.get_extension().to_lower() == "glb":
            load_visual(path)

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
    mount.position = Vector3(-.055,.04,0)
    slide = scene.find_child("*Slide*",true,false) as Node3D
    if slide:
        slide_home = slide.position
    art = "LOCAL GLB / %d meshes" % count

func swap():
    if reload_left > 0:
        reload_left = 0
    copies[slot].mag = ammo
    slot = 1-slot
    ammo = copies[slot].mag
    last = "Pistol "+str(slot+1)+"  /  "+copies[slot].id.left(8)
    pending = false

func begin_reload() -> bool:
    if not super():
        return false
    reload_left = 1.35
    last = "Reloading"
    return true

func finish_reload():
    var before := ammo
    super()
    copies[slot].mag = ammo
    last = "Loaded %d rounds" % (ammo-before)

func _unhandled_input(event):
    super(event)
    if active and event.is_action_pressed("fire"):
        pending = true

func _physics_process(dt):
    if not active:
        pending = false
        return
    var start := position
    super(dt)
    if pending:
        try_fire()
    var dist := Vector2(position.x-start.x,position.z-start.z).length()
    body.animate(dist,dt)
    if not third_person:
        camera.fov = 54 if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) else 82
    if slide:
        slide.position = slide_home - Vector3.RIGHT*.03/slide.get_parent_node_3d().global_transform.basis.x.length() if shot_left > .15 or ammo == 0 else slide_home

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
        return false
    ammo -= 1
    copies[slot].mag = ammo
    shot_left = .23
    shots += 1
    info.attack = body.actor_id+"-"+str(shots)
    var from := camera.global_position
    var hit := trace(from,from-camera.global_basis.z*55)
    var aim: Vector3 = hit.get("position",from-camera.global_basis.z*55)
    var eye := global_position+Vector3.UP*1.43
    hit = trace(eye,aim+(aim-eye).normalized()*.03)
    last = "Miss"
    if hit and hit.collider.has_meta("subject"):
        var subject = hit.collider.get_meta("subject")
        contacts += 1
        info.merge(subject.impact(hit.collider))
        info.event = info.attack+"-impact"
        info.distance = eye.distance_to(hit.position)
        if info.kill:
            kills += 1
        last = "%s  /  %s   %.2f HP dealt   %.2f left%s" % [info.victim.left(4),info.region,info.damage,info.remaining,"   KILL" if info.kill else ""]
    elif hit:
        last = "Surface hit"
    info.result = last
    fired.emit()
    return true

func trace(start: Vector3, end: Vector3) -> Dictionary:
    return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(start,end,1|8))
