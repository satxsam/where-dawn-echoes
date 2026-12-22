extends Node2D

signal continued

@export_group("Room")
@export var room_title := ""
@export_multiline var memory_line := ""
@export_multiline var intro := ""
@export_multiline var route := ""
@export_group("Atmosphere")
@export_range(0.,1.,.05) var wind := .65
@export_range(0.,1.,.05) var water := .65
@export_range(0.,1.,.05) var voices := 0.
@export_group("Tuning")

const Guardian = preload("res://godot/guardian.gd")
const Guard = preload("res://godot/guard.gd")
const STEP := 1.0/120
@export_range(215.,480.) var run_speed := 335.
@export_range(560.,925.) var jump_impulse := 735.
@export_range(.5,2.,.05) var warning_scale := 1.
@export_range(1.,6.,.25) var echo_seconds := 3.
@onready var platforms := $Platforms.get_children()
@onready var seals := [$DawnSeal.position,$DuskSeal.position] if has_node("DawnSeal") and has_node("DuskSeal") else []
# A standalone scene has no campaign parent and simply replays on completion.
var crossing
var show_prologue := false
var prologue
var arrival_fade:=0.
var companion
var chapter := 1
var chapters := 1
var previous_feathers := 0
var regent
var advancing := false
var p
var mode := "title"
var guards := []
var shots := []
var history := []
var tape := []
var ghost := {}
var frames := 0
var elapsed := 0.
var freeze := 0.
var message := ""
var until := 0.
var duet := false
var feather := false
var origin := Vector2.ZERO
var particles := []
var studio := false
var active_pad := -1
var pad: bool:
	get: return active_pad >= 0
var disconnected := false
var audio
var muted := false:
	set(value):
		muted = value
		if muted and audio != null:
			audio.silence()
var selection := 0
var parries := 0
var perfects := 0
var impacts := true
var feedback := preload("res://godot/feedback.gd").new()
var consumed := {}
var queued := {}

func _ready():
	if audio == null: # Standalone F6 playtest
		audio = preload("res://godot/soundscape.gd").new()
		add_child(audio)
	Input.joy_connection_changed.connect(joy_changed)
	var connected := Input.get_connected_joypads()
	if not connected.is_empty():
		active_pad = connected[0]
	bind("left",[KEY_A,KEY_LEFT],JOY_BUTTON_DPAD_LEFT,-1)
	bind("right",[KEY_D,KEY_RIGHT],JOY_BUTTON_DPAD_RIGHT,1)
	bind("jump",[KEY_SPACE,KEY_W,KEY_UP],JOY_BUTTON_A)
	bind("dash",[KEY_K,KEY_SHIFT],JOY_BUTTON_B)
	bind("strike",[KEY_J,KEY_X],JOY_BUTTON_X)
	bind("shift",[KEY_L],JOY_BUTTON_LEFT_SHOULDER)
	bind("echo",[KEY_Q],JOY_BUTTON_RIGHT_SHOULDER)
	bind("whistle",[KEY_E],JOY_BUTTON_Y)
	bind("pause",[KEY_ESCAPE],JOY_BUTTON_START)
	bind("style",[KEY_V],JOY_BUTTON_RIGHT_STICK)
	restart()
	mode = "title"

func bind(action: String, codes: Array, button: int, axis := 0):
	if InputMap.has_action(action):
		return
	InputMap.add_action(action,.4)
	for code in codes:
		var key := InputEventKey.new()
		key.keycode = code
		InputMap.action_add_event(action,key)
	var joy := InputEventJoypadButton.new()
	joy.device = -1  # Godot can change the device number after reconnecting.
	joy.button_index = button
	InputMap.action_add_event(action,joy)
	if axis:
		var stick := InputEventJoypadMotion.new()
		stick.device = -1
		stick.axis = JOY_AXIS_LEFT_X
		stick.axis_value = axis
		InputMap.action_add_event(action,stick)

func joy_changed(device: int, connected: bool):
	if connected:
		if active_pad < 0:
			active_pad = device
		disconnected = false
	elif device == active_pad:
		active_pad = -1
		for other in Input.get_connected_joypads():
			if other != device:
				active_pad = other
				break
		queued.clear()
		consumed.clear()
		if mode == "play":
			mode = "pause"
		disconnected = not pad and mode == "pause"

func toggle_fullscreen():
	var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)

func restart():
	disconnected = false
	queued.clear()
	p = Guardian.new($Guardian.position)
	crossing = null
	companion = preload("res://godot/companion.gd").new(p.pos)
	mode = "play"
	guards.clear()
	regent = null
	for marker in $Guards.get_children():
		var enemy = Guard.new(marker)
		for ledge in platforms:
			if absf(ledge.position.y-enemy.home)<1 and ledge.above(enemy.pos.x):
				enemy.span = Vector2(ledge.position.x,ledge.position.x+ledge.width)
				break
		guards.append(enemy)
		if enemy.kind == "warden":
			regent = enemy
	shots.clear()
	tape = []
	history = []
	ghost = {}
	particles.clear()
	freeze = 0
	elapsed = 0
	duet = false
	if chapters == 1:
		feather = false
	parries = 0
	perfects = 0
	feedback.stop_motor()
	feedback = preload("res://godot/feedback.gd").new()
	position = Vector2.ZERO
	for ledge in platforms:
		ledge.dusk = false
	tell(intro,4.)

func begin_prologue():
	queued.clear()
	mode = "prologue"
	$District.hide()
	prologue = preload("res://godot/prologue.tscn").instantiate()
	prologue.room = self
	prologue.finished.connect(end_prologue.bind(true),CONNECT_ONE_SHOT)
	add_child(prologue)

func end_prologue(natural:=false):
	if mode!="prologue":return
	prologue.hide()
	prologue.queue_free()
	prologue = null
	$District.show()
	restart()
	arrival_fade=1. if natural else 0.

func _input(event):
	if advancing:
		return
	# Actions used to close a menu must be released before gameplay sees them.
	for action in ["jump","dash","strike"]:
		if event.is_action_released(action):
			consumed.erase(action)
		if mode != "play" and event.is_action_pressed(action):
			consumed[action] = true
	var stick_moved: bool = event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_X and absf(event.axis_value) > .4
	if stick_moved or (event is InputEventJoypadButton and event.pressed):
		active_pad = event.device
		disconnected = false
		if mode == "pause":
			if event.is_action_pressed("strike"):
				restart()
				return
			if event.is_action_pressed("whistle"):
				toggle_sound()
				return
			if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_DPAD_DOWN:
				impacts = not impacts
				return
			if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_DPAD_UP:
				audio.music_enabled = not audio.music_enabled
				return
			if event is InputEventJoypadButton and event.button_index == JOY_BUTTON_BACK:
				toggle_fullscreen()
				return
	if mode == "prologue":
		if event is InputEventKey and event.pressed and not event.echo:
			active_pad = -1
			match event.keycode:
				KEY_M: toggle_sound()
				KEY_N: audio.music_enabled = not audio.music_enabled
				KEY_F: toggle_fullscreen()
				KEY_ENTER, KEY_ESCAPE, KEY_SPACE: end_prologue()
		elif event.is_action_pressed("jump") or event.is_action_pressed("pause"):
			end_prologue()
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			end_prologue()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		active_pad = -1
		disconnected = false
		match event.keycode:
			KEY_R: restart()
			KEY_M: toggle_sound()
			KEY_C: impacts = not impacts
			KEY_N: audio.music_enabled = not audio.music_enabled
			KEY_F: toggle_fullscreen()
			KEY_ENTER: confirm()
			KEY_DOWN, KEY_UP:
				if mode == "echo":
					selection = 1-selection
					return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if mode == "echo":
			selection = int(get_global_mouse_position().x > 640)
		confirm()
	if event.is_action_pressed("style"):
		studio = not studio
	if event.is_action_pressed("pause"):
		if mode == "play":
			mode = "pause"
		elif mode in ["pause","echo"]:
			mode = "play"
		else:
			restart()
	elif mode == "echo":
		if event.is_action_pressed("strike"):
			cast(true)
		elif event.is_action_pressed("dash"):
			cast(false)
		elif event.is_action_pressed("left"):
			selection = 0
		elif event.is_action_pressed("right"):
			selection = 1
		elif event.is_action_pressed("jump"):
			confirm()
	elif mode != "play" and event.is_action_pressed("jump"):
		confirm()

func confirm():
	match mode:
		"clear":
			if continued.has_connections():
				advancing = true
				continued.emit()
			else:
				restart()
		"title":
			if show_prologue:begin_prologue()
			else:restart()
		"prologue": end_prologue()
		"dead": restart()
		"pause":
			disconnected = false
			mode = "play"
		"echo": cast(selection == 0)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == "play":
		mode = "pause"

func _physics_process(dt):
	if mode == "dead":
		p.death += dt
	if mode != "play":
		return
	for action in ["jump","shift","dash","echo","whistle"]:
		if Input.is_action_just_pressed(action) and not consumed.has(action):
			queued[action] = true
	if Input.is_action_pressed("strike") and not consumed.has("strike"):
		queued.strike = true
	var direction := int(Input.is_action_pressed("right"))-int(Input.is_action_pressed("left"))
	var stopped := freeze > 0
	simulate(direction,queued)
	if not stopped:
		queued.clear()

func _process(dt):
	arrival_fade=move_toward(arrival_fade,0.,dt*2.)
	companion.update(self,dt)
	feedback.update(self,dt)
	audio.mix(self,dt)
	var shader = $Sky.material
	shader.set_shader_parameter("dusk",p.dark)
	shader.set_shader_parameter("origin",origin)
	shader.set_shader_parameter("radius",65+1470*clampf((.50-p.shift)/.36,0,1))
	shader.set_shader_parameter("pan",(p.pos.x-640)*.055)
	$Stage.queue_redraw()

func change_world(quiet:=false):
	if message.begins_with("Shift to Dusk"):
		until = 0
	origin = p.pos-Vector2(0,40)
	for ledge in platforms:
		ledge.dusk = p.dark
	for enemy in guards:
		if enemy.kind == "hunter":
			enemy.counter_shift(self)
	sparks(origin,Color("bdacff") if p.dark else Color("ffdf9a"))
	if not quiet:sound("shift" if p.dark else "dawn")

func tell(note: String, seconds := 2.):
	message = note
	until = elapsed + seconds

func hurt(x: float):
	if p.inv > 0 or p.dash > 0 or mode != "play":
		return
	p.health -= 1
	p.inv = 1.15
	p.flinch = .23
	p.pos.x = clampf(p.pos.x+(-42 if p.pos.x < x else 42),24,1256)
	sparks(p.pos-Vector2(0,38),Color("ff5854"))
	feedback.impulse(self,Vector2(signf(p.pos.x-x),-.36),5.)
	feedback.impact(p.pos-Vector2(0,38),Color("ff6863"),42.)
	sound("hurt")
	if p.health <= 0:
		mode = "dead"

func strike(a: Dictionary, echo: bool):
	if not a.active:
		return
	for enemy in guards:
		var d: float = (enemy.pos.x-a.pos.x)*a.face
		if enemy.marked[int(echo)] == a.serial or d < -enemy.w-12 or d >= enemy.w+(151 if a.blade else 114):
			continue
		if enemy.pos.y >= a.pos.y-89 and enemy.pos.y-enemy.h <= a.pos.y+6:
			enemy.marked[int(echo)] = a.serial
			var before = enemy.hp
			enemy.wound(self,2 if a.blade else 1,a.blade,false,a.face)
			if not echo and enemy.hp < before:
				p.charge = minf(1.,p.charge+.19)
	for shot in shots:
		if shot.friendly or absf(shot.pos.x-a.pos.x-50*a.face) >= 80 or absf(shot.pos.y-a.pos.y+43) >= 55:
			continue
		var target = null
		for enemy in guards:
			if enemy.hp > 0 and (not target or absf(enemy.pos.x-shot.pos.x) < absf(target.pos.x-shot.pos.x)):
				target = enemy
		if target:
			shot.friendly = true
			shot.dark = a.dark
			shot.vel = shot.pos.direction_to(target.pos-Vector2(0,target.h*.5))*720
			parries += 1
			# The opening 50 ms of a live blade can recover a quarter charge.
			var perfect: bool = not echo and a.get("precise",false)
			if perfect:
				perfects += 1
				p.charge = minf(1.,p.charge+.25)
				tell("Perfect parry   /   Echo restored" if p.charge >= 1. else "Perfect parry   /   +25% Echo",.85)
			feedback.impulse(self,Vector2(-a.face,-.2),4. if perfect else 1.8)
			feedback.impact(shot.pos,Color("fff6b2") if perfect else Color("9ffff2"),73. if perfect else 34.,perfect)
			sound("parry",1.23 if perfect else 1.)
			sparks(shot.pos,Color("9ffff2"))

func advance_shots():
	for shot in shots.duplicate():
		shot.pos += shot.vel * STEP
		if shot.friendly:
			for enemy in guards:
				if enemy.hp > 0 and absf(enemy.pos.x-shot.pos.x) < enemy.w+10 and absf(enemy.pos.y-enemy.h*.5-shot.pos.y) < enemy.h*.5+10:
					enemy.wound(self,3,shot.dark,true,int(signf(shot.vel.x)))
					shots.erase(shot)
					break
		elif absf(shot.pos.x-p.pos.x) < 26 and absf(shot.pos.y-p.pos.y+34) < 40:
			hurt(shot.pos.x)
			shots.erase(shot)
		if not Rect2(-20,-20,1320,675).has_point(shot.pos):
			shots.erase(shot)

func cast(replay: bool):
	queued.clear()
	mode = "play"
	p.charge = 0.
	sound("reprise" if replay else ("nightfall" if p.dark else "shelter"))
	if replay:
		p.listen = .58
		tape = history.duplicate()
		if not tape.is_empty():companion.reprise(tape[0].pos)
		frames = 0
		for enemy in guards:
			enemy.marked[1] = -1
	elif p.dark:
		for enemy in guards:
			if absf(enemy.pos.x-p.pos.x) < 360:
				enemy.wound(self,5,true)
		shots.clear()
		p.inv = .65
		tell("Nightfall   /   Nearby guards struck")
	else:
		p.health = mini(p.health+2,6)
		p.inv = 1.6
		shots = shots.filter(func(s): return s.friendly)
		tell("Shelter   /   Two hearts restored")

func puzzle() -> bool:
	return not duet and not seals.is_empty() and (guards.is_empty() or (regent != null and regent.phase == "sealed"))

func unlocked() -> bool:
	return guards.is_empty() and not puzzle()

func clear_echo():
	history = []
	tape = []
	ghost = {}
	frames = 0
	shots.clear()
	p.charge = 1.

func seal_regents():
	clear_echo()
	regent.phase = "sealed"
	regent.timer = 3.4
	regent.pos = (seals[0]+seals[1])*.5 - Vector2(0,223)
	tell("The Regents are sealed. Light both circles across worlds.",3.)
	sound("seal")
	sparks(regent.pos-Vector2(0,85),Color("ff6079"))

func on_seal(a, index: int) -> bool:
	return a.dark == (index == 1) and absf(a.pos.x-seals[index].x) < 65 and absf(a.pos.y-seals[index].y) <= 7

func lit(index: int) -> bool:
	return on_seal(p,index) or (not ghost.is_empty() and on_seal(ghost,index))

func at_overlook() -> bool:
	var overlook := $Overlook.position as Vector2
	if absf(p.pos.x-overlook.x)<82 and absf(p.pos.y-37-overlook.y)<119:
		return true
	for ledge in platforms:
		if ledge.position.y == overlook.y and ledge.position.y != $Platforms/Floor.position.y and p.pos.y == overlook.y and ledge.above(p.pos.x) and ledge.above(overlook.x):
			return true
	return false

func simulate(direction: int, keys: Dictionary):
	if mode != "play":
		return
	if crossing!=null:
		crossing.advance(self,STEP,keys.has("shift"))
		return
	if freeze > 0:
		freeze -= STEP
		return
	elapsed += STEP
	if puzzle() and tape.is_empty():
		p.charge = 1.
	if keys.has("echo"):
		if p.charge >= 1 and history.size() > 20 and tape.is_empty():
			mode = "echo"
			selection = 0
			return
		tell("Wait for Reprise to finish." if tape.size() else "Keep fighting to charge your echo.")
	if keys.has("whistle") and keys.has("shift") and unlocked() and at_overlook():
		keys=keys.duplicate()
		keys.erase("shift")
		keys["queued_reply"]=true
	p.move(self,STEP,direction,keys)
	strike(p.snapshot(elapsed,jump_impulse),false)
	ghost = {} if tape.is_empty() else tape[frames]
	if not ghost.is_empty():
		strike(ghost,true)
	advance_shots()
	var had := not guards.is_empty()
	guards = guards.filter(func(e): return e.hp > 0)
	for enemy in guards:
		enemy.advance(self,STEP)
	if had and guards.is_empty():
		shots.clear()
		regent = null
		sound("free")
		if puzzle():
			clear_echo()
			tell("The choir needs two voices. Stand on the left seal in Dawn.",2.)
		else:
			tell("Find the three lights and whistle.",1.)
	if puzzle() and lit(0) and lit(1):
		duet = true
		if regent != null:
			regent.phase = "approach"
			regent.pos.y = regent.home
			regent.timer = .85
			regent.cycle = 2
			shots.clear()
			p.charge = 1.
			tell("Defeat the twins within ten seconds of each other.",3.)
		else:
			tell("The choir remembers. Whistle from the ledge above.")
		for seal in seals:
			sparks(seal,Color("9bffee"))
		sound("duet")
	if tape.size():
		frames += 1
		if frames == tape.size():
			tape = []
	history.append(p.snapshot(elapsed,jump_impulse))
	if history.size() > roundi(echo_seconds/STEP):
		history.pop_front()
	for part in particles:
		part.pos += part.vel*STEP
		part.vel.y += 360*STEP
		part.life -= STEP
	particles = particles.filter(func(a): return a.life > 0)
	if mode != "play":
		return
	if not feather and (p.pos-Vector2(0,37)).distance_to($Feather.position) < 49:
		feather = true
		sound("feather")
		tell(memory_line,3.)
	if keys.has("whistle"):
		if puzzle():
			tell("Use Reprise to light both seals together.")
		elif not guards.is_empty():
			tell("Defeat the guards so your echo can hear you.")
		elif not at_overlook():
			tell(route)
		else:
			var ledge:Vector2=$Overlook.position
			# Preserve the generous interaction across the whole upper ledge.
			if not p.grounded or p.pos.y!=ledge.y:p.pos=ledge
			p.grounded=true
			p.vy=0.
			particles.clear()
			crossing=preload("res://godot/crossing.gd").new(self)
			crossing.requested=keys.has("queued_reply")

func sparks(at: Vector2, color: Color):
	for i in 18:
		particles.append({pos=at,vel=Vector2.from_angle(i*2.4)*(75+i*10),life=.4,color=color})

func sound(cue: String, speed := 1.):
	if not muted:
		audio.play(cue,speed)

func _exit_tree():
	feedback.stop_motor()

func toggle_sound():
	muted = not muted
