extends Node3D

const LOW := Color("#ed993c")
const HIGH := Color("#46cec3")
var roof: StaticBody3D

func build(bay):
    for low in [true,false]:
        var z := 3.0 if low else -2.0
        var h := 1.50 if low else 2.55
        var depth := 4.0 if low else .60
        var tint := LOW if low else HIGH
        var top = bay._solid(Vector3(0,h+.25,z),Vector3(3.2,.5,depth),Color("#223337"))
        top.reparent(self)
        if low:
            roof = top
        bay._mesh_box(top,Vector3(0,-.22,depth/2),Vector3(3.2,.06,.03),tint,true)
        var label = bay._label3d(top,"C   /   LOW    1.50 m" if low else "STAND    2.55 m",Vector3(0,.03,depth/2+.03),tint)
        label.pixel_size = .006
        label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
        for side in [-1,1]:
            var wall = bay._solid(Vector3(side*1.52,h/2,z),Vector3(.16,h,depth),tint)
            wall.reparent(self)
        bay._mesh_box(self,Vector3(0,.015,z+depth/2),Vector3(3,.01,.12),tint,true)
    for z in [6.2,3.0,0.0,-3.0]:
        bay._mesh_box(self,Vector3(0,.015,z),Vector3(2.7,.01,.15),HIGH,true)

const STEPS := [
    "W   Walk into the orange opening standing",
    "S   Back up past the near turquoise stripe",
    "Hold C for half a second to crouch, then release",
    "W   Move under the roof. Stop when prompted",
    "C   Try standing under the roof",
    "V   Switch camera while under the roof",
    "S   Back out past the near stripe while crouched",
    "C   Stand up in the open",
    "C   Crouch again",
    "T   Reset while crouched",
    "W   Walk into the orange opening again",
    "C   Crouch",
    "Esc   Pause while crouched",
    "Esc   Resume",
    "W   Move under the roof. Stop when prompted",
    "Double tap C under the roof   /   Within 0.6 seconds",
    "W   Stay crouched through the far end of the tunnel",
    "C   Stand up before the teal gate",
    "W   Walk through the teal gate standing",
    "Complete   /   F8 to save your test"
]
var step := 0
var held_since := -1
var denied_at := -1
var bay_ref
var notice := "Follow the guide below"

func begin(bay):
    bay_ref = bay
    bay.player.set_view(false)
    bay.report.record("f01_start",bay.player.pose())

func advance():
    var data: Dictionary = bay_ref.player.pose()
    step += 1
    if step in [4,15,17]:
        notice = "Stop   /   Release W"
    data.step = step
    bay_ref.report.record("f01_step",data)

func toggle(pressed: bool):
    var p = bay_ref.player
    var now := Time.get_ticks_msec()
    if not pressed:
        if held_since >= 0:
            var duration := now-held_since
            bay_ref.report.record("c_release",{"duration":duration})
            if step == 2 and p.crouched and duration >= 500:
                advance()
            elif step == 2 and p.crouched:
                notice = "Too short   /   C to rise, then hold C"
            held_since = -1
        return
    held_since = now
    var before: Dictionary = p.pose()
    var blocked: bool = p.crouched and not p.can_rise()
    if not blocked:
        p.apply_pose(not p.crouched)
    notice = "LOW CEILING   /   Stand blocked" if blocked else "Crouched" if p.crouched else "Standing"
    bay_ref.report.record("stance",{"before":before,"after":p.pose(),"blocked":blocked})
    if blocked and inside():
        if step == 4:
            advance()
        elif step == 15:
            if denied_at >= 0 and now-denied_at <= 600:
                advance()
            denied_at = now
    elif not blocked:
        if step in [7,17] and not p.crouched:
            advance()
        elif step in [8,11] and p.crouched:
            advance()

func inside() -> bool:
    var at: Vector3 = bay_ref.player.position
    return absf(at.x)<1.45 and at.z>1.35 and at.z<4.65

func pause_changed(paused: bool):
    held_since = -1
    bay_ref.report.record("f01_pause",{"paused":paused,"low":bay_ref.player.crouched})
    if bay_ref.player.crouched and ((step==12 and paused) or (step==13 and not paused)):
        advance()

func update():
    var p = bay_ref.player
    match step:
        0,10:
            if not p.crouched and p.third_person == (step==10):
                for i in p.get_slide_collision_count():
                    if p.get_slide_collision(i).get_collider() == roof and p.position.z>5:
                        advance()
                        break
        1,6:
            if p.position.z>=6.2 and p.crouched == (step==6):
                advance()
        3,14:
            if inside() and p.position.z <= 4.2 and p.crouched and p.third_person == (step==14):
                advance()
        5:
            if inside() and p.crouched and p.third_person:
                advance()
        16:
            if p.crouched and p.position.z<.55 and absf(p.position.x)<1.3:
                advance()
        18:
            if not p.crouched and p.position.z < -2.7 and absf(p.position.x)<1.2:
                advance()
