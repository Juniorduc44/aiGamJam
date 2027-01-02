extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, title: String):
    checks += 1
    if not ok:
        failures += 1
        push_error(title)

func key(code):
    var event := InputEventKey.new()
    event.physical_keycode = code
    event.keycode = code
    event.pressed = true
    return event

func tap(code):
    var event = key(code)
    root.push_input(event)
    event.pressed = false
    root.push_input(event)

func _initialize():
    run.call_deferred()

func run():
    var path := OS.get_cache_dir().path_join("dead-signal-test-%d.cfg" % OS.get_process_id())
    OS.set_environment("DEAD_SIGNAL_KEYS",path)
    var bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    for tick in 20:
        await physics_frame
    var menu = bay.controls
    tap(KEY_ESCAPE)
    var original = bay.drill_id
    check(bay.help_panel.visible and bay.resume_button.has_focus(),"pause focuses resume")
    check(bay.drill_buttons.size() == 10 and bay.drill_buttons[1].badge.visible,"show current drill")
    tap(KEY_ENTER)
    check(bay.status == "running" and bay.drill_id == original,"resume keeps attempt")
    tap(KEY_ESCAPE)
    var click := InputEventMouseButton.new()
    click.button_index = MOUSE_BUTTON_LEFT
    click.pressed = true
    var before_click = bay.report.events.size()
    bay.report._input(click)
    check(bay.report.events.size() == before_click,"pause menu click is not fire")
    tap(KEY_LEFT)
    tap(KEY_ENTER)
    check(menu.panel.visible and menu.buttons.move_forward.has_focus(),"open controls with keys")
    tap(KEY_RIGHT)
    tap(KEY_ENTER)
    check(menu.listening == "crouch","keyboard navigation to crouch")
    var count = bay.report.events.size()
    tap(KEY_4)
    tap(KEY_F8)
    tap(KEY_F9)
    check(menu.listening == "crouch" and bay.drill == 1 and bay.report.exports == 0,"reserved keys stay in menu")
    tap(KEY_Z)
    check(menu.conflict == "prone" and menu.bindings.crouch == KEY_C,"first press warns")
    tap(KEY_ESCAPE)
    check(menu.listening == "" and menu.panel.visible,"escape cancels assignment")
    menu.listen("crouch")
    tap(KEY_Z)
    tap(KEY_Z)
    check(menu.hints("C Z") == "Z C","confirmed swap updates both hints")
    menu.listen("crouch")
    tap(KEY_CTRL)
    menu.listen("move_forward")
    tap(KEY_UP)
    check(menu.hints("WASD C Z") == "Up A S D Ctrl C","mapped prompts")
    check(bay.report.events.size() == count,"captured keys stay private")
    tap(KEY_ESCAPE)
    check(bay.status == "paused" and not menu.panel.visible,"return to pause")
    check(menu.opener.has_focus() and bay.help_panel.visible,"restore menu focus")
    var prior = bay.report.events.size()
    tap(KEY_UP)
    check(bay.report.events.size() == prior,"menu navigation stays out of actions")
    tap(KEY_ESCAPE)
    tap(KEY_Z)
    check(not bay.player.prone and not bay.player.crouched,"former key released")
    tap(KEY_CTRL)
    check(bay.player.crouched,"new crouch binding")
    check(bay.report.events.any(func(e): return e.type == "control" and e.data.key == "C"),"report preserves crouch action")
    tap(KEY_C)
    check(bay.player.prone,"swapped prone binding")
    tap(KEY_ESCAPE)
    bay.drill_buttons[1].row.pressed.emit()
    check(bay.status == "running" and bay.drill_id == original and bay.player.prone,"active drill keeps posture")
    tap(KEY_ESCAPE)
    bay.drill_buttons[0].row.grab_focus()
    tap(KEY_LEFT)
    check(bay.drill_buttons[5].row.has_focus(),"drill columns line up")
    tap(KEY_ENTER)
    check(bay.status == "running" and bay.drill == 5 and not bay.help_panel.visible,"select new drill")
    tap(KEY_ESCAPE)
    check(bay.drill_buttons[5].badge.visible and not bay.drill_buttons[1].badge.visible,"active marker moves")
    bay.free()
    var arena = load("res://main.tscn").instantiate()
    root.add_child(arena)
    menu = arena.controls
    check(menu.bindings.crouch == KEY_CTRL and menu.bindings.move_forward == KEY_UP,"reload shared settings")
    check(key(KEY_UP).is_action_pressed("move_forward") and not key(KEY_W).is_action_pressed("move_forward"),"movement remapped")
    menu.opener.pressed.emit()
    menu.listen("jump")
    tap(KEY_ENTER)
    check(arena.status == "menu" and menu.bindings.jump == KEY_ENTER,"menu focus cannot start game during capture")
    menu.restore.pressed.emit()
    check(key(KEY_W).is_action_pressed("move_forward") and not key(KEY_UP).is_action_pressed("move_forward"),"reset input map")
    tap(KEY_ESCAPE)
    check(arena.overlay.visible and menu.opener.has_focus(),"return to extraction")
    arena.view_button.pressed.emit()
    check(arena.player.third_person,"camera toggle")
    arena.menu_button.pressed.emit()
    tap(KEY_ESCAPE)
    check(arena.status == "paused" and arena.overlay.visible and arena.menu_button.has_focus(),"extraction pause")
    tap(KEY_ENTER)
    check(arena.status == "running" and not arena.overlay.visible,"extraction resume")
    var saved := ConfigFile.new()
    check(saved.load(path) == OK and saved.get_value("keyboard","crouch") == KEY_C,"reset persists")
    arena.free()
    saved.set_value("keyboard","crouch",KEY_ESCAPE)
    saved.set_value("keyboard","jump",KEY_J)
    saved.save(path)
    arena = load("res://main.tscn").instantiate()
    root.add_child(arena)
    check(arena.controls.bindings == arena.controls.DEFAULTS,"invalid profile falls back as a unit")
    arena.free()
    DirAccess.remove_absolute(path)
    print("Menu and keyboard checks: ", checks,"   failures: ", failures)
    quit(int(failures > 0))
