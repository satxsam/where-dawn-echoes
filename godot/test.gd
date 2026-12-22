extends SceneTree

# Run with godot --headless --script godot/test.gd after import.
var game
var failed := false

func _initialize():
	call_deferred("run")

func check(ok: bool, what: String):
	if not ok:
		push_error(what)
		failed = true

func drive(direction := 0, keys := {}, repeats := 1):
	for n in repeats:
		for i in 6:
			game.simulate(direction, keys if not i else {"strike":true} if keys.has("strike") else {})

func travel(x: float):
	for i in 90:
		if absf(game.p.pos.x-x) <= 10:
			return
		drive(int(signf(x-game.p.pos.x)))

func run():
	game = load("res://godot/choir.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.restart()
	drive(1,{"jump":true})
	drive(1,{},7)
	check(game.p.pos.y < 460,"First jump")
	drive(1,{"jump":true})
	drive(1,{},8)
	check(game.p.pos.y < 330,"Second jump")
	game.restart()
	drive(0,{"dash":true})
	drive(0,{},3)
	check(game.p.pos.x > 285,"Dash")
	game.shots = [{pos=Vector2(350,562),vel=Vector2(-90,0),friendly=false,dark=false}]
	drive(0,{"strike":true})
	check(game.parries == 1,"Projectile reflection")
	game.restart()
	drive(0,{},10)
	drive(0,{"echo":true})
	game.cast(false)
	check(game.p.inv > 1.5,"Shelter")
	game.restart()
	# Clear the room with ordinary inputs, then solve both seals and whistle.
	for i in 400:
		if not game.guards.size() or game.mode != "play":
			break
		if not game.p.dark:
			drive(0,{"shift":true})
			continue
		var nearest = game.guards[0]
		for e in game.guards:
			if absf(e.pos.x-game.p.pos.x)<absf(nearest.pos.x-game.p.pos.x):
				nearest = e
		var dx: float = nearest.pos.x-game.p.pos.x
		var dir := int(signf(dx))
		var keys := {"strike":true}
		if game.p.grounded and nearest.pos.y<game.p.pos.y-85 and absf(dx)<190:
			keys.jump = true
		if game.p.charge >= 1 and game.elapsed > 2 and game.tape.is_empty():
			keys.echo = true
		drive(dir if absf(dx)>70 or dir!=game.p.face else 0,keys)
		if game.mode == "echo":
			game.cast(game.p.health>=4)
	print("Choir combat at %.2fs, %s health, %s guards" % [game.elapsed,game.p.health,game.guards.size()])
	check(game.guards.is_empty() and game.mode == "play","Combat")
	drive(0,{},25)
	if game.p.dark:
		drive(0,{"shift":true})
	travel(455)
	drive(0,{},22)
	drive(0,{"shift":true})
	travel(825)
	drive(0,{"echo":true})
	check(game.mode=="echo","Echo menu")
	game.cast(true)
	drive(0,{},64)
	check(game.duet,"Cross-world Reprise")
	travel(985)
	drive(0,{},25)
	drive(0,{"jump":true})
	drive(0,{},7)
	drive(0,{"jump":true})
	drive(0,{},25)
	check(game.p.pos.y == 415,"Dusk ledge")
	for i in 33:
		var dx: float = 640-game.p.pos.x
		drive(int(signf(dx)) if absf(dx)>10 else 0,{"jump":true} if i in [0,8] else {})
	drive(0,{"whistle":true})
	check(game.mode=="play" and game.crossing!=null,"Whistle waits for the other world")
	drive(0,{},42)
	check(game.mode=="play","No timeout before shifting")
	drive(0,{"shift":true})
	drive(0,{},97)
	check(game.mode == "clear","Call at %s" % game.p.pos)
	for x in [535,640,750]:
		game.p.pos = Vector2(x,270)
		check(game.at_overlook(),"Full upper ledge accepts Whistle")
	game.restart()
	game.guards.clear()
	game.p.pos = Vector2(825,605)
	game.p.dark = true
	var recorded = game.p.snapshot(0,game.jump_impulse)
	recorded.pos = Vector2(455,605)
	game.tape = [recorded]
	game.frames = 0
	game.simulate(0,{})
	check(not game.duet,"Same-world replay cannot solve seals")
	recorded.dark = false
	game.tape = [recorded]
	game.frames = 0
	game.simulate(0,{})
	check(game.duet,"One-frame replay counts")
	if not failed:
		print("PASS • Movement, combat, reflection, Echo, duet and upper overlook")
	quit(int(failed))
