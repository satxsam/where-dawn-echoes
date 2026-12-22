extends RefCounted

const SIZES := {"beetle":[3,33,47],"bat":[2,30,56],"bellguard":[6,36,92],
	"hunter":[9,38,105],"warden":[36,57,166]}
const QUAKE_OFFSETS := [-300,0,300]
const QUAKE_RADIUS := 66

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
var recovery := .72
var cycle := 0
var age := 0.
var gait := 0.
var flash := 0.
var recoil := 0.
var face := -1
var marked := [-1,-1]
var pools := []
var revive := 0.
var target := 0.
var span := Vector2(0,1280)

func _init(marker):
	kind = marker.kind
	pos = marker.position
	home = pos.y
	var sizes: Array = SIZES[kind]
	hp = sizes[0]
	total = hp
	w = sizes[1]
	h = sizes[2]
	if kind == "warden":
		pools = [18,18]

func counter_shift(game):
	face = -1 if game.p.pos.x < pos.x else 1
	move = "shot" if game.p.dark else "rush"
	phase = "warn"
	warning = .72 * game.warning_scale
	timer = warning

func wound(game, damage: int, dark: bool, reflected := false, direction := 0):
	if hp <= 0 or phase == "sealed" or (kind == "bat" and not dark):
		return
	if kind == "bellguard" and not dark and not reflected:
		game.tell("Shift to Dusk to pierce gilded armor.")
		return
	# Replayed and reflected hits carry the world in which they were made.
	if kind == "warden":
		var side := int(dark)
		var limit := 0 if game.duet or game.seals.is_empty() else 9
		var other := "Dawn" if dark else "Dusk"
		damage = mini(damage,pools[side]-limit)
		if damage <= 0:
			game.tell("Strike the "+other+" Regent.",1.6)
			return
		pools[side] -= damage
		if pools[side] == 0 and pools[1-side] > 0:
			revive = 10.
		elif pools[side] == limit and pools[1-side] > limit:
			game.tell("One seal broken. Strike the "+other+" Regent.",2.)
	hp -= damage
	flash = .13
	game.freeze = .046
	game.sound("hit",1. if hp > 0 else .77)
	var dir := direction if direction else (1 if pos.x>game.p.pos.x else -1)
	var contact:=pos-Vector2(dir*w*.63,h*.54)
	var force:=4.2 if hp<=0 or reflected else (3. if dark else 1.75)
	recoil = dir*force*(1.1 if kind=="warden" else 2.8)
	game.feedback.impulse(game,Vector2(dir,-.28),force)
	var hue:=Color("ae95fc") if kind=="bat" else (Color("aeecff") if kind in ["bellguard","warden","hunter"] else Color("ffad5e"))
	game.feedback.impact(contact,hue,16.+force*5)
	game.sparks(contact,hue)
	if hp<=0:
		game.feedback.defeat(self,dark,dir)
	if kind == "warden" and hp == 18 and not game.duet and not game.seals.is_empty():
		game.seal_regents()

func fire(game, angle := 0.):
	var source := pos - Vector2(0,h*.57)
	var aim := source.direction_to(game.p.pos-Vector2(0,35)).rotated(angle)
	game.shots.append({pos=source,vel=aim*(235 if kind=="bat" else 315),friendly=false,dark=false})

func attack_for(dist: float, dark: bool) -> String:
	if kind == "warden":
		if cycle%3 == 2:
			return "quake"
		if dark:
			return "shot"
	if kind == "beetle":
		return "rush"
	if kind == "bat" or dist > 325:
		return "shot"
	return "rush" if cycle%2 else "slam"

func slam_radius() -> float:
	return 192. if kind == "warden" else 132.

func rush_x(seconds: float) -> float:
	return clampf(pos.x + face*seconds*(635 if kind=="beetle" else 915),span.x+23,span.y-23)

func advance(game, dt: float):
	var p = game.p
	var bat := kind == "bat"
	var small := kind == "beetle"
	var boss := kind == "warden"
	if bat and not p.dark:
		return
	if revive > 0:
		revive -= dt
		if revive <= 0 and pools.has(0):
			pools[pools.find(0)] = 5
			hp += 5
			game.tell("The other twin restored its fallen sibling.",2.5)
	timer -= dt
	flash -= dt
	age += dt
	var rage := boss and hp <= 18
	var dx: float = p.pos.x - pos.x
	var dist := absf(dx)
	var old := pos.x
	match phase:
		"sealed":
			pos.y = home-240+sin(age*2)*12
			if timer <= 0:
				fire(game)
				game.sound("shot")
				timer = 2.3
		"approach":
			face = -1 if dx < 0 else 1
			if bat:
				pos.x += clampf(dx,-95,95)*dt
				pos.y += (clampf(p.pos.y-93,155,home+130)+24*sin(age*3)-pos.y)*dt*1.6
			elif dist > (56 if small else 100):
				var speed := 103 if small else 165 if rage else 90
				pos.x = clampf(pos.x + face*dt*speed,span.x+25,span.y-25)
			if timer <= 0:
				move = attack_for(dist,p.dark)
				cycle += 1
				phase = "warn"
				warning = (.56 if rage else .62 if small else .9) * game.warning_scale
				if boss and pools[int(not p.dark)] < pools[int(p.dark)]:
					warning *= .78
				timer = warning
				target = p.pos.x
		"warn":
			if timer <= 0:
				phase = "attack"
				timer = .38 if move == "rush" else .19
				if move == "shot":
					fire(game)
					if rage:
						fire(game,.28)
						fire(game,-.28)
				if move == "quake" or move == "slam":
					game.sparks(Vector2(target if move=="quake" else pos.x,pos.y),Color("ff6079"))
				if move in ["slam","quake"]:
					game.feedback.impulse(game,Vector2.DOWN,5. if move=="quake" else 3.)
				game.sound(move)
		"attack":
			if move == "rush":
				pos.x = rush_x(dt)
				if absf(pos.x-p.pos.x) < w+16 and p.pos.y > pos.y-h and p.pos.y-64 < pos.y:
					game.hurt(pos.x)
			elif move == "slam" and dist < slam_radius() and p.pos.y >= pos.y-85 and p.pos.y <= pos.y+60:
				game.hurt(pos.x)
			elif move == "quake":
				for offset in QUAKE_OFFSETS:
					if absf(p.pos.x-target-offset) < QUAKE_RADIUS:
						game.hurt(pos.x)
			if timer <= 0:
				phase = "recover"
				recovery = .38 if rage else .72
				timer = recovery
		"recover":
			if timer <= 0:
				phase = "approach"
				timer = .45 if rage else 1.3 if small else 1.
	gait += absf(pos.x-old)/(49 if small else h*.66)

func pose() -> Array:
	var alt := kind in ["bellguard","hunter","warden"] and move in ["rush","shot"]
	match phase:
		"sealed":
			return ["draw",.54+.31*sin(age*3)]
		"warn":
			return ["draw" if alt else "warn",1-timer/warning]
		"attack":
			var progress := 1-timer/(.38 if move == "rush" else .19)
			return ["lunge" if alt else "attack",progress*(.55 if alt else 1.)]
		"recover":
			return ["lunge",1-.45*timer/recovery] if alt else ["recover",1-timer/recovery]
	return ["travel",fmod(age*2.3 if kind == "bat" else gait,1)]
