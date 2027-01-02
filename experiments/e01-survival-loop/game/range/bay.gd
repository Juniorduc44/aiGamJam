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
var drill_name := ["","ANATOMY","CROSSING","LISTENERS","CLEARANCE","CRAWL"]
var crawl
var lane

func _ready():
    _inputs()
    preload("res://range/facility.gd").new().build(self)
    player = preload("res://range/sidearm.gd").new()
    add_child(player)
    player.fired.connect(func(): noise(player.position,34,"shot"))
    player.defeated.connect(func(): status="down")
    var layer := CanvasLayer.new()
    add_child(layer)
    for y in [0,626]:
        var bar := ColorRect.new()
        bar.color = Color("#0b141bed")
        bar.position.y = y
        bar.size = Vector2(1280,94)
        layer.add_child(bar)
    info_panel = caption(layer,12,22,Color("#ffc477"))
    result_panel = caption(layer,53,18,Color.WHITE)
    prompt = caption(layer,639,18,Color("#ffe1a9"))
    caption(layer,676,17,Color("#a1c1d5")).text = "WASD   Shift sprint   Q dash   RMB zoom   LMB fire   R reload   F swap   V view   Esc pause      F8 ZIP   F9 logs"
    var cross := caption(layer,343,22,Color.WHITE)
    cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    cross.text = "+"
    attach_report()
    reset_drill(1)

func caption(layer: CanvasLayer, y: int, size_px: int, tint: Color) -> Label:
    var item := Label.new()
    layer.add_child(item)
    item.position = Vector2(28,y)
    item.size = Vector2(1224,34)
    item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    _font(item,size_px,tint)
    return item

func reset_drill(number: int, retry := false):
    var halfway: bool = retry and drill==4 and lane != null and lane.step==9 and player.crouched and player.third_person
    if lane and not halfway:
        lane.free()
        lane = null
    var moving_reset: bool = crawl != null and retry and player.prone and Vector2(player.velocity.x,player.velocity.z).length()>.2
    if moving_reset:
        report.record("crawl_reset",{"pose":player.pose(),"speed":Vector2(player.velocity.x,player.velocity.z).length()})
    if crawl and number!=5:
        crawl.free()
        crawl = null
    if player.crouched or player.prone:
        player.apply_pose(false)
    report.record("reset",{"next":number,"reload_cancelled":player.reload_left>0})
    report.actors.clear()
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
    var spots := [Vector3(0,0,3)]
    if drill == 1:
        spots.append_array([Vector3(-2.6,0,2),Vector3(2.6,0,1),Vector3(-1.85,0,-2),Vector3(1.85,0,-3),Vector3(2.05,0,-10)])
    if drill == 3:
        spots = [Vector3(-3,0,-11),Vector3(5,0,-12)]
    if drill == 5:
        spots.clear()
        if not crawl:
            crawl = preload("res://range/crawl.gd").new()
            add_child(crawl)
            crawl.build(self,true)
            crawl.bay_ref = self
        crawl.start_attempt(moving_reset)
    if drill == 4:
        spots.clear()
        if halfway:
            lane.notice = "Reset   /   Standing"
            lane.held_since = -1
            lane.advance()
        else:
            lane = preload("res://range/clearance.gd").new()
            add_child(lane)
            lane.build(self)
            lane.begin(self)
    for pos in spots:
        var target = preload("res://range/body.gd").new()
        add_child(target)
        target.position = pos
        target.build("infected" if drill==3 else "trainer")
        target.lane = "T%02d" % (subjects.size()+1)
        subjects.append(target)
    status = "running"
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func noise(at: Vector3, radius: float, reason: String):
    for actor in subjects:
        if actor.hear(at,radius,reason):
            report.record("heard",{"id":actor.actor_id,"reason":reason,"position":report.point(at)})

func wound(actor, region: String):
    var before: int = player.health
    player.damage(15)
    var lost: int = before-player.health
    impacts.append({"drill":drill_id,"source":actor.actor_id,"victim":player.body.actor_id,"region":region,"damage":lost})
    report.record("incoming",impacts.back())
    player.last = "%s struck your %s   /   -%d HP" % [actor.actor_id.left(4),region,lost]

func _physics_process(dt):
    if status != "running":
        return
    if crawl:
        crawl.observe()
    if lane:
        lane.update()
    clock += dt
    var diff := player.position-previous
    previous = player.position
    if player.is_on_floor():
        metres += Vector2(diff.x,diff.z).length()
    if metres >= .75:
        report.audio.cue("step")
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
    prompt.text = "1   Anatomy       2   Crossing       3   Listeners       4   Clearance      5   Crawl     E   Refill reserve       T   Fresh targets"
    if drill==3:
        for a in subjects:
            prompt.text += "     %s / %s" % [a.state,a.cue]
    if lane:
        info_panel.text = "F01    /    CLEARANCE       %s       %s PERSON       %02d / 19" % ["CROUCHED" if player.crouched else "STANDING","THIRD" if player.third_person else "FIRST",lane.step]
        result_panel.text = "%s     |     Height %.2f m     Eye %.2f m     Shot %.2f m" % [lane.notice,player.movement_shape.shape.height,player.pivot.position.y,player.shot_height()]
        prompt.text = lane.STEPS[lane.step]+"      /      4   Restart test"
    if crawl:
        crawl.show_progress()
    if status != "running":
        prompt.text = "DOWN    /    T to retry" if status=="down" else "PAUSED    /    Esc to resume"

func _unhandled_input(event):
    if lane and event is InputEventKey and event.keycode==KEY_C and not event.echo and status=="running":
        lane.toggle(event.pressed)
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode==KEY_ESCAPE and status!="down":
            player.active = not player.active
            if lane:
                lane.pause_changed(not player.active)
            status = "running" if player.active else "paused"
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if player.active else Input.MOUSE_MODE_VISIBLE
        elif status!="paused":
            match event.keycode:
                KEY_1, KEY_2, KEY_3, KEY_4, KEY_5: reset_drill(event.keycode-KEY_0)
                KEY_C, KEY_Z:
                    if crawl:
                        crawl.request(event.keycode)
                KEY_T: reset_drill(drill,true)
                KEY_E:
                    report.record("restock",{"added":72-player.reserve})
                    player.reserve = 72
                KEY_F: player.swap()
