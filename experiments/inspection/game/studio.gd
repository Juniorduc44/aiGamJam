extends Node3D
const Model=preload("res://model.gd")
var model=Model.new()
var camera:=Camera3D.new()
var samples: Array[float]=[]
var phase:=0.0
var layout_dirty := true
var last_layout := Vector4.ZERO
var layout_count := 0
var spread:=false
var selected:=-1
var yaw:=.46
var pitch:=.18
var zoom:=1.0
var dragging:=false
var centers: Array[Vector3]=[]
var sizes: Array[float]=[]
var cells: Array[Button]=[]
var toggle: Button
var caption: Label
var choice: OptionButton
var notice: Label
var hud:=CanvasLayer.new()
var amber:=Color("f3bf76")

func lamp(angle:Vector3,tint:Color,energy:float):
    var light:=DirectionalLight3D.new()
    add_child(light)
    light.rotation_degrees=angle
    light.light_color=tint
    light.light_energy=energy
    light.shadow_enabled=true
    light.directional_shadow_max_distance=28
    light.shadow_bias=.025

func _ready():
    var env:=Environment.new()
    env.background_mode=Environment.BG_COLOR
    env.background_color=Color("686b6e")
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("cedae4")
    env.ambient_light_energy=.32
    var world:=WorldEnvironment.new()
    world.environment=env
    add_child(world)
    lamp(Vector3(-48,-38,0),Color("fff0d5"),1.65)
    lamp(Vector3(-24,138,0),Color("add8ff"),1.82)
    lamp(Vector3(23,47,0),Color("d6f1ff"),.43)
    add_child(camera)
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.current=true
    for line in FileAccess.get_file_as_string("res://motion.txt").split("\n",false):
        samples.append(float(line)/1000000.0)
    add_child(model)
    model.build()
    for piece in model.pieces:
        var bounds:=AABB()
        for child in piece.get_children():
            if child is MeshInstance3D or child is MultiMeshInstance3D:
                bounds=bounds.merge(child.transform*child.get_aabb())
        centers.append(bounds.get_center())
        sizes.append(maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z)))
    build_ui()
    redraw()
    print("Studio: ",model.pieces.size()," pieces / ",model.tri," triangles including instances")

func box_style(bg:Color,line:Color)->StyleBoxFlat:
    var s:=StyleBoxFlat.new()
    s.bg_color=bg
    s.border_color=line
    s.set_border_width_all(1)
    s.set_corner_radius_all(5)
    return s

func label(t:String,x:int,y:int,size:int,col:Color)->Label:
    var a:=Label.new()
    hud.add_child(a)
    a.text=t
    a.position=Vector2(x,y)
    a.add_theme_color_override("font_color",col)
    a.add_theme_font_size_override("font_size",size)
    return a

func button(t:String,x:int,y:int,w:int,h:int,fn:Callable)->Button:
    var a:=Button.new()
    hud.add_child(a)
    a.text=t
    a.position=Vector2(x,y)
    a.size=Vector2(w,h)
    a.focus_mode=Control.FOCUS_NONE
    a.add_theme_stylebox_override("normal",box_style(Color("26363d"),Color("455962")))
    a.add_theme_stylebox_override("hover",box_style(Color("394b51"),amber))
    a.pressed.connect(fn)
    return a

func build_ui():
    add_child(hud)
    label("GLOCK   /   PARTS STUDIO",23,11,23,amber)
    label("VISUAL STUDY     •     "+str(model.pieces.size())+" PIECES     •     "+str(model.tri)+" TRIANGLES",24,44,13,Color("adbdc5"))
    toggle=button("Disperse all",434,15,164,43,flip)
    toggle.add_theme_stylebox_override("normal",box_style(amber,amber))
    toggle.add_theme_color_override("font_color",Color("686b6e"))
    choice=OptionButton.new()
    hud.add_child(choice)
    choice.position=Vector2(612,15)
    choice.size=Vector2(254,43)
    choice.add_item("Inspect a piece…")
    for part in model.pieces: choice.add_item(part.name)
    choice.item_selected.connect(func(i): inspect(i-1))
    button("Previous",881,15,115,43,func(): cycle(-1))
    button("Next",1005,15,100,43,func(): cycle(1))
    button("Reset view",1116,15,140,43,reset_view)
    caption=label("",24,660,19,amber)
    notice=label("Drag to rotate    /    Wheel to zoom    /    Space to disperse    /    F8 log    /    Esc back",398,665,16,Color("c4d2d5"))
    for i in model.pieces.size():
        var a:=button(model.pieces[i].name,18+(i%7)*178,79+(i/7)*95,174,91,inspect.bind(i))
        a.add_theme_stylebox_override("normal",box_style(Color.TRANSPARENT,Color("36454c")))
        a.add_theme_stylebox_override("hover",box_style(Color("f3bf7614"),amber))
        a.add_theme_font_size_override("font_size",14)
        a.text=""
        var title:=Label.new()
        title.text=model.pieces[i].name
        title.add_theme_font_size_override("font_size",14)
        title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
        title.mouse_filter=Control.MOUSE_FILTER_IGNORE
        a.add_child(title)
        title.position=Vector2(0,66)
        title.size=Vector2(174,21)
        cells.append(a)

func reset_view():
    yaw=.46
    pitch=.18
    zoom=1.0

func inspect(i:int):
    selected=i
    choice.select(i+1)
    reset_view()
    redraw()

func cycle(step:int):
    inspect(posmod(selected+step if selected>=0 else (0 if step>0 else -1),model.pieces.size()))

func flip():
    if selected>=0:
        selected=-1
        choice.select(0)
        spread=true
    else: spread=not spread
    reset_view()
    redraw()

func _process(dt):
    if selected<0: phase=move_toward(phase,1.0 if spread else 0.0,dt*1.45)
    # Selection and spread transitions call redraw directly. Continuous
    # rotation, zoom and animation also invalidate the cached resting pose.
    if layout_dirty or last_layout != Vector4(yaw, pitch, zoom, phase):
        redraw()

func redraw():
    layout_dirty = false
    layout_count += 1
    last_layout = Vector4(yaw, pitch, zoom, phase)
    var k:=mini(99,int(phase*100))
    var f:=lerpf(samples[k],samples[k+1],phase*100-k)
    var grid:=selected<0 and phase==1.0
    var basis3:=Basis(Vector3.RIGHT,pitch)*Basis(Vector3.UP,yaw)
    camera.size=8.25/zoom
    camera.position=Vector3(0,0,14)
    var units:=camera.size/720
    for i in model.pieces.size():
        var part:Node3D=model.pieces[i]
        cells[i].visible=grid
        # Frame 19 already carries the grip texture. Keep the old panel as a
        # separate inspection sample, and only reveal it clear of the assembly.
        var sample_only := part.name == &"Grip panels" and selected < 0
        if sample_only:
            part.visible = f > .55
        else:
            part.visible = i == selected if selected >= 0 else (i < 20 or phase > 0)
        # Restore the hidden sample's pose too, so a new cycle starts at home.
        if not part.visible and not sample_only: continue
        var factor:=(9.0 if i in [0,1,2,3,10,14,21,27,28,36,38] else 5.3)/sizes[i] if selected>=0 else lerpf(1.0,units*60/sizes[i],f)
        if selected<0 and sizes[i]>1.4:
            factor=lerpf(1.0,units*minf(136/sizes[i],56/maxf(.1,extent_y(i))),f)
        if sample_only and part.visible:
            factor *= maxf(.001, smoothstep(.55, .9, f))
        var home:Vector3=part.get_meta("home")
        var cell:=Vector3(105+(i%7)*178-640,360-(111+(i/7)*95),0)*units
        var dest:=Vector3.ZERO if selected>=0 else (basis3*(home+centers[i])).lerp(cell,f)
        var rot:=basis3 if selected>=0 else basis3.slerp(Basis(Vector3.UP,-.16),f)
        part.transform=Transform3D(rot.scaled(Vector3.ONE*factor),dest-rot*centers[i]*factor)
    toggle.text="All pieces" if selected>=0 else ("Reassemble" if spread else "Disperse all")
    caption.text=str(model.pieces[selected].name) if selected>=0 else ("Select any piece to inspect" if grid else "Assembly   /   Visual prototype")

func extent_y(i:int)->float:
    return [1.2,.8,.4,.35,4.3,2.9,3.1,1.,1.,3.35,.5][i] if i<11 else (.34 if i>=20 else sizes[i])

func _unhandled_input(e):
    if e is InputEventMouseButton:
        if e.button_index==MOUSE_BUTTON_LEFT: dragging=e.pressed
        if e.pressed and (selected>=0 or not spread):
            if e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom=minf(4,zoom*1.12)
            if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom=maxf(.5,zoom/1.12)
    if e is InputEventMouseMotion and dragging and (e.button_mask&MOUSE_BUTTON_MASK_LEFT):
        yaw+=e.relative.x*.009
        pitch=clampf(pitch+e.relative.y*.009,-1.53,1.53)
    if e is InputEventKey and e.pressed and not e.echo:
        match e.keycode:
            KEY_SPACE: flip()
            KEY_LEFT: cycle(-1)
            KEY_RIGHT: cycle(1)
            KEY_R: reset_view()
            KEY_F8: snapshot()
            KEY_ESCAPE:
                if selected>=0: flip()
                elif spread: flip()
                else: get_tree().quit()

func snapshot():
    var dir:=ProjectSettings.globalize_path("res://").path_join("../../../logs").simplify_path()
    DirAccess.make_dir_recursive_absolute(dir)
    var path:=dir.path_join("studio_"+Time.get_datetime_string_from_system(true).replace(":","-")+"_"+Crypto.new().generate_random_bytes(6).hex_encode()+".json")
    var out:=FileAccess.open(path,FileAccess.WRITE)
    if not out:
        notice.text="Could not open logs/ for writing"
        return
    var data:={"event":"studio_snapshot","selected":str(model.pieces[selected].name) if selected>=0 else null,"phase":phase,"spread":spread,"zoom":zoom,"yaw":yaw,"pitch":pitch,"triangles":model.tri,"fps":Engine.get_frames_per_second(),"pieces":[]}
    for node in model.pieces: data.pieces.append({"label":str(node.name),"visible":node.visible,"transform":str(node.transform)})
    out.store_string(JSON.stringify(data,"  ")+"\n")
    out.flush()
    notice.text="Snapshot saved to logs/" if out.get_error()==OK else "Log write failed"
    out.close()
