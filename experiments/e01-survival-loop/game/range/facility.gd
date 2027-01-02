extends RefCounted

const STEEL := Color("#31383a")
const RUBBER := Color("#191e21")
const PAINT := Color("#ef9c39")
const WHITE := Color("#e0d8bb")
var bay

func box(x,y,z,w,h,d,tint,lit=false):
    return bay._mesh_box(bay,Vector3(x,y,z),Vector3(w,h,d),tint,lit)

func sign_at(text: String, pos: Vector3, scale: float, color := WHITE):
    var sign_node = bay._label3d(bay,text,pos,color)
    sign_node.pixel_size = scale
    sign_node.billboard = BaseMaterial3D.BILLBOARD_DISABLED
    sign_node.outline_size = 0
    return sign_node

func build(parent):
    bay = parent
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color("#161a1c")
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color("#d3dce1")
    env.ambient_light_energy = .47
    world.environment = env
    bay.add_child(world)
    var key := DirectionalLight3D.new()
    key.rotation_degrees = Vector3(-58,-24,0)
    key.shadow_enabled = true
    key.shadow_opacity = .67
    key.light_color = Color("#fff3da")
    key.light_energy = 1.12
    bay.add_child(key)
    bay.sunlight = key
    bay._solid(Vector3(0,-.12,-6),Vector3(24,.24,40),Color("#555a59"))
    box(0,5.08,-6,24,.14,40,RUBBER).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    for x in [-12,12]:
        bay._solid(Vector3(x,2.5,-6),Vector3(.25,5,40),STEEL)
        for i in 20:
            var z := 13-i*2
            box(x*.986,2.6,z,.11,4.8,1.95,Color("#41474a") if i%2==0 else Color("#393f40"))
        box(x*.976,1.06,-6,.08,.105,40,PAINT)
        box(x*.976,.48,-6,.09,.94,40,RUBBER)
    for z in [-26,14]:
        bay._solid(Vector3(0,2.5,z),Vector3(24,5,.25),RUBBER)
    for row in 9:
        box(0,.23+row*.55,-25.5,23.9,.53,.35,STEEL).rotation.x = -.44
    for i in 10:
        var z := 12-i*4
        box(0,4.56,z,23.9,.42,.23,STEEL)
        box(0,4.32,z,23.9,.07,.48,RUBBER)
        for x in [-10,-6,-2,2,6,10]:
            box(x,4.21,z,.48,.13,2.8,STEEL)
            box(x,4.13,z,.32,.04,2.64,Color("#ffefd2"),true)
        if i%2 == 0:
            var lamp := OmniLight3D.new()
            bay.add_child(lamp)
            lamp.position = Vector3(0,3.7,z)
            lamp.omni_range = 8
            lamp.light_energy = 2.3
            lamp.light_color = Color("#ffefda")
    for i in 7:
        var x := (i-3)*3.2
        box(x,3.88,-8,.09,.13,33,STEEL)
        box(x,3.80,-8,.04,.035,33,RUBBER)
        for z in [-24.4,-1.5]:
            box(x,3.4,z,1.05,.64,.1,RUBBER)
            box(x,3.10,z,1.05,.05,.12,PAINT)
            sign_at("%02d"%(i+1),Vector3(x,3.42,z+.06),.011)
        for side in [-1,1]:
            box(x+1.56*side,.008,-8,.025,.009,32,WHITE)
    for i in 8:
        var x := (i-3.5)*3.2
        bay._solid(Vector3(x,1.25,8.65),Vector3(.12,2.5,2.7),Color("#36474a"))
        for z in [7.28,10.02]:
            box(x,1.24,z,.18,2.56,.12,RUBBER)
            box(x,1.86,z,.19,.19,.14,PAINT)
        for y in [.24,1.1,2.47]:
            box(x,y,8.65,.16,.065,2.72,RUBBER)
    for i in range(1,7):
        var z := 8-i*5
        box(0,.004,z,23.5,.006,.05,PAINT)
        for x in [-11.6,11.6]:
            sign_at("%02d M" % (i*5),Vector3(x,1.6,z),.012).rotation.y = -sign(x)*PI/2
    for x in [-4,4]:
        bay._solid(Vector3(x,1.2,-4),Vector3(3,2.4,.55),Color("#41494b"))
        for y in range(1,8):
            box(x,y*.3,-3.71,2.94,.024,.02,RUBBER)
        for side in [-1,1]:
            box(x+side*1.44,1.2,-3.69,.1,2.4,.1,RUBBER)
        box(x,2.32,-4,3,.09,.62,PAINT)
        sign_at("COVER    /    "+("A" if x<0 else "B"),Vector3(x,1.36,-3.65),.006)
    box(0,.014,7.2,23.8,.01,.13,PAINT)
    box(0,.014,10.3,23.8,.01,.08,WHITE)
    sign_at("D E A D   S I G N A L      /      TRAINING   HALL",Vector3(0,2.6,13.8),.017).rotation.y = PI
