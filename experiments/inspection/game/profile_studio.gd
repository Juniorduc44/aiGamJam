extends SceneTree
# Sample script cost independently of renderer or VSync. No performance gate
# depends on a shared runner's clock.
func _initialize():
    call_deferred("run")

func run():
    var studio = preload("res://studio.tscn").instantiate()
    studio.model.free()
    studio.model = preload("res://candidate.gd").new()
    root.add_child(studio)
    studio.set_process(false)
    var motion = preload("res://feedback.gd").new()
    studio.add_child(motion)
    motion.set_process(false)
    for mode in ["assembly","orbit","grid","selected"]:
        if mode == "grid":
            studio.flip()
            studio._process(1.)
        if mode == "selected":
            studio.inspect(4)
        var samples := []
        for batch in 11:
            var start := Time.get_ticks_usec()
            for tick in 300:
                if mode == "orbit":
                    studio.yaw += .005
                studio._process(1./60.)
                motion._process(1./60.)
            if batch > 0:
                samples.append((Time.get_ticks_usec()-start)/300.)
        samples.sort()
        print("SCRIPT_US ",mode," median=", snappedf((samples[4]+samples[5])*.5,.01))
    studio.free()
    quit()
