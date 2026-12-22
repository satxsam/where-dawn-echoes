extends Node

# Keep all six loops rolling, even the silent parts. Only the gains change.
const TRACKS := {
	"dawn": preload("res://audio/music/dawn.ogg"),
	"dusk": preload("res://audio/music/dusk.ogg"),
	"choir": preload("res://audio/music/choir.ogg"),
	"regents": preload("res://audio/music/regents.ogg"),
	"wind": preload("res://audio/music/wind.ogg"),
	"water": preload("res://audio/music/water.ogg"),
}
# Peak gains for the normalized mono cues. Short physical sounds vary in pitch.
const CUES := {
	"lift": .23, "wingbeat": .32, "land": .30, "dash": .29, "blade": .29, "heavy": .34,
	"hit": .42, "parry": .49, "hurt": .43, "rush": .25, "shot": .21,
	"slam": .39, "quake": .43, "seal": .39, "shift": .34, "dawn": .26,
	"reprise": .25, "nightfall": .38, "shelter": .24, "duet": .27,
	"free": .18, "feather": .19, "whistle": .205, "reply": .215, "homeward": .22,
}
const VARIED := ["lift","wingbeat","land","dash","blade","heavy","hit","parry","rush","shot","slam"]
var layers := {}
var effects := {}
var music_enabled := true
var playback := DisplayServer.get_name() != "headless"
var random := RandomNumberGenerator.new()

func _ready():
	for cue in CUES:
		var voice := AudioStreamPlayer.new()
		voice.stream = load("res://audio/sfx/%s.wav" % cue)
		voice.volume_linear = CUES[cue]
		voice.max_polyphony = 3 if cue in VARIED else 1
		add_child(voice)
		effects[cue] = voice
	for track in TRACKS:
		var layer := AudioStreamPlayer.new()
		layer.stream = TRACKS[track]
		layer.volume_linear = 0.
		add_child(layer)
		layers[track] = layer
	# Fast headless simulations finish before the audio thread can drain.
	if playback:
		start()

func start():
	playback = true
	for layer in layers.values():
		layer.play()

func silence():
	for voice in effects.values():
		voice.stop()
	for layer in layers.values():
		layer.volume_linear = 0.

func play(cue: String, speed: float):
	var voice: AudioStreamPlayer = effects[cue]
	voice.pitch_scale = speed * (random.randf_range(.94,1.06) if cue in VARIED else 1.)
	if playback:
		voice.play()

func fade(track: String, gain: float, weight: float):
	var layer: AudioStreamPlayer = layers[track]
	var level := lerpf(layer.volume_linear,gain,weight)
	layer.volume_linear = 0. if level < .0001 else level

func mix(room, dt: float):
	if room.muted:
		return
	var weight := 1.-exp(-3.6*dt)
	var space := 1.
	match room.mode:
		"pause","dead": space = .24
		"echo","clear": space = .46
		"title": space = .76
		"prologue": space = 0.
	if room.crossing!=null:space*=.38
	var music := space if music_enabled else 0.
	var drums := 0.
	if room.regent != null and room.regent.phase != "sealed" and room.mode != "title":
		drums = .90 if room.duet else .45
	var score := music * (.61 if drums > 0 else .72)
	fade("dawn",0. if room.p.dark else score,weight)
	fade("dusk",score if room.p.dark else 0.,weight)
	fade("regents",drums*music,weight)
	fade("choir",room.voices*music,weight)
	fade("wind",room.wind*space,weight)
	fade("water",room.water*space,weight)

func _exit_tree():
	for player in get_children():
		player.stop()
