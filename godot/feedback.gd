extends RefCounted

# Timing here is visual time. Combat, invulnerability and echo history
# continue to use the room's fixed-step clock.
var kick := Vector2.ZERO
var age := 1.
var rings := []
var fallen := []
var feathers := []
var motor := -1

func stop_motor():
	if motor >= 0 and motor in Input.get_connected_joypads():
		Input.stop_joy_vibration(motor)
	motor = -1

func impulse(room, direction: Vector2, strength: float):
	if not room.impacts:
		return
	if age < .06 and kick.length() > strength:
		return
	kick = direction.normalized()*strength
	age = 0.
	if room.active_pad in Input.get_connected_joypads() and DisplayServer.get_name() != "headless":
		if motor != room.active_pad:
			stop_motor()
		motor = room.active_pad
		Input.start_joy_vibration(motor,minf(.68,.13*strength),minf(.54,.08*strength),.035+.014*strength)

func flap(at: Vector2, dark: bool):
	for side in [-1,1]:
		for i in 3:
			var speed:=Vector2(side*(66.+i*43.),37.+i*22.)
			feathers.append({pos=at,vel=speed,age=0.,dark=dark,spin=side*(4.+i*1.6)})

func impact(at: Vector2, hue: Color, size: float, perfect := false):
	rings.append({pos=at,hue=hue,size=size,age=0.,perfect=perfect})

func defeat(enemy, dark: bool, direction: int):
	var key: String = ("dusk" if dark else "dawn") if enemy.kind=="warden" else enemy.kind
	var anchor: Vector2 = enemy.pos-Vector2(0,enemy.h*.5 if enemy.kind=="bat" else 2)
	fallen.append({key=key,pos=anchor,face=enemy.face,height=enemy.h,dir=direction,age=0.})

func update(room, dt: float):
	room.position = Vector2.ZERO
	if room.mode != "play" or not room.impacts:
		stop_motor()
		age = 1.
	if room.mode in ["pause","echo"]:
		return
	age += dt
	if age < .16:
		room.position = (kick * cos(age*76.) * (1.-age/.16)**2).round()
	for feather in feathers:
		feather.age += dt
		feather.pos += feather.vel*dt
		feather.vel.x *= exp(-dt*3.)
	feathers = feathers.filter(func(f):return f.age < .51)
	for r in rings:
		r.age += dt
	for f in fallen:
		f.age += dt
	rings = rings.filter(func(r):return r.age < (.43 if r.perfect else .18))
	fallen = fallen.filter(func(f):return f.age < .54)
