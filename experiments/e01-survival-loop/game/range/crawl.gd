extends "res://range/clearance.gd"

const TASKS := {
    "stand_flat":"Z   Lie down from standing in open space",
    "flat_low":"C   Raise to crouch in open space",
    "low_flat":"Z   Lie down from crouch",
    "left":"A   Crawl left a short distance",
    "right":"D   Crawl right a short distance",
    "back":"S   Crawl backward briefly",
    "turn":"A   Move near a side wall, then turn slightly and face forward",
    "view":"V   Change view while prone",
    "enter":"W   Crawl under orange roof, stop halfway",
    "deny_low":"C   Try crouching beneath the orange roof",
    "deny_up":"Z   Try standing beneath the orange roof",
    "exit":"W   Crawl out the far end past the teal stripe",
    "stand":"Z   Stand up in open space",
    "reset":"Z to lie down, then hold W and tap T to reset mid-crawl"
}
var done := {}
var note := ""
var last_at: Vector3
var start_yaw := 0.0
var last_view := false
var entered := false
var travel := Vector2.ZERO

func start_attempt(moving: bool):
    var p = bay_ref.player
    last_at = p.position
    entered = false
    travel = Vector2.ZERO
    note = "Z   prone / stand      C   crouch      T   reset"
    bay_ref.report.record("crawl_start",p.pose())
    if moving:
        mark("reset")

func mark(task: String):
    if done.has(task):
        return
    done[task] = true
    var data: Dictionary = bay_ref.player.pose()
    data.task = task
    data.travel = [travel.x,travel.y]
    data.turn = bay_ref.player.yaw-start_yaw
    data.start_view = 3 if last_view else 1
    bay_ref.report.record("crawl_check",data)

func request(key):
    var p = bay_ref.player
    var before: Dictionary = p.pose()
    var flat: bool = key == KEY_Z and not p.prone
    var low: bool = key == KEY_C and not p.crouched
    var allowed: bool = p.fits_flat(p.yaw) if flat else p.can_rise(low)
    if allowed:
        if flat:
            p.lie_down()
            last_at = p.position
            start_yaw = p.yaw
            last_view = p.third_person
            travel = Vector2.ZERO
            entered = false
        else:
            p.apply_pose(low)
    note = "Clear" if allowed else "Blocked   /   Need more space"
    bay_ref.report.record("crawl_request",{"before":before,"after":p.pose(),"allowed":allowed,
        "target":"flat" if flat else "low" if low else "stand"})
    if allowed and flat:
        mark("low_flat" if before.low else "stand_flat")
    elif before.prone:
        if allowed:
            mark("flat_low" if low else "stand")
        elif inside():
            mark("deny_low" if low else "deny_up")

func observe():
    var p = bay_ref.player
    var delta_pos: Vector3 = p.basis.inverse()*(p.position-last_at)
    last_at = p.position
    if not p.prone or not p.is_on_floor():
        return
    travel += Vector2(delta_pos.x,delta_pos.z)
    if absf(travel.x)>.25:
        mark("left" if travel.x<0 else "right")
        travel.x = 0
    if travel.y>.25:
        mark("back")
    travel.y = maxf(0,travel.y)
    if absf(p.yaw-start_yaw)>.08 and (absf(absf(p.position.x)-1.6)<1.3 and p.position.z>7.3 or inside() and absf(p.position.x)>.3):
        mark("turn")
    if last_view != p.third_person:
        mark("view")
    if inside():
        entered = true
        mark("enter")
    if entered and p.position.z<-.1 and absf(p.position.x)<1.4:
        mark("exit")

func show_progress():
    var p = bay_ref.player
    var pose_name := "PRONE" if p.prone else "CROUCHED" if p.crouched else "STANDING"
    bay_ref.info_panel.text = "F02   /   CRAWL       %s       %s PERSON       %02d / %d" % [pose_name,"THIRD" if p.third_person else "FIRST",done.size(),TASKS.size()]
    bay_ref.result_panel.text = note+"     |     Any order   /   T keeps checks"
    bay_ref.prompt.text = "Complete   /   F8 to save your test"
    if inside() and p.prone and not done.has("deny_up"):
        bay_ref.prompt.text = "Stay under the roof   /   Tap Z to try standing, then C to try crouching"
        return
    if entered and p.prone and done.has("exit") and not done.has("stand"):
        bay_ref.prompt.text = "Tap Z now to stand directly from prone"
        return
    for task in TASKS:
        if not done.has(task):
            bay_ref.prompt.text = TASKS[task]
            break
