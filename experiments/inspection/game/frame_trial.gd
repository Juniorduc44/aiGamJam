extends SceneTree

func _initialize():
    call_deferred("capture")

func capture():
    var out:=OS.get_environment("FRAME_OUT")
    var studio=load("res://studio.tscn").instantiate()
    root.add_child(studio)
    studio.set_process(false)
    studio.hud.hide()
    var frame=studio.model.get_node_or_null("Frame")
    if not frame or studio.model.pieces.size()!=42 or out.is_empty():
        quit(1)
        return
    studio.inspect(studio.model.pieces.find(frame))
    print("Device ",RenderingServer.get_video_adapter_name()," MSAA ",root.msaa_3d)
    for view in [["side",.28,.13,1.81],["reverse",2.86,.13,1.81],["angle",.82,.31,1.48],["near",.28,.07,1.95]]:
        studio.yaw=view[1]
        studio.pitch=view[2]
        studio.zoom=view[3]
        studio.redraw()
        for piece in studio.model.pieces:
            if piece.visible!=(piece==frame):
                quit(1)
                return
        for tick in 4: await RenderingServer.frame_post_draw
        var shot:=root.get_texture().get_image()
        if shot.get_size()!=Vector2i(1280,720) or shot.save_png(out+"/"+view[0]+".png")!=OK:
            quit(1)
            return
    print("FRAME_CAPTURE_OK")
    quit()
