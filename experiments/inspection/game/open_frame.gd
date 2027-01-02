extends SceneTree

# Reuse the normal scene, camera, piece list and selection path.
static func focus(studio) -> bool:
    for i in studio.model.pieces.size():
        var piece: Node3D = studio.model.pieces[i]
        if piece.name != &"Frame":
            continue
        if not piece.has_node("Frame19_Studio"):
            return false
        studio.inspect(i)
        studio.yaw = 0.28
        studio.pitch = 0.13
        studio.zoom = 1.81
        studio.redraw()
        return true
    return false

func _initialize():
    call_deferred("open_frame")

func open_frame():
    var studio = preload("res://studio.tscn").instantiate()
    root.add_child(studio)
    current_scene = studio
    if not focus(studio):
        push_error("Fitted Frame is unavailable")
        quit(1)
        return
    print("Studio opened with Frame selected")
