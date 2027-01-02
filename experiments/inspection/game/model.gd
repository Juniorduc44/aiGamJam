extends Node3D
# Original visual study. Arbitrary art units, solid proxies, no functional interfaces.
var pieces: Array[Node3D]=[]
var part: Node3D
var steel:=finish("303b47",.71,.35)
var edge:=finish("697683",.68,.29)
var frame:=finish("202428",.14,.59)
var rubber:=finish("202629",.04,.69)
var void_mat:=finish("090e11",.05,.84)
var silver:=finish("a4acb4",.62,.27)
var brass:=finish("b49766",.54,.36)
var paint:=finish("dfe6d4",.05,.46)
var tri:=0

func finish(hex:String,metal:float,rough:float)->StandardMaterial3D:
    var m:=StandardMaterial3D.new()
    m.albedo_color=Color.html(hex)
    m.metallic=metal
    m.roughness=rough
    m.cull_mode=BaseMaterial3D.CULL_DISABLED
    return m

func start(label:String,at:Vector3):
    part=Node3D.new()
    add_child(part)
    part.name=label
    part.position=at
    part.set_meta("home",at)
    pieces.append(part)

func put(mesh:Mesh,mat:Material,pos:Vector3)->MeshInstance3D:
    var n:=MeshInstance3D.new()
    part.add_child(n)
    n.mesh=mesh
    n.material_override=mat
    n.position=pos
    tri+=mesh.get_faces().size()/3
    return n

# Rounded polygon profile with twelve swept bevel bands on both faces.
func profile(points:Array,d:float,r:float,mat:Material,p:=Vector3.ZERO)->MeshInstance3D:
    var v:=PackedVector2Array()
    var b:=minf(r*.44,d*.36)
    for i in points.size():
        var a:Vector2=points[i]
        var prev:Vector2=points[i-1]-a
        var nxt:Vector2=points[(i+1)%points.size()]-a
        var radius:=minf(r,minf(prev.length(),nxt.length())*.49)
        for k in 13:
            v.push_back((a+prev.normalized()*radius).bezier_interpolate(a,a,a+nxt.normalized()*radius,k/13.0))
    if Geometry2D.is_polygon_clockwise(v): v.reverse()
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var count:=v.size()
    var cap:=Geometry2D.triangulate_polygon(v)
    for i in count:
        var dir:=(v[(i+1)%count]-v[i-1]).normalized()
        var normal:=Vector3(dir.y,-dir.x,0)
        var xy:=Vector3(v[i].x,v[i].y,0)
        for side in [-1,1]:
            for j in 13:
                var t:=j*PI/24
                var n:Vector3=normal*cos(t)+Vector3.BACK*side*sin(t)
                st.set_normal(n)
                st.add_vertex(xy+Vector3.BACK*side*(d*.5-b)+b*n)
        var a:=i*26
        var c:=((i+1)%count)*26
        for j in 12:
            for idx in [a+j,c+j,c+j+1,a+j,c+j+1,a+j+1,a+13+j,a+14+j,c+14+j,a+13+j,c+14+j,c+13+j]:
                st.add_index(idx)
        for idx in [a,a+13,c+13,a,c+13,c]: st.add_index(idx)
    for i in cap: st.add_index(i*26+12)
    cap.reverse()
    for i in cap: st.add_index(i*26+25)
    return put(st.commit(),mat,p)

func block(x:float,y:float,z:float,w:float,h:float,d:float,m:Material,r:=.035)->MeshInstance3D:
    var a:=w*.5
    var b:=h*.5
    return profile([Vector2(-a,-b),Vector2(a,-b),Vector2(a,b),Vector2(-a,b)],d,minf(r,minf(a,b)*.8),m,Vector3(x,y,z))

func rod(x:float,y:float,z:float,r:float,l:float,m:Material,axis:=0)->MeshInstance3D:
    var c:=CylinderMesh.new()
    c.radial_segments=96
    c.rings=3
    c.top_radius=r
    c.bottom_radius=r
    c.height=l
    var node:=put(c,m,Vector3(x,y,z))
    if axis==0: node.rotation.z=PI/2
    if axis==2: node.rotation.x=PI/2
    return node

func coil(length:float,r:float,turns:int,wire:float):
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var steps:=turns*56
    for i in range(steps+1):
        var t:=float(i)/steps
        var a:=TAU*t*turns
        var radial:=Vector3(0,cos(a),sin(a))
        var center:=Vector3((t-.5)*length,0,0)+r*radial
        var tangent:=Vector3(length,-sin(a)*TAU*turns*r,cos(a)*TAU*turns*r).normalized()
        for j in 16:
            var n:=radial.rotated(tangent,j*TAU/16)
            st.set_normal(n)
            st.add_vertex(center+wire*n)
            if i<steps:
                var u:=i*16+j
                var v:=i*16+(j+1)%16
                for idx in [u,v,v+16,u,v+16,u+16]: st.add_index(idx)
    put(st.commit(),silver,Vector3.ZERO)

func texture_grid():
    var dots:=MultiMesh.new()
    dots.transform_format=MultiMesh.TRANSFORM_3D
    var s:=SphereMesh.new()
    s.radius=.029
    s.height=.058
    s.radial_segments=12
    s.rings=6
    s.material=rubber
    dots.mesh=s
    dots.instance_count=2*16*29
    for i in dots.instance_count:
        var x:=(i%16-7.5)*.068
        var y:=(floori(float(i%464)/16)-14)*.078
        var z:=.525 if i<464 else -.525
        dots.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(x-y*.30,y,z)))
    var mm:=MultiMeshInstance3D.new()
    mm.multimesh=dots
    part.add_child(mm)
    tri+=dots.instance_count*(s.get_faces().size()/3)

# Sculpted display shell. All contour samples are in the studio's arbitrary art space.
func molded(path:Array,depth:float,bevel:float,mat:Material):
    var outline:=PackedVector2Array()
    var point:Vector2=path[0]
    outline.append(point)
    for section in path.slice(1):
        if section is Vector2:
            point=section
            outline.append(point)
        else:
            for j in range(1,17):
                outline.append(point.bezier_interpolate(section[0],section[1],section[2],j/16.0))
            point=section[2]
    if Geometry2D.is_polygon_clockwise(outline): outline.reverse()
    var cap:=Geometry2D.triangulate_polygon(outline)
    assert(cap.size()>0)
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var count:=outline.size()
    for i in count:
        var p:=outline[i]
        var tangent:=((p-outline[i-1]).normalized()+(outline[(i+1)%count]-p).normalized()).normalized()
        var outward:=Vector3(tangent.y,-tangent.x,0)
        for side in [-1.0,1.0]:
            for k in 13:
                var t:=k*PI/24
                var n:Vector3=outward*cos(t)+Vector3.BACK*side*sin(t)
                st.set_normal(n)
                st.add_vertex(Vector3(p.x,p.y,side*(depth*.5-bevel))+n*bevel)
        var a:=i*26
        var c:=((i+1)%count)*26
        for k in 12:
            for idx in [a+k,c+k,c+k+1,a+k,c+k+1,a+k+1,a+13+k,a+14+k,c+14+k,a+13+k,c+14+k,c+13+k]:
                st.add_index(idx)
        for idx in [a,a+13,c+13,a,c+13,c]: st.add_index(idx)
    for idx in cap: st.add_index(idx*26+12)
    cap.reverse()
    for idx in cap: st.add_index(idx*26+25)
    put(st.commit(),mat,Vector3.ZERO)

func display_shell():
    var polymer:=ShaderMaterial.new()
    polymer.shader=preload("res://polymer.gdshader")
    var grip_finish:=polymer.duplicate() as ShaderMaterial
    grip_finish.set_shader_parameter("tactile_zone",1.0)
    var trim:=finish("191c1e",.05,.68)
    var recess:=finish("090c0d",.04,.74)
    molded([Vector2(-3.26,1.345),Vector2(3.21,1.345),
        [Vector2(3.43,1.35),Vector2(3.49,1.12),Vector2(3.24,1.08)],
        [Vector2(2.68,1.01),Vector2(2.50,.70),Vector2(2.69,.10)],
        Vector2(3.20,-1.57),
        [Vector2(3.30,-1.96),Vector2(3.63,-2.40),Vector2(3.26,-2.52)],
        Vector2(1.68,-2.59),
        [Vector2(1.49,-2.60),Vector2(1.64,-2.34),Vector2(1.51,-2.12)],
        [Vector2(1.44,-1.96),Vector2(1.31,-1.90),Vector2(1.25,-1.84)],
        [Vector2(1.14,-1.72),Vector2(1.40,-1.74),Vector2(1.27,-1.46)],
        [Vector2(1.21,-1.31),Vector2(1.07,-1.28),Vector2(1.02,-1.20)],
        [Vector2(.93,-1.08),Vector2(1.18,-1.09),Vector2(1.04,-.80)],
        [Vector2(.97,-.64),Vector2(.87,-.60),Vector2(.80,-.54)],
        [Vector2(.67,-.43),Vector2(.98,-.39),Vector2(.80,-.08)],
        [Vector2(.61,.25),Vector2(.74,.86),Vector2(.08,.86)],
        Vector2(-2.98,.86),
        [Vector2(-3.22,.86),Vector2(-3.29,.94),Vector2(-3.29,1.18)]],.91,.069,polymer)
    molded([Vector2(-1.395,.95),Vector2(-1.24,.95),
        [Vector2(-1.28,.68),Vector2(-1.32,.14),Vector2(-1.21,-.055)],
        [Vector2(-1.13,-.21),Vector2(-.93,-.20),Vector2(-.66,-.20)],
        Vector2(.10,-.20),
        [Vector2(.59,-.20),Vector2(.68,.16),Vector2(.51,.68)],
        Vector2(.86,.45),Vector2(.93,-.22),
        [Vector2(.58,-.16),Vector2(.54,-.365),Vector2(.14,-.365)],
        Vector2(-1.09,-.365),
        [Vector2(-1.22,-.37),Vector2(-1.27,-.46),Vector2(-1.45,-.41)],
        [Vector2(-1.39,-.06),Vector2(-1.37,.40),Vector2(-1.395,.75)]],.53,.046,polymer)
    for side in [-1,1]:
        block(-2.43,1.107,.455*side,1.65,.108,.015,recess,.05)
        block(-2.43,1.062,.465*side,1.57,.018,.012,trim)
        block(-.51,1.32,.457*side,5.43,.023,.009,recess)
        block(1.65,.61,.46*side,1.02,.176,.029,trim,.083).rotation.z=.072
        block(1.65,.63,.477*side,.91,.10,.011,recess,.049).rotation.z=.072
        # Raised border merges with the original detachable texture panels.
        block(2.13,-1.15,side*.445,1.31,2.52,.044,trim,.16).rotation.z=.291
        block(2.13,-1.15,side*.465,1.23,2.45,.012,grip_finish,.14).rotation.z=.291
        for j in 3:
            rod([.17,2.47,.13][j],[.986,.63,1.25][j],side*.459,.093 if j==0 else .070,.011,recess,2)
    for i in 7:
        block(-1.432,.027+i*.088,0,.061,.020,.38,trim,.008)

func build():
    start("Slide",Vector3(-.03,1.97,0))
    block(0,0,0,6.75,1.02,1.04,steel,.145)
    block(0,-.38,0,6.76,.17,1.07,steel,.043)
    for side in [-1,1]:
        for i in 11:
            block(1.94+i*.115,.046,side*.527,.052,.80,.024,void_mat,.014)
            block(1.97+i*.115,.046,side*.542,.014,.79,.016,edge)
        block(-.72,.425,side*.52,5.03,.014,.014,edge)
    block(.11,.465,0,1.39,.125,.82,void_mat,.06)
    block(.11,.51,0,1.29,.085,.76,edge,.05)
    rod(-3.433,.096,0,.302,.026,void_mat)
    rod(-3.454,.096,0,.244,.036,edge)
    rod(-3.481,.096,0,.199,.023,void_mat)
    rod(-3.45,-.29,0,.108,.04,rubber)
    var mark:=Label3D.new()
    mark.text="GLOCK     17     /     STUDY"
    mark.font_size=48
    mark.pixel_size=.0036
    mark.outline_size=0
    mark.modulate=Color("9fa8af")
    mark.position=Vector3(-1.95,.046,.535)
    part.add_child(mark)
    start("Barrel",Vector3(-1.27,2.05,0))
    rod(-.32,0,0,.24,3.55,steel)
    block(1.37,0,0,1.27,.58,.65,edge,.07)
    rod(-2.11,0,0,.19,.012,void_mat)
    start("Guide rod",Vector3(-1.65,1.68,0))
    rod(0,0,0,.065,3.15,edge)
    for x in [-1.52,1.52]: rod(x,0,0,.14,.06,steel)
    start("Recoil spring",Vector3(-1.65,1.68,0))
    coil(2.92,.119,20,.026)
    start("Frame",Vector3(0,.0,0))
    display_shell()
    start("Grip panels",Vector3(2.13,-1.15,0))
    for side in [-1,1]:
        block(0,0,side*.472,1.22,2.44,.084,rubber,.135).rotation.z=.291
    texture_grid()
    start("Backstrap",Vector3(3.07,-1.05,0))
    block(0,0,0,.34,2.93,.94,frame,.14).rotation.z=.29
    for i in 24:
        var y:=(i-11.5)*.104
        block(.17-.30*y,y,0,.05,.034,.80,rubber)
    start("Trigger",Vector3(-.20,.35,0))
    profile([Vector2(-.10,.47),Vector2(.22,.46),Vector2(.01,.08),Vector2(.03,-.14),Vector2(.21,-.39),Vector2(.06,-.42),Vector2(-.22,-.13),Vector2(-.24,.10)],.26,.062,rubber)
    start("Trigger insert",Vector3(-.42,.30,0))
    block(0,0,0,.09,.49,.09,steel).rotation.z=.23
    start("Magazine body",Vector3(2.1,-1.16,0))
    block(0,0,0,1.15,2.91,.72,steel,.086).rotation.z=.29
    for i in 7: rod(.29-.094*i,-.92+.31*i,.369,.062,.02,void_mat,2)
    start("Floorplate",Vector3(2.58,-2.72,0))
    block(0,0,0,1.95,.19,1.07,rubber,.072).rotation.z=.045
    start("Front sight",Vector3(-2.93,2.60,0))
    block(0,0,0,.29,.18,.17,rubber)
    rod(.155,0,0,.053,.02,paint)
    start("Rear sight",Vector3(2.93,2.615,0))
    block(0,-.048,0,.38,.13,.93,rubber)
    for z in [-.31,.31]:
        block(0,.045,z,.37,.19,.26,rubber)
        block(.194,.045,z,.012,.12,.04,paint)
    start("Magazine catch",Vector3(1.12,.25,0))
    block(0,0,0,.39,.34,1.075,rubber).rotation.z=.29
    for i in 6: block((i-2.5)*.051,0,.55,.018,.26,.026,edge).rotation.z=.29
    start("Slide stop",Vector3(1.14,1.12,.50))
    block(0,0,0,.63,.18,.095,steel)
    for i in 5: block(i*.07,0,.055,.03,.14,.03,edge)
    start("Slide lock",Vector3(-.57,1.09,0))
    block(0,0,0,.19,.24,1.10,steel).rotation.z=.27
    start("Cover plate",Vector3(3.405,1.93,0))
    block(0,0,0,.065,.85,.80,rubber)
    for i in 7: block(.04,i*.09-.27,0,.014,.025,.68,steel)
    for i in 3:
        start(["Trigger pin","Housing pin","Block pin"][i],Vector3([.17,2.47,.13][i],[.986,.63,1.25][i],0))
        rod(0,0,0,.081 if i==0 else .061,1.005,rubber,2)
        rod(0,0,.509,.039,.018,steel,2)
    # Display-only miniatures. Concealed parts park inside the silhouette.
    for label in ["Firing pin","Spacer sleeve","Pin spring","Spring cup L","Spring cup R","Safety","Safety spring","Extractor","Plunger","Plunger spring","Bearing","Sight screw","Catch spring","Lock spring","Locking block","Trigger housing","Connector","Trigger spring","Trigger bar","Follower","Magazine spring","Base insert"]:
        var i:=pieces.size()-20
        start(label,Vector3(1.73,1.94,0) if i<12 else Vector3(1.8,-.45,0))
        if "spring" in label:
            var counts:Dictionary={2:14,6:6,9:10,12:3,13:4,17:7,20:8}
            coil(1.55 if i==20 else .82,.21 if i==20 else .07+.015*(i%5),counts[i],.017 if i!=20 else .026)
            if i in [12,13,17]:
                rod(-.52,.1,0,.019,.33,silver).rotation.z=-.65
        elif i in [3,4]:
            block(0,0,0,.28,.18,.17,rubber,.074)
            block(.11,0,0,.07,.23,.21,steel,.026)
            part.get_child(0).rotation.x=.36 if i==3 else -.36
        elif i==0:
            rod(0,0,0,.065,1.27,silver)
            block(.44,.05,0,.34,.25,.18,steel)
            block(-.32,0,0,.19,.18,.19,edge)
        elif i==1:
            rod(0,0,0,.14,.68,rubber)
            for x in [-.31,.31]: rod(x,0,0,.154,.04,steel)
        elif i in [5,8,10,11]:
            var radius:=.15 if i==5 else .074
            rod(0,0,0,radius,.76 if i==8 else .34,edge)
            rod(.15,0,0,radius*1.42,.085,brass if i==10 else silver)
            if i==11: block(.2,0,0,.065,.31,.28,rubber)
            if i==5: rod(-.15,0,0,.17,.08,silver)
        elif i in [7,16,18]:
            profile([Vector2(-.59,-.11),Vector2(-.51,.11),Vector2(.23,.11),Vector2(.39,.29),Vector2(.56,.24),Vector2(.36,-.11)],.12,.03,silver)
            if i==7: block(-.48,.11,0,.18,.31,.28,steel)
            if i==16: block(.42,-.16,0,.18,.56,.17,edge).rotation.z=.20
            if i==18: block(-.78,-.09,0,.62,.12,.14,steel).rotation.z=.22
        else:
            block(0,0,0,.84,.29,.42,steel if i==14 else rubber,.058)
            if i==14:
                for x in [-.32,.32]: block(x,.17,0,.17,.29,.42,edge)
            if i==15: block(.16,-.26,0,.46,.39,.36,frame)
            if i==19: block(-.07,.17,.03,.67,.14,.27,edge).rotation.z=.13
            if i==21: rod(0,.19,0,.065,.15,steel,1)
