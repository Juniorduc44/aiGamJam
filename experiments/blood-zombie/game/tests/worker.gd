extends SceneTree
func _initialize():
    call_deferred("run")
func run():
    var w=load("res://worker.tscn").instantiate()
    root.add_child(w)
    w.freeze=true
    await physics_frame
    await physics_frame
    var ok:bool=w.worker_meshes.size()==19 and w.triangles>0 and w.triangles<=25000
    for key in w.regions:
        ok=ok and w.regions[key].get_node_or_null(NodePath(key)) in w.worker_meshes
    var click:=InputEventMouseButton.new()
    click.pressed=true
    click.button_index=MOUSE_BUTTON_LEFT
    click.position=w.cam.unproject_position(w.regions.chest.global_position)
    w._unhandled_input(click)
    ok=ok and w.last_region=="chest"
    w.freeze=false
    w._process(.20)
    ok=ok and w.impact>0 and absf(w.hips.left.rotation.x)>.1
    w._process(.5)
    ok=ok and w.impact==0
    w.freeze=true
    if OS.get_environment("WORKER_LOG_TEST")=="1": w.capture_experiment_log()
    var out:=OS.get_environment("WORKER_CAPTURE")
    if out!="":
        for view in [["baseline",false,.18,0.0],["worker",true,.18,0.0],["oblique",true,.89,0.0],["hit",true,.18,.32]]:
            w.show_worker(view[1])
            w.status.hide()
            w.seconds=.8
            w.stride=.21
            w.yaw=view[2]
            w.impact=view[3]
            w._process(0)
            for i in 5: await RenderingServer.frame_post_draw
            ok=ok and root.get_texture().get_image().save_png(out+"/"+view[0]+".png")==OK
        if OS.get_environment("WORKER_MOTION")=="1":
            for i in 24:
                w.seconds=i/12.0
                w.stride=fmod(w.seconds*.78,1.0)
                w.impact=clampf(.48-(i-12)/12.0,0,.48) if i>=12 else 0.0
                w._process(0)
                await RenderingServer.frame_post_draw
                ok=ok and root.get_texture().get_image().save_png(out+"/walk%02d.png"%i)==OK
    print("Worker checks ",ok," hit ",w.last_region)
    quit(0 if ok else 1)
