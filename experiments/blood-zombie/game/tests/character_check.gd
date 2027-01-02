extends SceneTree
const Record=preload("res://character_record.gd")
var errors: Array[String]=[]
var test_dir: String

func _initialize():
    call_deferred("check")

func require(condition: bool, message: String):
    if not condition: errors.append(message)

func check():
    test_dir="user://character-tests/"+Record.new_nonce()
    var a:=Record.defaults()
    var id1:=Record.new_nonce()
    var id2:=Record.new_nonce()
    var first:=Record.create_record(id1,"Subject A",a)
    var other:=Record.create_record(id2,"Subject B",a)
    require(first.character_id!=other.character_id,"independent identity IDs")
    require(first.build_hash==other.build_hash,"matching appearances produce matching build hashes")
    require(first.revision_hash!=other.revision_hash,"revision includes identity")
    require(Record.verify(JSON.parse_string(JSON.stringify(first)))==first,"canonical serialization round-trip")
    var reversed: Dictionary={}
    var keys:=a.keys()
    keys.reverse()
    for key in keys: reversed[key]=a[key]
    require(Record.appearance_hash(a)==Record.appearance_hash(reversed),"hash ignores key order")
    for key in a:
        var changed:=a.duplicate(true)
        if key in Record.COLOR_FIELDS:
            changed[key]="123456"
        elif key=="complexion":
            changed[key]="cool"
        elif key=="hair_style":
            changed[key]="bald"
        else:
            changed[key]=a[key]+1
        require(Record.appearance_hash(changed)!=first.build_hash and not Record.appearance_hash(changed).is_empty(),"hash changes for "+key)
    var bad:=a.duplicate(true)
    bad.height=116
    require(Record.normalize(bad).is_empty(),"out-of-range proportion rejected")
    bad=a.duplicate(true)
    bad.height=100.25
    require(Record.normalize(bad).is_empty(),"fractional integer rejected")
    bad=a.duplicate(true)
    bad.skin="nothex"
    require(Record.normalize(bad).is_empty(),"invalid color rejected")
    bad=a.duplicate(true)
    bad.extra=1
    require(Record.normalize(bad).is_empty(),"unknown build field rejected")
    var deep:=a.duplicate(true)
    deep.skin="362119"
    deep.complexion="cool"
    deep.pallor=100
    var pale:=deep.duplicate(true)
    pale.skin="fff4ec"
    require(Record.finished_skin(deep).v<.4 and Record.finished_skin(pale).v>.75,"dark pallor preserves deep skin while pale skin stays light")
    deep.pallor=0
    require(Record.finished_skin(deep).is_equal_approx(Color.html(deep.skin)),"zero pallor exactly base color")
    var revised:=a.duplicate(true)
    revised.skin="362119"
    revised.pallor=85
    revised.complexion="cool"
    revised.height=115
    revised.build=130
    revised.head_width=125
    revised.jaw_width=110
    revised.nose_width=130
    revised.eye_spacing=80
    revised.hair_style="bald"
    revised.shirt="bb6a38"
    var second:=Record.create_record(id1,"Subject A",revised)
    require(first.character_id==second.character_id and first.build_hash!=second.build_hash and first.revision_hash!=second.revision_hash,"identity stable across appearance revision")
    var saved:=Record.save(first,test_dir)
    require(saved.ok and Record.read(saved.get("path",""))==first,"save and verify file")
    var saved2:=Record.save(second,test_dir)
    require(saved2.ok and Record.read(saved2.get("path",""))==second,"save changed build")
    require(Record.list_records(test_dir).records.size()==2,"prior revision retained")
    require(Record.save(first,test_dir).ok and Record.list_records(test_dir).records.size()==2,"repeat save idempotent")
    var tampered:=first.duplicate(true)
    tampered.appearance.skin="ffffff"
    require(Record.verify(tampered).is_empty(),"modified appearance without hash rejected")
    tampered=first.duplicate(true)
    tampered.character_id=other.character_id
    require(Record.verify(tampered).is_empty(),"modified ID rejected")
    var dest: String=saved.path
    var f:=FileAccess.open(dest,FileAccess.WRITE)
    f.store_string(JSON.stringify(tampered))
    f.close()
    require(Record.read(dest).is_empty() and Record.list_records(test_dir).rejected==1,"corrupt record withheld from library")
    require(not Record.save(first,test_dir).ok,"corrupt existing revision not silently overwritten")

    var lab=load("res://lab.tscn").instantiate()
    root.add_child(lab)
    lab.set_process(false)
    var ui=lab.character_editor
    require(lab.apply_appearance(revised),"apply modified appearance")
    require(lab.regions.size()==19 and lab.root_rig.scale.is_equal_approx(Vector3.ONE*1.15),"rig anatomy unchanged; requested height applied")
    var shape: BoxShape3D=lab.regions.chest.get_node("HitRegion/CollisionShape3D").shape
    require(is_equal_approx(shape.size.x,.45*1.3),"chest hit box width follows body width")
    var jaw: Vector3=lab.face_parts.jaw.scale
    lab.apply_appearance(revised)
    require(jaw.is_equal_approx(lab.face_parts.jaw.scale),"repeated apply has no cumulative scaling")
    require(not lab.hair_nodes.patchy.visible and not lab.hair_nodes.buzz.visible and not lab.hair_nodes.short.visible,"bald hides all styles")
    for entry in lab.model_materials:
        if entry.role=="skin" and entry.shade==0:
            require(entry.mesh.material_override.albedo_color.is_equal_approx(Record.finished_skin(revised)),"skin material applied")
        if entry.role=="shirt" and entry.shade==0:
            require(entry.mesh.material_override.albedo_color.is_equal_approx(Color.html(revised.shirt)),"shirt material applied")
    var foot: Vector3=lab.regions.left_foot.global_position
    for i in range(121):
        lab.animate_at(float(i)/30.0)
        require(lab.regions.left_foot.global_position.is_equal_approx(foot),"customized rig fixed foot")
    # Actual editor signals and read-back path, not just data API.
    ui.swatches[0].pressed.emit()
    require(ui.appearance.skin=="241612" and lab.appearance.skin==ui.appearance.skin,"skin preset signal updates rig")
    ui.controls.pallor.value=92
    require(ui.appearance.pallor==92 and lab.appearance.pallor==92,"pallor slider signal")
    require(ui.load_path(saved2.path) and ui.current_record()==second and lab.appearance==revised,"load exact saved appearance and identity")
    var region_ids: Array[String]=[]
    for key in lab.regions:
        var region: Area3D=lab.regions[key].get_node("HitRegion")
        var rid: String=region.get_meta("region_id")
        require(not region_ids.has(rid) and rid==Record.region_id(second.character_id,key),"stable unique region ID "+key)
        region_ids.append(rid)
    ui.controls.eyes.color_changed.emit(Color.html("aabbcc"))
    require(ui.appearance.eyes=="aabbcc","custom picker signal")
    require(lab.regions.head.get_node("HitRegion").get_meta("region_id")==Record.region_id(second.character_id,"head"),"region ID stable after appearance edit")
    ui.set_value("eyes",revised.eyes)
    ui.tab_buttons[1].pressed.emit()
    require(ui.active_tab==1 and ui.pages[1].visible and not ui.pages[0].visible,"tab buttons route correctly")
    ui.begin_new(true)
    require(ui.current_record().character_id!=second.character_id and ui.current_record().build_hash==second.build_hash,"duplicate preserves appearance but changes identity")
    require(lab.regions.head.get_node("HitRegion").get_meta("region_id")!=Record.region_id(second.character_id,"head"),"duplicate changes anatomical identity")
    lab.set_editor_visible(false)
    require(not ui.panel.visible and not lab.editor_visible,"observation mode retains rig and hides editor")
    lab.set_editor_visible(true)
    # Leave no test records in personal library.
    for entry in DirAccess.get_files_at(test_dir):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(test_dir.path_join(entry)))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(test_dir))
    if errors.is_empty():
        print("PASS: all appearance fields, canonical hashes, independent identities, revisions, corrupt-file rejection, live rig, skin/pallor controls, reload and duplicate")
    else:
        for e in errors: push_error(e)
    quit(0 if errors.is_empty() else 1)
