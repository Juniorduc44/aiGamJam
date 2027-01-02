extends "res://range/foundation_test.gd"

const Senses = preload("res://scripts/senses.gd")
var observer
var brain
const DT := 1.0/60

func fresh(distance: float):
    brain = Senses.new()
    observer.position = Vector3(0,0,p.position.z-distance)
    p.sun_frame = -1

func observe(ticks := 1, facing := Vector3.BACK):
    for i in ticks:
        brain.update(observer,facing,p,DT)

func run():
    bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    p = bay.player
    bay.reset_drill(8)
    observer = bay.subjects[0]
    bay.set_physics_process(false)
    await frames(20)
    angles()
    await posture()
    await concealment()
    await sound()
    print("Perception checks: ",total,"   failures: ",failures)
    quit(int(failures>0))

func angles():
    for sign_x in [-1,1]:
        verify(Senses.in_view(Vector3.BACK.rotated(Vector3.UP,sign_x*PI/3)*5,Vector3.BACK,18),"60 degrees inclusive")
        verify(not Senses.in_view(Vector3.BACK.rotated(Vector3.UP,sign_x*1.05)*5,Vector3.BACK,18),"outside half cone")
    fresh(1.25)
    observe(1,Vector3.FORWARD)
    verify(brain.seen_part!="","rear proximity")
    fresh(1.26)
    observe(1,Vector3.FORWARD)
    verify(brain.seen_part=="","outside rear proximity")
    fresh(.85)
    observe(26)
    verify(not brain.can_attack(.85) and brain.state=="suspicious","partial contact cannot attack")
    observe()
    verify(brain.can_attack(.85) and not brain.can_attack(.851),"attack boundary")

func exposure(limit: float, ticks: int, radius: float):
    fresh(limit+.02)
    observe()
    verify(brain.seen_part=="","outside "+str(limit))
    fresh(limit)
    observe(ticks-1)
    verify(brain.state=="suspicious" and brain.evidence<1,"partial "+str(limit))
    observe()
    verify(brain.state=="alert" and brain.locked,"recognition "+str(ticks))
    verify(Senses.step_radius(p)==radius,"footstep radius "+str(radius))

func posture():
    bay.sunlight.shadow_enabled = false
    exposure(18,27,7)
    Input.action_press("sprint")
    verify(Senses.step_radius(p)==14,"sprint")
    Input.action_release("sprint")
    key(KEY_C)
    await frames(2)
    exposure(13,50,3.2)
    key(KEY_Z)
    await frames(2)
    exposure(10.4,80,1.4)
    var roof = bay._solid(Vector3(0,2.4,8),Vector3(6,.1,6),Color.GRAY)
    await frames(2)
    exposure(8,80,1.4)
    p.crawling = true
    exposure(10.4,80,1.4)
    bay.sunlight.visible = false
    exposure(8,80,1.4)
    roof.free()
    key(KEY_Z)
    await frames(3)

func concealment():
    fresh(4)
    observe(27)
    var last: Vector3 = brain.memory
    key(KEY_Z)
    await frames(2)
    observer.position.z = -5
    observe(1,Vector3.FORWARD)
    verify(brain.locked and brain.seen_part!="","established sight survives prone, distance and facing")
    key(KEY_Z)
    await frames(2)
    p.rotation.y = PI # Keep the extended firing hand behind the barrier.
    var wall = bay._solid(Vector3(0,1.2,7.5),Vector3(4,2.4,.08),Color.GRAY)
    await frames(2)
    observer.position.z = 7.2
    p.position.x = .1
    observe(90)
    verify(brain.locked and brain.state=="alert" and brain.memory==last,"near cover retains old point only")
    verify(brain.seen_part=="" and not brain.can_attack(.81),"no strike through cover")
    observer.position.z = -12
    observe(27)
    verify(brain.state=="alert" and is_equal_approx(brain.evidence,.82),"loss grace and 40 percent decay")
    observe()
    verify(brain.state=="search" and not brain.locked,"search past grace")
    observer.position.z = 4
    wall.position.y = 6
    wall.force_update_transform()
    observe()
    verify(brain.state=="alert" and brain.locked,"rediscovery during search")
    wall.position.y = 1.2
    wall.force_update_transform()
    observer.position.z = -12
    observe(1320)
    verify(brain.state=="quiet","22 second cap")
    p.position.x = 0
    p.rotation.y = 0
    wall.free()
    fresh(4)
    var narrow = bay._solid(Vector3(0,1.2,7.65),Vector3(.62,2.4,.04),Color.GRAY)
    await frames(2)
    observe()
    verify(brain.seen_part!="" and brain.corner>=0,"exposed corner with center hidden")
    verify(is_equal_approx(brain.evidence,2.3*DT),"corner has full weight")
    narrow.free()
    p.position.z = 5
    var screen = bay._solid(Vector3(0,1.2,3),Vector3(1.5,2.4,.1),Color.GRAY)
    bay.sunlight.visible = true
    bay.sunlight.shadow_enabled = true
    bay.sunlight.rotation_degrees = Vector3(-28,-90,0)
    await frames(2)
    fresh(4)
    observe(100)
    verify(brain.cue=="shadow" and brain.state=="suspicious" and brain.seen_part=="","shadow alone never alerts")
    verify(brain.memory.distance_to(p.position)>1,"remember patch only")
    bay.sunlight.visible = false
    fresh(4)
    observe()
    verify(brain.state=="quiet","no sunlight no shadow")
    screen.free()
    fresh(8)
    brain.remember(observer.position,"call",false)
    verify(brain.speed()==1.5,"investigation speed")
    observe(217,Vector3.FORWARD)
    verify(brain.state=="search" and brain.cue=="scan","scan at goal")
    observe(2,Vector3.FORWARD)
    verify(brain.state=="quiet","3.2 second scan ends")

func sound():
    fresh(2)
    observer.position.x = 50 # Unobstructed lane outside the hall for long radii.
    for kind in Senses.NOISE:
        var radius = Senses.NOISE[kind]
        brain = Senses.new()
        verify(brain.hear(observer,observer.position+Vector3.FORWARD*radius,radius,kind),"clear "+kind)
        verify(brain.state==("alert" if radius>=30 else "suspicious"),"strength "+kind)
        verify(not brain.hear(observer,observer.position+Vector3.FORWARD*(radius+.01),radius,kind),"clear limit "+kind)
    var wall = bay._solid(observer.position+Vector3(.5,1,0),Vector3(.1,2,2),Color.GRAY)
    await frames(2)
    for kind in Senses.NOISE:
        var radius = Senses.NOISE[kind]
        brain = Senses.new()
        verify(brain.hear(observer,observer.position+Vector3.RIGHT*(radius*.68-.001),radius,kind),"covered "+kind)
        verify(not brain.hear(observer,observer.position+Vector3.RIGHT*(radius*.68+.001),radius,kind),"covered limit "+kind)
    wall.free()
    fresh(4)
    brain.hear(observer,observer.position,34,"shot")
    verify(brain.speed()==2.7 and brain.state=="alert","pursuit speed")
    observe(14,Vector3.FORWARD)
    verify(not brain.hear(observer,p.position,7,"steps") and brain.cue=="shot","weaker sound suppressed")
    observe(1,Vector3.FORWARD)
    verify(brain.hear(observer,p.position,7,"steps") and brain.cue=="steps","priority expires")
