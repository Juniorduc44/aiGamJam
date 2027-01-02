extends CharacterBody3D

var target: CharacterBody3D
var hp := 68
var senses := preload("res://scripts/senses.gd").new()
var attack_timer := 0.0
var alive := true
var running := true
var body_mat: StandardMaterial3D
var flash_left := 0.0
var original_color := Color("#a65e4a")

func _ready() -> void:
    collision_layer = 4
    collision_mask = 1 | 2 | 4
    var shape := CollisionShape3D.new()
    var cap := CapsuleShape3D.new()
    cap.radius = 0.34
    cap.height = 1.63
    shape.shape = cap
    shape.position.y = 0.815
    add_child(shape)
    body_mat = StandardMaterial3D.new()
    body_mat.albedo_color = original_color
    _part(Vector3(0.54, 0.72, 0.38), Vector3(0, 1.05, 0), body_mat)
    _part(Vector3(0.35, 0.35, 0.34), Vector3(0, 1.57, 0), _material(Color("#b8c6a4")))
    _part(Vector3(0.18, 0.66, 0.2), Vector3(-0.15, 0.32, 0), _material(Color("#414e42")))
    _part(Vector3(0.18, 0.66, 0.2), Vector3(0.15, 0.32, 0), _material(Color("#414e42")))
    _part(Vector3(0.14, 0.58, 0.14), Vector3(-0.34, 1.0, -0.14), body_mat)
    _part(Vector3(0.14, 0.58, 0.14), Vector3(0.34, 1.0, -0.14), body_mat)
    var eyes := _material(Color("#ffcc6a"))
    eyes.emission_enabled = true
    eyes.emission = Color("#ff832f")
    _part(Vector3(0.07, 0.05, 0.04), Vector3(-0.08, 1.6, -0.18), eyes)
    _part(Vector3(0.07, 0.05, 0.04), Vector3(0.08, 1.6, -0.18), eyes)

func _material(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    return m

func _part(size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> void:
    var m := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    m.mesh = box
    m.position = pos
    m.material_override = mat
    add_child(m)

func _physics_process(delta: float) -> void:
    if not alive or not running or not is_instance_valid(target):
        return
    flash_left = maxf(0, flash_left - delta)
    body_mat.albedo_color = Color("#ffe1ab") if flash_left > 0 else original_color
    attack_timer = maxf(0, attack_timer - delta)
    var old_state := senses.state
    senses.update(self,-global_basis.z,target,delta)
    if senses.state != old_state:
        var report = target.get_parent().report
        report.record("perception",{"id":str(get_instance_id()),"state":senses.state,"cue":senses.cue,"part":senses.seen_part,
            "awareness":senses.evidence,"memory":report.point(senses.memory)})
    var offset := senses.horizontal(senses.memory-global_position)
    var direction := offset.normalized()
    var gap := senses.horizontal(target.global_position-global_position).length()
    var attack := senses.can_attack(gap)
    if senses.cue == "scan":
        rotate_y(delta*1.8)
    elif senses.state != "quiet" and offset.length() > .01:
        rotation.y = atan2(-direction.x, -direction.z)
    if senses.state != "quiet" and not attack and offset.length() > .3 and (senses.seen_part.is_empty() or gap>.82):
        # Local obstacle avoidance: steering probe, not a general navigation mesh.
        var origin := global_position + Vector3.UP * 0.65
        var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 1.4, 1, [get_rid()])
        var space := get_world_3d().direct_space_state
        if not space.intersect_ray(query).is_empty():
            var left := direction.rotated(Vector3.UP, 1.15)
            query = PhysicsRayQueryParameters3D.create(origin, origin + left * 1.45, 1, [get_rid()])
            direction = left if space.intersect_ray(query).is_empty() else direction.rotated(Vector3.UP, -1.15)
        velocity.x = direction.x * senses.speed()
        velocity.z = direction.z * senses.speed()
    else:
        velocity.x = 0
        velocity.z = 0
        if attack and attack_timer <= 0:
            target.damage(12)
            attack_timer = 0.85
    velocity.y = -0.15 if is_on_floor() else velocity.y - 19.0 * delta
    move_and_slide()

func hurt(amount: int) -> bool:
    if not alive:
        return false
    hp -= amount
    flash_left = 0.13
    if hp <= 0:
        alive = false
        collision_layer = 0
        collision_mask = 0
        queue_free()
        return true
    return false
