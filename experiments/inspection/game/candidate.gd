extends "res://model.gd"
# Review-only version. Inherit the exact fitted frame and studio helpers.
func _init():
    steel=finish("323941",.76,.39)
    edge=finish("56616b",.75,.34)
    silver=finish("899198",.78,.32)
    rubber=finish("252628",.02,.61)

func rod(x:float,y:float,z:float,r:float,l:float,m:Material,axis:=0)->MeshInstance3D:
    # Rounded highlight bands around the caps of the decorative cylinders.
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var steps:=96
    var bevel:=minf(.18*r,.23*l)
    for i in steps:
        var angle:=TAU*i/steps
        var radial:=Vector3(cos(angle),0,sin(angle))
        for sign_y in [-1,1]:
            var up:Vector3=Vector3.UP*sign_y
            for j in 4:
                var n:=radial*cos(j*PI/6)+up*sin(j*PI/6)
                st.set_normal(n)
                st.add_vertex(up*(l*.5-bevel)+radial*(r-bevel)+n*bevel)
        var a:=i*8
        var b:=((i+1)%steps)*8
        for j in 3:
            for idx in [a+j,b+j+1,b+j,a+j,a+j+1,b+j+1,a+4+j,b+5+j,a+5+j,a+4+j,b+4+j,b+5+j]:
                st.add_index(idx)
        for idx in [a,b+4,a+4,a,b,b+4]: st.add_index(idx)
        if i>0 and i<steps-1:
            for idx in [3,b+3,a+3,7,a+7,b+7]: st.add_index(idx)
    var node:=put(st.commit(),m,Vector3(x,y,z))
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
                for idx in [u,v+16,v,u,u+16,v+16]: st.add_index(idx)
    # Give the two exposed ends a visible surface in isolated review.
    for j in range(1,15):
        var last:=steps*16
        for idx in [0,j,j+1,last,last+j+1,last+j]: st.add_index(idx)
    put(st.commit(),silver,Vector3.ZERO)

func texture_grid():
    var dots:=MultiMesh.new()
    dots.transform_format=MultiMesh.TRANSFORM_3D
    var s:=SphereMesh.new()
    s.radius=.024
    s.height=.038
    s.radial_segments=12
    s.rings=6
    s.material=rubber
    dots.mesh=s
    dots.instance_count=2*16*29
    for i in dots.instance_count:
        var x:=(i%16-7.5)*.068
        var y:=(floori(float(i%464)/16)-14)*.078
        var z:=.525 if i<464 else -.525
        dots.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(x-y*.30+.012*(floori(i/16)%2),y,z)))
    var mm:=MultiMeshInstance3D.new()
    mm.multimesh=dots
    part.add_child(mm)
    tri+=dots.instance_count*(s.get_faces().size()/3)

func build():
    start("Slide",Vector3(-.03,1.97,0))
    block(0,0,0,6.75,1.02,1.04,steel,.145)
    block(0,-.38,0,6.76,.17,1.07,steel,.043)
    for side in [-1,1]:
        for i in 6:
            for offset in [0.0,.033]:
                var tint:=void_mat if offset==0.0 else edge
                block(-3.08+i*.122+offset,-.02,side*.525,.043 if offset==0.0 else .012,.59,.018,tint,.008).rotation.z=-.14
        for i in 11:
            block(1.94+i*.115,.046,side*.527,.052,.80,.024,void_mat,.014)
            block(1.97+i*.115,.046,side*.542,.014,.79,.016,edge)
        block(-.72,.425,side*.52,5.03,.014,.014,edge)
    for i in 3:
        block(-1.17+i*.085,.51,0,.016,.014,.83,edge)
    block(.11,.465,0,1.39,.125,.82,void_mat,.06)
    block(.11,.51,0,1.29,.085,.76,edge,.05)
    rod(-3.433,.096,0,.302,.026,void_mat)
    rod(-3.454,.096,0,.244,.036,edge)
    rod(-3.481,.096,0,.199,.023,void_mat)
    rod(-3.45,-.29,0,.108,.04,rubber)
    var mark:=Label3D.new()
    mark.text="G19     /     STUDY"
    mark.font_size=48
    mark.pixel_size=.0032
    mark.outline_size=0
    mark.modulate=Color("9fa8af")
    mark.position=Vector3(-1.36,.046,.535)
    part.add_child(mark)
    # Only the broad faces in the optional preview use this finish.
    var satin := ShaderMaterial.new()
    satin.shader = preload("res://satin.gdshader")
    for surface in part.get_children():
        if surface is MeshInstance3D and surface.material_override == steel:
            surface.material_override = satin
    start("Barrel",Vector3(-1.27,2.05,0))
    rod(-.32,0,0,.24,3.55,steel)
    block(1.37,0,0,1.27,.58,.65,edge,.07)
    rod(-2.11,0,0,.19,.012,void_mat)
    for x in [-1.91,-1.86,.71]: rod(x,0,0,.247,.025,steel)
    start("Guide rod",Vector3(-1.65,1.68,0))
    rod(0,0,0,.065,3.15,edge)
    for x in [-1.52,1.52]: rod(x,0,0,.14,.06,steel)
    for x in [-1.4,1.4]: rod(x,0,0,.085,.07,steel)
    start("Recoil spring",Vector3(-1.65,1.68,0))
    coil(2.92,.119,20,.026)
    start("Frame",Vector3(0,.0,0))
    display_shell()
    var display := part.get_node("Frame19_Studio") as MeshInstance3D
    var finish_mat := display.get_active_material(0) as ShaderMaterial
    finish_mat.set_shader_parameter("crown_review", true)
    start("Grip panels",Vector3(2.13,-1.15,0))
    for side in [-1,1]:
        block(0,0,side*.472,1.22,2.44,.084,rubber,.135).rotation.z=.291
    texture_grid()
    start("Backstrap",Vector3(3.07,-1.05,0))
    block(0,0,0,.34,2.93,.94,frame,.14).rotation.z=.29
    for i in 24:
        var y:=(i-11.5)*.104
        block(.17-.30*y,y,0,.055,.042,.74 if i%3 else .82,rubber)
    start("Trigger",Vector3(-.20,.35,0))
    profile([Vector2(-.10,.47),Vector2(.22,.46),Vector2(.01,.08),Vector2(.03,-.14),Vector2(.21,-.39),Vector2(.06,-.42),Vector2(-.22,-.13),Vector2(-.24,.10)],.26,.062,rubber)
    for z in [-.133,.133]:
        rod(.015,.268,z,.056,.009,steel,2)
    start("Trigger insert",Vector3(-.42,.30,0))
    block(0,0,0,.09,.49,.09,steel).rotation.z=.23
    for i in 4: block(.05,.07-i*.064,0,.023,.022,.083,frame,.006)
    start("Magazine body",Vector3(2.1,-1.16,0))
    block(0,0,0,1.15,2.91,.72,steel,.086).rotation.z=.29
    for i in 7: rod(.29-.094*i,-.92+.31*i,.369,.062,.02,void_mat,2)
    for side in [-1,1]:
        for x in [-.29,.28]:
            block(x,0,side*.367,.058,2.24,.024,steel,.018).rotation.z=.29
        for i in 4: block(-.1,.68-i*.19,side*.37,.195,.027,.027,edge,.009)
    start("Floorplate",Vector3(2.58,-2.72,0))
    block(0,0,0,1.95,.19,1.07,rubber,.072).rotation.z=.045
    for side in [-1,1]:
        block(0,.018,side*.535,1.76,.026,.013,frame,.009).rotation.z=.045
        for i in 6: block(.42+.068*i,-.013,side*.54,.026,.08,.017,frame,.01)
    start("Front sight",Vector3(-2.93,2.60,0))
    block(0,0,0,.29,.18,.17,rubber)
    rod(.149,0,0,.074,.017,void_mat)
    rod(.155,0,0,.053,.02,paint)
    start("Rear sight",Vector3(2.93,2.615,0))
    block(0,-.048,0,.38,.13,.93,rubber)
    for z in [-.31,.31]:
        block(0,.045,z,.37,.19,.26,rubber)
        block(.19,.045,z,.013,.169,.081,void_mat)
        block(.194,.045,z,.012,.12,.04,paint)
    start("Magazine catch",Vector3(1.12,.25,0))
    block(0,0,0,.39,.34,1.075,rubber).rotation.z=.29
    block(0,0,-.548,.31,.22,.025,frame).rotation.z=.29
    for i in 6: block((i-2.5)*.051,0,.55,.018,.26,.026,edge).rotation.z=.29
    start("Slide stop",Vector3(1.14,1.12,.50))
    block(0,0,0,.63,.18,.095,steel)
    block(-.153,0,.054,.196,.055,.015,frame)
    for i in 5: block(i*.07,0,.055,.03,.14,.03,edge)
    start("Slide lock",Vector3(-.57,1.09,0))
    block(0,0,0,.19,.24,1.10,steel).rotation.z=.27
    for side in [-1,1]:
        for i in 3: block(0,.056-i*.056,side*.559,.15,.018,.023,edge,.006).rotation.z=.27
    start("Cover plate",Vector3(3.405,1.93,0))
    block(0,0,0,.065,.85,.80,rubber)
    for i in 7: block(.04,i*.09-.27,0,.014,.025,.68,steel)
    block(.041,0,0,.017,.18,.26,steel)
    for i in 3:
        start(["Trigger pin","Housing pin","Block pin"][i],Vector3([.17,2.47,.13][i],[.986,.63,1.25][i],0))
        rod(0,0,0,.081 if i==0 else .061,1.005,rubber,2)
        rod(0,0,.509,.039,.018,steel,2)
        rod(0,0,-.505,.035,.01,steel,2)
    # Display-only miniatures. Concealed parts park inside the silhouette.
    for label in ["Firing pin","Spacer sleeve","Pin spring","Spring cup L","Spring cup R","Safety","Safety spring","Extractor","Plunger","Plunger spring","Bearing","Sight screw","Catch spring","Lock spring","Locking block","Trigger housing","Connector","Trigger spring","Trigger bar","Follower","Magazine spring","Base insert"]:
        var i:=pieces.size()-20
        start(label,Vector3(1.73,1.94,0) if i<12 else Vector3(1.8,-.45,0))
        if "spring" in label:
            var counts:Dictionary={2:14,6:6,9:10,12:3,13:4,17:7,20:8}
            coil(1.55 if i==20 else .82,.21 if i==20 else .07+.015*(i%5),counts[i],.017 if i!=20 else .026)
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
            # Distinct abstract study silhouettes. These pieces remain grid only.
            var ribbon := {
                7: [Vector2(-.59,-.06),Vector2(-.48,.08),Vector2(.19,.15),Vector2(.41,.29),Vector2(.56,.19),Vector2(.28,-.11)],
                16: [Vector2(-.59,-.07),Vector2(-.37,.12),Vector2(.17,.12),Vector2(.36,.29),Vector2(.56,.16),Vector2(.33,-.11)],
                18: [Vector2(-.59,-.10),Vector2(-.47,.07),Vector2(.12,.13),Vector2(.45,.29),Vector2(.56,.15),Vector2(.28,-.11)]
            }
            var tint := {7:"69727b",16:"636f81",18:"505c69"}
            profile(ribbon[i],.12,.065,finish(tint[i],.42,.56))
            if i==7: block(-.48,.11,0,.18,.31,.28,steel,.062)
            if i==16: block(.42,-.16,0,.18,.56,.17,edge,.069).rotation.z=.20
            if i==18: block(-.78,-.09,0,.62,.12,.14,steel,.047).rotation.z=.22
        elif i==14:
            profile([Vector2(-.42,-.10),Vector2(-.34,.145),Vector2(.34,.145),Vector2(.42,-.10)],.42,.076,steel)
            for sign_x in [-1,1]:
                var shoulder := [Vector2(-.085,-.145),Vector2(-.056,.10),Vector2(.065,.145),Vector2(.085,-.145)]
                for k in shoulder.size(): shoulder[k].x *= sign_x
                profile(shoulder,.42,.052,finish("55616b",.49,.50),Vector3(sign_x*.32,.17,0))
        elif i==15:
            profile([Vector2(-.42,-.11),Vector2(-.32,.145),Vector2(.42,.10),Vector2(.34,-.145)],.42,.095,rubber)
            profile([Vector2(-.21,-.16),Vector2(-.23,.19),Vector2(.23,.18),Vector2(.13,-.195)],.36,.089,finish("374049",.14,.58),Vector3(.16,-.26,0))
        elif i==19:
            profile([Vector2(-.42,-.085),Vector2(-.32,.145),Vector2(.42,.11),Vector2(.33,-.145)],.42,.083,rubber)
            profile([Vector2(-.335,-.054),Vector2(-.21,.07),Vector2(.335,.043),Vector2(.27,-.07)],.27,.045,edge,Vector3(-.07,.17,.03)).rotation.z=.13
        else:
            block(0,0,0,.84,.29,.42,rubber,.058)
            if i==21: rod(0,.19,0,.065,.15,steel,1)
