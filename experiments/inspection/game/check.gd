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
    var arrays := mesh.surface_get_arrays(0)
    var vertices: int = arrays[Mesh.ARRAY_VERTEX].size()
    if arrays[Mesh.ARRAY_TEX_UV].size() != vertices or arrays[Mesh.ARRAY_TANGENT].size() != 4 * vertices:
        return false
    s.inspect(-1)
    print("Frame 19 verified: 16400 triangles, fitted bounds, UVs, tangents and two 2048 maps")
    return true

func _initialize():
    call_deferred("run")
func run():
    var s=load("res://studio.tscn").instantiate()
    root.add_child(s)
    s.set_process(false)
    var out:=OS.get_environment("STUDIO_CAPTURE")
    var ok:bool=s.samples.size()==101 and s.model.pieces.size()==42
    if not check_frame(s):
        push_error("Frame fit, focus or material regression")
        quit(1)
        return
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
