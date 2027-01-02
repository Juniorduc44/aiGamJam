extends Node
# Visual-only adapter. Positions for the imported assemblies use the original
# Blender controls converted to the exported node axes.
var p
var upper: Node3D
var trigger: Node3D
var magazine: Node3D
var sight: MeshInstance3D
var home := {}
var aiming := false
var blend := 0.0
var cycle_time := 1.0
var dry_time := 1.0
var release_time := 1.0
var seated := false
var glove := Node3D.new()
var compact := false
var locked := false
var travel := 0.0

func bind(owner_player, scene: Node3D):
    p = owner_player
    if scene:
        upper = scene.find_child("Slide assembly",true,false)
        trigger = scene.find_child("Trigger assembly",true,false)
        magazine = scene.find_child("Magazine assembly",true,false)
        sight = scene.find_child("Crown mark",true,false)
        compact = upper!=null and trigger!=null and magazine!=null and sight!=null
    else:
        upper = p.fallback_slide
    for part in [upper,trigger,magazine]:
        if part:
            home[part] = part.transform
    p.weapon.add_child(glove)
    glove.position = Vector3(-.07,-.06,.205) if compact else Vector3(-.065,-.10,.215)
    var cloth := Color("#25323b")
    pad(Vector3(.13,.17,.116),Vector3(.018,.017,.041),cloth)
    pad(Vector3(.047,.057,.134),Vector3(-.045,.045,.015),cloth.lightened(.16))
    for i in 3:
        pad(Vector3(.115,.042,.068),Vector3(.017,.031-i*.033,-.049),cloth.lightened(.1))
    pad(Vector3(.128,.143,.41),Vector3(.06,-.064,.214),Color("#345465"))
    glove.get_child(5).rotation.x = .37
    p.flash.position = Vector3(-.07,.13,-.16) if compact else Vector3(-.065,.063,-.13)

func pad(size: Vector3, offset: Vector3, color: Color):
    var node := MeshInstance3D.new()
    node.mesh = SphereMesh.new()
    node.scale = size
    node.position = offset
    node.material_override = StandardMaterial3D.new()
    node.material_override.albedo_color = color
    glove.add_child(node)

func clear_motion():
    cycle_time = 1
    dry_time = 1
    release_time = 1
    seated = false
    blend = 0
    p.flash.light_energy = 0
    if p.active:
        update_pose(0)

func update_pose(dt: float):
    var audio = p.get_parent().report.audio
    var old := cycle_time
    cycle_time += dt
    dry_time += dt
    release_time += dt
    if old<.052 and cycle_time>=.052:
        audio.cue("catch" if p.ammo==0 else "cycle")
    var loading: bool = p.reload_left>0
    var progress: float = 1-p.reload_left/1.35 if loading else 0.0
    if loading and progress>=.8 and not seated:
        audio.cue("seat")
        seated = true
    locked = p.ammo==0
    travel = smoothstep(0,.036,cycle_time)
    if not locked:
        travel *= 1-smoothstep(.04,.105,cycle_time)
        travel = maxf(travel,1-smoothstep(0,.075,release_time))
    if upper:
        upper.transform = home[upper]
        upper.position += (Vector3.LEFT*1.5 if compact else Vector3.BACK*.056)*travel
    if trigger:
        trigger.transform = home[trigger]
        trigger.rotate_object_local(Vector3.FORWARD,deg_to_rad(14)*(1-smoothstep(.035,.14,minf(cycle_time,dry_time))))
    if magazine:
        magazine.transform = home[magazine]
        magazine.position += Vector3(-1.16593,-4.29454,0)*smoothstep(.07,.35,progress)*(1-smoothstep(.51,.80,progress))
    var target := aiming and not loading
    blend = move_toward(blend,1 if target else 0,dt*6)
    var weight := smoothstep(0,1,blend)
    var kick := smoothstep(0,.025,cycle_time)*(1-smoothstep(.025,.21,cycle_time))
    var tilt := sin(PI*progress)
    p.flash.light_energy = 1.65 if cycle_time<.048 else 0.0
    glove.visible = not p.third_person
    p.camera.fov = lerpf(75 if p.third_person else 82,58 if p.third_person else 54,weight)
    var basis := Basis(Vector3.UP,.68*tilt)*Basis(Vector3.RIGHT,.10*kick+.08*tilt)*Basis(Vector3.FORWARD,.44*tilt)
    var arm = p.body.joints["right arm"]
    arm.rotation = Vector3(-PI+.12 if p.prone else -1.52-p.pitch,-.19 if not p.prone else 0,0)
    if p.third_person:
        var hand: Vector3 = p.body.parts["right hand"].global_position
        var axes: Basis = p.pivot.global_basis*basis
        p.weapon.global_basis = axes.scaled(Vector3.ONE*.58)
        p.weapon.global_position = hand-axes*glove.position*.58
    else:
        var aligned := Vector3(.07028,-.15664,-.79) if compact else Vector3(.065,-.119,-.78)
        var at := Vector3(.27,-.26,-.58).lerp(aligned,weight)
        p.weapon.transform = Transform3D(basis,at+Vector3(-.18*tilt,.17*tilt,.04*kick-.34*tilt))
