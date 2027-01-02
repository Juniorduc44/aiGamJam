extends SceneTree
func _initialize():
    call_deferred("run")

func capture(path: String) -> bool:
    for i in range(5):
        await RenderingServer.frame_post_draw
    return root.get_texture().get_image().save_png(path)==OK

func run():
    var out:=OS.get_environment("BZ_FRAMES")
    if out.is_empty() or OS.get_environment("BZ_TEST_PROFILE")!="1":
        push_error("BZ_FRAMES and isolated BZ_TEST_PROFILE=1 required")
        quit(1)
        return
    var Record=preload("res://character_record.gd")
    var initial:=Record.list_records()
    if not initial.records.is_empty() or initial.rejected!=0:
        push_error("Capture requires an empty isolated character library")
        quit(1)
        return
    var lab=load("res://lab.tscn").instantiate()
    root.add_child(lab)
    var ui=lab.character_editor
    lab.freeze=true
    lab.yaw=.13
    lab.seconds=.8
    ui.name_input.text="Subject 01 — Ash"
    ui.set_value("skin","4d3025")
    ui.set_complexion("cool",85)
    ui.set_value("hair_style","short")
    ui.set_value("shirt","456362")
    ui.save_button.pressed.emit()
    if ui.is_dirty() or not await capture(out+"/character_ash.png"):
        push_error("Save or appearance capture failed")
        quit(1)
        return
    ui.begin_new(true)
    ui.name_input.text="Subject 02 — Pallid"
    ui.set_value("skin","f9e7db")
    ui.set_complexion("cool",90)
    ui.set_value("hair_style","bald")
    ui.set_value("eyes","6b9d98")
    ui.set_value("shirt","665044")
    ui.set_value("pants","394849")
    ui.set_value("height",108)
    ui.set_value("build",90)
    ui.set_value("head_width",94)
    ui.set_value("nose_width",116)
    ui.save_button.pressed.emit()
    lab.focus_head=true
    lab.seconds=2.0
    if ui.is_dirty() or not await capture(out+"/character_pallid.png"):
        push_error("Save or face capture failed")
        quit(1)
        return
    lab.focus_head=false
    lab.yaw=.53
    ui.select_tab(1)
    if not await capture(out+"/character_shape.png"):
        quit(1)
        return
    ui.select_tab(2)
    if ui.library_items.size()!=2 or not await capture(out+"/character_library.png"):
        push_error("Expected two verified library revisions")
        quit(1)
        return
    # Load second item from the actual library and verify the state.
    var wanted: Dictionary=ui.library_items[1].record
    ui.library_list.select(1)
    ui.request_load()
    if ui.current_record()!=wanted:
        push_error("Library activation did not restore exact identity/build")
        quit(1)
        return
    print("PASS: rendered four editor views and saved/loaded two verified records")
    quit()
