extends SceneTree
func _initialize():
    call_deferred("run")

func run():
    var lab=load("res://lab.tscn").instantiate()
    root.add_child(lab)
    lab.freeze=true
    var out=OS.get_environment("BZ_FRAMES")
    for view in [["front",.22,3.25,.8,false],["side",1.25,3.25,2.2,false],["anatomy",-.40,3.0,1.8,true]]:
        lab.yaw=view[1]
        lab.zoom=view[2]
        lab.seconds=view[3]
        for marker in lab.markers:
            marker.visible=view[4]
        for i in range(5):
            await RenderingServer.frame_post_draw
        var err=root.get_texture().get_image().save_png(out+"/"+view[0]+".png")
        if err!=OK:
            push_error("capture failed: "+str(err))
            quit(1)
            return
    quit()
