extends "res://lab.gd"

var walking := true
var impact := 0.0
var last_region := ""
var stride := 0.0
var triangles := 0
var worker_meshes := []
var originals := []
var knees := {}
var status := Label.new()

func _ready():
    super._ready()
    set_editor_visible(false)
    character_editor.hide()
    get_viewport().msaa_3d=Viewport.MSAA_4X
    for node in root_rig.find_children("*","MeshInstance3D",true,false):
        if node.is_visible_in_tree(): originals.append(node)
    var doc:=GLTFDocument.new()
    var state:=GLTFState.new()
    var path:=ProjectSettings.globalize_path("res://../art/worker.glb")
    if doc.append_from_file(path,state)!=OK:
        push_error("Cannot load "+path)
        get_tree().quit(1)
        return
    var scene:=doc.generate_scene(state)
    var mat:=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.vertex_color_is_srgb=true
    mat.roughness=.91
    var grain:=NoiseTexture2D.new()
    grain.width=256
    grain.height=256
    grain.seamless=true
    grain.as_normal_map=true
    grain.bump_strength=.48
    var noise:=FastNoiseLite.new()
    noise.frequency=.23
    grain.noise=noise
    mat.uv1_triplanar=true
    mat.uv1_scale=Vector3.ONE*3
    mat.normal_enabled=true
    mat.normal_texture=grain
    mat.normal_scale=.45
    for item in scene.find_children("*","MeshInstance3D",true,false):
        var target=regions[item.name]
        item.owner=null
        item.reparent(target,false)
        item.material_override=mat
        triangles+=item.mesh.get_faces().size()/3
        worker_meshes.append(item)
    scene.free()
    print("Worker regions ",worker_meshes.size()," triangles ",triangles)
    show_worker(true)
    for side in hips:
        var knee:=pivot(hips[side],Vector3(0,-.35,0))
        regions[side+"_shin"].reparent(knee)
        regions[side+"_foot"].reparent(knee)
        knees[side]=knee
    add_child(status)
    status.position=Vector2(24,22)
    status.add_theme_font_size_override("font_size",17)
    status.add_theme_color_override("font_color",Color("f2cd81"))
    status.add_theme_constant_override("outline_size",5)
    yaw=.18
    zoom=3.05
    update_worker()

func show_worker(enabled:bool):
    for node in originals: node.visible=not enabled
    for node in worker_meshes: node.visible=enabled

func react(region:String):
    if regions.has(region):
        impact=.48
        last_region=region

func update_worker():
    animate_at(seconds)
    var recoil:=sin(PI*pow(1.0-impact/.48,.45))
    var cycle:=stride*TAU
    var reach:=sin(cycle) if walking else 0.0
    torso.rotation.x+=-.16+.42*recoil
    torso.rotation.y=reach*.11+(-.26 if last_region.begins_with("left") else .26)*recoil
    head.rotation.x=.21-.58*recoil
    head.rotation.z+=.14
    root_rig.position.y=.006-.037*reach*reach
    for side in hips:
        var sign_x:=1.0 if side=="left" else -1.0
        var swing:=reach*sign_x
        var bend:=maxf(0,sign_x*cos(cycle))*.46 if walking else 0.0
        hips[side].rotation.x=-.31*swing-bend*.5
        knees[side].rotation.x=bend
        regions[side+"_foot"].rotation.x=-hips[side].rotation.x-bend
        arms[side].rotation.x+=swing*.35-.24+.52*recoil
    status.text="INFECTED   /   01      W  Walk or idle      Click  Hit      A/D  Orbit      Space  Pause      H  Regions      F8  Log      Esc  Exit"
    if last_region!="": status.text+="\nLast hit   "+last_region

func _process(dt):
    if not freeze:
        seconds+=dt
        if walking: stride=fmod(stride+dt*.78,1.0)
        impact=maxf(impact-dt,0)
    yaw+=dt*1.4*(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)))
    update_worker()
    camera_update()

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_W: walking=not walking
            KEY_ESCAPE: get_tree().quit()
            _: super._unhandled_input(event)
    elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
        var origin:=cam.project_ray_origin(event.position)
        var ray:=PhysicsRayQueryParameters3D.create(origin,origin+cam.project_ray_normal(event.position)*20,2)
        ray.collide_with_areas=true
        ray.collide_with_bodies=false
        var hit:=get_world_3d().direct_space_state.intersect_ray(ray)
        if not hit.is_empty(): react(hit.collider.get_meta("region"))
    else: super._unhandled_input(event)

func worker_snapshot():
    return {"model":"worker_01","walking":walking,"stride":stride,"last_hit":last_region,"reaction_remaining":impact}
