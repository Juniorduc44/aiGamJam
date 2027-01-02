extends CanvasLayer

# Physical defaults double as stable identifiers for range prompts and F8 events.
const DEFAULTS := {
    "move_forward": KEY_W, "move_left": KEY_A, "move_back": KEY_S, "move_right": KEY_D,
    "sprint": KEY_SHIFT, "jump": KEY_SPACE, "dash": KEY_Q, "reload": KEY_R, "switch_view": KEY_V,
    "crouch": KEY_C, "prone": KEY_Z, "interact": KEY_E, "swap_pistol": KEY_F, "drop": KEY_G,
    "toggle_gate": KEY_B, "call": KEY_N, "hit_regions": KEY_H, "reset_drill": KEY_T
}
const TIP := "Select a key to change it. Changes save automatically."
var bindings := DEFAULTS.duplicate()
var path := OS.get_environment("DEAD_SIGNAL_KEYS")
const Menu = preload("res://scripts/menu.gd")
var panel := Menu.new()
var opener := Button.new()
var restore := Button.new()
var message: Label
var buttons := {}
var listening := ""
var conflict := ""
var tokens := RegEx.new()
var replacements := {}

func _ready():
    layer = 20
    if path.is_empty() and DisplayServer.get_name() != "headless" and OS.get_environment("DEAD_SIGNAL_AUTOMATED") != "1" and not "--script" in OS.get_cmdline_args():
        path = "user://keyboard.cfg"
    var config := ConfigFile.new()
    if not path.is_empty() and config.load(path) == OK:
        var saved := {}
        for action in DEFAULTS:
            var code = config.get_value("keyboard",action,DEFAULTS[action])
            if typeof(code) != TYPE_INT or not allowed(code) or saved.values().has(code):
                saved.clear()
                break
            saved[action] = code
        if not saved.is_empty():
            bindings = saved
    tokens.compile("\\b(WASD|Shift|SHIFT|Space|[WASDQRVCZEFGBNHT])\\b")
    build_menu()
    apply_layout()

func allowed(code: int) -> bool:
    if code in [KEY_NONE,KEY_UNKNOWN,KEY_ESCAPE,KEY_F8,KEY_F9] or (code >= KEY_0 and code <= KEY_9):
        return false
    if code >= KEY_SPACE and code <= KEY_ASCIITILDE:
        return true
    if (code >= KEY_F1 and code <= KEY_F12) or (code >= KEY_KP_MULTIPLY and code <= KEY_KP_9):
        return true
    return code in [KEY_SHIFT,KEY_CTRL,KEY_ALT,KEY_TAB,KEY_ENTER,KEY_BACKSPACE,
        KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_INSERT,KEY_DELETE,KEY_HOME,KEY_END,
        KEY_PAGEUP,KEY_PAGEDOWN,KEY_KP_ENTER]

func canonical(event: InputEventKey) -> int:
    var code := event.physical_keycode if event.physical_keycode else event.keycode
    var action = bindings.find_key(code)
    if action != null:
        return DEFAULTS[action]
    return KEY_NONE if DEFAULTS.values().has(code) else code

func apply_layout():
    replacements.clear()
    for action in bindings:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        Input.action_release(action)
        InputMap.action_erase_events(action)
        var event := InputEventKey.new()
        event.physical_keycode = bindings[action]
        InputMap.action_add_event(action,event)
        var title := OS.get_keycode_string(bindings[action])
        buttons[action].text = title
        if bindings[action] != DEFAULTS[action]:
            replacements[OS.get_keycode_string(DEFAULTS[action])] = title
    if replacements.has("Shift"):
        replacements["SHIFT"] = replacements["Shift"]
    var movement := hints("W A S D")
    if movement != "W A S D":
        replacements["WASD"] = movement
    for item in get_tree().get_nodes_in_group("control_hints"):
        update_hint(item)

func hints(template: String) -> String:
    if replacements.is_empty():
        return template
    var result := template
    var matches := tokens.search_all(template)
    matches.reverse()
    for token in matches:
        if replacements.has(token.get_string()):
            result = result.left(token.get_start()) + replacements[token.get_string()] + result.substr(token.get_end())
    return result

func bind_hint(item, template: String):
    if not item.is_in_group("control_hints"):
        item.add_to_group("control_hints")
    item.set_meta("template",template)
    if item is Label and (item.get_parent() is Menu or item.get_parent() is Button):
        item.set_meta("base_size",item.get_theme_font_size("font_size"))
    update_hint(item)

func update_hint(item):
    item.text = hints(item.get_meta("template"))
    if item.has_meta("base_size"):
        # Keep even long keyboard names inside the menu column.
        var width = item.get_parent().size.x - item.position.x - (20 if item.get_parent() is Button else 72)
        var px = item.get_meta("base_size")
        var font = item.get_theme_font("font")
        while px > 12 and font.get_string_size(item.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > width:
            px -= 1
        item.add_theme_font_size_override("font_size",px)

func save_layout():
    apply_layout()
    listen("")
    var config := ConfigFile.new()
    for action in bindings:
        config.set_value("keyboard",action,bindings[action])
    if path.is_empty() or config.save(path) != OK:
        message.text = "Applied for this session only. Could not save keyboard settings."
    else:
        message.text = "Keyboard settings saved."

func listen(action: String):
    if listening != "":
        Menu.skin(buttons[listening])
        buttons[listening].text = OS.get_keycode_string(bindings[listening])
    listening = action
    conflict = ""
    message.text = TIP
    if action != "":
        Menu.skin(buttons[action],true)
        buttons[action].text = "Press key"
        message.text = "Assign " + action.capitalize() + "   /   Esc cancels"

func _input(event):
    if not panel.visible or not event is InputEventKey:
        return
    if listening == "" and event.keycode != KEY_ESCAPE:
        return # Let Godot navigate buttons with arrows, Tab and Enter.
    get_viewport().set_input_as_handled()
    if not event.pressed or event.echo:
        return
    var code = event.physical_keycode if event.physical_keycode else event.keycode
    if code == KEY_ESCAPE:
        if listening == "":
            close_menu()
        else:
            listen("")
    elif listening != "":
        if not allowed(code):
            conflict = ""
            message.text = "Unavailable key. Esc, 0–9, F8 and F9 are reserved. Try another key."
            return
        var other = bindings.find_key(code)
        if other != null and other != listening:
            if other != conflict:
                conflict = other
                message.text = "Used by " + other.capitalize() + ". Press again to swap, or choose another key."
                return
            bindings[other] = bindings[listening]
        bindings[listening] = code
        save_layout()

func add_opener(menu,x,y,width):
    menu.button("Keyboard controls",x,y,width,50,open_menu,false,opener)

func open_menu():
    listen("")
    opener.get_parent().hide()
    panel.show()
    buttons.move_forward.grab_focus()

func close_menu():
    listen("")
    panel.hide()
    opener.get_parent().show()
    opener.grab_focus()

func build_menu():
    add_child(panel)
    panel.hide()
    panel.heading("SETTINGS","Keyboard controls")
    panel.button("Restore defaults",820,62,200,50,func():
        bindings = DEFAULTS.duplicate()
        save_layout(),false,restore)
    panel.button("Back   ·   Esc",1036,62,172,50,close_menu,true)
    message = panel.caption(TIP,72,134,18,Menu.GOLD)
    for col in 2:
        var left := 72 + col * 580
        panel.card(left,182,556,392)
        panel.caption("MOVEMENT & COMBAT" if col == 0 else "RANGE ACTIONS",left+22,195,15,Menu.MINT)
        for row in 9:
            var action = DEFAULTS.keys()[col*9+row]
            var y := 226 + 38*row
            panel.caption(action.capitalize(),left+22,y+3,18)
            var item = panel.button("",left+333,y,201,31,listen.bind(action))
            item.add_theme_font_size_override("font_size",16)
            buttons[action] = item
            if col == 1:
                var peer = buttons[DEFAULTS.keys()[row]]
                peer.focus_neighbor_right = peer.get_path_to(item)
                item.focus_neighbor_left = item.get_path_to(peer)
    panel.caption("FIXED CONTROLS",72,616,15,Menu.MINT)
    panel.caption("Left click   Fire       Right click   Aim       0–9   Drills       Esc   Menu       F8   Save report       F9   Open logs",72,647,18,Menu.MUTED)
