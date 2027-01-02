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
    await traversals()
    await camera_clearance()
    await anatomy()
    await items()
    await observers()
    await strikes()
    await paired()
    await more_controls()
    await prop_matrix()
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
            await place(side*7.5,.4)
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
    await place(7.5,.5)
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

func observers():
    for pose in [0,KEY_C,KEY_Z]:
        bay.reset_drill(8)
        var a = bay.subjects[0]
        a.position.z = -13 # Beyond both the player and the sunlit shadow.
        await frames(4)
        if pose:
            key(pose)
        await frames(34)
        verify(a.state=="quiet","far silent")
        a.position.z = -6
        key(KEY_B)
        await frames(35)
        verify(a.state=="quiet" and a.seen_part=="","full cover")
        verify(a.hear(p.position,34,"shot") and a.cue=="shot","covered sound")
        var original: Vector3 = a.memory
        p.position.x = .6
        await frames(66)
        verify(a.plans<=5 and a.state=="search" and a.memory==original and a.position.z==-6,"blocked bounded")
        key(KEY_B)
        await frames(32)
        verify(a.position.z> -6 and (a.cue=="sight" if not pose else a.cue in ["shot","shadow"]),"reopen respects initial posture range")
        await frames(60 if pose==KEY_C else 170 if pose==KEY_Z else 1)
        verify(a.cue=="sight","reacquire on approach")
        await frames(240)
        verify(a.position.z>1,"pass gate")
    bay.reset_drill(8)
    key(KEY_B)
    var actor = bay.subjects[0]
    key(KEY_N)
    verify(actor.cue=="call" and actor.memory.z==8,"N heard from closed gate spawn")
    await frames(1330)
    verify(actor.state=="quiet" and actor.plans<=88,"search budget and expiry")
    bay.noise(p.position,34,"shot")
    verify(actor.cue=="shot" and actor.state=="alert","new sound")
    for side in ["left","right"]:
        bay.reset_drill(8)
        actor = bay.subjects[0]
        var leg = actor.parts[side+" shin"]
        actor.impact(leg)
        verify(actor.speed()==2.7,"above health threshold")
        actor.impact(leg)
        actor.impact(leg)
        verify(is_equal_approx(actor.speed(),1.755) and actor.legs[side]==48.75,"non stacking "+side)
        await frames(90)
        verify(actor.position.z> -3.8 and actor.position.z< -3.68,"measured impairment")
        await frames(235)
        verify(actor.position.z>1,"impaired route")
    bay.reset_drill(8)
    actor = bay.subjects[0]
    actor.rotation.y = PI
    actor.remember(Vector3.ZERO,"call")
    await frames(10)
    verify(actor.position.z> -6,"valid goal at origin")
    bay.reset_drill(8)
    actor = bay.subjects[0]
    var screen = bay.course.solid(Vector3(-.4,1.05,6),Vector3(1.2,2.1,.1))
    await frames(3)
    verify(actor.seen_part.begins_with("right"),"exposed limb "+actor.seen_part)
    screen.free()

func encounter():
    bay.reset_drill(8)
    var a = bay.subjects[0]
    await place(0,5.6)
    a.position = Vector3(0,0,4.5)
    await frames(32)
    verify(a.state=="windup","warning")
    return a

func strikes():
    for case in ["hit","step","wall","back","crouch","crawl"]:
        var a = await encounter()
        var count: int = bay.impacts.size()
        match case:
            "wall":
                bay.course.solid(Vector3(0,1,5.1),Vector3(1,2,.1))
            "step":
                await walk("move_right",18)
            "back":
                await walk("move_back",16)
            "crouch":
                key(KEY_C)
            "crawl":
                key(KEY_Z)
        await frames(55)
        var expected := 1 if case=="hit" or case=="crouch" else 0
        verify(p.health==100-15*expected and bay.impacts.size()==count+expected and a.state=="recovery","sweep "+case+" hp="+str(p.health))
        if expected and bay.impacts.size()>count:
            verify(bay.impacts.back().region==("head" if case=="crouch" else "left upper arm"),"region "+bay.impacts.back().region)
        if case=="hit":
            await frames(60)
            verify(a.state=="recovery" and p.health==85,"recovery enforced")
            await frames(65)
            verify(a.swings==2 and p.health==70,"second strike")
    for stage in ["windup","swing","recovery"]:
        for lethal in [false,true]:
            var a = await encounter()
            while a.state!=stage and bay.clock<2:
                await frames(1)
            verify(a.state==stage,"interrupt "+stage)
            var before: int = p.health
            var old: String = a.actor_id
            var life: String = p.body.actor_id
            var result = a.impact(a.parts.head if lethal else a.parts.chest)
            if lethal:
                verify(result.kill and not a.impact(a.parts.head).kill,"one lethal")
                await frames(42)
                verify(a.fall==1 and a.state=="down" and p.health==before and a.parts.head.collision_layer==0,"fall and cancel")
            else:
                verify(a.hp==75 and a.state==stage,"survived")
            var ammo: int = p.ammo
            key(KEY_T)
            verify(bay.subjects[0].actor_id!=old and p.body.actor_id!=life and p.health==100 and p.ammo==ammo and bay.subjects[0].hp==100,"new life")
    var fatal = await encounter()
    p.health = 10
    await frames(60)
    verify(bay.status=="down" and bay.impacts.back().damage==10,"final wound clamped")
    key(KEY_T)
    verify(bay.status=="running" and p.health==100 and fatal==null,"reset after death")

func paired():
    bay.reset_drill(9)
    await frames(32)
    var a = bay.subjects[0]
    var b = bay.subjects[1]
    verify(a.cue=="sight" and b.state=="quiet","separate visibility")
    bay.noise(b.position,2,"near")
    verify(b.cue=="near" and a.cue=="sight","one hears")
    bay.noise(p.position,34,"shot")
    verify(b.cue=="shot" and a.cue=="shot","both hear")
    a.impact(a.parts["right shin"])
    a.impact(a.parts["right shin"])
    verify(b.hp==100 and a.speed()<b.speed(),"injury isolated")
    var safe := true
    for i in 530:
        await physics_frame
        for observer in [a,b]:
            if absf(observer.position.z-1)<.54 and absf(observer.position.x)>.60:
                safe = false
    verify(safe and a.position.z>1 and b.position.z>1,"pair doorway %s %s"%[a.position,b.position])
    a.impact(a.parts.head)
    verify(b.hp==100 and b.state!="down","partner survives")
    key(KEY_T)
    a = bay.subjects[0]
    b = bay.subjects[1]
    a.position = Vector3(-.42,0,7)
    b.position = Vector3(.42,0,7)
    var count: int = bay.impacts.size()
    await frames(90)
    verify(p.health==70 and bay.impacts.size()==count+2 and bay.impacts[-1].strike!=bay.impacts[-2].strike,"simultaneous strikes")

func traversals():
    for pose in [0,KEY_C,KEY_Z]:
        bay.reset_drill(6)
        await place(0,2)
        if pose:
            key(pose)
        for side in [-1,1]:
            await place(side*7.5,-3.35)
            var ticks := 42 if not pose else 84 if pose==KEY_C else 145
            await walk("move_back",ticks)
            verify((p.position.z>-.9)==(side<0),"backward doorway %s"%p.position)
            await place(side*7.5-.6,.5)
            Input.action_press("move_right",.33)
            await walk("move_forward",ticks+12)
            Input.action_release("move_right")
            verify((p.position.z< -1.7)==(side<0),"diagonal doorway %s"%p.position)
        await place(10.5,1)
        Input.action_press("move_right")
        await walk("move_forward",95)
        Input.action_release("move_right")
        verify(p.position.x<11.6 and p.position.z<0,"wall slide")
        p.velocity = Vector3.ZERO
        p.position = Vector3(-7.5,.185,-8)
        await frames(4)
        await walk("move_forward",94 if pose==KEY_Z else 50 if pose else 23)
        await frames(24)
        verify(p.is_on_floor() and p.position.y<.02,"ledge landing "+str(p.position))
    bay.reset_drill(2)
    await frames(12)
    p.rotation.y = .34
    p.yaw = .34
    await walk("jump",5)
    verify(p.position.y>.2,"airborne pose")
    for actor in [p.body,bay.subjects[0]]:
        for name in actor.parts:
            var zone = actor.parts[name]
            var query := PhysicsPointQueryParameters3D.new()
            query.position = zone.global_position
            query.collision_mask = zone.collision_layer
            var found := false
            for hit in p.get_world_3d().direct_space_state.intersect_point(query):
                if hit.collider==zone:
                    found = true
            verify(found,"turned airborne rig "+name)
    bay.reset_drill(1)
    await frames(12)
    var before: int = p.shots
    action("fire")
    Input.action_press("fire")
    await frames(40)
    Input.action_release("fire")
    verify(p.shots==before+1,"held semiautomatic")
    p.shot_left = 0
    p.pivot.rotation.x = 1.12
    await frames(4)
    verify(fire() and p.last=="Miss","true miss "+p.last)
    p.begin_reload()
    key(KEY_T)
    verify(p.reload_left==0 and not p.pending,"interrupt on reset")
    p.ammo = 12
    p.copies[p.slot].mag = 12

func camera_clearance():
    for code in [0,KEY_C,KEY_Z]:
        bay.reset_drill(1)
        await place(1.08 if code==KEY_Z else 1.2,8)
        if code:
            key(code)
        for third in [true,false]:
            p.set_view(third)
            await frames(5)
            verify(p.camera.global_position.x<1.5,"shoulder wall clearance")
            var point := PhysicsPointQueryParameters3D.new()
            point.position = p.camera.global_position
            point.collision_mask = 1
            verify(p.get_world_3d().direct_space_state.intersect_point(point).is_empty(),"camera outside wall")
    for drill in [4,5]:
        bay.reset_drill(drill)
        await frames(12)
        key(KEY_C if drill==4 else KEY_Z)
        await place(0,3)
        for third in [true,false]:
            p.set_view(third)
            await frames(5)
            verify(p.camera.global_position.y<(1.5 if drill==4 else .78),"low roof camera")

func more_controls():
    bay.reset_drill(7)
    await frames(12)
    var c = bay.course
    var tag = c.tokens[0]
    var p0: Vector3 = p.position
    tag.node.position = p0+Vector3(0,.28,2.01)
    verify(c.focus().item.kind=="ammo","nearer safe second token")
    c.tokens[1].node.position.z = 11
    verify(not c.focus().has("item"),"2.01 outside")
    tag.node.position.z = p0.z+1.99
    c.use(false)
    verify(c.held==tag,"1.99 inside")
    await place(0,6.92)
    c.use(true)
    verify(c.held==tag,"drop cannot cross lip")
    key(KEY_T)
    verify(bay.course.held==null,"reset ownership")
    bay.reset_drill(6)
    await place(0,2)
    Input.action_press("move_left")
    await frames(4)
    action("dash")
    key(KEY_Z)
    verify(p.dash_direction.x<-.99 and not p.prone,"moving dash and posture refusal")
    var remaining: float = p.dash_cooldown
    action("dash")
    verify(p.dash_cooldown==remaining,"rejected dash retains timer")
    Input.action_release("move_left")
    key(KEY_T)
    await frames(5)
    verify(p.velocity.x==0 and p.dash_cooldown==0,"reset mid dash")
    for drill in [4,5]:
        bay.reset_drill(drill)
        await frames(12)
        key(KEY_C if drill==4 else KEY_Z)
        await place(0,3)
        Input.action_press("sprint")
        action("dash")
        await walk("jump",3)
        verify(not p.fast() and p.dash_cooldown==0 and p.is_on_floor(),"low ceiling actions")
        Input.action_release("sprint")

func prop_matrix():
    key(KEY_E)
    for code in [0,KEY_C,KEY_Z]:
        for third in [false,true]:
            bay.reset_drill(1)
            p.set_view(third)
            await frames(12)
            if code:
                key(code)
            await frames(6)
            var other: int = p.copies[1-p.slot].mag
            var reserve: int = p.reserve
            p.ammo = 1
            p.copies[p.slot].mag = 1
            var shot: int = p.shots
            verify(fire(),"matrix shot")
            await frames(15)
            var v = p.visual
            verify(v.locked and v.travel==1 and not fire() and p.shots==shot+1,"matrix lock")
            verify(p.begin_reload(),"matrix reload")
            await frames(35)
            key(KEY_ESCAPE)
            var left: float = p.reload_left
            await frames(5)
            verify(p.reload_left==left and p.reserve==reserve,"paused reload")
            key(KEY_ESCAPE)
            p.swap()
            verify(p.ammo==other and p.reserve==reserve and p.reload_left==0,"matrix swap")
            p.swap()
            verify(p.ammo==0 and p.begin_reload(),"matrix retained")
            await frames(90)
            verify(p.ammo==12 and p.reserve==reserve-12 and not v.locked and v.travel==0,"matrix transfer")
            if v.upper:
                verify(v.upper.transform==v.home[v.upper],"matrix upper rest")
            if v.compact:
                verify(v.trigger.transform==v.home[v.trigger] and v.magazine.transform==v.home[v.magazine],"matrix parts rest")
            key(KEY_E)
