extends RefCounted

var kind: String
var pos: Vector2
var home: float
var hp: int
var total: int
var w: float
var h: float
var phase := "approach"
var move := ""
var timer := 1.4
var warning := 1.
var cycle := 0
var age := 0.
var gait := 0.
var flash := 0.
var face := -1
var marked := [-1,-1]

func _init(marker):
	kind = marker.name.to_lower()
	pos = marker.position
	home = pos.y
	var sizes = {"beetle":[3,33,47],"bat":[2,30,56],"bellguard":[6,36,92]}[kind]
	hp = sizes[0]
	total = hp
	w = sizes[1]
	h = sizes[2]

func wound(game, damage: int, dark: bool, reflected := false):
	if hp <= 0 or (kind == "bat" and not dark):
		return
	if kind == "bellguard" and not dark and not reflected:
		game.tell("Shift to Dusk to pierce gilded armor.")
		return
	hp -= damage
	flash = .13
	game.freeze = .046
	game.sound(310 if hp > 0 else 660,.23)
	game.sparks(pos-Vector2(0,h*.5),Color("ffe496"))

func advance(game, dt: float):
	var p = game.p
	var bat := kind == "bat"
	var small := kind == "beetle"
	if bat and not p.dark:
		return
	timer -= dt
	flash -= dt
	age += dt
	var dx: float = p.pos.x - pos.x
	var dist := absf(dx)
	var old := pos.x
	match phase:
		"approach":
			face = -1 if dx < 0 else 1
			if bat:
				pos.x += clampf(dx,-95,95)*dt
				pos.y += (clampf(p.pos.y-93,155,home+130)+24*sin(age*3)-pos.y)*dt*1.6
			elif dist > (56 if small else 100):
				pos.x = clampf(pos.x + face * dt * (103 if small else 90),25,1255)
			if timer <= 0:
				move = "rush" if small else "shot" if bat or dist > 325 else "rush" if cycle%2 else "slam"
				cycle += 1
				phase = "warn"
				warning = (.62 if small else .9) * game.warning_scale
				timer = warning
		"warn":
			if timer <= 0:
				phase = "attack"
				timer = .38 if move == "rush" else .19
				if move == "shot":
					var source := pos - Vector2(0,h*.57)
					var aim := source.direction_to(p.pos-Vector2(0,35))
					game.shots.append({pos=source,vel=aim*(235 if bat else 315),friendly=false,dark=false})
				game.sound(145 if move != "shot" else 480,.2)
		"attack":
			if move == "rush":
				pos.x = clampf(pos.x + face*dt*(635 if small else 915),23,1257)
				if absf(pos.x-p.pos.x) < w+16 and p.pos.y > pos.y-h and p.pos.y-64 < pos.y:
					game.hurt(pos.x)
			elif move == "slam" and dist < 132 and p.pos.y >= pos.y-85 and p.pos.y <= pos.y+60:
				game.hurt(pos.x)
			if timer <= 0:
				phase = "recover"
				timer = .72
		"recover":
			if timer <= 0:
				phase = "approach"
				timer = 1.3 if small else 1.
	gait += absf(pos.x-old)/(49 if small else h*.66)

func pose() -> Array:
	var alt := kind == "bellguard" and move != "slam"
	match phase:
		"warn":
			return ["draw" if alt else "warn",1-timer/warning]
		"attack":
			var progress := 1-timer/(.38 if move == "rush" else .19)
			return ["lunge" if alt else "attack",progress*(.55 if alt else 1.)]
		"recover":
			return ["lunge",1-.45*timer/.72] if alt else ["recover",1-timer/.72]
	return ["travel",fmod(age*2.3 if kind == "bat" else gait,1)]
