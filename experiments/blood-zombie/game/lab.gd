extends Node3D

const HEADER := "frame,chest_roll,head_yaw,left_arm,right_arm,elbow"
var regions := {}
var torso: Node3D
var head: Node3D
var arms := {}
var elbows := {}
var root_rig: Node3D
var cam: Camera3D
var status: Label
var data: Array[PackedInt32Array] = []
var source := "POSE TABLE INVALID"
var seconds := 0.0
var yaw := .33
var zoom := 3.25
var freeze := false
var overlay := false
var markers := []
var bones := {}
var skin := Color("#929b79")
var cloth := Color("#394c4b")
var denim := Color("#4b4a53")
var sole := Color("#222a2b")
var dark := Color("#4a5444")
var rust := Color("#986c4b")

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

func build_zombie():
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
    ball(skull,Vector3(0,-.086,.025),Vector3(.18,.12,.19),skin.darkened(.08))
    ball(skull,Vector3(0,.127,-.024),Vector3(.23,.065,.185),Color("#4b5046"))
    ball(skull,Vector3(.106,.072,-.014),Vector3(.05,.128,.13),dark)
    ball(skull,Vector3(-.12,-.005,-.01),Vector3(.038,.075,.046),skin.darkened(.12))
    ball(skull,Vector3(.12,-.008,-.006),Vector3(.034,.074,.05),skin.darkened(.12))
    for s in [-1,1]:
        ball(skull,Vector3(s*.051,.028,.095),Vector3(.077,.052,.04),dark.darkened(.32))
        ball(skull,Vector3(s*.051,.031,.121),Vector3(.034,.025,.015),Color("#dacda0"))
        ball(skull,Vector3(s*.051,.031,.13),Vector3(.011,.012,.006),Color("#363b32"))
        ball(skull,Vector3(s*.052,.061,.096),Vector3(.089,.029,.052),skin.darkened(.16)).rotation.z=s*.2
    ball(skull,Vector3(0,-.015,.124),Vector3(.043,.078,.057),skin.darkened(.1))
    ball(skull,Vector3(.004,-.072,.101),Vector3(.102,.036,.037),Color("#44453a"))
    for i in 5:
        box(skull,Vector3(-.029+.015*i,-.063,.123),Vector3(.012,.015,.01),Color("#b9b199"))
    for label in ["left","right"]:
        var s := 1 if label=="left" else -1
        var hip := pivot(root_rig,Vector3(s*.103,.83,0))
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
    env.ambient_light_color = Color("#b8c3bd")
    env.ambient_light_energy = .56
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
    lamp(Vector3(-2.3,3.1,2.5),Color("#ffe1ae"),3.0)
    lamp(Vector3(2.5,2.6,1.3),Color("#b4d9ed"),1.7)
    lamp(Vector3(0,2.8,-2.0),Color("#e6b483"),2.6)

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
    cam.position=Vector3(sin(yaw)*zoom,1.28+zoom*.12,cos(yaw)*zoom)
    cam.look_at(Vector3(0,1.04,0),Vector3.UP)

func label_ui(parent: Node, pos: Vector2, msg: String, size: int, color: Color) -> Label:
    var l := Label.new()
    parent.add_child(l)
    l.position=pos
    l.text=msg
    l.add_theme_font_size_override("font_size",size)
    l.add_theme_color_override("font_color",color)
    return l

func build_ui():
    var layer := CanvasLayer.new()
    add_child(layer)
    for row in [Vector2(0,0),Vector2(0,645)]:
        var panel := ColorRect.new()
        layer.add_child(panel)
        panel.position=row
        panel.size=Vector2(1280,75)
        panel.color=Color("#101a1bea")
        panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
    label_ui(layer,Vector2(26,8),"BZ01   /   INFECTED STUDY",24,Color("#f5c77e"))
    status=label_ui(layer,Vector2(26,40),"",17,Color("#b7d2cd"))
    label_ui(layer,Vector2(26,658),"A / D orbit     Wheel zoom     Space pause     H anatomy     R reset     Esc quit",19,Color("#f0dfc7"))
    label_ui(layer,Vector2(970,12),"19 REGIONS  /  IDLE",18,Color("#d3e1dc"))

func _ready():
    build_room()
    build_zombie()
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
    if Input.is_physical_key_pressed(KEY_A):
        yaw-=dt*1.4
    if Input.is_physical_key_pressed(KEY_D):
        yaw+=dt*1.4
    if not freeze:
        seconds+=dt
    animate_at(seconds)
    camera_update()
    status.text=source+"   |   "+("PAUSED" if freeze else "OBSERVING")

func _unhandled_input(event):
    if event is InputEventMouseButton and event.pressed:
        if event.button_index==MOUSE_BUTTON_WHEEL_UP:
            zoom=maxf(1.55,zoom-.25)
        elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
            zoom=minf(5.3,zoom+.25)
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_SPACE: freeze=not freeze
            KEY_H:
                overlay=not overlay
                for m in markers:
                    m.visible=overlay
            KEY_R:
                yaw=.33
                zoom=3.25
                seconds=0
            KEY_ESCAPE: get_tree().quit()
