extends SceneTree
const Record=preload("res://character_record.gd")
const NONCE="0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
func _initialize():
    call_deferred("run")
func run():
    if OS.get_environment("BZ_TEST_PROFILE")!="1":
        push_error("Use bash play.sh --test for isolated persistence tests")
        quit(1)
        return
    var a:=Record.defaults()
    a.skin="40261c"
    a.complexion="cool"
    a.pallor=90
    var expected:=Record.create_record(NONCE,"Persistence test",a)
    var args:=OS.get_cmdline_user_args()
    if args==PackedStringArray(["write"]):
        var result:=Record.save(expected)
        if result.ok:
            print("PASS: wrote independent-process test record")
            quit(0)
            return
    elif args==PackedStringArray(["read"]):
        var found:=Record.list_records()
        if found.rejected==0 and found.records.size()==1 and found.records[0].record==expected:
            var lab=load("res://lab.tscn").instantiate()
            root.add_child(lab)
            if lab.character_editor.load_path(found.records[0].path) and lab.appearance==expected.appearance and lab.character_editor.current_record()==expected:
                print("PASS: separate Godot process restored exact record, appearance and identity")
                quit(0)
                return
    push_error("Independent process persistence-check failed")
    quit(1)
