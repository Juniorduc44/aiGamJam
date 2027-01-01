extends SceneTree

func _initialize():
    call_deferred("run")

func frames(n: int):
    for i in n:
        await RenderingServer.frame_post_draw

func run():
    var dir := OS.get_environment("RANGE_FRAMES")
    if not dir.is_absolute_path() or not DirAccess.dir_exists_absolute(dir) or DisplayServer.get_name()=="headless":
        quit(2)
        return
    var game = load("res://range/bay.tscn").instantiate()
    root.add_child(game)
    for drill in [1,3]:
        game.reset_drill(drill)
        await frames(8)
        game.player.pending = true
        await frames(2 if drill==1 else 100)
        var path := dir.path_join("anatomy.png" if drill==1 else "listeners.png")
        if FileAccess.file_exists(path) or root.get_texture().get_image().save_png(path)!=OK:
            quit(1)
            return
    quit()
