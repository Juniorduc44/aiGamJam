extends RefCounted
# One floor only. Layer 1 static boxes are the walls and furniture of the test hall.
const CELL := .25
const CLEARANCE := .38
const PERIOD := .26
const STALL := .45
var grid := AStarGrid2D.new()
var obstacles: Array[AABB] = []
var plans := 0
var retry := 0.0
var waypoint := Vector3.ZERO
var goal := Vector3.ZERO
var available := false
var motion_time := 0.0
var anchor := Vector3.ZERO
var stalled := false
var attempts := 0
var blocked_by := "none"

func _init():
    grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
    grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE

func cell(at: Vector3) -> Vector2i:
    return Vector2i(roundi(at.x/CELL),roundi(at.z/CELL))

func sample(scene):
    obstacles.clear()
    for solid in scene.find_children("*","StaticBody3D",true,false):
        if (solid.collision_layer & 1) == 0:
            continue
        for child in solid.get_children():
            if not child is CollisionShape3D or child.disabled or not child.shape is BoxShape3D:
                continue
            var size: Vector3 = child.shape.size
            var bounds: AABB = child.global_transform * AABB(-size*.5,size)
            if bounds.end.y <= .01 or bounds.position.y >= 1.8:
                continue
            var box := bounds.grow(CLEARANCE)
            box.position.y = -1
            box.size.y = 3
            obstacles.append(box)

func clear_segment(actor, end: Vector3) -> bool:
    for box in obstacles:
        if not box.has_point(actor.position) and box.intersects_segment(actor.position,end) != null:
            return false
    return not actor.test_move(actor.global_transform,end-actor.position)

func rebuild():
    grid.clear()
    grid.region = Rect2i(-48,-104,97,161)
    grid.update()
    for box in obstacles:
        var first := Vector2i(ceili(box.position.x/CELL),ceili(box.position.z/CELL))
        var last := Vector2i(floori(box.end.x/CELL),floori(box.end.z/CELL))
        var area := Rect2i(first,last-first+Vector2i.ONE).intersection(grid.region)
        if area.has_area():
            grid.fill_solid_region(area)

func plan(actor):
    var scene = actor.get_parent()
    var start: Vector3 = actor.position
    goal = actor.memory
    plans += 1
    retry = clampf(attempts*.15,PERIOD,1.0)
    sample(scene)
    available = clear_segment(actor,goal)
    var direct := available
    if direct:
        waypoint = goal
    else:
        rebuild()
        var origin := cell(start)
        var end := cell(goal)
        if grid.is_in_boundsv(origin) and grid.is_in_boundsv(end) and not grid.is_point_solid(end):
            # Rounding a valid body position can put the start inside the margin.
            grid.set_point_solid(origin,false)
            var path := grid.get_id_path(origin,end)
            for i in range(path.size()-1,0,-1):
                var point := Vector3(path[i].x*CELL,0,path[i].y*CELL)
                if clear_segment(actor,point):
                    waypoint = point
                    available = true
                    break
    var logbook = scene.report
    logbook.record("route",{"id":actor.actor_id,"goal":logbook.point(goal),"at":logbook.point(start),
        "via":logbook.point(waypoint) if available else null,"plan":plans,
        "mode":"direct" if direct else "grid" if available else "unreachable"})

func trace(actor, outcome: String):
    var logbook = actor.get_parent().report
    logbook.record("navigation",{"id":actor.actor_id,"outcome":outcome,"at":logbook.point(actor.position),
        "goal":logbook.point(goal),"attempt":attempts,"cause":blocked_by,"plan":plans})

func stop():
    motion_time = 0
    stalled = false
    attempts = 0
    retry = 0
    available = false
    blocked_by = "none"

func advance(actor, dt: float, speed: float):
    retry -= dt
    if retry <= 0:
        plan(actor)
    if motion_time == 0:
        anchor = actor.position
    if available:
        move(actor,dt*speed)
    else:
        blocked_by = "no_path"
    motion_time += dt
    if actor.position.distance_to(anchor) >= .08:
        if stalled:
            trace(actor,"resumed")
        motion_time = 0
        stalled = false
        attempts = 0
        blocked_by = "none"
    elif motion_time >= STALL:
        motion_time = 0
        attempts += 1
        if not stalled:
            trace(actor,"stalled")
        stalled = true


func move(actor, distance: float):
    var start: Vector3 = actor.position
    var direction := (waypoint-start).normalized()
    if direction.is_zero_approx():
        return
    actor.rotation.y = atan2(direction.x,direction.z)
    var next := start.move_toward(waypoint,distance)
    for other in actor.get_parent().subjects:
        if other==actor or other.hp<=0 or next.distance_to(other.position)>=.69 or next.distance_to(other.position)>=start.distance_to(other.position):
            continue
        blocked_by = "partner"
        var away: Vector3 = (next-other.position).normalized()
        next = other.position+away*.69
        if next.distance_to(start)>distance+.00001 or next.distance_to(goal)>=start.distance_to(goal):
            return
    if actor.move_and_collide(next-start):
        blocked_by = "solid"
