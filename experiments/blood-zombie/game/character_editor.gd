extends Control
## Character editor shares the BZ01 rig and preserves standalone observation mode.
const Record = preload("res://character_record.gd")
const GOLD := Color("#e8b882")
const MUTED := Color("#a2b1af")
const INK := Color("#e8ece8")
const PANEL := Color("#141e20")
const EDGE := Color("#354549")
const TONES := ["241612","362119","4d3025","663f30","80503b","9e664a","b77e5d","c99070","d6a787","e1b89a","edccb2","f2d8c4","f9e7db","fff4ec"]
const TONE_NAMES := ["Deep espresso","Deep brown","Rich brown","Dark brown","Warm brown","Medium brown","Golden brown","Tan","Light tan","Warm beige","Light beige","Fair","Very fair","Pale"]

var lab: Node3D
var appearance: Dictionary
var nonce := ""
var saved_revision := ""
var controls := {}
var slider_values := {}
var swatches: Array[Button]=[]
var tab_buttons: Array[Button]=[]
var pages: Array[Control]=[]
var active_tab := 0
var syncing := false
var panel: Panel
var header_toggle: Button
var name_input: LineEdit
var identity_line: Label
var build_line: Label
var save_status: Label
var selection_status: Label
var view_status: Label
var pause_button: Button
var anatomy_button: Button
var focus_button: Button
var tone_preview: ColorRect
var base_hex: Label
var library_list: ItemList
var library_items: Array=[]
var library_note: Label
var load_button: Button
var save_button: Button
var confirm: ConfirmationDialog
var next_action: Callable
var last_view_text := ""

func style(bg: Color, border: Color=Color.TRANSPARENT, corner: int=6) -> StyleBoxFlat:
    var s:=StyleBoxFlat.new()
    s.bg_color=bg
    s.border_color=border
    s.set_border_width_all(1)
    s.set_corner_radius_all(corner)
    s.content_margin_left=10
    s.content_margin_right=10
    s.content_margin_top=5
    s.content_margin_bottom=5
    return s

func theme_for_editor() -> Theme:
    var t:=Theme.new()
    t.default_font_size=15
    for cls in ["Label","Button","OptionButton","CheckButton","LineEdit","ItemList"]:
        t.set_color("font_color",cls,INK)
        t.set_color("font_hover_color",cls,INK)
        t.set_color("font_pressed_color",cls,Color("#141e20"))
        t.set_color("font_disabled_color",cls,Color("#6b7979"))
    for cls in ["Button","OptionButton","ColorPickerButton"]:
        t.set_stylebox("normal",cls,style(Color("#233033"),EDGE))
        t.set_stylebox("hover",cls,style(Color("#334448"),GOLD))
        t.set_stylebox("pressed",cls,style(GOLD,GOLD))
        t.set_stylebox("disabled",cls,style(Color("#1c2526"),EDGE))
        t.set_stylebox("focus",cls,style(Color.TRANSPARENT,GOLD))
    t.set_stylebox("normal","LineEdit",style(Color("#10181a"),EDGE))
    t.set_stylebox("focus","LineEdit",style(Color("#10181a"),GOLD))
    t.set_color("caret_color","LineEdit",GOLD)
    t.set_color("font_placeholder_color","LineEdit",MUTED)
    t.set_stylebox("panel","ItemList",style(Color("#10181a"),EDGE))
    t.set_stylebox("selected","ItemList",style(Color("#3d514f"),GOLD))
    t.set_stylebox("selected_focus","ItemList",style(Color("#3d514f"),GOLD))
    t.set_stylebox("slider","HSlider",style(Color("#38474a"),Color.TRANSPARENT,3))
    t.set_stylebox("grabber_area","HSlider",style(Color("#bc8f5d"),Color.TRANSPARENT,3))
    t.set_stylebox("grabber_area_highlight","HSlider",style(GOLD,Color.TRANSPARENT,3))
    t.set_constant("separation","VBoxContainer",7)
    t.set_constant("separation","HBoxContainer",7)
    return t

func fixed(parent: Node, child: Control, pos: Vector2, extent: Vector2):
    parent.add_child(child)
    child.position=pos
    child.size=extent
    return child

func text_label(parent: Node, content: String, px: int=15, color: Color=INK) -> Label:
    var l:=Label.new()
    l.text=content
    l.add_theme_font_size_override("font_size",px)
    l.add_theme_color_override("font_color",color)
    l.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(l)
    return l

func button(parent: Node, title: String, action: Callable, primary: bool=false) -> Button:
    var b:=Button.new()
    b.text=title
    b.custom_minimum_size.y=34
    b.focus_mode=Control.FOCUS_NONE
    if primary:
        b.add_theme_stylebox_override("normal",style(GOLD,GOLD))
        b.add_theme_stylebox_override("hover",style(Color("#f7d0a5"),GOLD))
        b.add_theme_color_override("font_color",Color("#182020"))
        b.add_theme_color_override("font_hover_color",Color("#182020"))
    parent.add_child(b)
    b.pressed.connect(action)
    return b

func row(parent: Node) -> HBoxContainer:
    var h:=HBoxContainer.new()
    parent.add_child(h)
    return h

func separator(parent: Node):
    var h:=HSeparator.new()
    var line:=StyleBoxLine.new()
    line.color=EDGE
    line.thickness=1
    h.add_theme_stylebox_override("separator",line)
    parent.add_child(h)

func section(parent: Node, title: String):
    text_label(parent,title,14,GOLD)

func setup(scene: Node3D):
    lab=scene
    appearance=Record.defaults()
    nonce=Record.new_nonce()
    theme=theme_for_editor()
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var bar:=Panel.new()
    bar.add_theme_stylebox_override("panel",style(Color("#111a1c"),EDGE,0))
    bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
    fixed(self,bar,Vector2(0,0),Vector2(1280,66))
    var title:=text_label(bar,"CHARACTER LAB",24,GOLD)
    title.position=Vector2(24,5)
    var sub:=text_label(bar,"BZ01d  /  ANATOMICAL STUDY",13,MUTED)
    sub.position=Vector2(25,39)
    view_status=text_label(bar,"",14,MUTED)
    view_status.position=Vector2(402,24)
    header_toggle=button(bar,"Observation mode",func(): lab.set_editor_visible(not lab.editor_visible))
    header_toggle.position=Vector2(1083,15)
    header_toggle.size=Vector2(180,36)
    var frame:=Panel.new()
    frame.add_theme_stylebox_override("panel",style(Color("#111a1cee"),EDGE,8))
    frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
    fixed(self,frame,Vector2(16,79),Vector2(262,62))
    var view_label:=text_label(frame,"LIVE RIG  /  19 REGIONS",14,GOLD)
    view_label.position=Vector2(12,7)
    var info:=text_label(frame,"Planted feet · 4-second idle",14,MUTED)
    info.position=Vector2(12,33)

    var toolbar:=Panel.new()
    toolbar.add_theme_stylebox_override("panel",style(Color("#10191bef"),EDGE,8))
    fixed(self,toolbar,Vector2(16,600),Vector2(782,104))
    var tools:=HBoxContainer.new()
    fixed(toolbar,tools,Vector2(12,10),Vector2(758,39))
    for view in [["Front",0.0],["Side",PI/2],["Back",PI]]:
        var angle: float=view[1]
        button(tools,view[0],func(): lab.yaw=angle)
    focus_button=button(tools,"Face close-up",func(): lab.focus_head=not lab.focus_head; refresh_view_controls())
    pause_button=button(tools,"Pause",func(): lab.freeze=not lab.freeze; refresh_view_controls())
    anatomy_button=button(tools,"Anatomy",func(): lab.set_anatomy(not lab.overlay))
    button(tools,"Reset view",func(): lab.yaw=.33; lab.zoom=3.25; lab.focus_head=false)
    var hint:=text_label(toolbar,"A / D orbit    •    Wheel zoom    •    Space pause    •    H anatomy    •    Esc quit",14,MUTED)
    hint.position=Vector2(12,57)

    panel=Panel.new()
    panel.add_theme_stylebox_override("panel",style(PANEL,EDGE,9))
    fixed(self,panel,Vector2(814,78),Vector2(450,626))
    var content:=VBoxContainer.new()
    fixed(panel,content,Vector2(14,12),Vector2(422,602))
    var name_row:=row(content)
    var name_label:=text_label(name_row,"Character name",14,MUTED)
    name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    name_input=LineEdit.new()
    name_input.max_length=48
    name_input.custom_minimum_size=Vector2(252,34)
    name_input.text="Infected 01"
    name_input.text_changed.connect(func(_value): if not syncing: refresh_identity())
    name_input.text_submitted.connect(func(_value): name_input.release_focus())
    name_row.add_child(name_input)
    var tabs:=row(content)
    for i in range(3):
        var b:=button(tabs,["Appearance","Shape & gear","Saved builds"][i],func(): select_tab(i))
        b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        b.toggle_mode=true
        tab_buttons.append(b)
    var page_area:=Control.new()
    page_area.size_flags_vertical=Control.SIZE_EXPAND_FILL
    page_area.mouse_filter=Control.MOUSE_FILTER_IGNORE
    page_area.custom_minimum_size.y=384
    content.add_child(page_area)
    for i in range(3):
        var scroll:=ScrollContainer.new()
        scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
        page_area.add_child(scroll)
        scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        pages.append(scroll)
        var body:=VBoxContainer.new()
        body.size_flags_horizontal=Control.SIZE_EXPAND_FILL
        scroll.add_child(body)
        match i:
            0: build_appearance(body)
            1: build_shape(body)
            2: build_library(body)
    separator(content)
    identity_line=text_label(content,"",13,MUTED)
    build_line=text_label(content,"",13,MUTED)
    var actions:=row(content)
    button(actions,"New",func(): guard(func(): begin_new(false)))
    button(actions,"Duplicate",func(): guard(func(): begin_new(true)))
    save_button=button(actions,"Save build",save_current,true)
    save_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    save_status=text_label(content,"",13,GOLD)
    save_status.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
    save_status.custom_minimum_size.y=20
    confirm=ConfirmationDialog.new()
    confirm.title="Unsaved character"
    add_child(confirm)
    confirm.confirmed.connect(func(): if next_action.is_valid(): next_action.call())
    select_tab(0)
    sync_controls()
    refresh_identity()

func build_appearance(body: VBoxContainer):
    section(body,"BASE SKIN TONE")
    var grid:=GridContainer.new()
    grid.columns=7
    grid.add_theme_constant_override("h_separation",6)
    grid.add_theme_constant_override("v_separation",6)
    body.add_child(grid)
    for i in range(TONES.size()):
        var hex: String=TONES[i]
        var b:=Button.new()
        b.custom_minimum_size=Vector2(53,30)
        b.tooltip_text=tone_tooltip(i,hex)
        b.focus_mode=Control.FOCUS_NONE
        b.add_theme_stylebox_override("normal",style(Color.html(hex),Color("#6f7572"),4))
        b.add_theme_stylebox_override("hover",style(Color.html(hex),GOLD,4))
        b.pressed.connect(func(): set_value("skin",hex))
        grid.add_child(b)
        swatches.append(b)
    var skin_row:=row(body)
    color_control(skin_row,"Custom","skin",92)
    base_hex=text_label(skin_row,"",13,MUTED)
    base_hex.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    tone_preview=ColorRect.new()
    tone_preview.custom_minimum_size=Vector2(28,28)
    tone_preview.mouse_filter=Control.MOUSE_FILTER_IGNORE
    skin_row.add_child(tone_preview)
    text_label(skin_row,"Result",13,MUTED)
    section(body,"COMPLEXION")
    var presets:=row(body)
    for p in [["Living","neutral",0],["Pallid","cool",85],["Infected","olive",67]]:
        var mode: String=p[1]
        var strength: int=p[2]
        var b:=button(presets,p[0],func(): set_complexion(mode,strength))
        b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    slider(body,"Pallor","pallor","%")
    options(body,"Undertone","complexion",["neutral","cool","olive"],["Neutral","Cool ash","Olive"])
    separator(body)
    section(body,"HAIR & EYES")
    options(body,"Hair style","hair_style",Record.HAIR_STYLES,["Patchy","Bald","Buzz cut","Short textured"])
    var colors:=row(body)
    color_control(colors,"Hair","hair",75)
    color_control(colors,"Eyes","eyes",75)

func tone_tooltip(i: int, hex: String) -> String:
    return TONE_NAMES[i]+"  #"+hex.to_upper()

func build_shape(body: VBoxContainer):
    section(body,"BODY")
    slider(body,"Height","height","%")
    slider(body,"Body width","build","%")
    section(body,"FACE")
    slider(body,"Head width","head_width","%")
    slider(body,"Jaw width","jaw_width","%")
    slider(body,"Nose width","nose_width","%")
    slider(body,"Eye spacing","eye_spacing","%")
    separator(body)
    section(body,"CLOTHING")
    var gear:=row(body)
    color_control(gear,"Shirt","shirt",82)
    color_control(gear,"Pants","pants",82)
    color_control(gear,"Boots","boots",82)

func build_library(body: VBoxContainer):
    section(body,"LOCAL CHARACTER LIBRARY")
    library_note=text_label(body,"",13,MUTED)
    library_list=ItemList.new()
    library_list.custom_minimum_size.y=152
    library_list.allow_reselect=true
    library_list.item_selected.connect(func(_i): update_library_selection())
    library_list.item_activated.connect(func(_i): request_load())
    body.add_child(library_list)
    selection_status=text_label(body,"Select a saved revision to load.",13,MUTED)
    selection_status.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
    var actions:=row(body)
    load_button=button(actions,"Load selected",request_load,true)
    load_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    button(actions,"Refresh",refresh_library)
    button(actions,"Folder",open_folder)
    separator(body)
    section(body,"COPY CURRENT HASHES")
    var hashes:=row(body)
    button(hashes,"Identity",func(): copy_hash("identity"))
    button(hashes,"Appearance",func(): copy_hash("build"))
    button(hashes,"Revision",func(): copy_hash("revision"))
    text_label(body,"Identical looks can belong to different identities.",13,MUTED)
    text_label(body,"Saves are immutable local JSON revisions.",13,MUTED)

func color_control(parent: Node, title: String, key: String, width: int):
    text_label(parent,title,14,INK)
    var b:=ColorPickerButton.new()
    b.edit_alpha=false
    b.custom_minimum_size=Vector2(width,30)
    b.focus_mode=Control.FOCUS_NONE
    parent.add_child(b)
    controls[key]=b
    b.color_changed.connect(func(c: Color): if not syncing: set_value(key,c.to_html(false)))

func slider(parent: Node, title: String, key: String, suffix: String):
    var h:=row(parent)
    var label:=text_label(h,title,14)
    label.custom_minimum_size.x=119
    var s:=HSlider.new()
    s.min_value=Record.LIMITS[key][0]
    s.max_value=Record.LIMITS[key][1]
    s.step=1
    s.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    s.custom_minimum_size.y=28
    s.focus_mode=Control.FOCUS_NONE
    h.add_child(s)
    var value:=text_label(h,"",14,GOLD)
    value.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    value.custom_minimum_size.x=48
    slider_values[key]=[value,suffix]
    controls[key]=s
    s.value_changed.connect(func(v: float): if not syncing: set_value(key,int(v)))

func options(parent: Node, title: String, key: String, values: Array, captions: Array):
    var h:=row(parent)
    var label:=text_label(h,title,14)
    label.custom_minimum_size.x=119
    var op:=OptionButton.new()
    op.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    op.custom_minimum_size.y=31
    op.focus_mode=Control.FOCUS_NONE
    for i in range(values.size()):
        op.add_item(captions[i])
        op.set_item_metadata(i,values[i])
    h.add_child(op)
    controls[key]=op
    op.item_selected.connect(func(i: int): if not syncing: set_value(key,op.get_item_metadata(i)))

func set_value(key: String, value: Variant):
    var candidate:=appearance.duplicate(true)
    candidate[key]=value
    if lab.apply_appearance(candidate):
        appearance=lab.appearance.duplicate(true)
        sync_controls()
        refresh_identity()

func set_complexion(mode: String, strength: int):
    var candidate:=appearance.duplicate(true)
    candidate.complexion=mode
    candidate.pallor=strength
    if lab.apply_appearance(candidate):
        appearance=lab.appearance.duplicate(true)
        sync_controls()
        refresh_identity()

func sync_controls():
    syncing=true
    for key in controls:
        var c: Control=controls[key]
        if c is ColorPickerButton:
            c.color=Color.html(appearance[key])
        elif c is HSlider:
            c.set_value_no_signal(appearance[key])
            slider_values[key][0].text=str(appearance[key])+slider_values[key][1]
        elif c is OptionButton:
            for i in range(c.item_count):
                if c.get_item_metadata(i)==appearance[key]:
                    c.select(i)
                    break
    for i in range(swatches.size()):
        var selected: bool=appearance.skin==TONES[i]
        var s:=style(Color.html(TONES[i]),GOLD if selected else Color("#6f7572"),4)
        if selected: s.set_border_width_all(3)
        swatches[i].add_theme_stylebox_override("normal",s)
    tone_preview.color=Record.finished_skin(appearance)
    base_hex.text="#"+appearance.skin.to_upper()
    syncing=false

func select_tab(index: int):
    active_tab=index
    for i in range(pages.size()):
        pages[i].visible=i==index
        tab_buttons[i].set_pressed_no_signal(i==index)
    if index==2: refresh_library()

func current_record() -> Dictionary:
    return Record.create_record(nonce,name_input.text,appearance)

func is_dirty() -> bool:
    var r:=current_record()
    return r.is_empty() or saved_revision!=r.revision_hash

func refresh_identity():
    var id:=Record.identity_from_nonce(nonce)
    lab.set_character_identity(id)
    var hash_value:=Record.appearance_hash(appearance)
    var record:=current_record()
    identity_line.text="IDENTITY   "+id.left(16)+"…"
    identity_line.tooltip_text=id
    identity_line.mouse_filter=Control.MOUSE_FILTER_STOP
    build_line.text="BUILD       "+hash_value.left(16)+"…"
    build_line.tooltip_text=hash_value
    build_line.mouse_filter=Control.MOUSE_FILTER_STOP
    save_button.disabled=record.is_empty()
    if record.is_empty():
        save_status.text="Enter a valid character name."
    elif is_dirty():
        save_status.text="Unsaved build • ready to save locally"
    else:
        save_status.text="Saved • revision verified"

func save_current():
    var r:=current_record()
    if r.is_empty():
        save_status.text="Invalid name or appearance."
        return
    var result:=Record.save(r)
    if result.ok:
        saved_revision=r.revision_hash
        name_input.text=r.name
        refresh_identity()
        if active_tab==2: refresh_library()
    save_status.text=result.message

func begin_new(duplicate: bool):
    nonce=Record.new_nonce()
    saved_revision=""
    if duplicate:
        name_input.text=(name_input.text.left(41)+" copy").strip_edges()
    else:
        name_input.text="Infected 01"
        appearance=Record.defaults()
    lab.apply_appearance(appearance)
    sync_controls()
    refresh_identity()
    select_tab(0)

func refresh_library():
    var info:=Record.list_records()
    library_items=info.records
    library_list.clear()
    for item in library_items:
        var r: Dictionary=item.record
        var i:=library_list.add_item(r.name+"   /   "+r.build_hash.left(10))
        library_list.set_item_tooltip(i,"Identity: "+r.character_id+"\nRevision: "+r.revision_hash)
    library_note.text=str(library_items.size())+" verified revisions"
    if info.rejected>0:
        library_note.text+=" • "+str(info.rejected)+" rejected"
    if not library_items.is_empty(): library_list.select(0)
    update_library_selection()

func update_library_selection():
    var items:=library_list.get_selected_items()
    load_button.disabled=items.is_empty()
    if items.is_empty():
        selection_status.text="No saved revision selected."
    else:
        var r: Dictionary=library_items[items[0]].record
        selection_status.text="ID "+r.character_id.left(12)+"…  /  REV "+r.revision_hash.left(12)+"…"

func request_load():
    var selected:=library_list.get_selected_items()
    if selected.is_empty(): return
    var path: String=library_items[selected[0]].path
    guard(func(): load_path(path))

func load_path(path: String):
    var r:=Record.read(path)
    if r.is_empty():
        save_status.text="Load refused: file missing or integrity check failed."
        refresh_library()
        return false
    nonce=r.nonce
    appearance=r.appearance.duplicate(true)
    lab.apply_appearance(appearance)
    saved_revision=r.revision_hash
    name_input.text=r.name
    sync_controls()
    refresh_identity()
    select_tab(0)
    return true

func copy_hash(kind: String):
    var value: String
    match kind:
        "identity": value=Record.identity_from_nonce(nonce)
        "build": value=Record.appearance_hash(appearance)
        "revision": value=current_record().get("revision_hash","")
    if value.is_empty():
        save_status.text="Invalid character record."
        return
    DisplayServer.clipboard_set(value)
    save_status.text="Copied "+kind+" SHA-256."

func open_folder():
    var path:=ProjectSettings.globalize_path(Record.DIRECTORY)
    var err:=DirAccess.make_dir_recursive_absolute(path)
    if err==OK:
        err=OS.shell_open(path)
    save_status.text="Opened character folder." if err==OK else "Folder could not be opened."

func guard(action: Callable):
    if is_dirty():
        next_action=action
        confirm.dialog_text="This build has unsaved changes. Continue without saving?"
        confirm.popup_centered(Vector2i(440,160))
    else:
        action.call()

func request_quit():
    guard(func(): get_tree().quit())

func set_editor_mode(value: bool):
    panel.visible=value
    header_toggle.text="Observation mode" if value else "Character editor"

func refresh_view_controls():
    var current: String=lab.source+"  |  "+("PAUSED" if lab.freeze else "LIVE IDLE")
    if current!=last_view_text:
        view_status.text=current
        last_view_text=current
    pause_button.text="Resume" if lab.freeze else "Pause"
    anatomy_button.text="Hide anatomy" if lab.overlay else "Anatomy"
    focus_button.text="Full body" if lab.focus_head else "Face close-up"
