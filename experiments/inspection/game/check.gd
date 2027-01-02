extends SceneTree
const FrameView = preload("res://open_frame.gd")

func check_frame(s) -> bool:
    if not FrameView.focus(s):
        return false
    var frame: Node3D = s.model.pieces[s.selected]
    if frame.get_child_count() != 1 or s.caption.text != "Frame" or s.choice.selected != s.selected + 1:
        return false
    for piece in s.model.pieces:
        if piece.visible != (piece == frame):
            return false
    var node := frame.get_child(0) as MeshInstance3D
    if node == null or node.material_override != null or node.mesh.get_surface_count() != 1:
        return false
    var mesh := node.mesh
    var bounds := mesh.get_aabb()
    var mat := mesh.surface_get_material(0) as StandardMaterial3D
    if mesh.get_faces().size() != 3 * 16400 or mat == null or not mat.normal_enabled:
        return false
    if bounds.position.distance_to(Vector3(-3.316, -2.648, -0.519)) > 0.01:
        return false
    if bounds.size.distance_to(Vector3(6.809, 4.138, 1.038)) > 0.01:
        return false
    for texture in [mat.albedo_texture, mat.normal_texture]:
        if texture == null or texture.get_size() != Vector2(2048, 2048):
            return false
    var finish := node.get_active_material(0) as ShaderMaterial
    if finish == null or finish.shader != preload("res://frame_finish.gdshader"):
        return false
    if finish.get_shader_parameter("pigment") != mat.albedo_texture:
        return false
    if finish.get_shader_parameter("relief") != mat.normal_texture:
        return false
    if not is_equal_approx(finish.get_shader_parameter("bake_depth"), mat.normal_scale):
        return false
    var arrays := mesh.surface_get_arrays(0)
    var vertices: int = arrays[Mesh.ARRAY_VERTEX].size()
    if arrays[Mesh.ARRAY_TEX_UV].size() != vertices or arrays[Mesh.ARRAY_TANGENT].size() != 4 * vertices:
        return false
    s.inspect(-1)
    print("Frame 19 verified: 16400 triangles, fitted bounds, UVs, tangents and two 2048 maps")
    return true

func check_grip(s) -> bool:
    var panel: Node3D = s.model.get_node("Grip panels")
    var frame: Node3D = s.model.get_node("Frame")
    var index: int = s.model.pieces.find(panel)
    if index < 0 or panel.get_child_count() < 3:
        return false
    for cycle in 2:
        if panel.visible or not frame.visible:
            return false
        s.flip()
        s._process(1.0)
        if not panel.visible or not s.cells[index].visible:
            return false
        s.cells[index].pressed.emit()
        if not panel.visible or frame.visible or s.selected != index:
            return false
        s.flip()
        s.flip()
        s._process(1.0)
    return not panel.visible and frame.visible and s.selected == -1

func _initialize():
    call_deferred("run")
func run():
    var base=await exercise(false)
    var candidate=await exercise(true)
    quit(0 if base and candidate else 1)

func exercise(review:bool):
    var s=load("res://studio.tscn").instantiate()
    if review:
        s.model.free()
        s.model=preload("res://candidate.gd").new()
    root.add_child(s)
    s.set_process(false)
    var out:=OS.get_environment("STUDIO_CAPTURE")
    var ok:bool=s.samples.size()==101 and s.model.pieces.size()==42
    ok=ok and s.model.tri==(919148 if review else 700188)
    var coating = s.model.pieces[0].get_child(0).material_override
    if review:
        ok = ok and coating is ShaderMaterial and coating.shader == preload("res://satin.gdshader")
    else:
        ok = ok and coating == s.model.steel
    if not check_frame(s):
        push_error("Frame fit, focus or material regression")
        s.free()
        return false
    if not check_grip(s):
        push_error("Grip plate must be visible in grid and isolation only")
        s.free()
        return false
    print("Frame 19 grip exposed, separate panel selection and two returns verified")
    var motion=preload("res://feedback.gd").new()
    s.add_child(motion)
    motion.set_process(false)
    s.inspect(-1)
    s._process(1.)
    var count = s.layout_count
    for tick in 20:
        s._process(1./60.)
    ok = ok and count == s.layout_count
    s.yaw += .11
    s._process(.016)
    ok = ok and count + 1 == s.layout_count
    s.reset_view()
    s._process(.016)
    var rest=s.model.pieces[0].transform
    for clip in ["pulse","swap"]:
        for rate in [30,60,144]:
            ok=motion.play(clip) and not motion.play(clip) and ok
            for tick in range(rate*2):
                s._process(1.0/rate)
                motion._process(1.0/rate)
                if s.model.get_node("Grip panels").visible: ok=false
                for piece in s.model.pieces:
                    if piece.visible and not piece.transform.is_finite(): ok=false
                if tick==rate/10: ok=ok and not rest.is_equal_approx(s.model.pieces[0].transform)
            ok=ok and motion.active=="" and rest.is_equal_approx(s.model.pieces[0].transform)
    motion.play("swap")
    s.inspect(4)
    motion._process(.1)
    ok=ok and motion.active=="" and not motion.play("pulse")
    s.inspect(-1)
    motion.free()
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
        if out!="" and not review:
            for j in 3: await RenderingServer.frame_post_draw
            ok=ok and root.get_texture().get_image().save_png(out+"/"+view+".png")==OK
    s.flip()
    s.flip()
    s._process(1.0)
    ok=ok and s.phase==0 and s.selected==-1
    print("Studio checks ",ok)
    s.free()
    return ok
