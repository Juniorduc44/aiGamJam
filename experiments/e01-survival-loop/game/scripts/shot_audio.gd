extends Node
# Sound playback is cosmetic. Only the simulation decides which enemies hear an action.
var clips := {}
var voices := []
var pointer := 0
var source := "synth"
var counts := {}

func _ready():
    for i in 9:
        var speaker := AudioStreamPlayer.new()
        speaker.volume_db = -10
        add_child(speaker)
        voices.append(speaker)
    var path := OS.get_environment("GLOCK_WAV")
    if not path.is_empty() and FileAccess.file_exists(path):
        var sample := AudioStreamWAV.load_from_file(path)
        if sample:
            clips.shot = sample
            source = "sidearm.wav"
    var spec := {"cycle":[.092,820],"catch":[.08,1360],"seat":[.115,370],"shot":[.56,92],"dry":[.065,1190],"mag":[.21,590],"lock":[.14,420],"plate":[.23,1190],"impact":[.16,93],"warning":[.075,2550],"draw":[.17,300],"step":[.12,75]}
    for key in spec:
        if not clips.has(key):
            clips[key] = synth(key,spec[key][0],spec[key][1])

func synth(key: String, duration: float, freq: float) -> AudioStreamWAV:
    var rng := RandomNumberGenerator.new()
    rng.seed = 92
    var clip := AudioStreamWAV.new()
    clip.mix_rate = 44100
    clip.format = AudioStreamWAV.FORMAT_16_BITS
    var samples := PackedByteArray()
    var count := int(duration*44100)
    samples.resize(count*2)
    var low := 0.0
    for i in count:
        var t := i/44100.0
        var noise := rng.randf_range(-1,1)
        low += .13*(noise-low)
        var value := (.55*noise+.28*sin(TAU*freq*t))*(exp(-100*t)+.6*exp(-145*absf(t-duration*.45)))
        match key:
            "shot":
                value += .56*sin(TAU*(freq*t+2.6*(1-exp(-112*t))))*exp(-31*t)
                value += noise*.32*exp(-55*t)+1.25*low*exp(-10*t)
                for delay in [.032,.057,.096,.142]:
                    if t>delay:
                        value += noise*.16*exp(-75*(t-delay)-7*delay)
            "cycle","catch","seat","lock","mag":
                var second := maxf(0,t-.024)
                value = (.44*noise+.19*sin(TAU*freq*t))*exp(-145*t)
                value += (.3*noise+.22*sin(TAU*freq*.68*t))*exp(-86*second) if t>.024 else 0.0
                if key in ["mag","seat"]:
                    value += .35*low*exp(-21*t)
            "warning":
                value = .34*sin(TAU*freq*t)*exp(-110*(t-.022)) if t>.022 else 0
            "plate":
                value = .36*(sin(TAU*freq*t)+.42*sin(TAU*freq*1.47*t))*exp(-25*t)
            "step","impact":
                value = (.64*low+.31*sin(TAU*freq*t))*exp(-36*t)*(.35 if key=="step" else 1.0)
        samples.encode_s16(i*2,int(tanh(value)*26800))
    clip.data = samples
    return clip

func cue(key: String):
    var speaker = voices[pointer]
    pointer = (pointer+1)%voices.size()
    speaker.stream = clips[key]
    speaker.pitch_scale = randf_range(.96,1.04)
    counts[key] = counts.get(key,0)+1
    get_parent().record("audio",{"cue":key,"pitch":speaker.pitch_scale,"voice":pointer})
    if DisplayServer.get_name()!="headless":
        speaker.play()

func fire():
    cue("shot")
    var logbook = get_parent()
    var p = logbook.scene.player
    if logbook.ranged:
        var hit = p.history.back()
        if hit.has("victim"):
            cue("plate" if hit.kind=="trainer" else "impact")
    elif p.last_contact:
        cue("impact")
    if p.ammo<3:
        cue("warning")
