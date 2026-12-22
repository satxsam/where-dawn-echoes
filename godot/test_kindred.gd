extends SceneTree

var failed:=false

func _initialize():
	call_deferred("run")

func check(value:bool, reason:String):
	if not value:
		failed=true
		push_error(reason)

func pad(room,button:int,pressed:bool):
	var event:=InputEventJoypadButton.new()
	event.button_index=button
	event.pressed=pressed
	room._input(event)

func run():
	var game=load("res://godot/campaign.tscn").instantiate()
	root.add_child(game)
	var room=game.current
	room.set_physics_process(false)
	pad(room,JOY_BUTTON_A,true)
	check(room.mode=="prologue","A starts the prologue")
	pad(room,JOY_BUTTON_A,false)
	room.simulate(1,{"jump":true})
	check(room.elapsed==0. and room.history.is_empty(),"No movement recorded in opening")
	var film=room.prologue
	check(absf(film.get_node("Strings").stream.get_length()-32.)<.01,"Score length")
	check(absf(film.get_node("Calls").stream.get_length()-32.)<.01,"Whistle length")
	game.audio.music_enabled=false
	film.set_levels()
	check(film.get_node("Strings").volume_linear<.001 and film.get_node("Calls").volume_linear>.9,"Whistles independent of music")
	pad(room,JOY_BUTTON_A,true)
	check(room.mode=="play" and room.consumed.has("jump"),"Skip never jumps")
	pad(room,JOY_BUTTON_A,false)
	check(not room.consumed.has("jump"),"A released")
	game.open_room(0)
	room=game.current
	room.set_physics_process(false)
	room.confirm()
	film=room.prologue
	film.get_node("Timeline").advance(32.1)
	check(room.mode=="play" and room.prologue==null,"Opening hands off to the first room")
	var owl=room.companion
	room.p.resting=3.
	for i in 90:owl.update(room,.016)
	check(owl.state=="perch" and owl.perched>.5,"Folded wings")
	room.p.health=1
	owl.update(room,.016)
	check(owl.state=="nuzzle","Low hearts")
	room.p.dash=.1
	owl.update(room,.016)
	check(owl.state=="dash","Catch up after dash")
	room.p.dash=0.
	room.guards[0].phase="warn"
	owl.update(room,.016)
	check(owl.state=="watch","Face a warning")
	room.guards.clear()
	room.p.pos=room.get_node("Feather").position
	owl.update(room,.016)
	check(owl.state=="circle" and not room.feather,"Shows the feather without collecting it")
	for i in 90:room.simulate(0,{})
	room.cast(true)
	owl.update(room,.3)
	check(owl.state=="reprise" and owl.flight==0.,"Reprise takes the companion's place")
	for i in 91:room.simulate(0,{})
	owl.update(room,.01)
	check(owl.state!="reprise","Companion returns")
	game.open_room(2)
	room=game.current
	room.set_physics_process(false)
	room.guards.clear()
	room.p.pos=room.seals[0]
	for i in 325:room.companion.update(room,.016)
	check(room.companion.state=="guide" and not room.duet,"Seal hint cannot solve the puzzle")
	room.simulate(0,{"whistle":true})
	check(room.crossing==null,"Puzzle gates the call")
	room.duet=true
	room.p.pos=room.get_node("Overlook").position
	room.muted=true
	room.simulate(0,{"whistle":true,"shift":true})
	check(room.crossing!=null and not room.p.dark,"Simultaneous shift buffered")
	for i in 235:room.simulate(0,{})
	check(room.crossing.answering and room.p.dark,"Early shift triggers reply")
	for i in 300:room.simulate(0,{})
	check(room.mode=="clear","Silent completion")
	game.open_room(4)
	room=game.current
	room.set_physics_process(false)
	room.guards.clear()
	room.regent=null
	room.duet=true
	room.p.dark=true
	room.p.pos=room.get_node("Overlook").position
	room.simulate(0,{"whistle":true})
	for i in 1800:room.simulate(0,{})
	check(room.mode=="play" and not room.crossing.last_memory,"No deadline or automatic perfect ending")
	room.simulate(0,{"shift":true})
	for i in 270:room.simulate(0,{})
	check(room.mode=="clear" and not room.p.dark,"Dusk call can finish in Dawn")
	game.queue_free()
	if not failed:print("PASS • Prologue, controller skip, companion cues, quiet mode, early and delayed replies")
	quit(int(failed))
