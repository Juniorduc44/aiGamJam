extends CharacterBody3D

const Senses = preload("res://scripts/senses.gd")
var regions := {}
var shadows: Array[Vector3] = []
var sun_frame := -1
var daylight := false
var sunlit := false
var crawling := false

func region(label: String, node: Node3D, size: Vector3):
    regions[label] = {"node":node,"bounds":AABB(-size*.5,size)}

# Share the same projected footprints across observers during a physics tick.
func sample_sun():
    var tick := Engine.get_physics_frames()
    if sun_frame == tick:
        return
    sun_frame = tick
    shadows.clear()
    sunlit = false
    var light = get_parent().sunlight
    daylight = light.is_visible_in_tree() and light.light_energy > 0 and light.global_basis.z.y > 0
    if not daylight:
        return
    var space = get_world_3d().direct_space_state
    var sunward: Vector3 = light.global_basis.z
    for box in regions.values():
        var point: Vector3 = box.node.global_position
        if not Senses.ray(space,point,point+sunward*100).is_empty():
            continue
        sunlit = true
        if light.shadow_enabled and light.shadow_opacity > 0:
            var hit = Senses.ray(space,point,point-sunward*100)
            if hit and hit.normal.y > .5:
                shadows.append(hit.position+hit.normal*.015)

signal fired
signal changed
signal defeated

var last_contact := false
var health := 100
var ammo := 12
var reserve := 72
var kills := 0
var third_person := false
var active := false
var reload_left := 0.0
var shot_left := 0.0
var dash_left := 0.0
var dash_cooldown := 0.0
var last_hit := 0.0
var yaw := 0.0
var pitch := -0.04
var mouse_sensitivity := 0.0024
var pivot: Node3D
var camera: Camera3D
var arm: SpringArm3D
var model: Node3D
var weapon: Node3D
var flash: OmniLight3D
var prone := false
var crouched := false
var movement_shape: CollisionShape3D
var dash_direction := Vector3.ZERO

func _ready() -> void:
    collision_layer = 2
    collision_mask = 1 | 4
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    movement_shape = shape
    capsule.radius = 0.33
    capsule.height = 1.75
    shape.shape = capsule
    shape.position.y = 0.875
    add_child(shape)
    model = Node3D.new()
    add_child(model)
    _box(model, Vector3(0.48, 0.76, 0.34), Vector3(0, 1.04, 0), Color("#496a78"))
    _box(model, Vector3(0.34, 0.34, 0.34), Vector3(0, 1.57, 0), Color("#d9b698"))
    _box(model, Vector3(0.38, 0.14, 0.42), Vector3(0, 1.76, 0), Color("#283842"))
    _box(model, Vector3(0.18, 0.55, 0.19), Vector3(-0.15, 0.28, 0), Color("#293943"))
    _box(model, Vector3(0.18, 0.55, 0.19), Vector3(0.15, 0.28, 0), Color("#293943"))
    _box(model, Vector3(0.13, 0.65, 0.19), Vector3(-0.32, 1.05, -0.1), Color("#496a78"))
    _box(model, Vector3(0.13, 0.65, 0.19), Vector3(0.32, 1.05, -0.1), Color("#496a78"))
    var labels := ["chest","head","helmet","left leg","right leg","left arm","right arm"]
    for part in model.get_children():
        region(labels[part.get_index()],part,part.mesh.size)
    pivot = Node3D.new()
    pivot.position.y = 1.53
    add_child(pivot)
    arm = SpringArm3D.new()
    arm.collision_mask = 1
    arm.margin = 0.12
    arm.add_excluded_object(get_rid())
    pivot.add_child(arm)
    camera = Camera3D.new()
    camera.fov = 78.0
    camera.near = 0.04
    arm.add_child(camera)
    camera.current = true
    weapon = Node3D.new()
    camera.add_child(weapon)
    weapon.position = Vector3(0.27, -0.26, -0.58)
    _box(weapon, Vector3(0.15, 0.18, 0.44), Vector3.ZERO, Color("#283741"))
    _box(weapon, Vector3(0.08, 0.07, 0.22), Vector3(0, 0.025, -0.29), Color("#92a7ac"))
    _box(weapon, Vector3(0.10, 0.08, 0.09), Vector3(0, 0.11, -0.13), Color("#dfac56"))
    flash = OmniLight3D.new()
    flash.position = Vector3(0, 0, -0.45)
    flash.light_color = Color("#ffc96a")
    flash.omni_range = 4.0
    flash.light_energy = 0
    weapon.add_child(flash)
    set_view(false)

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
    var instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    instance.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.8
    instance.material_override = mat
    instance.position = pos
    parent.add_child(instance)

func set_view(third: bool) -> void:
    third_person = third
    if is_instance_valid(arm):
        arm.spring_length = 3.5 if third else 0.0
        pivot.position = Vector3(0.38 if third else 0, 1.88 if third else 1.53, 0)
        if prone:
            pivot.position = Vector3(.24,.53,0) if third else Vector3(0,.36,-.72)
        elif crouched:
            pivot.position.y = 1.13 if third else .96
        for part in model.get_children():
            if part is MeshInstance3D:
                part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if third else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
        weapon.visible = not third
        camera.fov = 75.0 if third else 82.0
    changed.emit()

func reset_player() -> void:
    crawling = false
    sun_frame = -1
    health = 100
    ammo = 12
    reserve = 72
    kills = 0
    reload_left = 0
    shot_left = 0
    dash_left = 0
    dash_cooldown = 0
    last_hit = 0
    velocity = Vector3.ZERO
    global_position = Vector3(0, 0.08, 8)
    yaw = 0
    pitch = -0.04
    rotation.y = yaw
    pivot.rotation.x = pitch
    set_view(third_person)
    changed.emit()

func _unhandled_input(event: InputEvent) -> void:
    if not active:
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        yaw -= event.relative.x * mouse_sensitivity
        pitch = clampf(pitch - event.relative.y * mouse_sensitivity, -1.25, 1.15)
        rotation.y = yaw
        pivot.rotation.x = pitch
    if event.is_action_pressed("switch_view"):
        set_view(not third_person)
    if event.is_action_pressed("reload"):
        begin_reload()
    if event.is_action_pressed("dash") and dash_cooldown <= 0:
        dash_left = 0.17
        dash_cooldown = 3.0
        var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
        dash_direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
        if dash_direction.length_squared() < 0.1:
            dash_direction = -transform.basis.z

func _physics_process(delta: float) -> void:
    if not active:
        return
    shot_left = maxf(0, shot_left - delta)
    last_hit = maxf(0, last_hit - delta)
    dash_cooldown = maxf(0, dash_cooldown - delta)
    dash_left = maxf(0, dash_left - delta)
    flash.light_energy = 1.5 if shot_left > 0.18 else 0.0
    weapon.position.z = -0.58 + maxf(0.0, shot_left - 0.17) * 0.38
    if reload_left > 0:
        reload_left -= delta
        if reload_left <= 0:
            finish_reload()
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    var speed := 8.0 if fast() else 5.3
    if prone:
        speed = 1.45
    elif crouched:
        speed = 2.4
    elif dash_left > 0:
        direction = dash_direction
        speed = 18.0
    if guide_stop():
        speed = 0
    accelerate(direction,speed,delta)
    if not is_on_floor():
        velocity.y -= 19.0 * delta
    elif jump_requested():
        velocity.y = 5.7
    else:
        velocity.y = -0.15
    move_and_slide()
    crawling = prone and Vector2(get_position_delta().x,get_position_delta().z).length() > .0001
    if Input.is_action_pressed("fire") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        try_fire()

func accelerate(direction: Vector3, speed: float, delta: float):
    velocity.x = move_toward(velocity.x, direction.x * speed, delta * 42.0)
    velocity.z = move_toward(velocity.z, direction.z * speed, delta * 42.0)

func fast() -> bool:
    return Input.is_action_pressed("sprint")

func jump_requested() -> bool:
    return not prone and not crouched and Input.is_action_just_pressed("jump")

func guide_stop() -> bool:
    return false

func begin_reload() -> bool:
    if reload_left > 0 or ammo >= 12 or reserve <= 0:
        return false
    reload_left = 1.15
    changed.emit()
    return true

func finish_reload() -> void:
    var loaded := mini(12 - ammo, reserve)
    ammo += loaded
    reserve -= loaded
    reload_left = 0
    changed.emit()

func try_fire() -> bool:
    if not active or shot_left > 0 or reload_left > 0:
        return false
    if ammo <= 0:
        begin_reload()
        return false
    ammo -= 1
    shot_left = 0.24
    var origin := camera.global_position
    var dest := origin - camera.global_transform.basis.z * 75
    var space := get_world_3d().direct_space_state
    var ray := PhysicsRayQueryParameters3D.create(origin, dest, 1 | 4, [get_rid()])
    var hit := space.intersect_ray(ray)
    if not hit.is_empty():
        dest = hit.position
    # Shoulder view cannot shoot through cover between the avatar and the target.
    var eye := global_position + Vector3(0, 1.43, 0)
    var aim_direction := (dest - eye).normalized()
    ray = PhysicsRayQueryParameters3D.create(eye, dest + aim_direction * 0.08, 1 | 4, [get_rid()])
    hit = space.intersect_ray(ray)
    last_contact = false
    if not hit.is_empty() and hit.collider.has_method("hurt"):
        last_contact = hit.collider.alive
        if hit.collider.hurt(34):
            kills += 1
    fired.emit()
    changed.emit()
    return true

func damage(amount: int) -> void:
    if not active or last_hit > 0:
        return
    last_hit = 0.48
    health = maxi(0, health - amount)
    changed.emit()
    if health == 0:
        active = false
        defeated.emit()

func supply(amount: int, heal: int) -> void:
    reserve += amount
    health = mini(100, health + heal)
    changed.emit()
