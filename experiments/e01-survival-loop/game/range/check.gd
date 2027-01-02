extends SceneTree
var total := 0
var failures := 0
var bay
var p

func verify(condition: bool, label: String):
    total += 1
    if not condition:
        failures += 1
        printerr("FAIL ",label)

func _initialize():
    call_deferred("run")

func frames(n: int):
    for i in n:
        await physics_frame

func run():
    bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    p = bay.player
    await frames(5)
    if OS.get_environment("GLOCK_GLB") != "":
        verify(p.art.begins_with("LOCAL GLB"),"preview actually loaded")
        print(p.art)
    var dummy = bay.subjects[0]
    verify(p.body.parts.size()==19 and dummy.parts.size()==19,"region count")
    for angle in [0.0, PI]:
        dummy.rotation.y = angle
        await frames(2)
        for region in dummy.parts:
            var point: Vector3 = dummy.parts[region].global_position
            var hit = p.trace(Vector3(point.x,point.y,8),point)
            verify(hit and hit.collider == dummy.parts[region],region+" angle "+str(angle))
    p.pending = true
    verify(p.try_fire() and p.history.back().region=="chest" and dummy.hp==75,"reticle hit")
    verify(not p.try_fire() and p.ammo==11,"held trigger")
    p.pending = true
    verify(not p.try_fire() and p.shots==1,"cooldown")
    verify(p.begin_reload(),"reload starts")
    p.swap()
    verify(p.ammo==12 and p.reserve==72 and p.reload_left==0 and p.copies[0].id!=p.copies[1].id,"separate copies and cancel")
    p.swap()
    verify(p.ammo==11 and p.begin_reload(),"mag retained")
    await frames(85)
    verify(p.ammo==12 and p.reserve==71,"reload transfer")
    verify(not dummy.impact(dummy.parts.head).kill and dummy.hp==0,"practice no credit")
    bay.reset_drill(2)
    var mover = bay.subjects[0]
    await frames(20)
    verify(mover.position.x>0 and mover.joints["left leg"].rotation.x!=0,"walking pivot")
    bay.reset_drill(3)
    await frames(5)
    var a = bay.subjects[0]
    var b = bay.subjects[1]
    verify(a.actor_id!=b.actor_id and a.state=="quiet" and b.state=="quiet","independent quiet start")
    p.ammo = 0
    p.pending = true
    verify(not p.try_fire() and a.state=="quiet" and b.state=="quiet","dry click")
    p.ammo = 1
    p.pending = true
    verify(p.try_fire() and a.cue=="shot" and b.cue=="shot","one shot two listeners")
    var heard: Vector3 = b.memory
    p.position.x = 6
    await frames(33)
    verify(b.state=="search" and b.memory==heard,"hidden movement does not update memory")
    verify(not b.hear(Vector3(5,0,13.5),34,"shot"),"distant shot behind cover outside reduced hearing")
    verify(not a.hear(Vector3(-3,0,13),7,"steps"),"distant walking stays quiet")
    var leg = a.parts["left shin"]
    verify(a.impact(leg).damage==16.25 and a.speed()==2.7,"first leg")
    a.impact(a.parts["right shin"])
    verify(a.speed()==2.7,"no cross-side threshold")
    a.impact(leg)
    verify(is_equal_approx(a.speed(),1.755),"same-side impairment")
    var lethal = a.impact(a.parts.head)
    verify(lethal.kill and lethal.damage==51.25 and not a.impact(leg).kill,"cap and single kill")
    bay.reset_drill(3)
    a = bay.subjects[0]
    a.position = Vector3(0,0,7)
    await frames(35)
    verify(a.state=="windup","sight buildup")
    await frames(65)
    verify(p.health==85 and bay.impacts.size()==1 and bay.impacts[0].victim==p.body.actor_id,"one contact per strike")
    bay.reset_drill(3)
    a = bay.subjects[0]
    a.position = Vector3(0,0,7)
    await frames(35)
    p.position.x = 3
    await frames(60)
    verify(p.health==100 and a.state=="recovery","evade telegraphed strike")
    bay.reset_drill(3)
    a = bay.subjects[0]
    a.position = Vector3(0,0,3)
    await frames(3)
    p.pitch = .041
    p.pivot.rotation.x = p.pitch
    p.shot_left = 0
    p.ammo = 1
    p.pending = true
    verify(p.try_fire() and p.kills==1 and p.history.back().victim==a.actor_id and p.history.back().kill,"shot to kill linkage")
    bay.reset_drill(3)
    b = bay.subjects[1]
    bay.noise(p.position,34,"shot")
    await frames(440)
    verify(b.position.z > -4,"listener routes around divider")
    bay.reset_drill(3)
    a = bay.subjects[0]
    a.remember(a.position,"shot")
    await frames(240)
    verify(a.state=="quiet","search ends without new evidence")
    bay.reset_drill(4)
    await frames(10)
    var feet: float = p.position.y
    bay.lane.toggle(true)
    verify(p.crouched and p.position.y==feet and p.pivot.position.y<1 and p.shot_height()<1,"crouch in place")
    p.position.z=3
    await frames(3)
    var before = p.pose()
    bay.lane.toggle(true)
    verify(before==p.pose() and p.crouched,"blocked rise unchanged")
    p.set_view(true)
    verify(p.pivot.position.y<1.5 and p.crouched,"camera preserves crouch")
    bay.lane.roof.position.y=2.15
    await frames(3)
    verify(not p.can_rise(),"1.90 m below clearance margin")
    bay.lane.roof.position.y=2.18
    await frames(3)
    verify(p.can_rise(),"1.93 m clears head")
    bay.reset_drill(1)
    await frames(3)
    verify(not p.crouched and bay.lane==null and p.movement_shape.shape.height==1.75,"leave drill clean")
    bay.reset_drill(5)
    await frames(5)
    var crawl = bay.crawl
    crawl.request(KEY_Z)
    verify(p.prone and p.shot_height()==.30 and p.movement_shape.shape.size.z>2,"prone footprint")
    crawl.request(KEY_C)
    verify(p.crouched and not p.prone,"flat to crouch")
    crawl.request(KEY_Z)
    verify(p.prone and not p.crouched,"crouch to flat")
    p.position = Vector3(.93,.001,3)
    await frames(4)
    verify(not p.fits_flat(PI/2),"wall blocks turning legs")
    var motion := InputEventMouseMotion.new()
    motion.relative.x = PI/2/p.mouse_sensitivity
    p._unhandled_input(motion)
    verify(absf(p.yaw)<.01,"wall-safe heading")
    before = p.pose()
    crawl.request(KEY_C)
    crawl.request(KEY_Z)
    verify(p.pose()==before and p.prone,"roof denies both rises")
    p.position.z = -1
    crawl.request(KEY_Z)
    verify(not p.prone and not p.crouched and p.pivot.position.y>1.5,"open rise")
    bay.reset_drill(1)
    verify(bay.crawl==null and p.model.transform==Transform3D.IDENTITY,"clean crawl exit")
    print("Range checks: ",total,"   failures: ",failures)
    quit(1 if failures else 0)
