# Cosmetic pose player. Studio redraw restores the rest pose before each sample.
extends Node
signal finished(clip: String)
var active := ""
var elapsed := 0.0
var slow := false
var notice_left := 0.0
const DURATIONS = {"pulse":0.38, "swap":1.14}
const TOP = [&"Slide", &"Front sight", &"Rear sight", &"Cover plate"]
const LOWER = [&"Magazine body", &"Floorplate"]

func _ready():
    process_priority = 10

func available() -> bool:
    var s = get_parent()
    return s.selected == -1 and not s.spread and s.phase == 0

func play(clip: String) -> bool:
    if not available() or active != "" or not DURATIONS.has(clip):
        return false
    elapsed = 0
    active = clip
    return true

func _unhandled_key_input(event):
    if event.pressed and not event.echo:
        match event.keycode:
            KEY_F8: notice_left = 2.0
            KEY_F: play("pulse")
            KEY_M: play("swap")
            KEY_T: slow = not slow

func _process(delta):
    var s = get_parent()
    notice_left = maxf(0, notice_left-delta)
    if not available():
        if notice_left == 0: s.notice.text = "Drag to rotate   /   Wheel to zoom   /   Space to return   /   Esc back"
        active = ""
        return
    if notice_left == 0: s.notice.text = "F   Kick     /     M   Swap     /     T   Speed ×" + ("0.25" if slow else "1") + "     /     Space   Inspect"
    if active == "":
        return
    elapsed += delta * (.25 if slow else 1.0)
    var t: float = elapsed / DURATIONS[active]
    if t >= 1:
        var previous := active
        active = ""
        finished.emit(previous)
        return
    var kick := smoothstep(0.,.14,t)*(1.-smoothstep(.14,.88,t)) if active=="pulse" else 0.
    var shift := smoothstep(0.,.13,t)*(1.-smoothstep(.13,.49,t)) if active=="pulse" else 0.
    var dip := sin(PI*t)*sin(PI*t) if active=="swap" else 0.
    var travel := smoothstep(.08,.44,t)*(1.-smoothstep(.56,.92,t)) if active=="swap" else 0.
    # The next tick must restore the resting pose even on the last sample.
    s.layout_dirty = true
    # Keep the full gesture within the central canvas at the default zoom.
    s.camera.size *= 1.0 + .49*dip
    s.camera.position.y -= 1.65*dip
    var basis := Basis(Vector3.RIGHT,s.pitch)*Basis(Vector3.UP,s.yaw)
    var tilt := basis*Basis(Vector3.BACK,-.112*kick+.096*dip)*basis.inverse()
    for piece in s.model.pieces:
        if not piece.visible: continue
        var offset := Vector3(.29*kick,-.36*dip,0)
        if piece.name in TOP: offset.x += .54*shift
        if piece.name in LOWER: offset += Vector3(.78,-2.65,0)*travel
        piece.transform = Transform3D(tilt,basis*offset)*piece.transform
