extends "res://range/foundation_test.gd"

func events(kind: String, outcome: String) -> int:
    var count := 0
    for e in bay.report.events:
        if e.drill_id == bay.drill_id and e.type == kind and e.data.get("outcome",e.data.get("mode")) == outcome:
            count += 1
    return count

func run():
    bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    p = bay.player
    bay.sunlight.visible = false
    for barrier in [false,true]:
        bay.reset_drill(8)
        var actor = bay.subjects[0]
        actor.position = Vector3(0,0,2)
        if barrier:
            bay.course.solid(Vector3(0,1.2,4),Vector3(3,2.4,.6))
        await frames(5)
        bay.noise(p.position,34,"shot")
        var safe := true
        var ticks := 0
        while actor.swings==0 and ticks<720:
            await physics_frame
            ticks += 1
            if barrier and absf(actor.position.z-4)<.30 and absf(actor.position.x)<1.85:
                safe = false
        print("Obstacle=",barrier," ticks=",ticks," plans=",actor.plans," swings=",actor.swings)
        verify(safe and actor.swings==1 and actor.seen_part!="","safe arrival within 12 seconds")
        verify(events("route","grid" if barrier else "direct")>0,"route type")
        verify(events("navigation","stalled")==0,"no false stalls on a detour")
    bay.reset_drill(8)
    var a = bay.subjects[0]
    key(KEY_B)
    await frames(8)
    bay.noise(p.position,34,"shot")
    var known: Vector3 = a.memory
    p.position.x += .4
    await frames(220)
    verify(a.memory==known and a.position.z==-6 and a.swings==0,"hidden movement cannot steer a blocked route")
    verify(events("navigation","stalled")==1 and a.plans<=12,"bounded and deduplicated stall")
    var before: int = a.plans
    key(KEY_ESCAPE)
    await frames(50)
    verify(before==a.plans,"pause freezes retries")
    key(KEY_ESCAPE)
    key(KEY_B)
    await frames(90)
    verify(a.position.z> -6 and events("navigation","resumed")==1,"gate reopens and movement resumes")
    bay.reset_drill(8)
    a = bay.subjects[0]
    verify(a.plans==0 and not a.route.stalled and a.senses.state=="quiet","fresh actor")
    for width in [.55,1.4]:
        bay.reset_drill(8)
        a = bay.subjects[0]
        a.position.z = 2
        for side in [-1,1]:
            bay.course.solid(Vector3(side*(6+width*.25),1,4),Vector3(12-width*.5,2,.4))
        await frames(4)
        var contact = a.move_and_collide(Vector3(0,0,4),true)
        verify((contact!=null)==(width<.72),"body sweep rejects narrow slot")
        a.route.sample(bay)
        a.route.rebuild()
        verify(a.route.grid.is_point_solid(a.route.cell(Vector3(0,0,4)))==(width<.72),"inflated grid agrees with hull")
    if DisplayServer.get_name()!="headless":
        verify(not bay.report.export_zip().is_empty(),"navigation report")
    print("Navigation checks: ",total,"   failures: ",failures)
    quit(int(failures>0))
