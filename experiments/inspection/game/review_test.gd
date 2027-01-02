extends SceneTree

var studio
var motion
var failures := 0
var output := OS.get_environment("REVIEW_IMAGES")

func _initialize():
    call_deferred("run")

func verify(value: bool, description: String):
    if not value:
        failures += 1
        push_error(description)

func press(code):
    for down in [true,false]:
        var event := InputEventKey.new()
        event.keycode = code
        event.pressed = down
        root.push_input(event,true)

func capture(label: String):
    if output.is_empty(): return
    await process_frame
    RenderingServer.force_draw()
    var shot := root.get_texture().get_image()
    verify(shot.get_size()==Vector2i(1280,720),label+" resolution")
    verify(shot.save_png(output.path_join(label+".png"))==OK,label+" image")

func run():
    studio=preload("res://studio.tscn").instantiate()
    studio.model.free()
    studio.model=preload("res://candidate.gd").new()
    root.add_child(studio)
    current_scene=studio
    motion=preload("res://feedback.gd").new()
    studio.add_child(motion)
    await process_frame
    await process_frame
    await capture("assembly")
    var rest := []
    for piece in studio.model.pieces: rest.append(piece.transform)
    press(KEY_T)
    verify(motion.slow,"slow key")
    press(KEY_F)
    verify(motion.active=="pulse","kick key")
    press(KEY_M)
    verify(motion.active=="pulse","overlap")
    for tick in 12: await process_frame
    verify(not studio.model.pieces[0].transform.is_equal_approx(rest[0]),"kick visible")
    await capture("kick")
    press(KEY_SPACE)
    for tick in 50: await process_frame
    verify(studio.phase==1 and motion.active=="","interrupt")
    await capture("grid")
    for i in 42:
        studio.cells[i].pressed.emit()
        await process_frame
        verify(studio.selected==i and studio.model.pieces[i].visible,"select "+str(i))
        for j in 42:
            verify(studio.model.pieces[j].visible==(i==j),"isolated "+str(i))
        await capture("part_%02d"%i)
        if not output.is_empty():
            studio.yaw = -0.74
            studio.pitch = -0.21
            studio.zoom = 1.24 if studio.sizes[i] > 1.65 * studio.extent_y(i) else 0.95
            for lamp in studio.get_children():
                if lamp is DirectionalLight3D: lamp.rotation.y += 1.2
            await process_frame
            await process_frame
            await capture("alternate_%02d"%i)
            for lamp in studio.get_children():
                if lamp is DirectionalLight3D: lamp.rotation.y -= 1.2
        press(KEY_ESCAPE)
        await process_frame
    press(KEY_SPACE)
    for tick in 50: await process_frame
    verify(studio.phase==0 and not studio.spread,"return to assembly")
    press(KEY_T)
    verify(not motion.slow,"speed restore")
    press(KEY_M)
    for tick in 33: await process_frame
    verify(motion.active=="swap","swap key")
    verify(studio.model.pieces[9].position.y<rest[9].origin.y-1.0,"swap visible")
    var bottom:float=studio.camera.position.y-studio.camera.size*.39
    verify(studio.model.pieces[10].position.y>bottom+.25,"swap bottom margin")
    await capture("swap")
    for tick in 50: await process_frame
    verify(motion.active=="" and is_zero_approx(studio.camera.position.y) and is_equal_approx(studio.camera.size,8.25),"swap and camera restored")
    for i in 20:
        verify(studio.model.pieces[i].transform.is_equal_approx(rest[i]),"pose restored "+str(i))
    press(KEY_F8)
    for tick in 8: await process_frame
    verify(studio.notice.text.begins_with("Snapshot saved"),"F8 notice persists")
    for tick in 125: await process_frame
    verify(studio.notice.text.begins_with("F   Kick"),"controls return")
    print("REVIEW_FAILURES=",failures)
    quit(1 if failures else 0)
