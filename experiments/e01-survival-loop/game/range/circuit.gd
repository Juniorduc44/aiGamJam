extends "res://range/foundation_test.gd"
# Time actual displayed frames separately from the 60 Hz physics inputs.
var samples: Array[int] = []
var last_usec := 0
var started := Time.get_ticks_usec()

func sample():
    var now := Time.get_ticks_usec()
    if last_usec:
        samples.append(now-last_usec)
    last_usec = now

func run():
    bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    p = bay.player
    var graphical := DisplayServer.get_name()!="headless"
    if graphical:
        await RenderingServer.frame_post_draw
        RenderingServer.frame_post_draw.connect(sample)
    print("FIRST ms=", (Time.get_ticks_usec()-started)/1000.0," ",p.art," ",root.size," cap=",Engine.max_fps," physics=",Engine.physics_ticks_per_second)
    var references := {}
    for n in (3 if graphical else 1):
        for armed in [true,false]:
            samples.clear()
            last_usec = 0
            var result: Dictionary = await route(armed)
            if references.has(armed):
                verify(references[armed].end.distance_to(result.end)<.1 and references[armed].tick==result.tick,"matched route")
            references[armed] = result
            if samples:
                var count := samples.size()
                var fps: float = count*1e6/samples.reduce(func(a,b):return a+b,0)
                samples.sort()
                print("PACING fps=%.2f median=%.3f p95=%.3f"%[fps,samples[count/2]/1000.0,samples[ceili(.95*count)-1]/1000.0])
    if graphical:
        verify(not bay.report.export_zip().is_empty(),"report")
    print("Circuit checks: ",total,"   failures: ",failures)
    quit(1 if failures else 0)

func route(armed: bool) -> Dictionary:
    bay.reset_drill(0)
    p.set_view(false)
    await frames(12)
    var ammo: int = p.ammo
    var a = bay.subjects[0]
    key(KEY_Z)
    await walk("move_forward",260)
    await frames(4)
    verify(p.prone and p.position.z<2 and p.position.z>1,"passage "+str(p.position))
    key(KEY_Z)
    key(KEY_E)
    action("switch_view")
    await frames(12)
    verify(not p.prone and bay.course.held!=null and p.third_person,"use and view")
    if armed:
        aim_at(a.parts.chest.global_position)
        await frames(5)
        verify(fire() and a.hp==100 and p.last=="Surface hit","cover "+p.last)
    else:
        await frames(5)
    await walk("move_right",18)
    await frames(10)
    var ticks := 0
    while a.state!="windup" and ticks<450:
        await physics_frame
        ticks += 1
    verify(a.state=="windup","pursuit "+str(a.position)+" "+a.state)
    Input.action_press("move_right")
    action("dash")
    await frames(20)
    Input.action_release("move_right")
    await frames(50)
    verify(a.state=="recovery" and p.health==100,"evade")
    var result := {"end":p.position,"tick":ticks}
    print("ROUTE armed=",armed," ",result," hp=",p.health," spent=",ammo-p.ammo," state=",a.state)
    key(KEY_T)
    verify(bay.course.held==null and p.ammo==ammo-int(armed) and p.dash_cooldown==0 and not p.prone and bay.subjects[0].state=="quiet","reset")
    return result
