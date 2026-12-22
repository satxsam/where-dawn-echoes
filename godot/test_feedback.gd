extends SceneTree

var failed := false
var room

func _initialize():
	call_deferred("run")

func check(ok: bool, reason: String):
	if not ok:
		push_error(reason)
		failed = true

func reflect(late: bool, echo: bool):
	room.restart()
	room.p.charge = .3
	room.p.swing = .10 if late else .18
	room.p.reload = .18
	var snap = room.p.snapshot(0,room.jump_impulse)
	room.shots = [{pos=room.p.pos+Vector2(66,-39),vel=Vector2.LEFT*125,friendly=false,dark=false}]
	room.strike(snap,echo)
	var perfect := not late and not echo
	check(room.parries==1 and room.shots[0].friendly,"Reflection")
	check(room.perfects==int(perfect),"Only a live, early parry counts")
	check(is_equal_approx(room.p.charge,.55 if perfect else .30),"Parry charge")

func run():
	var campaign = load("res://godot/campaign.tscn").instantiate()
	root.add_child(campaign)
	room = campaign.current
	room.set_physics_process(false)
	for late in [true,false]:
		for echo in [true,false]:
			reflect(late,echo)
	room.restart()
	room.simulate(0,{"jump":true})
	check(room.feedback.feathers.is_empty(),"First jump stays folded")
	for i in 36:
		room.simulate(0,{})
	room.simulate(0,{"jump":true})
	check(room.p.pose(0,room.jump_impulse)[0]=="double","Wingbeat in air")
	check(is_equal_approx(room.p.vy,-room.jump_impulse+1580.*room.STEP),"Unchanged jump impulse")
	check(room.feedback.feathers.size()==6,"Six down feathers")
	room.simulate(0,{"jump":true})
	check(room.feedback.feathers.size()==6,"No third jump")
	room.restart()
	room.p.resting = 3.9
	check(room.p.pose(0,room.jump_impulse)[0]=="preen","Preen")
	room.p.health = 1
	check(room.p.pose(0,room.jump_impulse)[0]=="weary","Weary")
	room.restart()
	var enemy = room.guards[0]
	enemy.wound(room,enemy.hp,true)
	room.freeze = 0
	room.simulate(0,{})
	check(room.guards.is_empty() and room.unlocked() and room.feedback.fallen.size()==1,"Defeat releases the overlook immediately")
	room.feedback.update(room,.65)
	check(room.feedback.fallen.is_empty() and room.position==Vector2.ZERO,"Camera and defeat settle")
	var key := InputEventJoypadButton.new()
	key.button_index = JOY_BUTTON_DPAD_DOWN
	key.pressed = true
	room.mode = "pause"
	room._input(key)
	campaign.open_room(1)
	room = campaign.current
	check(not room.impacts,"Comfort setting carries across rooms")
	room.feedback.impulse(room,Vector2.RIGHT,5.)
	room.feedback.update(room,.01)
	check(room.position==Vector2.ZERO and room.feedback.motor<0,"Comfort disables shake and vibration")
	campaign.queue_free()
	if not failed:
		print("PASS • Wingbeat, idle poses, parry timing, defeat and comfort controls")
	quit(int(failed))
