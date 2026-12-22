extends SceneTree
# Scripted inputs for the unmodified campaign, plus targeted edge cases.
var game
var failed := false

func _initialize():
	call_deferred("run")

func check(ok: bool, reason: String):
	if not ok:
		push_error("%s: %s" % [game.room_title,reason])
		failed = true

# Each command covers six simulation ticks. Only Strike is held across ticks.
func drive(direction := 0, keys := {}, repeats := 1):
	for n in repeats:
		for i in 6:
			game.simulate(direction,keys if not i else {"strike":true} if keys.has("strike") else {})

func travel(x: float):
	for i in 90:
		if absf(game.p.pos.x-x) <= 10:
			return
		drive(int(signf(x-game.p.pos.x)))

func land(x: float):
	travel(x)
	drive(0,{},25)
	drive(0,{"jump":true})
	drive(0,{},7)
	drive(0,{"jump":true})
	drive(0,{},25)

func duet():
	if game.p.dark:
		drive(0,{},12)
		drive(0,{"shift":true})
	travel(game.seals[0].x)
	drive(0,{},22)
	drive(0,{"shift":true})
	travel(game.seals[1].x)
	drive(0,{"echo":true})
	check(game.mode=="echo","Echo offered at the second seal")
	if game.mode=="echo":
		game.confirm()
	for i in 64:
		if game.duet:
			break
		drive()
	check(game.duet,"Duet completed")

func fight():
	for i in 1200:
		if game.guards.is_empty() or game.mode != "play":
			break
		if game.puzzle():
			drive(0,{},20)
			duet()
			if failed:
				return
			continue
		var swap: bool = game.chapter>1 and not game.p.dark
		if game.regent:
			swap = game.regent.pools[int(game.p.dark)] <= (0 if game.duet else 9)
		if swap and game.p.shift<=0:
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
		if game.p.charge>=1 and game.elapsed>2 and game.tape.is_empty():
			keys.echo = true
		drive(dir if absf(dx)>70 or dir!=game.p.face else 0,keys)
		if game.mode == "echo":
			game.cast(game.p.health>=4)
	print("%s: combat %.2fs, %d hearts, %d guards" % [game.room_title,game.elapsed,game.p.health,game.guards.size()])
	check(game.guards.is_empty() and game.mode=="play","All guards defeated")

func finish_room():
	drive(0,{},25)
	if game.puzzle():
		duet()
	var chapter: int = game.chapter
	if chapter==2 and game.p.dark:
		drive(0,{"shift":true})
	if chapter==4 and not game.p.dark:
		drive(0,{"shift":true})
	if chapter==5 and game.p.dark:
		drive(0,{"shift":true})
	if chapter==5:
		check(not game.at_overlook() or absf(game.p.pos.x-640)<82,"Floor overlook requires proximity")
	if not game.feather:
		land(game.get_node("Feather").position.x)
	check(game.feather,"Feather reachable by jumping")
	if chapter==3:
		land(985)
	if chapter==4:
		land(500)
	if chapter==2:
		land(860)
	var x: float = game.get_node("Overlook").position.x
	if chapter in [2,3]:
		for i in 33:
			var dx: float = x-game.p.pos.x
			drive(int(signf(dx)) if absf(dx)>10 else 0,{"jump":true} if i in [0,8] else {})
	else:
		land(x)
	drive(0,{"whistle":true})
	check(game.mode=="play" and game.crossing!=null,"Whistle waits for the other world")
	drive(0,{},42)
	check(game.mode=="play","No timeout before shifting")
	drive(0,{"shift":true})
	drive(0,{},97)
	check(game.mode=="clear","Whistle at %s, target %s" % [game.p.pos,game.get_node("Overlook").position])

func edge_cases(campaign):
	for i in campaign.rooms.size():
		game = campaign.rooms[i].instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		game.confirm()
		check(game.chapter==1 and game.chapters==1 and game.mode=="play","Standalone start")
		game.p.pos = game.get_node("Overlook").position
		drive(0,{"whistle":true})
		check(game.mode=="play" and game.crossing==null,"Call locked during fight")
		if i==3:
			var hunter = game.guards.filter(func(e): return e.kind=="hunter")[0]
			drive(0,{"shift":true})
			check(hunter.phase=="warn" and hunter.move=="shot","Hunter counters Dusk")
			drive(0,{},10)
			drive(0,{"shift":true})
			check(hunter.phase=="warn" and hunter.move=="rush","Hunter counters Dawn")
		if i==4:
			var boss = game.regent
			game.p.pos = Vector2(60,605)
			check(not game.at_overlook(),"Cannot call from far end of floor")
			boss.wound(game,50,false)
			check(boss.pools==[9,18],"First seal caps damage")
			boss.wound(game,50,true)
			check(game.puzzle() and boss.hp==18,"Midpoint seals the twins")
			boss.wound(game,4,true)
			check(boss.hp==18,"Sealed boss immune")
			game.duet = true
			boss.phase = "approach"
			boss.pos = Vector2(250,605)
			game.p.dark = true
			var recorded = game.p.snapshot(0,game.jump_impulse)
			recorded.pos = Vector2(145,605)
			recorded.active = true
			recorded.blade = false
			game.strike(recorded,true)
			check(boss.pools==[8,9],"Reprise hits original world")
			boss.wound(game,8,false)
			check(boss.revive==10.,"Revival countdown")
			boss.advance(game,10.01)
			check(boss.pools==[5,9] and boss.hp==14,"Fallen twin revives")
		game.free()

func run():
	var campaign = load("res://godot/campaign.tscn").instantiate()
	edge_cases(campaign)
	# Fixed steps are driven exclusively by the script, even during scene changes.
	campaign.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(campaign)
	for i in 5:
		game = campaign.current
		game.set_physics_process(false)
		if i==0:
			game.confirm()
			check(game.mode=="prologue","Campaign opening")
			game.confirm()
			game.studio = true
			game.muted = true
		check(game.chapter==i+1 and game.mode=="play","Correct room after transition")
		check(game.previous_feathers==i and game.studio and game.muted,"Campaign progress and options")
		fight()
		if failed:
			break
		finish_room()
		if failed:
			break
		print("Crossing %d answered • %d feathers" % [i+1,game.previous_feathers+int(game.feather)])
		game.confirm()
		await process_frame
		await process_frame
	if not failed:
		game = campaign.current
		check(game.mode=="title" and game.chapter==1 and campaign.feathers==0,"Fresh start after finale")
	if not failed:
		print("PASS • All five scenes, guards, feathers, seals, replies and campaign transitions")
	quit(int(failed))
