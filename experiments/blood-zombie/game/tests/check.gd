extends SceneTree

func _initialize():
    call_deferred("check")

func check():
    var lab=load("res://lab.tscn").instantiate()
    root.add_child(lab)
    lab.set_process(false)
    var expected=["head","neck","chest","abdomen","pelvis"]
    for side in ["left","right"]:
        for part in ["shoulder","upper_arm","forearm","hand","thigh","shin","foot"]:
            expected.append(side+"_"+part)
    var errors=[]
    if lab.regions.size()!=19 or lab.data.size()!=120:
        errors.append("incorrect anatomy or frame count")
    for name in expected:
        if not lab.regions.has(name) or not lab.regions[name].has_node("HitRegion"):
            errors.append("missing "+name)
        elif lab.regions[name].get_node("HitRegion").get_meta("region")!=name:
            errors.append("wrong ID "+name)
    var initial=lab.root_rig.position
    var left=lab.regions.left_foot.global_position
    var right=lab.regions.right_foot.global_position
    lab.animate_at(0.0)
    var start=lab.head.rotation
    lab.animate_at(0.7)
    if start.is_equal_approx(lab.head.rotation):
        errors.append("head did not move")
    for frame in range(121):
        lab.animate_at(frame/30.0)
        if lab.root_rig.position!=initial or lab.regions.left_foot.global_position!=left or lab.regions.right_foot.global_position!=right:
            errors.append("root or feet moved")
            break
    if not lab.head.rotation.is_equal_approx(start):
        errors.append("pose does not loop")
    var f=FileAccess.open("user://bz_invalid.csv",FileAccess.WRITE)
    f.store_string(lab.HEADER+"\n0,9000,0,0,0,0\n")
    f.close()
    if lab.read_pose("user://bz_invalid.csv") or not lab.data.is_empty():
        errors.append("invalid data was accepted")
    if not lab.read_pose():
        errors.append("valid table rejected")
    if errors.is_empty():
        print("PASS: 19 anatomy IDs, pose schema, movement, fixed feet, cyclic playback, invalid input rejection")
    else:
        for problem in errors: push_error(problem)
    quit(0 if errors.is_empty() else 1)
