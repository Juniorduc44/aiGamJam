extends CanvasLayer

# Physical defaults double as stable identifiers for range prompts and F8 events.
const DEFAULTS := {
    "move_forward": KEY_W, "move_left": KEY_A, "move_back": KEY_S, "move_right": KEY_D,
    "sprint": KEY_SHIFT, "jump": KEY_SPACE, "dash": KEY_Q, "reload": KEY_R, "switch_view": KEY_V,
    "crouch": KEY_C, "prone": KEY_Z, "interact": KEY_E, "swap_pistol": KEY_F, "drop": KEY_G,
    "toggle_gate": KEY_B, "call": KEY_N, "hit_regions": KEY_H, "reset_drill": KEY_T
}
const TIP := "Choose an action, then press a key.   Esc cancels.   Changes save automatically."
var bindings := DEFAULTS.duplicate()
var path := OS.get_environment("DEAD_SIGNAL_KEYS")
var panel := ColorRect.new()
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
        item.text = hints(item.get_meta("template"))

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
    item.text = hints(template)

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
        buttons[listening].text = OS.get_keycode_string(bindings[listening])
    listening = action
    conflict = ""
    message.text = TIP
    if action != "":
        buttons[action].text = "Press key"
        message.text = "Assign " + action.capitalize() + "   /   Esc cancels"

func _input(event):
    if not panel.visible or not event is InputEventKey:
        return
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

func close_menu():
    listen("")
    panel.hide()

func _process(_delta):
    opener.visible = get_parent().status in ["menu","paused","won","lost"] and not panel.visible

func label_at(title, x, y, font_size, color):
    var item := Label.new()
    panel.add_child(item)
    item.position = Vector2(x,y)
    item.text = title
    item.add_theme_font_size_override("font_size",font_size)
    item.add_theme_color_override("font_color",Color(color))
    return item

func button_at(parent, button, title, x, y, callback):
    parent.add_child(button)
    button.text = title
    button.position = Vector2(x,y)
    button.size = Vector2(194,39)
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size",18)
    button.pressed.connect(callback)
    return button

func build_menu():
    button_at(self,opener,"Keyboard controls",965,35,func():
        listen("")
        panel.show())
    opener.hide()
    add_child(panel)
    panel.color = Color("#0b141b")
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    panel.hide()
    label_at("KEYBOARD",142,33,32,"#93f0cf")
    message = label_at(TIP,142,85,20,"#ffe1a9")
    label_at("MOVEMENT  /  COMBAT",142,144,17,"#a1c1d5")
    label_at("RANGE",689,144,17,"#a1c1d5")
    var i := 0
    for action in DEFAULTS:
        var x := 142 if i < 9 else 689
        var y := 178 + 47 * (i % 9)
        label_at(action.capitalize(),x,y+6,20,"#ffffff")
        buttons[action] = button_at(panel,Button.new(),"",x+250,y,listen.bind(action))
        i += 1
    button_at(panel,restore,"Restore defaults",142,638,func():
        bindings = DEFAULTS.duplicate()
        save_layout())
    button_at(panel,Button.new(),"Back   /   Esc",939,638,close_menu)
    label_at("LMB  Fire      RMB  Aim      0–9  Drills      F8 / F9  Logs",407,646,18,"#a1c1d5")
