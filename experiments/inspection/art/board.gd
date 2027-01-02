# Export a contact sheet of individual display pieces for Blender review.
extends SceneTree

func _initialize():
    call_deferred("run")

func run():
    var s=load("res://studio.tscn").instantiate()
    if "--candidate" in OS.get_cmdline_user_args():
        s.model.free()
        s.model=load("res://candidate.gd").new()
    root.add_child(s)
    s.set_process(false)
    var board=Node3D.new()
    root.add_child(board)
    for i in s.model.pieces.size():
        var piece=s.model.pieces[i]
        var basis=Basis(Vector3.RIGHT,.28)*Basis(Vector3.UP,.46)
        if "--side" in OS.get_cmdline_user_args(): basis=Basis.IDENTITY
        var k= minf(1.69/s.sizes[i],1.02/maxf(.01,s.extent_y(i) if i<11 else s.sizes[i]))
        var pos=Vector3((i%7-3)*2.0,(2.5-i/7)*1.44,0)
        var anchor=Transform3D(basis.scaled(Vector3.ONE*k),pos-basis*s.centers[i]*k)
        var count=0
        for child in piece.get_children():
            if child is MeshInstance3D:
                var copy=MeshInstance3D.new()
                copy.mesh=child.mesh
                copy.material_override=child.material_override
                board.add_child(copy)
                copy.transform=anchor*child.transform
                count+=child.mesh.get_faces().size()/3
        print(i+1," | ",piece.name," | ",count)
    var doc=GLTFDocument.new()
    var state=GLTFState.new()
    if doc.append_from_scene(board,state)!=OK:
        quit(1)
        return
    quit(doc.write_to_filesystem(state,OS.get_cmdline_user_args()[0]))
