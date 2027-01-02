extends Node3D

const HEADER := "frame,chest_roll,head_yaw,left_arm,right_arm,elbow"
var regions := {}
var torso: Node3D
var head: Node3D
var arms := {}
var elbows := {}
var root_rig: Node3D
var cam: Camera3D
var data: Array[PackedInt32Array] = []
var source := "POSE TABLE INVALID"
var seconds := 0.0
var yaw := .33
var zoom := 3.25
var freeze := false
var overlay := false
var markers := []
var skin := Color("#929b79")
var cloth := Color("#394c4b")
var denim := Color("#4b4a53")
var sole := Color("#222a2b")
var dark := Color("#4a5444")
var rust := Color("#986c4b")
const Record = preload("res://character_record.gd")
const Editor = preload("res://character_editor.gd")
var character_editor: Control
var appearance: Dictionary = Record.defaults()
var model_materials: Array[Dictionary] = []
var building_character := false
var hair_nodes := {}
var hips := {}
var region_baselines := {}
var face_parts := {}
var editor_visible := true
var focus_head := false


func pivot(parent: Node3D, at: Vector3) -> Node3D:
    var n := Node3D.new()
    parent.add_child(n)
    n.position = at
    return n

func material(color: Color, metallic := 0.0, emission := false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = .9
    m.metallic = metallic
    if emission:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = .7
    return m

func mesh(parent: Node3D, shape: Mesh, at: Vector3, size: Vector3, color: Color, metallic := 0.0, emission := false) -> MeshInstance3D:
    var m := MeshInstance3D.new()
    m.mesh = shape
    m.material_override = material(color,metallic,emission)
    parent.add_child(m)
    m.position = at
    m.scale = size
    if building_character:
        # The original material shades are mapped to configurable color roles.
        var palette := [
            [skin,"skin",0.0],[skin.darkened(.08),"skin",-.08],
            [skin.darkened(.12),"skin",-.12],[skin.darkened(.16),"skin",-.16],
            [skin.darkened(.1),"skin",-.1],[skin.darkened(.06),"skin",-.06],
            [cloth,"shirt",0.0],[cloth.lightened(.09),"shirt",.09],
            [denim,"pants",0.0],[denim.darkened(.12),"pants",-.12],
            [sole,"boots",0.0],[Color("#555952"),"boots",.21],
            [Color("#4b5046"),"hair",0.0]
        ]
        for entry in palette:
            if entry[1]=="boots" and not str(parent.name).ends_with("_foot"):
                continue
            if color==entry[0]:
                tint_role(m,entry[1],entry[2])
                break
    return m

func ball(parent: Node3D, at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
    var s := SphereMesh.new()
    s.radius = .5
    s.height = 1
    s.radial_segments = 24
    s.rings = 16
    return mesh(parent,s,at,size,tint)

func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, lit := false) -> MeshInstance3D:
    return mesh(parent,BoxMesh.new(),pos,size,color,0,lit)

func cylinder(parent: Node3D, pos: Vector3, size: Vector3, color: Color, upper := .5, lower := .5) -> MeshInstance3D:
    var c := CylinderMesh.new()
    c.top_radius = upper
    c.bottom_radius = lower
    c.height = 1
    c.radial_segments = 24
    return mesh(parent,c,pos,size,color)

func register_region(key: String, parent: Node3D, pos: Vector3, size: Vector3, tint: Color, round := true) -> Node3D:
    var n := pivot(parent,pos)
    n.name = key
    regions[key] = n
    var area := Area3D.new()
    area.name = "HitRegion"
    area.set_meta("region",key)
    n.add_child(area)
    area.collision_layer = 2
    area.collision_mask = 0
    var col := CollisionShape3D.new()
    col.name="CollisionShape3D"
    var shape := BoxShape3D.new()
    shape.size = size
    col.shape = shape
    area.add_child(col)
    if round:
        ball(n,Vector3.ZERO,size,tint)
    else:
        cylinder(n,Vector3.ZERO,size,tint,.5,.43)
    var marker := Label3D.new()
    marker.text = key.replace("_"," ")
    marker.font_size = 16
    marker.pixel_size = .0024
    marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    marker.no_depth_test = true
    marker.modulate = Color("#ffc478")
    marker.position.z = size.z*.65
    n.add_child(marker)
    marker.hide()
    markers.append(marker)
    return n

func tint_role(m: MeshInstance3D, role: String, shade: float=0.0):
    for entry in model_materials:
        if entry.mesh==m:
            entry.role=role
            entry.shade=shade
            return
    model_materials.append({"mesh":m,"role":role,"shade":shade})

func build_zombie():
    building_character=true
    root_rig = pivot(self,Vector3.ZERO)
    root_rig.name = "Infected_01"
    var pelvis := register_region("pelvis",root_rig,Vector3(0,.91,0),Vector3(.365,.22,.275),denim)
    box(pelvis,Vector3(0,.062,.139),Vector3(.32,.048,.027),sole)
    box(pelvis,Vector3(.018,.062,.161),Vector3(.058,.047,.014),Color("#90928b"))
    torso = pivot(root_rig,Vector3(0,1.005,0))
    var abdomen := register_region("abdomen",torso,Vector3(0,.12,0),Vector3(.32,.25,.245),cloth,false)
    var chest := register_region("chest",torso,Vector3(0,.355,0),Vector3(.45,.325,.28),cloth)
    # Front fabric seams and asymmetric worn workwear.
    box(chest,Vector3(.032,.0,.145),Vector3(.025,.25,.015),Color("#778078"))
    box(chest,Vector3(-.119,.025,.127),Vector3(.125,.107,.025),cloth.lightened(.09)).rotation.z=.04
    for i in 4:
        ball(chest,Vector3(.032,-.085+i*.055,.164),Vector3(.018,.017,.012),sole)
    for i in 3:
        box(abdomen,Vector3(-.06+i*.022,-.07+i*.025,.125),Vector3(.075,.012,.013),rust).rotation.z=-.55
    var neck := register_region("neck",torso,Vector3(0,.548,0),Vector3(.133,.15,.133),skin,false)
    head = pivot(neck,Vector3(0,.165,.014))
    var skull := register_region("head",head,Vector3(0,0,0),Vector3(.245,.285,.226),skin)
    face_parts.jaw=ball(skull,Vector3(0,-.086,.025),Vector3(.18,.12,.19),skin.darkened(.08))
    var patchy := pivot(skull,Vector3.ZERO)
    hair_nodes.patchy=patchy
    ball(patchy,Vector3(0,.127,-.024),Vector3(.23,.065,.185),Color("#4b5046"))
    tint_role(ball(patchy,Vector3(.106,.072,-.014),Vector3(.05,.128,.13),dark),"hair",-.1)
    var buzz := pivot(skull,Vector3.ZERO)
    hair_nodes.buzz=buzz
    tint_role(ball(buzz,Vector3(0,.098,-.025),Vector3(.239,.12,.207),dark),"hair",0.0)
    var short := pivot(skull,Vector3.ZERO)
    hair_nodes.short=short
    tint_role(ball(short,Vector3(0,.105,-.027),Vector3(.244,.135,.215),dark),"hair",0.0)
    for ix in range(-2,3):
        for iz in range(-1,2):
            var top: float = .145-.006*abs(ix)-.006*abs(iz)
            tint_role(ball(short,Vector3(ix*.042,top,iz*.049-.025),Vector3(.065,.063,.066),dark),"hair",.025*float((ix+iz+5)%3))

    ball(skull,Vector3(-.12,-.005,-.01),Vector3(.038,.075,.046),skin.darkened(.12))
    ball(skull,Vector3(.12,-.008,-.006),Vector3(.034,.074,.05),skin.darkened(.12))
    face_parts.eyes=[]
    for s in [-1,1]:
        var eye := pivot(skull,Vector3(s*.051,0,0))
        face_parts.eyes.append(eye)
        tint_role(ball(eye,Vector3(0,.028,.095),Vector3(.077,.052,.04),dark.darkened(.32)),"skin",-.52)
        ball(eye,Vector3(0,.031,.121),Vector3(.034,.025,.015),Color("#dacda0"))
        tint_role(ball(eye,Vector3(0,.031,.131),Vector3(.018,.019,.008),Color("#796e47")),"eyes")
        ball(eye,Vector3(0,.031,.136),Vector3(.009,.010,.004),Color("#222627"))
        ball(eye,Vector3(0,.061,.096),Vector3(.089,.029,.052),skin.darkened(.16)).rotation.z=s*.2
    face_parts.nose=ball(skull,Vector3(0,-.015,.124),Vector3(.043,.078,.057),skin.darkened(.1))
    ball(skull,Vector3(.004,-.072,.101),Vector3(.102,.036,.037),Color("#44453a"))
    for i in 5:
        box(skull,Vector3(-.029+.015*i,-.063,.123),Vector3(.012,.015,.01),Color("#b9b199"))
    for label in ["left","right"]:
        var s := 1 if label=="left" else -1
        var hip := pivot(root_rig,Vector3(s*.103,.83,0))
        hips[label]=hip
        register_region(label+"_thigh",hip,Vector3(0,-.16,0),Vector3(.178,.374,.23),denim,false)
        var shin := register_region(label+"_shin",hip,Vector3(0,-.556,0),Vector3(.145,.414,.178),denim.darkened(.12),false)
        box(shin,Vector3(.004,-.135,.085),Vector3(.105,.055,.014),skin.darkened(.08)).rotation.z=s*.25
        var shoe := register_region(label+"_foot",root_rig,Vector3(s*.105,.085,.049),Vector3(.17,.16,.31),sole)
        box(shoe,Vector3(0,-.058,.00),Vector3(.17,.04,.29),Color("#555952"))
        for i in 3:
            box(shoe,Vector3(0,.049,.028+i*.03),Vector3(.094,.01,.014),Color("#888b79"))
        var arm := pivot(torso,Vector3(s*.244,.42,0))
        arms[label] = arm
        arm.rotation.z = s*.19
        register_region(label+"_shoulder",arm,Vector3(0,-.009,0),Vector3(.166,.17,.19),cloth)
        register_region(label+"_upper_arm",arm,Vector3(0,-.159,0),Vector3(.139,.205,.157),cloth,false)
        var elbow := pivot(arm,Vector3(0,-.27,0))
        elbows[label] = elbow
        var fore := register_region(label+"_forearm",elbow,Vector3(0,-.126,.008),Vector3(.121,.26,.128),skin,false)
        if label=="right":
            cylinder(fore,Vector3(0,.08,0),Vector3(.13,.09,.14),cloth)
        var hand := register_region(label+"_hand",elbow,Vector3(0,-.285,.024),Vector3(.101,.126,.07),skin)
        for i in 4:
            ball(hand,Vector3(-.031+i*.021,-.073,.007),Vector3(.019,.075,.026),skin.darkened(.1))
        ball(hand,Vector3(-s*.056,-.005,.023),Vector3(.03,.069,.03),skin.darkened(.06))

    building_character=false
    for key in regions:
        var node: Node3D=regions[key]
        var baseline := {"shape":node.get_node("HitRegion/CollisionShape3D").shape.size,"visuals":[]}
        for child in node.get_children():
            if child is MeshInstance3D or child is Label3D or (key=="head" and child is Node3D and not child is Area3D):
                baseline.visuals.append({"node":child,"position":child.position,"scale":child.scale})
        region_baselines[key]=baseline

func shape_region(key: String, factor: Vector3):
    var base: Dictionary=region_baselines[key]
    for entry in base.visuals:
        entry.node.position=entry.position*factor
        entry.node.scale=entry.scale*factor
    var shape: BoxShape3D=regions[key].get_node("HitRegion/CollisionShape3D").shape
    shape.size=base.shape*factor

func apply_appearance(raw: Variant) -> bool:
    var normalized:=Record.normalize(raw)
    if normalized.is_empty(): return false
    appearance=normalized
    var colors: Dictionary={"skin":Record.finished_skin(appearance)}
    for key in Record.COLOR_FIELDS:
        if key!="skin": colors[key]=Color.html(appearance[key])
    for entry in model_materials:
        var c: Color=colors[entry.role]
        var shade: float=entry.shade
        entry.mesh.material_override.albedo_color=c.lightened(shade) if shade>=0 else c.darkened(-shade)
    for key in hair_nodes:
        hair_nodes[key].visible=appearance.hair_style==key
    root_rig.scale=Vector3.ONE*float(appearance.height)/100.0
    var width:=float(appearance.build)/100.0
    var factor:=Vector3(width,1.0,lerpf(1.0,width,.7))
    for name in regions:
        if name!="head" and name!="neck":
            shape_region(name,factor)
    for side in ["left","right"]:
        var sign_x:=1.0 if side=="left" else -1.0
        arms[side].position.x=sign_x*.244*width
        hips[side].position.x=sign_x*.103*width
        regions[side+"_foot"].position.x=sign_x*.105*width
    var head_width:=float(appearance.head_width)/100.0
    shape_region("head",Vector3(head_width,1.0,1.0))
    face_parts.jaw.scale.x*=float(appearance.jaw_width)/100.0
    face_parts.nose.scale.x*=float(appearance.nose_width)/100.0
    for eye in face_parts.eyes:
        eye.position.x*=float(appearance.eye_spacing)/100.0
    return true

func set_character_identity(id: String):
    if not Record.is_hex(id,64): return
    root_rig.set_meta("character_id",id)
    for key in regions:
        var area: Area3D=regions[key].get_node("HitRegion")
        area.set_meta("character_id",id)
        area.set_meta("region_id",Record.region_id(id,key))

func label_world(msg: String, pos: Vector3, size: float, color: Color):
    var n := Label3D.new()
    add_child(n)
    n.position = pos
    n.text = msg
    n.font_size = 42
    n.pixel_size = size
    n.modulate = color
    n.outline_size = 1

func lamp(pos: Vector3, color: Color, energy: float):
    var l := OmniLight3D.new()
    add_child(l)
    l.position = pos
    l.light_color = color
    l.light_energy = energy
    l.omni_range = 7
    l.shadow_enabled = true

func build_room():
    var world := WorldEnvironment.new()
    add_child(world)
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("#172021")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#c4cac7")
    env.ambient_light_energy = .45
    world.environment = env
    box(self,Vector3(0,-.13,0),Vector3(22,.25,24),Color("#444d4c"))
    for i in range(-6,7):
        box(self,Vector3(i*1.4,.001,0),Vector3(.012,.005,20),Color("#626d68"))
        box(self,Vector3(0,.002,i*1.4),Vector3(20,.005,.012),Color("#626d68"))
    cylinder(self,Vector3(0,-.005,0),Vector3(2.05,.035,2.05),Color("#1d292b"))
    for i in 48:
        var angle := i*TAU/48
        var b := box(self,Vector3(sin(angle)*1.06,.02,cos(angle)*1.06),Vector3(.054,.008,.13),Color("#d5aa5b") if i%4==0 else Color("#697778"),i%4==0)
        b.rotation.y=angle
    for z in [-5.9,5.9]:
        box(self,Vector3(0,2.6,z),Vector3(12,5.2,.18),Color("#293536"))
        for x in [-5.5,-3.3,-1.1,1.1,3.3,5.5]:
            box(self,Vector3(x,2.3,z-signf(z)*.13),Vector3(2.03,4.4,.13),Color("#344345"))
            box(self,Vector3(x,1.1,z-signf(z)*.22),Vector3(2.03,.075,.03),Color("#ba9251"))
    for x in [-6.0,6.0]:
        box(self,Vector3(x,2.6,0),Vector3(.19,5.2,12),Color("#243032"))
        for z in [-4.5,-1.5,1.5,4.5]:
            box(self,Vector3(x-signf(x)*.15,2.2,z),Vector3(.16,4.2,2.8),Color("#354346"))
    for z in [-4,-1,2,4]:
        box(self,Vector3(0,4.8,z),Vector3(11,.17,.38),Color("#303b3b"))
        box(self,Vector3(0,4.65,z),Vector3(7,.055,.22),Color("#eedcba"),true)
    label_world("OBSERVATION   /   01",Vector3(0,3.23,-5.72),.017,Color("#f1c37a"))
    label_world("ANATOMICAL MOTION LAB",Vector3(0,2.84,-5.72),.007,Color("#b7c3be"))
    box(self,Vector3(-3,.55,-3.6),Vector3(1.6,1.1,.65),Color("#222e2f"))
    box(self,Vector3(-3,1.13,-3.6),Vector3(1.67,.07,.72),Color("#627076"))
    box(self,Vector3(3,1.05,-4.5),Vector3(.9,1.8,.65),Color("#293b3a"))
    for i in 5:
        box(self,Vector3(3,.57+.15*i,-4.15),Vector3(.15,.045,.02),Color("#9ba57e"),true)
    lamp(Vector3(-2.3,3.1,2.5),Color("#fff1dc"),1.0)
    lamp(Vector3(2.5,2.6,1.3),Color("#e3f0f6"),.6)
    lamp(Vector3(0,2.8,-2.0),Color("#f2d9c0"),.85)

func read_pose(path: String = "res://idle.csv") -> bool:
    data.clear()
    var f := FileAccess.open(path,FileAccess.READ)
    if not f or f.get_line().strip_edges()!=HEADER:
        return false
    var parsed: Array[PackedInt32Array] = []
    while not f.eof_reached():
        var line := f.get_line().strip_edges()
        if line.is_empty():
            continue
        var fields := line.split(",")
        if fields.size()!=6:
            return false
        var arr := PackedInt32Array()
        for val in fields:
            if not val.is_valid_int() or absi(val.to_int())>12000:
                return false
            arr.append(val.to_int())
        if arr[0]!=parsed.size() or parsed.size()>=120:
            return false
        for i in range(1,6):
            if absi(arr[i]) > [0,3000,9000,6000,6000,3000][i]:
                return false
        parsed.append(arr)
    if parsed.size()!=120:
        return false
    data=parsed
    return true

func animate_at(t: float):
    if data.size()!=120:
        return
    var frame := fmod(t*30.0,120.0)
    var a := int(frame)
    var b := (a+1)%120
    var f := frame-a
    var values := []
    for i in range(1,6):
        values.append(deg_to_rad(lerpf(data[a][i],data[b][i],f)/1000.0))
    torso.rotation.z=values[0]
    torso.rotation.x=-.07+values[0]*.22
    head.rotation.y=values[1]
    head.rotation.z=.10+values[0]*.35
    arms.left.rotation.x=-.34+values[2]
    arms.right.rotation.x=-.14+values[3]
    elbows.left.rotation.x=-.20+values[4]
    elbows.right.rotation.x=-.38-values[4]

func camera_update():
    var height:=float(appearance.height)/100.0
    var target:=Vector3(0,1.04*height if not focus_head else 1.71*height,0)
    var distance:=zoom*height
    if focus_head: distance*=.46
    cam.position=target+Vector3(sin(yaw)*distance,.30*distance if not focus_head else .08*distance,cos(yaw)*distance)
    cam.look_at(target,Vector3.UP)
    # Shift the character to the center of the unobstructed viewport.
    cam.h_offset=distance*.26 if editor_visible else 0.0

func build_ui():
    var layer := CanvasLayer.new()
    add_child(layer)
    character_editor=Editor.new()
    layer.add_child(character_editor)
    character_editor.setup(self)

func set_editor_visible(value: bool):
    editor_visible=value
    character_editor.set_editor_mode(value)
    camera_update()

func set_anatomy(value: bool):
    overlay=value
    for m in markers:
        m.visible=overlay
    character_editor.refresh_view_controls()

func text_input_active() -> bool:
    var focused:=get_viewport().gui_get_focus_owner()
    return focused is LineEdit or focused is TextEdit

func _ready():
    build_room()
    build_zombie()
    apply_appearance(appearance)
    cam=Camera3D.new()
    add_child(cam)
    cam.fov=48
    camera_update()
    if read_pose():
        source=FileAccess.get_file_as_string("res://pose_source.txt").strip_edges()
    else:
        data.clear()
        push_error("Invalid or missing Blood idle pose table; character stationary.")
    build_ui()
    animate_at(0)

func _process(dt):
    if not text_input_active() and Input.is_physical_key_pressed(KEY_A):
        yaw-=dt*1.4
    if not text_input_active() and Input.is_physical_key_pressed(KEY_D):
        yaw+=dt*1.4
    if not freeze:
        seconds+=dt
    animate_at(seconds)
    camera_update()
    character_editor.refresh_view_controls()

func _unhandled_input(event):
    if event is InputEventMouseButton and event.pressed:
        if event.button_index==MOUSE_BUTTON_LEFT and text_input_active():
            get_viewport().gui_get_focus_owner().release_focus()
        if event.button_index==MOUSE_BUTTON_WHEEL_UP:
            zoom=maxf(1.55,zoom-.25)
        elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
            zoom=minf(5.3,zoom+.25)
    if event is InputEventKey and event.pressed and not event.echo and not text_input_active():
        match event.keycode:
            KEY_SPACE: freeze=not freeze
            KEY_H: set_anatomy(not overlay)
            KEY_R:
                yaw=.33
                zoom=3.25
                seconds=0
                focus_head=false
            KEY_ESCAPE: character_editor.request_quit()

# F8 captures the current experimental state without changing the character.
func _input(event):
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8:
        get_viewport().set_input_as_handled()
        capture_experiment_log()

func capture_experiment_log():
    var directory := ProjectSettings.globalize_path("res://../../../logs").simplify_path()
    var err := DirAccess.make_dir_recursive_absolute(directory)
    if err != OK:
        character_editor.save_status.text = "F8 log failed: " + error_string(err)
        push_error(character_editor.save_status.text)
        return
    var record: Dictionary = character_editor.current_record()
    var anatomy := {}
    for key in regions:
        var node: Node3D = regions[key]
        var area: Area3D = node.get_node("HitRegion")
        var p := node.global_position
        var rot := node.global_rotation
        var shape: BoxShape3D = area.get_node("CollisionShape3D").shape
        anatomy[key] = {"region_id": area.get_meta("region_id", ""), "position_m": [p.x,p.y,p.z], "rotation_rad": [rot.x,rot.y,rot.z], "box_size_m_local": [shape.size.x,shape.size.y,shape.size.z]}
    var stamp := Time.get_datetime_string_from_system(true).replace(":", "-")
    var path := directory.path_join("bz01d_" + stamp + "_" + Record.new_nonce().left(16) + ".json")
    var payload := {"schema": 1, "event": "f8_snapshot", "utc": Time.get_datetime_string_from_system(true), "unix_seconds": Time.get_unix_time_from_system(), "character": record, "appearance": appearance, "identity": root_rig.get_meta("character_id", ""), "unsaved": character_editor.is_dirty(), "pose_source": source, "animation_seconds": seconds, "paused": freeze, "camera_yaw_rad": yaw, "camera_zoom": zoom, "face_closeup": focus_head, "anatomy_overlay": overlay, "regions": anatomy, "fps": Engine.get_frames_per_second(), "godot": Engine.get_version_info()}
    if has_method("worker_snapshot"):
        payload["worker"]=call("worker_snapshot")
        payload["appearance"]={"preset":"worker_01"}
        payload["character"]=null
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        character_editor.save_status.text = "F8 log failed: " + error_string(FileAccess.get_open_error())
        push_error(character_editor.save_status.text)
        return
    file.store_string(JSON.stringify(payload, "  ", true) + "\n")
    file.flush()
    err = file.get_error()
    file.close()
    if err != OK:
        character_editor.save_status.text = "F8 log write failed: " + error_string(err)
        push_error(character_editor.save_status.text)
        return
    character_editor.save_status.text = "F8 snapshot written to logs/"
    print("F8 snapshot: ", path)
