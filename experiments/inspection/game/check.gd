extends SceneTree
func _initialize():
    call_deferred("run")
func run():
    var s=load("res://studio.tscn").instantiate()
    root.add_child(s)
    s.set_process(false)
    var out:=OS.get_environment("STUDIO_CAPTURE")
    var ok:bool=s.samples.size()==101 and s.model.pieces.size()==42
    for i in 101:
        ok=ok and is_equal_approx(s.samples[i],i*i*(300-2*i)/1000000.0)
    for view in ["assembled","spread","detail"]:
        if view=="spread":
            s.toggle.pressed.emit()
            s._process(1.0)
            ok=ok and s.phase==1.0
        if view=="detail":
            for i in s.cells.size():
                s.cells[i].pressed.emit()
                ok=ok and s.selected==i
                for j in s.cells.size(): ok=ok and s.model.pieces[j].visible==(j==i)
                s.flip()
            s.inspect(0)
        if out!="":
            for j in 3: await RenderingServer.frame_post_draw
            ok=ok and root.get_texture().get_image().save_png(out+"/"+view+".png")==OK
    s.flip()
    s.flip()
    s._process(1.0)
    ok=ok and s.phase==0 and s.selected==-1
    print("Studio checks ",ok)
    quit(0 if ok else 1)
