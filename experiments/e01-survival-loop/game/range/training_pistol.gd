extends RefCounted
# Original presentation mesh for offline use when the owner's model is absent.
static func build(p):
    var frame := Color("#25292b")
    var steel := Color("#41474c")
    var dark := Color("#101213")
    for child in p.weapon.get_children():
        if child is MeshInstance3D:
            child.hide()
    var base := Node3D.new()
    p.weapon.add_child(base)
    base.position = Vector3(-.065,.063,.10)
    p._box(base,Vector3(.092,.055,.36),Vector3(0,-.055,-.021),frame)
    var grip := Node3D.new()
    base.add_child(grip)
    grip.position = Vector3(0,-.152,.112)
    grip.rotation.x = -.22
    p._box(grip,Vector3(.091,.203,.106),Vector3.ZERO,frame)
    p._box(grip,Vector3(.10,.022,.123),Vector3(0,-.10,0),dark)
    for i in 13:
        p._box(grip,Vector3(.093,.005,.11),Vector3(0,-.072+i*.011,0),dark)
    p._box(base,Vector3(.028,.075,.016),Vector3(0,-.113,-.046),dark)
    p._box(base,Vector3(.027,.016,.115),Vector3(0,-.149,.007),frame)
    p._box(base,Vector3(.014,.05,.014),Vector3(0,-.104,.015),dark)
    var slide := Node3D.new()
    base.add_child(slide)
    p._box(slide,Vector3(.088,.067,.405),Vector3.ZERO,steel)
    p._box(slide,Vector3(.079,.012,.397),Vector3(0,.036,0),Color("#555b5c"))
    for i in 9:
        p._box(slide,Vector3(.090,.052,.005),Vector3(0,0,.095+.011*i),dark)
    p._box(slide,Vector3(.076,.05,.003),Vector3(0,0,.204),frame)
    p._box(slide,Vector3(.017,.024,.019),Vector3(0,.053,-.173),dark)
    p._box(slide,Vector3(.009,.012,.004),Vector3(0,.056,-.162),Color("#ff8433"))
    for side in [-1,1]:
        p._box(slide,Vector3(.024,.023,.026),Vector3(.024*side,.052,.158),dark)
        p._box(slide,Vector3(.008,.009,.004),Vector3(.019*side,.055,.173),Color.WHITE)
    return slide
