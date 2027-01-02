extends SceneTree
# Disposable geometry, independent of playable scenes, settings, logs and profiles.
var region := Node3D.new()
var failures := 0
var checks := 0
var start := Vector3(-10,.05,4)
var landing := Vector3(10,2.05,4)

func _initialize():
    run.call_deferred()

func check(ok, label):
    checks += 1
    if not ok:
        failures += 1
        printerr("FAIL ",label)

func block(at: Vector3, size: Vector3, incline := 0.0):
    var body := StaticBody3D.new()
    region.add_child(body)
    body.position = at
    body.rotation.z = incline
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    shape.shape = box
    body.add_child(shape)

func walker(at: Vector3, goal: Vector3, avoid: bool):
    var body := CharacterBody3D.new()
    body.position = at
    body.floor_snap_length = .25
    body.collision_layer = 2
    body.collision_mask = 3
    root.add_child(body)
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.height = 1.7
    capsule.radius = .34
    shape.shape = capsule
    shape.position.y = .85
    body.add_child(shape)
    var agent := NavigationAgent3D.new()
    body.add_child(agent)
    agent.radius = .38
    agent.height = 1.7
    agent.max_speed = 2.7
    agent.path_desired_distance = .36
    agent.target_desired_distance = .3
    agent.avoidance_enabled = avoid
    agent.time_horizon_agents = 1.5
    agent.neighbor_distance = 5
    var row := {"body":body,"agent":agent,"goal":goal,"done":false,"safe":Vector3.ZERO,"callbacks":0}
    if avoid:
        agent.velocity_computed.connect(func(v):
            row.safe = v
            row.callbacks += 1)
    agent.target_position = goal
    return row

func travel(rows: Array, limit: int):
    var closest := INF
    var contacts := 0
    var arrivals := 0
    var ticks := 0
    for tick in limit:
        await physics_frame
        ticks += 1
        for i in rows.size():
            var row = rows[i]
            var body: CharacterBody3D = row.body
            for j in i:
                closest = minf(closest,body.position.distance_to(rows[j].body.position))
            if row.done:
                continue
            var agent: NavigationAgent3D = row.agent
            if body.position.distance_to(row.goal)<.38:
                arrivals += 1
                row.done = true
                agent.velocity = Vector3.ZERO
                continue
            var desired := body.position.direction_to(agent.get_next_path_position())
            desired.y = 0
            desired = desired.normalized()*agent.max_speed
            if agent.avoidance_enabled:
                agent.velocity = desired
                desired = row.safe
            body.velocity = Vector3(desired.x,-2,desired.z)
            body.move_and_slide()
            for k in body.get_slide_collision_count():
                if body.get_slide_collision(k).get_collider() is CharacterBody3D:
                    contacts += 1
        if ticks==660 and arrivals < rows.size():
            print("Late at 11s ",rows.size()-arrivals)
        if arrivals == rows.size():
            break
    print("Traffic n=",rows.size()," avoidance=",rows[0].agent.avoidance_enabled,
        " arrived=",arrivals," ticks=",ticks," min_gap=",snappedf(closest,.001) if rows.size()>1 else -1," contacts=",contacts)
    return {"arrivals":arrivals,"contacts":contacts,"closest":closest,"ticks":ticks}

func run():
    root.add_child(region)
    block(Vector3(-6,-.1,0),Vector3(12,.2,16))
    block(Vector3(6,-.1,-4),Vector3(12,.2,8))
    block(Vector3(-5,1,4),Vector3(1.4,2,2.4))
    block(Vector3(3,.90,4),Vector3(sqrt(40),.2,4),atan2(2,6))
    block(Vector3(9,1.9,4),Vector3(6,.2,8))
    block(Vector3(18,-.1,4),Vector3(4,.2,4))
    var mesh := NavigationMesh.new()
    mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
    mesh.cell_size = .25
    mesh.cell_height = .125
    mesh.agent_radius = .5
    mesh.agent_height = 1.75
    mesh.agent_max_climb = .25
    mesh.agent_max_slope = 38
    var map = root.world_3d.navigation_map
    NavigationServer3D.map_set_use_async_iterations(map,false)
    NavigationServer3D.map_set_cell_height(map,.125)
    await physics_frame
    await physics_frame
    var source := NavigationMeshSourceGeometryData3D.new()
    NavigationServer3D.parse_source_geometry_data(mesh,source,region)
    NavigationServer3D.bake_from_source_geometry_data(mesh,source)
    # Use synchronous registration in this fixed-step lab, before assigning the mesh.
    await process_frame
    var area := NavigationRegion3D.new()
    NavigationServer3D.region_set_use_async_iterations(area.get_rid(),false)
    area.navigation_mesh = mesh
    root.add_child(area)
    await process_frame
    for i in 10:
        await physics_frame
        if NavigationServer3D.map_get_iteration_id(map)>0 and NavigationServer3D.region_get_bounds(area.get_rid()).has_volume():
            break
    check(mesh.get_polygon_count()>0,"baked geometry")
    var route := NavigationServer3D.map_get_path(map,start,landing,true)
    print("Polygons=",mesh.get_polygon_count()," waypoints=",route.size())
    check(not route.is_empty() and route[-1].distance_to(landing)<.3,"ramp path")
    var island := Vector3(18,.05,4)
    var unreachable := NavigationServer3D.map_get_path(map,start,island,true)
    check(NavigationServer3D.map_get_closest_point(map,island).distance_to(island)<.3,"separate island baked")
    check(unreachable.is_empty() or unreachable[-1].distance_to(island)>1,"island unreachable")
    if failures:
        quit(1)
        return
    var solo = walker(start,landing,false)
    var result = await travel([solo],900)
    print("Final ramp position ",solo.body.position)
    check(result.arrivals==1 and solo.body.position.y>1.9,"physical arrival at elevation")
    solo.body.free()
    for n in [1,4,12]:
        for enabled in [false,true]:
            var rows := []
            for i in n:
                var side := 1 if i%2 else -1
                var z := -6.75+floori(i/2.0)*1.1+side*.12
                rows.append(walker(Vector3(side*9,.02,z),Vector3(-side*9,.02,z),enabled))
            result = await travel(rows,900)
            for item in rows:
                if not item.done:
                    print("Unfinished ",item.body.position," to ",item.goal)
            if enabled:
                check(result.closest>=.68 and result.contacts==0,"avoidance separation")
                check(rows.all(func(row): return row.callbacks>0),"RVO callbacks")
            check(result.arrivals==n,"all actors arrive within 15 s")
            for row in rows:
                row.body.free()
            await physics_frame
    print("Navigation lab checks: ",checks,"   failures: ",failures)
    quit(int(failures>0))
