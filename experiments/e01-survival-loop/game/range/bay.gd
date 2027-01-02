extends "res://scripts/arena.gd"

var subjects := []
var drill := 1
var drill_id := ""
var metres := 0.0
var previous := Vector3.ZERO
var impacts := []
var resolved := {}
var clock := 0.0
var info_panel: Label
var result_panel: Label
var cross: Label
var prompt: Label
var help_panel := Menu.new()
var resume_button: Button
var drill_buttons := {}
const GOALS := [
    "Crawl, take the tag and evade pursuit.",
    "H shows hit regions. Blue left, orange right.",
    "Track a moving target and time your shot.",
    "Fire once and watch both reactions.",
    "Follow C and V prompts under the roof.",
    "Try Z and C under cover, then stand outside.",
    "Test both lanes. Teal lets you through.",
    "V changes view. E picks up and G drops.",
    "B gate, N call. Crawl sideways on low sweeps.",
    "Break sight and compare both reactions."
]
var drill_name := ["CIRCUIT","ANATOMY","CROSSING","LISTENERS","CLEARANCE","CRAWL","COURSE","BENCH","SOLO","PAIR"]
var course
var pack_left := 6
var regions_visible := false
var crawl
var lane

func _ready():
    _inputs()
    preload("res://range/facility.gd").new().build(self)
    player = preload("res://range/sidearm.gd").new()
    add_child(player)
    player.fired.connect(func(): noise(player.position,Senses.NOISE.pistol,"shot"))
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
    controls.bind_hint(caption(layer,676,17,Color("#a1c1d5")), "WASD   Shift sprint   Q dash   RMB aim   LMB fire   R reload   F swap   V view   Esc guide      F8 ZIP   F9 logs")
    cross = caption(layer,343,22,Color.WHITE)
    cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    cross.text = "+"
    layer.add_child(help_panel)
    build_guide()
    attach_report()
    reset_drill(1)

func build_guide():
    help_panel.hide()
    help_panel.heading("FIRING RANGE    /    PAUSED","Choose a drill")
    resume_button = help_panel.button("Resume   ·   Esc",1004,62,204,50,toggle_pause,true)
    controls.add_opener(help_panel,769,62,218)
    help_panel.caption("Select a new drill to start it immediately. Resume keeps your current attempt.",72,133,18,Menu.MUTED)
    for index in 10:
        var number := (index+1)%10
        var x := 72 if index < 5 else 652
        var y := 180 + 82*(index%5)
        var row = help_panel.button("",x,y,556,72,select_drill.bind(number))
        help_panel.caption(str(number),22,17,26,Menu.MINT,row)
        help_panel.caption(drill_name[number].capitalize(),66,8,19,Menu.TEXT,row)
        var goal = help_panel.caption("",66,37,16,Menu.MUTED,row)
        controls.bind_hint(goal,GOALS[number])
        var badge = help_panel.caption("ACTIVE",471,11,14,Menu.MINT,row)
        drill_buttons[number] = {"row":row,"badge":badge}
        if index >= 5:
            var peer = drill_buttons[index-4].row
            peer.focus_neighbor_right = peer.get_path_to(row)
            row.focus_neighbor_left = row.get_path_to(peer)
    controls.bind_hint(help_panel.caption("",72,613,17,Menu.TEXT),
        "WASD   Move      Shift   Sprint      Space   Jump      Q   Dash      C   Crouch      Z   Prone      V   View      T   Reset")
    controls.bind_hint(help_panel.caption("",72,652,17,Menu.MUTED),
        "RMB   Aim      LMB   Fire      R   Reload      F   Swap pistol      E   Use / refill      F8   Save report      F9   Logs")

func select_drill(number: int):
    if drill == number:
        toggle_pause()
    else:
        help_panel.hide()
        reset_drill(number)

func toggle_pause():
    player.active = not player.active
    player.visual.aiming = false
    if lane:
        lane.pause_changed(not player.active)
    status = "running" if player.active else "paused"
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if player.active else Input.MOUSE_MODE_VISIBLE
    help_panel.visible = not player.active
    if help_panel.visible:
        for number in drill_buttons:
            var entry = drill_buttons[number]
            Menu.skin(entry.row,false,number == drill)
            entry.badge.visible = number == drill
        resume_button.grab_focus()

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
    if course:
        course.free()
        course = null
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
    report.record("reset",{"next":number,"retry":retry,"reload_cancelled":player.reload_left>0})
    report.actors.clear()
    resolved.clear()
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
    player.visual.aiming = false
    player.visual.clear_motion()
    player.body.actor_id = Crypto.new().generate_random_bytes(16).hex_encode()
    report.record("life",{"id":player.body.actor_id})
    if drill in [0,6,7,8,9]:
        course = preload("res://range/course.gd").new()
        add_child(course)
        course.build(self)
    previous = player.position
    metres = 0
    player.pending = false
    player.last = "Fire once and watch both listeners" if drill==3 else "C crouch   Z prone   H regions   /   T reset   /   E supply outside Bench and Circuit"
    var spots := [Vector3(0,0,3)]
    if drill == 6:
        spots.clear()
    if drill == 7:
        spots = [Vector3(0,0,1)]
    if drill in [8,9,0]:
        spots = [Vector3(0,0,-6)]
        if drill==9:
            spots.append(Vector3(4,0,-2))
    if drill == 1:
        spots.append_array([Vector3(-2.6,0,2),Vector3(2.6,0,1),Vector3(-1.85,0,-2),Vector3(1.85,0,-3),Vector3(2.05,0,-10)])
    if drill == 3:
        spots = [Vector3(-3,0,-12),Vector3(5,0,-12)]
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
        target.build("infected" if drill in [0,3,8,9] else "trainer")
        target.lane = "T%02d" % (subjects.size()+1)
        subjects.append(target)
    show_regions()
    status = "running"
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func show_regions():
    player.body.overlay(regions_visible)
    player.show_body()
    for actor in subjects:
        actor.overlay(regions_visible)

func noise(at: Vector3, radius: float, reason: String):
    for actor in subjects:
        if actor.hear(at,radius,reason):
            var heard := {"radius":actor.senses.heard_radius,"covered":actor.senses.covered,"base":radius,"id":actor.actor_id,"reason":reason,"position":report.point(at)}
            if reason=="shot" and not player.history.is_empty():
                heard.attack = player.history.back().get("attack","")
            if reason=="call" and course and course.gate:
                heard.closed = course.gate.position.y<3
            report.record("heard",heard)

func wound(actor, region: String):
    if not player.active or actor.hp<=0 or actor.state!="swing" or actor.strike_id.is_empty():
        return
    if actor.strike_id in resolved:
        return
    resolved[actor.strike_id] = true
    var before: int = player.health
    player.last_hit = 0 # Per-strike deduplication instead of global invulnerability.
    player.damage(15)
    var lost: int = before-player.health
    impacts.append({"drill":drill_id,"strike":actor.strike_id,"source":actor.actor_id,"victim":player.body.actor_id,
        "region":region,"low":actor.low_swing,"prone":player.prone,"damage":lost,"before":before,"after":player.health})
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
    if course and drill in [0,6]:
        course.observe(previous,dt)
    previous = player.position
    if player.is_on_floor():
        metres += Vector2(diff.x,diff.z).length()
    if metres >= Senses.STRIDE:
        report.record("footfall",{"radius":Senses.step_radius(player),"metres":metres,"at":report.point(player.position)})
        report.audio.cue("step")
        noise(player.position,Senses.step_radius(player),"steps")
        metres = fmod(metres,Senses.STRIDE)
    for actor in subjects:
        if actor.kind=="infected":
            actor.step(player,dt)
        else:
            var old: float = actor.position.x
            if drill == 2:
                actor.position.x = 3.4*sin(clock*1.05)
            actor.animate(absf(actor.position.x-old),dt)

func _process(_dt):
    info_panel.text = "RANGE   /   %s       HP %d       P%d   %02d / %02d       PRESSES %d    SHOTS %d    HITS %d    KILLS %d" % [drill_name[drill],player.health,player.slot+1,player.ammo,player.reserve,player.presses,player.shots,player.contacts,player.kills]
    result_panel.text = player.art+"   "+player.copies[player.slot].id.left(6)+"     |     "+player.last
    prompt.text = "1 Anatomy   2 Crossing   3 Listen   4 Low   5 Crawl   6 Course   7 Bench   8 Solo   9 Pair   0 Circuit   H Regions   T Reset"
    if drill==6:
        prompt.text = "C crouch   Z prone   Space jump   /   Teal pass   Gold stop   /   Steps and ramps at outer walls   T reset"
    if drill==7:
        prompt.text = "V shoulder   /   Clear the lip   /   "+course.hint()+"   /   F swap   T reset"
    if drill==0:
        prompt.text = "Z crawl   /   "+course.hint()+"   /   V shoulder   /   Fire or sneak   /   Q evade   T reset"
    if drill in [3,8,9]:
        prompt.text = "B gate   N sound   C/Z low   Q evade   T reset" if drill!=3 else "Q evade   T reset"
        for a in subjects:
            prompt.text += "    %s %s / %s" % [a.actor_id.left(4),("LOW" if a.low_swing else a.state.to_upper()),a.cue]
    for actor in subjects:
        if actor.state=="windup":
            if actor.low_swing:
                result_panel.text = "LOW SWEEP   /   "+actor.actor_id.left(4)+"    %.2f s   /   Hold A or D to crawl sideways"%actor.phase
                break
            result_panel.text = "WINDUP   /   "+actor.actor_id.left(4)+"    %.2f s   /   Move sideways or dash now"%actor.phase
    if lane:
        info_panel.text = "F01    /    CLEARANCE       %s       %s PERSON       %02d / 19" % ["CROUCHED" if player.crouched else "STANDING","THIRD" if player.third_person else "FIRST",lane.step]
        result_panel.text = "%s     |     Height %.2f m     Eye %.2f m     Shot %.2f m" % [lane.notice,player.movement_shape.shape.height,player.pivot.position.y,player.shot_height()]
        prompt.text = lane.STEPS[lane.step]+"      /      4   Restart test"
    if crawl:
        crawl.show_progress()
    cross.visible = player.third_person or player.visual.blend<.93 or player.ammo==0
    if status != "running":
        prompt.text = "DOWN    /    T to retry" if status=="down" else "PAUSED    /    Esc to resume"

    prompt.text = controls.hints(prompt.text)
    result_panel.text = controls.hints(result_panel.text)

func _unhandled_input(event):
    if not event is InputEventKey:
        return
    var key = controls.canonical(event)
    if lane and key==KEY_C and not event.echo and status=="running":
        lane.toggle(event.pressed)
    if event.pressed and not event.echo:
        if key==KEY_ESCAPE and status!="down":
            toggle_pause()
        elif status!="paused":
            match key:
                KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0: reset_drill(key-KEY_0)
                KEY_C, KEY_Z:
                    if crawl:
                        crawl.request(key)
                    elif not lane and player.active:
                        player.request_pose(key)
                KEY_H:
                    regions_visible = not regions_visible
                    show_regions()
                    report.record("regions",{"visible":regions_visible})
                KEY_B:
                    if drill in [8,9] and player.active:
                        course.toggle_gate()
                KEY_N:
                    if drill in [8,9] and player.active:
                        noise(player.position,22,"call")
                KEY_T: reset_drill(drill,true)
                KEY_E:
                    if not player.active:
                        return
                    if course and course.tokens:
                        course.use(false)
                        return
                    report.record("restock",{"added":72-player.reserve})
                    player.reserve = 72
                KEY_G:
                    if course and course.tokens and player.active:
                        course.use(true)
                KEY_F:
                    if player.active:
                        player.swap()
