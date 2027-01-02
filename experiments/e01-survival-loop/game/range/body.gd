extends Node3D
var lane := ""
# +Z faces the firing line. Positive local X is the subject's left.
var parts := {}
var joints := {}
var actor_id := Crypto.new().generate_random_bytes(16).hex_encode()
var kind := "trainer"
var hp := 100.0
var legs := {"left":0.0, "right":0.0}
var state := "quiet"
var memory := Vector3.ZERO
var age := 0.0
var evidence := 0.0
var cue := "none"
var phase := 0.0
var blink := 0.0
var last_part: MeshInstance3D
var badge: Label3D
var stride := 0.0
var detour := Vector3.ZERO
var has_route := false
var retry := 0.0
var plans := 0
var strike_id := ""
var warning_position := Vector3.ZERO
var expects_low := false
var low_swing := false
const LOW_WARNING := 1.15
var swings := 0
var fall := 0.0
var seen_part := ""

func joint(key: String, pos: Vector3):
    var pivot := Node3D.new()
    add_child(pivot)
    pivot.position = pos
    joints[key] = pivot

func part(key: String, parent: String, pos: Vector3, size: Vector3, factor: float, tint: Color):
    var zone := StaticBody3D.new()
    joints[parent].add_child(zone)
    zone.position = pos
    zone.collision_layer = 16 if kind == "player" else 8
    zone.collision_mask = 0
    zone.set_meta("part", key)
    zone.set_meta("subject", self)
    zone.set_meta("factor", factor)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    zone.add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = .5
    mesh.height = 1
    mesh.radial_segments = 20
    mesh.rings = 12
    visual.mesh = mesh
    visual.scale = size * Vector3(1.03,1.13,1.04)
    if key in ["chest","abdomen","pelvis"] or key.ends_with("shin") or key.ends_with("thigh") or key.ends_with("arm"):
        var segment := CylinderMesh.new()
        segment.top_radius = .43 if key == "pelvis" else .505
        segment.bottom_radius = .51 if key == "pelvis" else .425
        segment.height = 1.0
        segment.radial_segments = 24
        visual.mesh = segment
        visual.scale = size * Vector3(1,1.04,1)
    visual.position = Vector3.ZERO
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.emission = Color("#fff58d")
    visual.material_override = material
    zone.add_child(visual)
    if kind=="trainer" and key in ["chest","head","abdomen"]:
        var ring := MeshInstance3D.new()
        var bull := CylinderMesh.new()
        bull.height = .008
        bull.top_radius = .094 if key=="chest" else .041
        bull.bottom_radius = bull.top_radius
        ring.mesh = bull
        ring.rotation.x = PI/2
        ring.position.z = size.z*.52
        var ink := StandardMaterial3D.new()
        ink.albedo_color = Color("#c14b1c") if key!="abdomen" else Color("#343433")
        ring.material_override = ink
        zone.add_child(ring)
        if key=="chest":
            var dot := ring.duplicate()
            dot.scale = Vector3(.55,1,.55)
            dot.position.z += .006
            dot.material_override = ink.duplicate()
            dot.material_override.albedo_color = Color("#fbe4ba")
            zone.add_child(dot)
    parts[key] = zone

func build(role: String):
    kind = role
    var suit := Color("#d9b98c") if role == "trainer" else Color("#e36c47") if role == "infected" else Color("#518ac2")
    var trim := suit.darkened(0.22)
    joint("core",Vector3.ZERO)
    part("head","core",Vector3(0,1.735,0),Vector3(.28,.30,.29),4,suit.lightened(.09))
    part("neck","core",Vector3(0,1.545,0),Vector3(.16,.074,.17),2,trim)
    part("chest","core",Vector3(0,1.38,0),Vector3(.43,.25,.33),1,suit)
    part("abdomen","core",Vector3(0,1.15,0),Vector3(.39,.20,.295),1,trim)
    part("pelvis","core",Vector3(0,.965,0),Vector3(.41,.16,.30),.9,suit)
    for side in ["left","right"]:
        var sign_x := 1 if side == "left" else -1
        var arm: String = side+" arm"
        var leg: String = side+" leg"
        joint(arm,Vector3(sign_x*.31,1.44,0))
        joint(leg,Vector3(sign_x*.11,.88,0))
        part(side+" shoulder",arm,Vector3.ZERO,Vector3(.17,.15,.19),.65,trim)
        part(side+" upper arm",arm,Vector3(0,-.18,0),Vector3(.15,.20,.17),.65,suit)
        part(side+" forearm",arm,Vector3(0,-.40,.035),Vector3(.14,.23,.15),.65,trim)
        part(side+" hand",arm,Vector3(0,-.60,.09),Vector3(.13,.16,.14),.65,suit)
        part(side+" thigh",leg,Vector3(0,-.19,0),Vector3(.19,.37,.23),.65,trim)
        part(side+" shin",leg,Vector3(0,-.565,0),Vector3(.16,.37,.2),.65,suit)
        part(side+" foot",leg,Vector3(0,-.815,.055),Vector3(.175,.12,.30),.65,trim)
    if role != "player":
        badge = Label3D.new()
        add_child(badge)
        badge.position.y = 2.18
        badge.font_size = 34
        badge.pixel_size = .0038
        badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        badge.outline_size = 8

func overlay(enabled: bool):
    for key in parts:
        var zone = parts[key]
        var box = zone.get_node_or_null("Overlay")
        if enabled and not box:
            box = MeshInstance3D.new()
            box.name = "Overlay"
            box.mesh = BoxMesh.new()
            box.mesh.size = zone.get_child(0).shape.size
            var mat := StandardMaterial3D.new()
            mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
            mat.albedo_color = Color("#58c7ff66" if key.begins_with("left") else "#ff954e66" if key.begins_with("right") else "#a0ffbf55")
            box.material_override = mat
            zone.add_child(box)
        if box:
            box.visible = enabled

func speed() -> float:
    return 1.755 if maxf(legs.left,legs.right) >= 25 else 2.7

func animate(distance: float, dt: float):
    stride += distance * 4
    var wave := sin(stride)*.42 if distance > .0001 else 0.0
    joints["left leg"].rotation.x = wave
    joints["right leg"].rotation.x = -wave
    joints["left arm"].rotation.x = -wave
    joints["right arm"].rotation.x = -2.45 if state == "windup" else -1.32 if state == "swing" else wave
    if low_swing:
        bend_knees()
        var stroke := clampf(1-phase/.23,0,1)
        joints["right arm"].rotation.x = -1.85 if state=="windup" else -.48
        joints["right arm"].rotation.y = -.5 if state=="windup" else lerpf(-.5,.5,stroke)
    if last_part:
        blink -= dt
        if blink <= 0:
            last_part.material_override.emission_enabled = false
            last_part = null
    if badge:
        badge.text = (lane if kind == "trainer" else "LOW" if low_swing else state.to_upper())+"  "+actor_id.left(4)+"  ·  "+str(snappedf(hp,.01))+" HP"
        badge.modulate = Color("#ffac64") if state in ["alert","windup","swing"] else Color.WHITE

func impact(zone: StaticBody3D) -> Dictionary:
    var region: String = zone.get_meta("part")
    var raw := 25.0 * float(zone.get_meta("factor"))
    var applied := minf(hp,raw)
    hp -= applied
    if region.get_slice(" ",1) in ["shin","foot","thigh"]:
        legs[region.get_slice(" ",0)] += applied
    if last_part:
        last_part.material_override.emission_enabled = false
    last_part = zone.get_child(1)
    last_part.material_override.emission_enabled = true
    blink = .18
    var lethal := hp == 0 and applied > 0 and kind == "infected"
    if lethal:
        low_swing = false
        expects_low = false
        state = "down"
        phase = 0
        fall = 0
        for p in parts.values():
            p.collision_layer = 0
    return {"region":region,"victim":actor_id,"scaled":raw,"damage":applied,"remaining":hp,"kill":lethal}

func blocked(start: Vector3, end: Vector3) -> bool:
    return not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(start,end,1)).is_empty()

func hear(at: Vector3, radius: float, reason: String) -> bool:
    if kind != "infected" or hp <= 0:
        return false
    if blocked(position+Vector3.UP,at+Vector3.UP):
        radius *= .68
    if position.distance_to(at) > radius:
        return false
    remember(at,reason)
    return true

func remember(at: Vector3, reason: String):
    memory = Vector3(at.x,0,at.z)
    age = 0
    cue = reason
    if state not in ["windup","swing","recovery"]:
        state = "alert"

func visible_part(player) -> String:
    var eye := position+Vector3.UP*1.7
    for key in player.body.parts:
        if not blocked(eye,player.body.parts[key].global_position):
            return key
    return ""

# Three rays reserve lateral clearance along the route, including the doorway.
func clear_path(a: Vector3, b: Vector3) -> bool:
    var side := (b-a).normalized().cross(Vector3.UP)*.36
    for offset in [Vector3.ZERO,side,-side]:
        if blocked(a+Vector3.UP+offset,b+Vector3.UP+offset):
            return false
    return true

func plan():
    plans += 1
    retry = .26
    has_route = false
    if clear_path(position,memory):
        detour = memory
        has_route = true
    else:
        var best := INF
        var corners := []
        if get_parent().drill in [8,9] and (position.z-1)*(memory.z-1)<0:
            if get_parent().course.gate.position.y>3:
                corners.append(Vector3(0,0,1.85 if position.z<1 else .15))
                corners.append(Vector3(0,0,.15 if position.z<1 else 1.85))
        else:
            for x in [-6.25,-1.75,1.75,6.25]:
                corners.append(Vector3(x,0,-4.95 if position.z < -4.3 else -3.05))
            if get_parent().drill==0:
                for x in [-1.35,1.35]:
                    corners.append(Vector3(x,0,-1.3 if position.z<-.45 else .4))
        for corner in corners:
            var cost: float = position.distance_to(corner)+corner.distance_to(memory)
            if position.distance_to(corner)>.2 and cost<best and clear_path(position,corner):
                best = cost
                detour = corner
                has_route = true
    var logbook = get_parent().report
    logbook.record("route",{"id":actor_id,"goal":logbook.point(memory),"at":logbook.point(position),
        "via":logbook.point(detour) if has_route else null,"plan":plans})

func pursue(dt: float):
    if retry<=0:
        plan()
    if not has_route or position.distance_to(detour)<.05:
        return
    var direction := (detour-position).normalized()
    rotation.y = atan2(direction.x,direction.z)
    var next := position.move_toward(detour,dt*minf(speed(),1.5 if state=="search" else 3.0))
    for other in get_parent().subjects:
        if other!=self and other.hp>0 and next.distance_to(other.position)<.69 and next.distance_to(other.position)<position.distance_to(other.position):
            return
    if clear_path(position,next+direction*.36):
        position = next

func recover():
    if low_swing:
        set_low(false)
        joints["right arm"].rotation.y = 0
    low_swing = false
    state = "recovery"
    phase = 1.5

func step(player, dt: float):
    if hp <= 0:
        fall = minf(fall+dt/.55,1)
        rotation.x = -PI/2*smoothstep(0,1,fall)
        position.y = .19*fall
        badge.visible = false
        return
    retry -= dt
    var start := position
    var delta_pos: Vector3 = player.position-position
    delta_pos.y = 0
    var dist := delta_pos.length()
    var sees := dist <= 18 and (dist < 1.25 or basis.z.dot(delta_pos.normalized()) >= .5)
    seen_part = visible_part(player) if sees else ""
    if seen_part.is_empty() or not player.prone or dist>1.65:
        expects_low = false
    if not seen_part.is_empty():
        evidence = minf(1,evidence+dt*2.3)
        if evidence >= 1 or state not in ["quiet","suspicious"]:
            remember(player.position,"sight")
        else:
            state = "suspicious"
    else:
        evidence = maxf(0,evidence-dt)
        if state == "suspicious" and evidence == 0:
            state = "quiet"
    age += dt
    phase -= dt
    if state == "windup":
        if phase <= 0:
            state = "swing"
            phase = .23
    elif state == "swing":
        # Sweep a short contact ray through the anatomical player rig once.
        var hand := position+Vector3.UP*(.265 if low_swing else 1.36)
        var arc := .38 if low_swing else .72
        var reach := hand+basis.z.rotated(Vector3.UP,lerpf(-arc,arc,clampf(1-phase/.23,0,1)))*1.65
        var strike := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(hand,reach,1|16))
        if strike and strike.collider.has_meta("part"):
            player.get_parent().wound(self,strike.collider.get_meta("part"))
            recover()
        elif phase <= 0:
            var offset: Vector3 = player.position-warning_position
            # Only the next visible, close follow-up can change height.
            expects_low = get_parent().drill in [8,9] and player.prone and not seen_part.is_empty() and dist<=1.65
            get_parent().report.record("evaded",{"strike":strike_id,"source":actor_id,"low":low_swing,"prone":player.prone,"moved":Vector2(offset.x,offset.z).length()})
            recover()
    elif state == "recovery":
        if phase <= 0:
            state = "alert"
    elif state in ["alert","search"]:
        if age > .45:
            state = "search"
        var gap := memory-position
        if age >= 22 or (state == "search" and gap.length()<.3 and phase <= 0 and cue=="scan"):
            state = "quiet"
            cue = "none"
            evidence = 0
        elif state == "alert" and gap.length()<.3 and cue != "sight":
            pass
        elif state == "search" and gap.length()<.3:
            if cue != "scan":
                cue = "scan"
                phase = 3.2
            rotate_y(dt*1.8)
        else:
            rotation.y = atan2(gap.x,gap.z)
            if state == "alert" and gap.length() < 1.22 and cue == "sight" and not seen_part.is_empty():
                low_swing = expects_low and player.prone
                expects_low = false
                if low_swing:
                    set_low(true)
                warning_position = player.position
                swings += 1
                strike_id = actor_id+"-"+str(swings)
                get_parent().report.record("windup",{"strike":strike_id,"source":actor_id,"target":player.body.actor_id,"low":low_swing,"prone":player.prone})
                get_parent().report.audio.cue("warning")
                state = "windup"
                phase = LOW_WARNING if low_swing else .65
            else:
                pursue(dt)
    animate(position.distance_to(start),dt)

# Fold the two leg segments while keeping the feet at the floor.
func bend_knees():
    for side in ["left","right"]:
        joints[side+" leg"].rotation.x = 0
        parts[side+" thigh"].rotation.x = -1.22
        parts[side+" shin"].rotation.x = 1.22
        parts[side+" thigh"].position = Vector3(0,-.065,.179)
        parts[side+" shin"].position = Vector3(0,-.195,.179)

func set_low(low: bool):
    var drop := .50 if low else 0.0
    joints.core.position.y = -drop
    for side in ["left","right"]:
        joints[side+" arm"].position.y = 1.44-drop
        joints[side+" leg"].position.y = .88-drop
        parts[side+" foot"].position.y = -.815+drop
        if not low:
            parts[side+" thigh"].rotation.x = 0
            parts[side+" shin"].rotation.x = 0
            parts[side+" thigh"].position = Vector3(0,-.19,0)
            parts[side+" shin"].position = Vector3(0,-.565,0)
    if low:
        bend_knees()

func crawl_pose(distance: float):
    var stroke := sin(stride)*.12 if distance>.0001 else 0.0
    for side in ["left","right"]:
        var sign_x := 1 if side == "left" else -1
        joints[side+" leg"].rotation.x = sign_x*stroke
        joints[side+" arm"].rotation.x = -.12+sign_x*stroke
