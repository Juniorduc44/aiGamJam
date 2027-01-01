extends SceneTree
var failed := 0

func expect(ok: bool, tag: String):
    if not ok:
        printerr("FAIL ",tag)
        failed += 1

func _initialize():
    call_deferred("run")

func run():
    var folder := OS.get_environment("DEAD_SIGNAL_LOGS")
    if not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder):
        printerr("Set DEAD_SIGNAL_LOGS to a fresh temporary directory")
        quit(2)
        return
    for path in ["res://range/bay.tscn","res://main.tscn"]:
        var bay = load(path).instantiate()
        root.add_child(bay)
        if path=="res://main.tscn":
            bay.begin_run()
        for n in 5:
            await physics_frame
        var p = bay.player
        if bay.report.ranged:
            expect(bay.subjects.size()==6,"six trainers")
            p.pending = true
            expect(p.try_fire(),"chest shot")
            p.pending = true
            expect(not p.try_fire(),"cooldown")
            p.shot_left = 0
            p.ammo = 0
            p.pending = true
            expect(not p.try_fire(),"dry")
            p.ammo = 1
            p.yaw = PI/2
            p.rotation.y = PI/2
            p.pending = true
            expect(p.try_fire(),"wall shot")
        else:
            p.try_fire()
        expect(bay.report.audio.clips.shot.data.size()>40000,"shot waveform")
        for n in 2:
            var key := InputEventKey.new()
            key.keycode = KEY_F8
            key.pressed = true
            root.push_input(key)
            await process_frame
            key.pressed = false
            root.push_input(key)
            var file := "DeadSignal_E02.03_%s_%03d.zip" % [bay.report.session,n+1]
            var zip := ZIPReader.new()
            if zip.open(folder.path_join(file))!=OK:
                expect(false,"F8 archive")
                continue
            var summary := zip.read_file("summary.txt").get_string_from_utf8()
            expect(summary.contains(bay.report.session),"summary")
            var rows := zip.read_file("events.jsonl").get_string_from_utf8().strip_edges().split("\n")
            var shots := 0
            for i in rows.size():
                var e = JSON.parse_string(rows[i])
                expect(e.seq==i+1,"event order")
                if e.type=="shot":
                    shots += 1
            expect(shots==(2 if bay.report.ranged else 1),"committed shots")
            if bay.report.ranged:
                var history = JSON.parse_string(zip.read_file("interactions.json").get_string_from_utf8())
                expect(history.size()==4 and history[0].damage==25 and history[1].rejected=="Cooldown" and history[2].rejected.begins_with("Empty") and history[3].result=="Surface hit","reconcile presses")
            zip.close()
        bay.free()
        await process_frame
    print("F8 failures: ",failed)
    quit(1 if failed else 0)
