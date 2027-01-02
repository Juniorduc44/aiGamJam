extends SceneTree
# Read only the game output bus. No microphone or system audio input.
func _initialize():
    call_deferred("run")

func run():
    var bay = load("res://range/bay.tscn").instantiate()
    root.add_child(bay)
    var capture := AudioEffectCapture.new()
    capture.buffer_length = 2
    AudioServer.add_bus_effect(0,capture)
    await create_timer(.25).timeout
    var audio = bay.report.audio
    var failed := false
    for name in ["shot","dry","mag","lock","seat","catch","cycle"]:
        capture.clear_buffer()
        if name=="shot":
            bay.player.pending = true
        else:
            audio.cue(name)
        await create_timer(.85 if name=="shot" else .36).timeout
        var samples := capture.get_buffer(capture.get_frames_available())
        var peak := 0.0
        var power := 0.0
        for sample in samples:
            peak = maxf(peak,maxf(absf(sample.x),absf(sample.y)))
            power += sample.length_squared()
        var rms := sqrt(power/(2*maxi(1,samples.size())))
        print("MIX ",name," frames=",samples.size()," peak=",peak," rms=",rms)
        if peak>=1 or peak<.001 or rms<.0001 or capture.get_discarded_frames()!=0:
            failed = true
    AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
    print("MIX ", "FAIL" if failed else "PASS")
    quit(1 if failed else 0)
