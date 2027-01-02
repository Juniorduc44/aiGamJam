extends Node
# Only in-game actions and simulation state. No global input, raw text, paths or account data.
var scene
var ranged := false
var events := []
var session := Crypto.new().generate_random_bytes(10).hex_encode()
var sequence := 0
var exports := 0
var folder := OS.get_environment("DEAD_SIGNAL_LOGS")
var feedback := Label.new()
var hide_at := 0
var previous := {}
var actors := {}
var last_sample := -1000
var start := Time.get_ticks_msec()
var audio := preload("res://scripts/shot_audio.gd").new()

func _ready():
    scene = get_parent()
    ranged = scene.has_method("reset_drill")
    if folder.is_empty():
        folder = ProjectSettings.globalize_path("res://logs")
    add_child(audio)
    scene.player.fired.connect(audio.fire)
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)
    layer.add_child(feedback)
    feedback.position = Vector2(22,105)
    scene._font(feedback,19,Color("#ffdf83"))
    var automated := OS.get_environment("DEAD_SIGNAL_AUTOMATED")=="1" or DisplayServer.get_name()=="headless" or "--script" in OS.get_cmdline_args()
    record("start",{"automated":automated,"mode":"range" if ranged else "extraction","visual":scene.player.art if ranged else "E01","sound":audio.source,"audio":AudioServer.get_driver_name()})

func record(kind: String, details: Dictionary = {}):
    sequence += 1
    var entry := {"seq":sequence,"ms":Time.get_ticks_msec()-start,"tick":Engine.get_physics_frames(),"type":kind,"data":details.duplicate(true)}
    if ranged:
        entry.drill_id = scene.drill_id
        entry.drill = scene.drill
    events.append(entry)

func point(v: Vector3) -> Array:
    return [snappedf(v.x,.001),snappedf(v.y,.001),snappedf(v.z,.001)]

func state() -> Dictionary:
    var p = scene.player
    var result := {"status":scene.status,"hp":p.health,"ammo":p.ammo,"reserve":p.reserve,"kills":p.kills,"view":3 if p.third_person else 1,"reloading":p.reload_left>0}
    if ranged:
        result.merge({"presses":p.presses,"shots":p.shots,"contacts":p.contacts,"item":p.copies[p.slot].id,"player":p.body.actor_id,"targets":scene.subjects.size(),"drill_id":scene.drill_id})
    else:
        result.merge({"cells":scene.recovered,"shots":scene.shot_count,"result":scene.result_text})
    return result

func observe(force := false):
    var current := state()
    if current != previous:
        record("state",current)
        previous = current
    var now := Time.get_ticks_msec()
    var sample := force or now-last_sample >= 250
    var p = scene.player
    var positions := {}
    if ranged:
        for a in scene.subjects:
            var detail := [a.state,a.cue,a.hp,a.speed(),a.seen_part.is_empty(),a.senses.locked,a.senses.sight_range,a.senses.corner>=0]
            if actors.get(a.actor_id)!=detail:
                actors[a.actor_id] = detail
                record("actor",{"awareness":a.evidence,"perception":a.senses.state,"locked":a.senses.locked,"range":a.senses.sight_range,"corner":a.senses.corner,"id":a.actor_id,"kind":a.kind,"state":a.state,"cue":a.cue,"hp":a.hp,"speed":a.speed(),"at":point(a.position),"memory":point(a.memory),"part":a.seen_part,"strike":a.strike_id})
            if sample:
                positions[a.actor_id] = point(a.position)
    elif sample:
        for a in scene.enemies.get_children():
            positions[str(a.get_instance_id())] = point(a.position)
    if sample and (force or scene.status=="running"):
        last_sample = now
        if ranged:
            record("pose",p.pose())
        if ranged:
            var v = p.visual
            record("presentation",{"compact":v.compact,"aim":v.blend,"locked":v.locked,"travel":v.travel,"item":p.copies[p.slot].id})
        record("movement",{"at":point(p.position),"velocity":point(p.velocity),"aim":point(-p.camera.global_basis.z),"actors":positions,"fps":Engine.get_frames_per_second()})

func _physics_process(_dt):
    observe()
    if feedback.visible:
        feedback.position = Vector2(22,105) if scene.status == "running" else Vector2(72,685)
    if feedback.visible and Time.get_ticks_msec()>hide_at:
        feedback.hide()

func note(msg: String):
    feedback.text = msg
    feedback.show()
    hide_at = Time.get_ticks_msec()+5500
    print(msg)

func _input(event):
    if scene.controls.panel.visible:
        return
    if event is InputEventKey and event.pressed and not event.echo:
        var key = scene.controls.canonical(event)
        if key == KEY_F8:
            get_viewport().set_input_as_handled()
            export_zip()
            return
        if key == KEY_F9:
            get_viewport().set_input_as_handled()
            if DirAccess.make_dir_recursive_absolute(folder)!=OK or OS.shell_open(folder)!=OK:
                note("Open logs/ beside play.sh manually")
            return
        if scene.status not in ["running","down"] and key != KEY_ESCAPE:
            return
        if key in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_H,KEY_B,KEY_N,KEY_G,KEY_C,KEY_Z,KEY_F,KEY_T,KEY_E,KEY_ESCAPE]:
            record("control",{"key":OS.get_keycode_string(key),"status":scene.status})
    if scene.status != "running":
        return
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT:
        record("zoom",{"held":event.pressed})
    for action in ["move_left","move_right","move_back","move_forward","sprint","dash","jump","reload","fire","switch_view"]:
        if event.is_action_pressed(action) or event.is_action_released(action):
            record("input",{"action":action,"held":event.is_pressed(),"status":scene.status})

func export_zip() -> String:
    observe(true)
    exports += 1
    var file := "DeadSignal_E02.03_%s_%03d.zip" % [session,exports]
    var path := folder.path_join(file)
    var zip := ZIPPacker.new()
    if DirAccess.make_dir_recursive_absolute(folder)!=OK or zip.open(path+".tmp")!=OK:
        note("F8 failed. Check write access to logs/ beside play.sh")
        return ""
    var summary := "Dead Signal E02.03    %s    report %d\n" % [session,exports]
    summary += "Session through F8, %d events. Time is milliseconds since launch.\n" % sequence
    summary += JSON.stringify(state(),"  ")+"\n"
    var timeline := PackedStringArray()
    var count := {}
    for e in events:
        timeline.append(JSON.stringify(e))
        var tag: String = e.data.get("rejected",e.type)
        count[tag] = count.get(tag,0)+1
    summary += "Event counts including rejection reasons\n"+JSON.stringify(count,"  ")+"\n"
    var files := {"summary.txt":summary,"events.jsonl":"\n".join(timeline)+"\n"}
    if ranged:
        files["interactions.json"] = JSON.stringify(scene.player.history,"  ")
        files["incoming.json"] = JSON.stringify(scene.impacts,"  ")
    var ok := true
    for key in files:
        if zip.start_file(key)!=OK or zip.write_file(files[key].to_utf8_buffer())!=OK or zip.close_file()!=OK:
            ok = false
            break
    if zip.close()!=OK or not ok or DirAccess.rename_absolute(path+".tmp",path)!=OK:
        DirAccess.remove_absolute(path+".tmp")
        note("F8 failed. Check disk space and permissions")
        return ""
    var evaluator := OS.get_environment("DEAD_SIGNAL_EVALUATOR")
    if not evaluator.is_empty() and not events[0].data.automated and FileAccess.file_exists(evaluator):
        var pid := OS.create_process("python3",PackedStringArray([evaluator,folder,"--progress","--quiet"]))
        if pid==-1:
            push_warning("Checklist refresh unavailable. The F8 archive was saved.")
    note("Saved logs/"+file+"    /    F9 opens folder")
    return path
