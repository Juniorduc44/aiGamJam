extends SceneTree
func _initialize():
    call_deferred("record")

func record():
    var studio=load("res://studio.tscn").instantiate()
    root.add_child(studio)
    studio.set_process(false)
    var out:=OS.get_environment("STUDIO_CAPTURE")
    if out.is_empty():
        quit(1)
        return
    for i in 4: await RenderingServer.frame_post_draw
    studio.inspect(4)
    studio.zoom=1.81
    studio.yaw=.28
    studio.pitch=.13
    studio.redraw()
    for i in 3: await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(out+"/frame.png")
    for view in [["frame-opposite",2.86,.13,1.81],["frame-oblique",.82,.31,1.48],["frame-close",.28,.07,1.95]]:
        studio.yaw=view[1]
        studio.pitch=view[2]
        studio.zoom=view[3]
        studio.redraw()
        for i in 3: await RenderingServer.frame_post_draw
        if root.get_texture().get_image().save_png(out+"/"+view[0]+".png")!=OK:
            quit(1)
            return
    studio.inspect(-1)
    for i in 31:
        if i==1 or i==16: studio.toggle.pressed.emit()
        studio._process(1.0/21.5)
        if i==15: assert(studio.phase==1.0)
        if i==30: assert(studio.phase==0.0)
        await RenderingServer.frame_post_draw
        var err:=root.get_texture().get_image().save_png(out+"/%02d.png"%i)
        if err!=OK:
            quit(1)
            return
    quit()
