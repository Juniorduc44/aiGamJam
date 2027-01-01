extends SceneTree
# Wall-clock frame intervals under the active presentation path, not GPU timestamps.
func _initialize():
    call_deferred("run")

func run():
    var bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    bay.reset_drill(2)
    print("ASSET ", bay.player.art, " viewport ", root.size)
    for trial in 4:
        var times: Array[int] = []
        var start := Time.get_ticks_usec()
        var previous := start
        var length := 20000000 if trial == 0 else 60000000
        while previous - start < length:
            await RenderingServer.frame_post_draw
            var now := Time.get_ticks_usec()
            times.append(now - previous)
            previous = now
        times.sort()
        var n := times.size()
        print("TRIAL ", trial, " seconds=", (previous-start)/1e6, " frames=", n,
              " median_ms=", times[ceili(n*0.5)-1]/1000.0, " p95_ms=", times[ceili(n*0.95)-1]/1000.0)
    quit()
