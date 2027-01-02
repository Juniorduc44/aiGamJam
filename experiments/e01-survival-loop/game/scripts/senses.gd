extends RefCounted

# Units are metres, seconds and normalized awareness. Each observer owns its memory.
const NOISE := {"steps":7.0,"sprint":14.0,"crouch":3.2,"crawl":1.4,
    "knife":2.0,"pistol":34.0,"rifle":46.0,"shotgun":42.0,"grenade":40.0}
const STRIDE := .75
const REACH := .85
var state := "quiet"
var memory := Vector3.ZERO
var cue := "none"
var evidence := 0.0
var seen_part := ""
var corner := -1
var sight_range := 18.0
var locked := false
var recognized := false
var lost := 0.0
var scan := 0.0
var strongest := 0.0
var priority := 0.0
var heard_radius := 0.0
var covered := false

static func step_radius(player) -> float:
    if player.prone:
        return NOISE.crawl
    if player.crouched:
        return NOISE.crouch
    return NOISE.sprint if player.fast() or player.dash_left > 0 else NOISE.steps

static func horizontal(v: Vector3) -> Vector3:
    return Vector3(v.x,0,v.z)

static func ray(space, a: Vector3, b: Vector3) -> Dictionary:
    var query := PhysicsRayQueryParameters3D.create(a,b,1)
    query.hit_from_inside = true
    return space.intersect_ray(query)

static func in_view(offset: Vector3, forward: Vector3, limit: float) -> bool:
    var flat := horizontal(offset)
    return flat.length() <= limit and (flat.length() <= 1.25 or forward.dot(flat.normalized()) >= .5-0.000001)

func visible_part(space, eye: Vector3, player) -> String:
    for region in player.regions:
        var box = player.regions[region]
        var pose: Transform3D = box.node.global_transform
        if ray(space,eye,pose.origin).is_empty():
            return region
        for index in 8:
            var point = pose * box.bounds.get_endpoint(index)
            if ray(space,eye,point).is_empty():
                corner = index
                return region
    return ""

func remember(at: Vector3, reason: String, full := true):
    memory = horizontal(at)
    cue = reason
    lost = 0
    scan = 0
    state = "alert" if full else "suspicious"
    recognized = recognized or full

func hear(observer, at: Vector3, radius: float, reason: String) -> bool:
    var origin: Vector3 = observer.global_position
    covered = not ray(observer.get_world_3d().direct_space_state,origin+Vector3.UP,at+Vector3.UP).is_empty()
    heard_radius = radius * (.68 if covered else 1.0)
    if horizontal(at-origin).length() > heard_radius+.00001 or (priority > 0 and radius < strongest):
        return false
    priority = .25
    strongest = radius
    var loud := radius >= 30
    if loud:
        evidence = 1
    remember(at,reason,loud or state=="alert" or locked)
    return true

func speed() -> float:
    return 2.7 if state == "alert" else 1.5

func can_attack(distance: float) -> bool:
    return state == "alert" and not seen_part.is_empty() and distance <= REACH+.000001

func update(observer, forward: Vector3, player, dt: float):
    priority = maxf(0,priority-dt)
    if priority < .000001:
        priority = 0
    var space = observer.get_world_3d().direct_space_state
    var origin: Vector3 = observer.global_position
    var eye := origin + Vector3.UP*1.7
    var offset := horizontal(player.global_position-origin)
    sight_range = 13.0 if player.crouched else 18.0
    if player.prone:
        player.sample_sun()
        sight_range = 10.4 if player.daylight and (player.sunlit or player.crawling) else 8.0
    corner = -1
    var eligible := locked or in_view(offset,forward,sight_range)
    seen_part = visible_part(space,eye,player) if eligible else ""
    if not seen_part.is_empty():
        var rate := .75 if player.prone else 1.2 if player.crouched else 2.3
        evidence = minf(1,evidence+dt*rate)
        locked = recognized or evidence >= .999999
        if locked:
            evidence = 1
        remember(player.global_position,"sight",locked)
        return
    # A close, confirmed target stays remembered, never updated through cover.
    if locked and offset.length() <= sight_range:
        lost = 0
        return
    lost += dt
    evidence = maxf(0,evidence-dt*.4)
    if lost > .450001:
        locked = false
        if state in ["alert","suspicious"]:
            state = "search"
    if not locked and state != "alert" and priority <= 0:
        player.sample_sun()
        for patch in player.shadows:
            if in_view(patch-origin,forward,sight_range) and ray(space,eye,patch).is_empty():
                remember(patch,"shadow",false)
                return
    if state == "search":
        if horizontal(memory-origin).length() < .3:
            cue = "scan"
            scan += dt
        if lost >= 21.999999 or scan >= 3.199999:
            state = "quiet"
            recognized = false
            evidence = 0
            cue = "none"
            scan = 0
