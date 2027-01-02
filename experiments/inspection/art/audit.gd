# Run outside the viewer using --path experiments/inspection/game --script <absolute path>.
extends SceneTree

func _initialize():
    var model=load("res://model.gd").new()
    model.build()
    var rest:=HashingContext.new()
    rest.start(HashingContext.HASH_SHA256)
    var frame_triangles:=0
    var frame_nodes:=0
    var others:=0
    var valid:bool=model.pieces.size()==42
    for part in model.pieces:
        if part.name=="Frame":
            for node in part.get_children():
                if node is MeshInstance3D:
                    frame_nodes+=1
                    frame_triangles+=node.mesh.get_faces().size()/3
                    if "--candidate" in OS.get_cmdline_user_args():
                        valid=valid and node.material_override is ShaderMaterial
            continue
        others+=1
        rest.update(var_to_bytes([str(part.name),part.transform]))
        for node in part.get_children():
            rest.update(var_to_bytes([node.get_class(),node.transform]))
            if node is MeshInstance3D:
                for index in node.mesh.get_surface_count():
                    rest.update(var_to_bytes(node.mesh.surface_get_arrays(index)))
            elif node is MultiMeshInstance3D:
                rest.update(var_to_bytes(node.multimesh.mesh.surface_get_arrays(0)))
                rest.update(var_to_bytes([node.multimesh.instance_count,node.multimesh.buffer]))
            elif node is Label3D:
                rest.update(node.text.to_utf8_buffer())
    valid=valid and others==41 and frame_triangles>0
    if "--candidate" in OS.get_cmdline_user_args():
        valid=valid and frame_nodes==1 and frame_triangles==19000
    print("FRAME meshes=",frame_nodes," triangles=",frame_triangles)
    print("OTHERS ",others," ",rest.finish().hex_encode())
    model.free()
    quit(0 if valid else 1)
