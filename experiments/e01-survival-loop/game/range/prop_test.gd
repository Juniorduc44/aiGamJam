extends "res://range/foundation_test.gd"
var graphical := false
var folder := OS.get_environment("RANGE_FRAMES")

func capture(label: String):
    if not graphical:
        return
    await RenderingServer.frame_post_draw
    var image := root.get_texture().get_image()
    verify(image.save_png(folder.path_join(label+".png"))==OK,label+" capture")

func aim(held: bool):
    var event := InputEventMouseButton.new()
    event.button_index = MOUSE_BUTTON_RIGHT
    event.pressed = held
    p._unhandled_input(event)

func run():
    graphical = DisplayServer.get_name()!="headless"
    if graphical and (not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder)):
        quit(2)
        return
    bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    p = bay.player
    var v = p.visual
    var audio = bay.report.audio
    await frames(12)
    print("VISUAL ",p.art," compact=",v.compact," audio=",audio.source)
    if OS.get_environment("GLOCK_GLB").ends_with("compact-prop_38.glb"):
        verify(v.compact,"compact assemblies required")
    await capture("hip")
    for code in [0,KEY_C,KEY_Z]:
        if code:
            key(code)
        for third in [false,true]:
            p.set_view(third)
            aim(true)
            await frames(15)
            verify(v.blend==1 and p.ammo==12 and p.shots==0,"aim settles")
            if third:
                var hand: Vector3 = p.body.parts["right hand"].global_position
                verify(hand.distance_to(v.glove.global_position)<.002,"grip anchor")
            elif v.compact:
                var mark: Vector3 = v.sight.to_global(v.sight.get_aabb().get_center())
                var pixel: Vector2 = p.camera.unproject_position(mark)
                var centre: Vector2 = p.camera.get_viewport().get_visible_rect().size/2
                verify(pixel.distance_to(centre)<3*centre.x/640,"sight "+str(pixel))
            await capture(("third" if third else "ads")+str(code))
            aim(false)
            await frames(14)
            verify(v.blend==0,"release")
    p.set_view(false)
    bay.reset_drill(1)
    await frames(12)
    var stop: Node3D
    var rest: Transform3D
    if v.compact:
        stop = p.imported.find_child("Slide stop assembly",true,false)
        rest = stop.transform
    aim(true)
    await frames(13)
    for n in 12:
        verify(fire(),"live round")
        await frames(3)
        if v.upper:
            verify(v.travel>.8 and v.upper.transform!=v.home[v.upper],"slide moves")
        if v.compact:
            verify(v.trigger.transform!=v.home[v.trigger] and stop.transform==rest,"trigger and fixed stop")
        if n==0:
            verify(p.history.back().aimed and p.history.back().get("region")=="chest","aimed chest")
            await capture("cycle")
            aim(false)
        verify(not fire(),"cooldown")
        await frames(14)
        verify(v.locked==(n==11) and v.travel==float(n==11),"return or lock")
    await capture("lock")
    verify(not fire() and p.shots==12 and audio.counts.shot==12 and audio.counts.dry==1,"dry")
    verify(audio.counts.cycle==11 and audio.counts.catch==1,"one cycle per shot")
    verify(p.begin_reload(),"reload")
    await frames(37)
    if v.compact:
        verify(v.magazine.transform!=v.home[v.magazine],"mag out")
    await capture("reload")
    p.swap()
    await frames(2)
    verify(p.ammo==12 and p.reserve==72 and not v.locked,"swap")
    if v.compact:
        verify(v.magazine.transform==v.home[v.magazine],"cancelled travel")
    p.swap()
    await frames(2)
    verify(v.locked and p.begin_reload(),"retry empty")
    await frames(90)
    verify(p.ammo==12 and p.reserve==60 and not v.locked and v.travel==0,"loaded")
    verify(audio.counts.mag==2 and audio.counts.seat==1 and audio.counts.lock==1,"reload mix")
    if audio.source=="synth":
        for tag in ["shot","cycle","catch","mag","seat","lock","dry"]:
            var data: PackedByteArray = audio.clips[tag].data
            var peak := 0
            for i in range(0,data.size(),2):
                peak = maxi(peak,absi(data.decode_s16(i)))
            verify(peak>1000 and peak<32767,"sample "+tag)
    key(KEY_ESCAPE)
    await capture("guide")
    key(KEY_ESCAPE)
    for n in [6,7,8,9,0]:
        bay.reset_drill(n)
        await frames(12)
        await capture("drill"+str(n))
    bay.reset_drill(8)
    await frames(340)
    await capture("warning")
    await frames(66)
    verify(p.health==85,"incoming strike")
    if graphical:
        verify(not bay.report.export_zip().is_empty(),"export")
    print("Prop checks: ",total,"   failures: ",failures)
    quit(1 if failures else 0)
