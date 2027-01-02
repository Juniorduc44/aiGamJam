extends SceneTree

func _initialize():
    call_deferred("open")

func open():
    var studio=preload("res://studio.tscn").instantiate()
    studio.model.free()
    studio.model=preload("res://candidate.gd").new()
    root.add_child(studio)
    current_scene=studio
    var motion=preload("res://feedback.gd").new()
    studio.add_child(motion)
    print("Motion preview ready")
