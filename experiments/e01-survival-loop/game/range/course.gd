extends Node3D

const TEAL := Color("#38d4c6")
const GOLD := Color("#ffb44f")
const SLATE := Color("#374856")
var bay
var tokens := []
var held = null
var gate
var lip

func solid(at: Vector3, size: Vector3, tint := SLATE):
    var wall = bay._solid(at,size,tint)
    wall.reparent(self)
    return wall

func label(text: String, at: Vector3, tint := TEAL):
    var sign_node = bay._label3d(self,text,at,tint)
    sign_node.pixel_size = .004
    return sign_node

func build(scene):
    bay = scene
    match bay.drill:
        6:
            bay.player.position.z = 2
            label("←  1.40 m  /  PASS",Vector3(-2.4,1.5,-1.6))
            label("STOP  /  0.50 m  →",Vector3(2.4,1.5,-1.6),GOLD)
            for i in 8:
                var spoke = bay._mesh_box(self,Vector3(0,.022,-1.25).rotated(Vector3.UP,i*PI/4)+Vector3.BACK*2,Vector3(.04,.012,2.5),TEAL)
                spoke.rotation.y = i*PI/4
            for i in 2:
                var x := 7.5 if i else -7.5
                var gap := .50 if i else 1.4
                var tint := GOLD if i else TEAL
                for side in [-1,1]:
                    var post = solid(Vector3(x+side*(.5+gap/2),1,-1.5),Vector3(1,2,.4))
                    if i:
                        post.set_meta("course","narrow")
                label("%.2f m"%gap,Vector3(x,2.3,-1.5),tint)
                var h := 1.2 if i else .18
                var step = solid(Vector3(x,h/2,-8),Vector3(3,h,2),tint)
                step.set_meta("course","high" if i else "step")
                if not i:
                    ramp(x,-6.70,20,.74,tint)
                label("%.2f m"%h,Vector3(x,h+.4,-7),tint)
                ramp(x,-13,65 if i else 20,3,tint)
                label("65°" if i else "20°",Vector3(x,3,-13),tint)
        7:
            lip = solid(Vector3(0,.74,6.3),Vector3(1.25,1.48,.34))
            token("tag",Vector3(-1,.28,6.85))
            token("ammo",Vector3(1,.28,6.85))
            for side in [-1,1]:
                solid(Vector3(side*2.25,1,4.5),Vector3(1.8,2,.32))
        8,9:
            for side in [-1,1]:
                solid(Vector3(side*6.45,1.3,1),Vector3(11,2.6,.4))
            gate = solid(Vector3(0,1.3,1),Vector3(1.9,2.6,.4),GOLD)
            gate.position.y = 4.2
            var sign_node = label("B   /   GATE",Vector3(0,2.8,1.25),GOLD)
            bay.controls.bind_hint(sign_node,sign_node.text)
        0:
            solid(Vector3(0,.8,4.7),Vector3(3,.24,2),GOLD)
            for side in [-1,1]:
                solid(Vector3(side*1.55,.4,4.7),Vector3(.12,.8,2))
            token("tag",Vector3(-.55,.25,1.35))
            lip = solid(Vector3(0,1.05,-.45),Vector3(1.25,2.10,.34))

func ramp(x: float, z: float, angle: float, length_m: float, tint: Color):
    var a := deg_to_rad(angle)
    var block = solid(Vector3(x,sin(a)*length_m/2-.085,z),Vector3(3,.12,length_m),tint)
    block.rotation.x = a
    if length_m>1:
        block.set_meta("course","steep" if angle>45 else "slope")

func token(kind: String, at: Vector3):
    var obj = bay._mesh_box(self,at,Vector3(.32,.34,.32),TEAL if kind=="tag" else GOLD)
    var sign_node = label(kind.to_upper(),at+Vector3.UP*.84,TEAL if kind=="tag" else GOLD)
    sign_node.pixel_size = .0022
    sign_node.reparent(obj)
    tokens.append({"id":Crypto.new().generate_random_bytes(8).hex_encode(),"kind":kind,"node":obj})

func focus() -> Dictionary:
    var p = bay.player
    var eye: Vector3 = p.position+Vector3.UP*p.shot_height()
    var best := 2.001
    var result := {"reason":"out of reach"}
    for item in tokens:
        var delta: Vector3 = item.node.position-p.position
        var distance := Vector2(delta.x,delta.z).length()
        if distance > 2 or distance >= best:
            continue
        if p.body.blocked(eye,item.node.position):
            if not result.has("item"):
                result.reason = "blocked"
            continue
        result = {"item":item,"reason":"ready"}
        best = distance
    return result

func use(drop: bool):
    var p = bay.player
    var found := focus()
    var result := {"action":"drop" if drop else "take","added":0,"accepted":false,"before":p.reserve}
    if drop:
        var at: Vector3 = p.position-p.basis.z*.85+Vector3.UP*.28
        if not held:
            result.reason = "empty hands"
        elif p.body.blocked(p.position+Vector3.UP*.28,at-p.basis.z*.18):
            result.reason = "blocked"
        else:
            held.node.position = at
            held.node.show()
            result.id = held.id
            result.accepted = true
            result.reason = "dropped "+held.kind
            held = null
    elif held:
        result.reason = "already carrying"
    elif found.has("item"):
        held = found.item
        held.node.hide()
        result.id = held.id
        result.accepted = true
        result.reason = "took "+held.kind
        if held.kind=="ammo":
            result.added = mini(bay.pack_left,72-p.reserve)
            bay.pack_left -= result.added
            p.reserve += result.added
    else:
        result.reason = found.reason
    result.after = p.reserve
    p.last = result.reason+"   /   +%d rounds"%result.added
    bay.report.record("object",result)

func hint() -> String:
    if held:
        return "G   drop "+held.kind
    var found := focus()
    return "E   take "+found.item.kind if found.has("item") else found.reason

func toggle_gate():
    var closing: bool = gate.position.y>3
    if closing:
        for actor in [bay.player]+bay.subjects:
            if absf(actor.position.z-1)<1.4 and absf(actor.position.x)<2:
                bay.player.last = "Gate occupied"
                return
    gate.position.y = 1.3 if closing else 4.2
    gate.force_update_transform()
    bay.report.record("gate",{"closed":closing})

var measured := {}
var in_tunnel := false
var entry_side := 0

func measure(action: String):
    if measured.has(action):
        return
    measured[action] = true
    bay.report.record("course",{"action":action,"at":bay.report.point(bay.player.position)})

func observe(previous: Vector3, dt: float):
    var p = bay.player
    var at: Vector3 = p.position
    if bay.drill==0:
        if p.prone and absf(at.x)<1.1 and at.z>4 and at.z<5.4:
            in_tunnel = true
        if in_tunnel and (not p.prone or absf(at.x)>1.1 or at.z>5.7):
            in_tunnel = false
        if in_tunnel and at.z<3.6:
            bay.report.record("passage",p.pose())
            in_tunnel = false
        return
    if not p.is_on_floor():
        if p.velocity.y>1 and Input.is_action_pressed("jump"):
            measure("jump")
        return
    var speed := Vector2(at.x-previous.x,at.z-previous.z).length()/dt
    if p.dash_left>0 and speed>1:
        measure("dash")
    elif p.fast() and speed>6:
        measure("sprint")
    if absf(at.x+7.5)>.7:
        entry_side = 0
    elif absf(at.z+1.5)>.25:
        var side := 1 if at.z> -1.5 else -1
        if entry_side==-side:
            measure("wide")
        entry_side = side
    for i in p.get_slide_collision_count():
        var contact = p.get_slide_collision(i)
        var wall = contact.get_collider()
        if wall and wall.has_meta("course"):
            var key: String = wall.get_meta("course")
            var up: float = contact.get_normal().y
            if key in ["step","slope"] and up>.7 and at.y>.13:
                measure(key)
            elif key in ["narrow","high","steep"] and up<.7 and absf(contact.get_normal().z)>.4:
                measure(key)
