extends RefCounted

# Positions are at the feet. A snapshot holds the attack's original allegiance,
# even if the player changes worlds before the sword connects.
var pos: Vector2
var face := 1
var vy := 0.0
var health := 6
var inv := 0.0
var shift := 0.0
var dark := false
var blade := false
var serial := 0
var reload := 0.0
var swing := 0.0
var dash := 0.0
var cool := 0.0
var stride := 0.0
var charge := 1.0
var grounded := true
var air := true
var buffer := 0.0
var coyote := .09
var second := 0.0
var land := 0.0
var gait := 0.0
var running := false
var resting := 0.
var edge := false
var listen := 0.
var death := 0.0
var flinch := 0.0

func _init(at: Vector2):
	pos = at

func move(game, dt: float, direction: int, keys: Dictionary):
	listen = maxf(0.,listen-dt)
	for key in ["inv","shift","dash","cool","buffer","coyote","second","land","reload","swing","flinch"]:
		set(key, get(key) - dt)
	if keys.has("shift") and shift <= 0:
		dark = not dark
		shift = .5
		game.change_world()
	if direction and dash <= 0:
		face = direction
	if keys.has("jump"):
		buffer = .13
	if buffer > 0 and (coyote > 0 or air):
		second = 0
		if coyote <= 0:
			air = false
			second = .32
		land = 0
		coyote = 0
		buffer = 0
		grounded = false
		dash = 0
		vy = -game.jump_impulse
		if second > 0:
			game.feedback.flap(pos-Vector2(0,41),dark)
			game.sound("wingbeat")
		else:
			game.sound("lift")
	if keys.has("dash") and cool <= 0:
		stride = 190 * (1.45 if dark else 1.)
		dash = .15
		cool = .65
		inv = maxf(.22,inv)
		vy = 0
		game.sound("dash")
	if keys.has("strike") and reload <= 0:
		blade = dark
		reload = .48 if dark else .26
		swing = .22
		serial += 1
		game.sound("heavy" if dark else "blade")
	if dash > 0:
		pos.x += face * stride * dt / .15
	else:
		var dx := clampf(pos.x + direction * game.run_speed * dt,24,1256) - pos.x
		if grounded:
			gait += absf(dx)/90
		running = dx != 0
		pos.x += dx
		var before := pos.y
		vy += dt * (1820 if dark else 1580)
		pos.y += vy * dt
		grounded = false
		for ledge in game.platforms:
			var y: float = ledge.position.y
			if before <= y and pos.y >= y and ledge.solid() and ledge.above(pos.x):
				if vy > 380:
					land = .115
					game.sound("land")
					game.feedback.impulse(game,Vector2.DOWN,minf(2.,vy/510.))
				pos.y = y
				grounded = true
				vy = 0
				air = true
				coyote = .09
	pos.x = clampf(pos.x,24,1256)
	charge = minf(1.,charge + dt*.052)
	if grounded and not running and reload<=0 and dash<=0 and flinch<=0:
		resting += dt
		edge = true
		for ledge in game.platforms:
			if ledge.solid() and ledge.position.y==pos.y and ledge.above(pos.x+face*47):
				edge = false
				break
	else:
		resting = 0.
		edge = false

func striking() -> bool:
	return swing >= .075 and swing <= (.185 if blade else .203)

func pose(t: float, jump: float) -> Array:
	if health <= 0:
		return ["death",death/.72]
	if flinch > 0 and not striking():
		return ["hurt",1-flinch/.23]
	if dash > 0 and not striking():
		return ["dash",1-dash/.15]
	if not grounded and second>0 and not striking():
		return ["double",1.-second/.32]
	if reload > 0:
		var elapsed := .22-swing
		if blade:
			return ["heavy",elapsed/.145*.61 if elapsed < .145 else .61+.39*(elapsed-.145)/.335]
		return ["light",elapsed/.145*.64 if elapsed < .145 else .64+.36*(elapsed-.145)/.115]
	if not grounded:
		if vy < 0:
			return ["jump",1+vy/jump]
		return ["fall",fmod(t*2.5,1)]
	if land > 0:
		return ["land",1-land/.115]
	if running:
		return ["run",fmod(gait,1)]
	if listen>0:
		return ["listen",1.-listen/.58]
	if health==1:
		return ["weary",fmod(resting/.98,1.)]
	if edge and resting>.16:
		return ["peer",clampf((resting-.16)*1.26,0.,.5)+.05*sin(resting*3.)]
	var beat:=fmod(resting,7.7)
	if beat>3.25 and beat<4.65:
		return ["preen",(beat-3.25)/1.4]
	return ["idle",fmod(t*.5,1)]

func snapshot(t: float, jump: float) -> Dictionary:
	var opening:=.185 if blade else .203
	return {pos=pos,face=face,dark=dark,blade=blade,serial=serial,active=striking(),
		precise=striking() and swing>opening-.05,pose=pose(t,jump)}
