extends "res://range/foundation_test.gd"

func run():
    bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    p = bay.player
    var graphical := DisplayServer.get_name()!="headless"
    for third in [false,true]:
        p.set_view(third)
        for case in ["stay","left","right","cover","retire","reset"]:
            var a = await encounter()
            var before: int = bay.impacts.size()
            key(KEY_Z)
            await frames(60)
            verify(p.prone and p.health==100 and a.state=="recovery","first high miss")
            for i in 110:
                if a.state=="windup":
                    break
                await physics_frame
            verify(a.low_swing and a.phase>.98 and a.swings==2,"low follow-up")
            var id: String = a.strike_id
            await frames(5)
            if graphical and case=="stay":
                await RenderingServer.frame_post_draw
                var filename := "low-third.png" if third else "low-first.png"
                var folder := OS.get_environment("RANGE_FRAMES")
                verify(root.get_texture().get_image().save_png(folder.path_join(filename))==OK,"low frame")
            match case:
                "left","right":
                    await walk("move_"+case,60)
                "cover":
                    bay.course.solid(Vector3(0,.27,a.position.z+.08),Vector3(2,.54,.07))
                "retire":
                    a.impact(a.parts.head)
                "reset":
                    key(KEY_T)
            await frames(32 if case in ["left","right"] else 92)
            var landed: bool = case=="stay"
            verify(p.health==(85 if landed else 100) and bay.impacts.size()==before+int(landed),"low "+case)
            if landed:
                verify(bay.impacts.back().strike==id and bay.impacts.back().low,"one linked wound")
            if case in ["left","right","stay","cover"]:
                verify(a.state=="recovery" and not a.low_swing and a.joints.core.position.y==0,"restore pose")
            if case=="retire":
                verify(a.state=="down" and not a.low_swing and not a.expects_low,"retire low warning")
            if case=="reset":
                verify(not p.prone and not bay.subjects[0].expects_low,"fresh trial")
    bay.reset_drill(3)
    await place(0,5.6)
    bay.subjects[0].position = Vector3(0,0,4.5)
    key(KEY_Z)
    await frames(270)
    verify(p.health==100 and bay.subjects[0].swings>=2,"Listeners high control")
    bay.reset_drill(9)
    await place(0,5.6)
    var first = bay.subjects[0]
    first.position = Vector3(0,0,4.5)
    key(KEY_Z)
    await frames(245)
    verify(first.low_swing and not bay.subjects[1].low_swing,"independent low commitment")
    if graphical:
        verify(not bay.report.export_zip().is_empty(),"sweep export")
    print("Sweep checks: ",total,"   failures: ",failures)
    quit(1 if failures else 0)
