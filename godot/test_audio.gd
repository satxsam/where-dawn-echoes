extends SceneTree
# Use the real decoder and mixer with Godot's silent headless audio driver.
var failed := false

func check(ok: bool, reason: String):
	if not ok:
		push_error(reason)
		failed = true

func _initialize():
	call_deferred("run")

func run():
	var game = load("res://godot/campaign.tscn").instantiate()
	root.add_child(game)
	var audio = game.audio
	game.open_room(2)
	var room = game.current
	room.set_physics_process(false)
	check(room.audio == audio, "Music survives a room change")
	check(AudioServer.get_bus_effect_count(0) > 0, "Master peak limiter")
	for key in audio.effects:
		check(audio.effects[key].stream is AudioStreamWAV, "Missing effect "+key)
	for key in audio.layers:
		var stream = audio.layers[key].stream
		check(stream.loop and absf(stream.get_length()-64.) < .01, "Invalid loop "+key)
	var capture := AudioEffectCapture.new()
	AudioServer.add_bus_effect(0,capture)
	audio.start()
	for layer in audio.layers.values():
		layer.seek(63.7)
	audio.mix(room,4.)
	var layers = audio.layers
	check(layers.dawn.volume_linear > .6 and layers.choir.volume_linear > .7, "Choir in Dawn")
	await create_timer(.09).timeout
	check(layers.dawn.get_playback_position() > 63., "Seek near the end of the loop")
	await create_timer(.71).timeout
	check(capture.get_frames_available() > 0, "No audio frames")
	var peak := 0.
	for frame in capture.get_buffer(capture.get_frames_available()):
		peak = maxf(peak,maxf(frame.abs().x,frame.abs().y))
	check(peak > .005 and peak < 1., "Silent or clipped score")
	for key in layers:
		var layer = layers[key]
		check(layer.playing and layer.get_playback_position() < 2., "Loop boundary "+key)
	room.simulate(0,{"shift":true})
	audio.mix(room,.15)
	check(layers.dawn.volume_linear > .1 and layers.dusk.volume_linear > .1, "World crossfade")
	audio.mix(room,4.)
	check(layers.dawn.volume_linear < .001 and layers.dusk.volume_linear > .6, "Dusk")
	room.mode = "pause"
	audio.mix(room,4.)
	check(layers.dusk.volume_linear < .25, "Pause attenuation")
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_DPAD_UP
	pad.pressed = true
	room._input(pad)
	audio.mix(room,4.)
	check(layers.dusk.volume_linear < .001 and layers.water.volume_linear > .1, "Ambience only")
	room.sound("whistle")
	check(audio.effects["whistle"].playing, "Call audible with music off")
	game.open_room(4)
	room = game.current
	room.set_physics_process(false)
	check(audio.effects["whistle"].playing and not audio.music_enabled, "Call and options carry across rooms")
	var key := InputEventKey.new()
	key.keycode = KEY_N
	key.pressed = true
	room._input(key)
	audio.mix(room,4.)
	var before: float = layers.regents.volume_linear
	room.seal_regents()
	audio.mix(room,4.)
	check(before > .3 and layers.regents.volume_linear < .001, "Drums drop out for seals")
	room.regent.phase = "approach"
	room.duet = true
	audio.mix(room,4.)
	check(layers.regents.volume_linear > before, "Regents crescendo")
	room.toggle_sound()
	room.sound("hit")
	for voice in audio.effects.values():
		check(not voice.playing, "Mute stops effects")
	for layer in layers.values():
		check(layer.volume_linear < .001, "Mute silences score and ambience")
	room.toggle_sound()
	audio.mix(room,4.)
	check(layers.dawn.volume_linear > .5, "Unmute")
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	game.queue_free()
	await create_timer(.25).timeout
	if not failed:
		print("PASS • Audio resources, loop, mix, controls, transitions and boss phases")
	quit(int(failed))
