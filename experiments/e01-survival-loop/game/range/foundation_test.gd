extends "res://range/check.gd"

func key(code: int):
    var ev := InputEventKey.new()
    ev.keycode = code
    ev.pressed = true
    bay._unhandled_input(ev)

func action(name: String):
    var ev := InputEventAction.new()
    ev.action = name
    ev.pressed = true
    p._unhandled_input(ev)

func walk(name: String, ticks: int):
    Input.action_press(name)
    await frames(ticks)
    Input.action_release(name)

func place(x: float,z: float):
    p.position = Vector3(x,.005,z)
    p.velocity = Vector3.ZERO
    bay.previous = p.position
    await frames(3)

func fire() -> bool:
    p.pending = true
    return p.try_fire()

func run():
    bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    p = bay.player
    await mobility()
    await anatomy()
    await items()
    print("Foundation checks: ",total,"   failures: ",failures)
    quit(1 if failures else 0)

func mobility():
    bay.reset_drill(6)
    await frames(5)
    var dirs := ["move_forward","move_left","move_back","move_right"]
    for pose in [0,1,2]:
        await place(0,2)
        if pose:
            key(KEY_C if pose==1 else KEY_Z)
            action("dash")
            verify(p.dash_cooldown==0,"low dash rejected")
            await walk("jump",2)
            verify(p.is_on_floor(),"low jump rejected")
        for i in 8:
            await place(0,2)
            var a = dirs[i/2]
            var b = dirs[(i/2+i%2)%4]
            Input.action_press(a)
            Input.action_press(b)
            await frames(10)
            var start: Vector3 = p.position
            await frames(10)
            var rate := start.distance_to(p.position)*6
            verify(absf(rate-[5.3,2.4,1.45][pose])<.03,"speed %d/%d %.3f"%[pose,i,rate])
            Input.action_release(a)
            Input.action_release(b)
            await frames(10)
            verify(Vector2(p.velocity.x,p.velocity.z).length()<.01,"brake")
        for side in [-1,1]:
            await place(side*3,.4)
            await walk("move_forward",150 if pose==2 else 85 if pose==1 else 40)
            verify((p.position.z < -2)==(side==-1),"gate %d/%d %.2f"%[pose,side,p.position.z])
            await place(side*7.5,-5.5)
            await walk("move_forward",110 if pose==2 else 67 if pose==1 else 34)
            verify((p.position.y>.12 and p.position.z < -7)==(side==-1),"step %d/%d %s"%[pose,side,p.position])
            await place(side*7.5,-10)
            await walk("move_forward",117 if pose==2 else 70 if pose==1 else 36)
            verify((p.position.y>.18 and p.position.z < -12)==(side==-1),"slope %d/%d %s"%[pose,side,p.position])
    bay.reset_drill(6)
    await frames(4)
    Input.action_press("sprint")
    await walk("move_forward",14)
    verify(absf(p.velocity.z+8)<.03,"sprint")
    Input.action_release("sprint")
    await walk("move_back",23)
    verify(p.velocity.z>5,"reverse")
    key(KEY_ESCAPE)
    await walk("move_left",5)
    key(KEY_ESCAPE)
    await frames(12)
    verify(absf(p.velocity.x)<.01,"pause release")
    await walk("jump",4)
    action("dash")
    key(KEY_C)
    var vy: float = p.velocity.y
    await walk("jump",3)
    verify(vy>0 and p.velocity.y<vy and p.dash_cooldown==0 and not p.crouched,"airborne refusal")
    await frames(45)
    await place(3,.5)
    action("dash")
    verify(p.dash_cooldown>0,"dash restored")
    await walk("move_forward",40)
    var steps: int = bay.report.audio.counts.get("step",0)
    await walk("move_forward",35)
    verify(p.position.z> -1.5 and steps==bay.report.audio.counts.get("step",0),"wall no step noise")
    key(KEY_T)
    verify(p.dash_left==0 and p.velocity==Vector3.ZERO,"reset movement")

func anatomy():
    bay.reset_drill(2)
    await frames(4)
    key(KEY_H)
    for code in [0,KEY_C,KEY_Z]:
        await place(0,8)
        if code:
            key(code)
        for third in [false,true]:
            p.set_view(third)
            await walk("move_forward",3)
            for actor in [p.body,bay.subjects[0]]:
                var mask := 16 if actor==p.body else 8
                verify(actor.parts.size()==19,"19 regions")
                for name in actor.parts:
                    var zone = actor.parts[name]
                    var q := PhysicsPointQueryParameters3D.new()
                    q.position = zone.global_position
                    q.collision_mask = mask
                    var found := false
                    for hit in p.get_world_3d().direct_space_state.intersect_point(q):
                        if hit.collider==zone:
                            found = true
                    verify(found and zone.get_node("Overlay").is_visible_in_tree(),"region "+name)
    key(KEY_H)
    bay.reset_drill(1)
    await frames(4)
    verify(not p.trace(Vector3(0,.42,6),Vector3(0,.42,2)),"gap")
    var dummy = bay.subjects[0]
    dummy.impact(dummy.parts.head)
    var result = dummy.impact(dummy.parts.chest)
    verify(result.damage==0 and not result.kill,"depleted trainer")
    bay.reset_drill(7)
    await frames(8)
    var target = bay.subjects[0]
    aim_at(target.parts.chest.global_position)
    await frames(4)
    verify(fire() and p.last=="Surface hit" and p.ammo==11 and target.hp==100,"lip blocks shoulder shot")
    await place(1.23,6.99)
    aim_at(target.parts.chest.global_position)
    await frames(16)
    verify(fire() and target.hp<100 and p.ammo==10,"clear shoulder shot "+p.last)
    for code in [0,KEY_C,KEY_Z]:
        await place(0,8)
        if code:
            key(code)
        var before = p.pose()
        for third in [false,true]:
            p.set_view(third)
            await frames(4)
            verify(p.pose().yaw==before.yaw and p.pose().height==before.height and p.ammo==10,"view invariant")
    verify(p.begin_reload() and p.prone,"prone reload")
    await frames(84)
    key(KEY_Z)
    verify(p.movement_shape.shape is CapsuleShape3D and not p.prone,"prone reload preserves collider")
    p.set_view(false)

func aim_at(at: Vector3):
    var offset: Vector3 = at-p.pivot.global_position
    p.yaw = atan2(-offset.x,-offset.z)
    p.pitch = asin(offset.normalized().y)
    p.rotation.y = p.yaw
    p.pivot.rotation.x = p.pitch

func items():
    bay.reset_drill(7)
    await frames(4)
    var c = bay.course
    verify(not p.begin_reload(),"full")
    p.reserve = 0
    p.ammo = 1
    verify(not p.begin_reload(),"no reserve")
    verify(fire() and p.ammo==0,"last round")
    await frames(18)
    verify(not fire() and p.ammo==0 and bay.report.audio.counts.dry==1,"dry")
    c.use(false)
    var id: String = c.held.id
    c.use(false)
    verify(c.held.id==id and p.reserve==0,"duplicate tag")
    await place(0,5)
    c.use(true)
    c.use(false)
    verify(c.held.id==id,"doorway recovery")
    c.use(true)
    await place(1,8)
    c.use(false)
    verify(p.reserve==6 and c.held.kind=="ammo","ammo")
    c.use(true)
    c.use(false)
    verify(p.reserve==6,"no duplicate ammo")
    p.begin_reload()
    p.swap()
    p.swap()
    verify(p.ammo==0 and p.reserve==6,"cancel")
    p.begin_reload()
    await frames(84)
    verify(p.ammo==6 and p.reserve==0 and p.copies[1].mag==12,"partial reload balance")
    key(KEY_T)
    await place(1,8)
    bay.course.use(false)
    verify(p.reserve==0 and p.ammo==6,"reset preserves spend")
    key(KEY_T)
    await place(0,2)
    verify(bay.course.focus().reason=="out of reach","reach")
    await place(0,5.7)
    verify(bay.course.focus().reason=="blocked","blocked use")
