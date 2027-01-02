extends SceneTree

# Freeze the viewing parameters independently of the model and its materials.
# Yaw, pitch, orthographic height, vertical offset. No automatic framing.
const FRAME_VIEWS = {
    "side": [.44, -.36, 4.52, .04],
    "top": [-2.32, .85, 5.98, .06],
    "lower": [2.44, -.82, 5.69, .06],
    "high": [2.48, .70, 3.95, .765],
    "low": [-.62, -.64, 4.03, .67],
}
const ASSEMBLY = [.28, .13, 6.42, -.05]
const CONTROL = [.46, .18, 8.25, 0.]
var output := OS.get_environment("FINISH_OUT")
var count := 0
var failed := false

func _initialize():
    call_deferred("run")

func take(studio, subject: int, view: Array, label: String):
    studio.inspect(subject)
    studio.yaw = view[0]
    studio.pitch = view[1]
    studio.zoom = 8.25 / view[2]
    studio.redraw()
    studio.camera.position.y = view[3]
    if not is_equal_approx(studio.camera.size, view[2]) or studio.selected != subject:
        failed = true
    if not output.is_empty():
        await process_frame
        RenderingServer.force_draw()
        RenderingServer.force_draw()
        var image := root.get_texture().get_image()
        if image == null or image.get_size() != Vector2i(1280,720) or image.save_png(output.path_join(label + ".png")) != OK:
            failed = true
    print("VIEW ", label, " ", view)
    count += 1

func run():
    var extra := OS.get_environment("CROWN_OUT")
    for review in [false,true]:
        var studio = preload("res://studio.tscn").instantiate()
        if review:
            studio.model.free()
            studio.model = preload("res://candidate.gd").new()
        root.add_child(studio)
        studio.set_process(false)
        studio.hud.hide()
        var frame: int = studio.model.pieces.find(studio.model.get_node("Frame"))
        var slide: int = studio.model.pieces.find(studio.model.get_node("Slide"))
        if frame < 0 or slide < 0:
            quit(1)
            return
        if not review:
            await take(studio, slide, CONTROL, "control")
        for suffix in ["", "-alt"]:
            if suffix:
                for lamp in studio.get_children():
                    if lamp is DirectionalLight3D:
                        lamp.rotation.y += 1.2
            await take(studio, -1, ASSEMBLY, ("motion" if review else "assembly") + suffix)
            if not review or not extra.is_empty():
                var previous := output
                if review and not previous.is_empty(): output = extra
                for key in FRAME_VIEWS:
                    await take(studio, frame, FRAME_VIEWS[key], key + suffix)
                output = previous
        studio.free()
    if failed or count != (15 if extra.is_empty() else 25):
        quit(1)
        return
    print("FINISH_VIEWS=", count, " pixels=", not output.is_empty())
    quit()
