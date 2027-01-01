extends "res://scripts/arena.gd"

var subjects := []
var drill := 1
var drill_id := ""
var metres := 0.0
var previous := Vector3.ZERO
var impacts := []
var clock := 0.0
var info_panel: Label
var result_panel: Label
var prompt: Label
var drill_name := ["","ANATOMY","CROSSING","LISTENERS"]

func _ready():
    _inputs()
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("#12263c")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#c6d9ff")
    env.ambient_light_energy = .84
    world.environment = env
    add_child(world)
    var key := DirectionalLight3D.new()
    key.rotation_degrees = Vector3(-48,-28,0)
    key.shadow_enabled = true
    key.light_energy = 1.15
    add_child(key)
    _solid(Vector3(0,-.1,-6),Vector3(24,.2,40),Color("#334453"))
    for x in [-12,12]:
        _solid(Vector3(x,2,-6),Vector3(.25,4,40),Color("#223244"))
    for z in [-26,14]:
        _solid(Vector3(0,2,z),Vector3(24,4,.25),Color("#203349"))
    for x in [-8,-4,0,4,8]:
        _mesh_box(self,Vector3(x,.004,-6),Vector3(.026,.005,40),Color("#547484"))
        _mesh_box(self,Vector3(x,2,-25.82),Vector3(.06,4,.02),Color("#48abbd"),true)
    for i in range(1,7):
        var z := 8-i*5
        _mesh_box(self,Vector3(0,.006,z),Vector3(23.7,.005,.038),Color("#88b6b3"))
        for side in [-1,1]:
            _label3d(self,"%02d M" % (i*5),Vector3(11.7*side,1.4,z),Color("#a4e5e6"))
    _label3d(self,"D E A D    S I G N A L     /     0 2",Vector3(0,3.2,-25.7),Color("#81ece2")).pixel_size = .022
    for x in [-4,4]:
        _solid(Vector3(x,1.2,-4),Vector3(3,2.4,.55),Color("#425672"))
        _mesh_box(self,Vector3(x,2.34,-4),Vector3(3.04,.095,.60),Color("#f2aa56"),true)
    _mesh_box(self,Vector3(0,.006,8),Vector3(23.8,.006,.08),Color("#ffaf5a"),true)
    player = preload("res://range/sidearm.gd").new()
    add_child(player)
    player.fired.connect(func(): noise(player.position,34,"shot"))
    player.defeated.connect(func(): status="down")
    var layer := CanvasLayer.new()
    add_child(layer)
    for y in [0,626]:
        var bar := ColorRect.new()
        bar.color = Color("#ed071625")
        bar.position.y = y
        bar.size = Vector2(1280,94)
        layer.add_child(bar)
    info_panel = caption(layer,12,22,Color("#7ae8d5"))
    result_panel = caption(layer,53,18,Color.WHITE)
    prompt = caption(layer,639,18,Color("#ffe1a9"))
    caption(layer,676,17,Color("#a1c1d5")).text = "WASD move   Shift sprint   Q dash   RMB zoom   LMB shoot   R reload   F swap pistol   V view   T reset   Esc pause"
    var cross := caption(layer,343,22,Color.WHITE)
    cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    cross.text = "+"
    reset_drill(1)

func caption(layer: CanvasLayer, y: int, size_px: int, tint: Color) -> Label:
    var item := Label.new()
    layer.add_child(item)
    item.position = Vector2(28,y)
    item.size = Vector2(1224,34)
    item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _font(item,size_px,tint)
    return item

func reset_drill(number: int):
    for old in subjects:
        old.free()
    subjects.clear()
    clock = 0
    drill = number
    drill_id = Crypto.new().generate_random_bytes(12).hex_encode()
    player.active = true
    var mag: int = player.ammo
    var reserve: int = player.reserve
    player.reset_player()
    player.ammo = mag
    player.reserve = reserve
    previous = player.position
    metres = 0
    player.pending = false
    player.last = "Fire once and watch both listeners" if drill==3 else "Aim for a named region    /    T resets targets    /    E refills reserve"
    for pos in ([Vector3(-3,0,-11),Vector3(5,0,-12)] if drill==3 else [Vector3(0,0,3)]):
        var target = preload("res://range/body.gd").new()
        add_child(target)
        target.position = pos
        target.build("infected" if drill==3 else "trainer")
        subjects.append(target)
    status = "running"
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func noise(at: Vector3, radius: float, reason: String):
    for actor in subjects:
        actor.hear(at,radius,reason)

func wound(actor, region: String):
    var before: int = player.health
    player.damage(15)
    var lost: int = before-player.health
    impacts.append({"drill":drill_id,"source":actor.actor_id,"victim":player.body.actor_id,"region":region,"damage":lost})
    player.last = "%s struck your %s   /   -%d HP" % [actor.actor_id.left(4),region,lost]

func _physics_process(dt):
    if status != "running":
        return
    clock += dt
    var diff := player.position-previous
    previous = player.position
    if player.is_on_floor():
        metres += Vector2(diff.x,diff.z).length()
    if metres >= .75:
        noise(player.position,14 if Input.is_action_pressed("sprint") or player.dash_left > 0 else 7,"steps")
        metres = fmod(metres,.75)
    for actor in subjects:
        if drill == 3:
            actor.step(player,dt)
        else:
            var old: float = actor.position.x
            if drill == 2:
                actor.position.x = 3.4*sin(clock*1.05)
            actor.animate(absf(actor.position.x-old),dt)

func _process(_dt):
    info_panel.text = "RANGE   /   %s       HP %d       P%d   %02d / %02d       PRESSES %d    SHOTS %d    HITS %d    KILLS %d" % [drill_name[drill],player.health,player.slot+1,player.ammo,player.reserve,player.presses,player.shots,player.contacts,player.kills]
    result_panel.text = player.art+"   "+player.copies[player.slot].id.left(6)+"     |     "+player.last
    prompt.text = "1   Anatomy       2   Crossing       3   Listeners       E   Refill reserve       T   Fresh targets"
    if drill==3:
        for a in subjects:
            prompt.text += "     %s / %s" % [a.state,a.cue]
    if status != "running":
        prompt.text = "DOWN    /    T to retry" if status=="down" else "PAUSED    /    Esc to resume"

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode==KEY_ESCAPE and status!="down":
            player.active = not player.active
            status = "running" if player.active else "paused"
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if player.active else Input.MOUSE_MODE_VISIBLE
        elif status!="paused":
            match event.keycode:
                KEY_1, KEY_2, KEY_3: reset_drill(event.keycode-KEY_0)
                KEY_T: reset_drill(drill)
                KEY_E: player.reserve = 72
                KEY_F: player.swap()
