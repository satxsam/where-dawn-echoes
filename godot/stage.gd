extends Node2D

const Spirit := preload("res://godot/spirit.gd")

const GOLD := Color("ffda93")
const PAPER := Color("fff5db")
const INK := Color("051321")
const MOON := Color("bfafff")
const TEAL := Color("91fff1")
const RED := Color("ff6079")
const DIM := Color("c0d5dc")
const HERO := [preload("res://art/cel.webp"), preload("res://art/model.webp")]
const CAST := [preload("res://art/cast-cel.webp"),preload("res://art/cast-model.webp")]
const COVER := preload("res://art/answer.png")
@onready var g = get_parent()
@onready var font := ThemeDB.fallback_font
@onready var motions: Dictionary = load("res://art/motions.json").data
@onready var cast: Dictionary = load("res://art/cast.json").data
var glow_tex := GradientTexture2D.new()
var display := SystemFont.new()
var style := 0
var clock := 0.

func _ready():
	display.font_names = PackedStringArray(["Georgia","Times New Roman","DejaVu Serif"])
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0,.4,1])
	gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.34),Color(1,1,1,0)])
	glow_tex.width = 128
	glow_tex.height = 128
	glow_tex.gradient = gradient
	glow_tex.fill = GradientTexture2D.FILL_RADIAL
	glow_tex.fill_from = Vector2(.5,.5)
	glow_tex.fill_to = Vector2(.5,0)

func _process(dt):
	clock += dt

func glow(at: Vector2, radius: float, color: Color):
	draw_texture_rect(glow_tex,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2),false,color)

func text(s: String, x: float, y: float, size := 19, color := PAPER):
	var typeface: Font = display if size >= 25 else font
	var at := Vector2(roundf(x-typeface.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5),roundf(y+size*.34))
	draw_string(typeface,at+Vector2(1,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("000614df"))
	draw_string(typeface,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func diamond(at: Vector2, radius: float, color: Color):
	draw_colored_polygon(PackedVector2Array([at+Vector2.UP*radius,at+Vector2.RIGHT*radius,at+Vector2.DOWN*radius,at+Vector2.LEFT*radius]),color)

func ornament(y: float, width: float):
	for d in [-1,1]:
		draw_line(Vector2(640+d*14,y),Vector2(640+d*width,y),GOLD,1.)
		diamond(Vector2(640+d*width,y),3.,GOLD)
	diamond(Vector2(640,y),7.,GOLD)
	diamond(Vector2(640,y),4.,INK)

# Every crop has a signed offset from the feet (or the middle of the wings).
func pose(sheet: Texture2D, data: Dictionary, clip: Array, at: Vector2, face: int, factor: float, tint := Color.WHITE):
	var frames: Array = data.clips[clip[0]]
	var i := clampi(floori(clip[1]*frames.size()),0,frames.size()-1)
	var r: Array = data.rects[str(int(frames[i]))]
	draw_set_transform(at,0,Vector2(face*factor,factor))
	draw_texture_rect_region(sheet,Rect2(r[4],r[5],r[2],r[3]),Rect2(r[0],r[1],r[2],r[3]),tint)
	draw_set_transform(Vector2.ZERO)

func guardian(a: Dictionary, replay := false):
	var color := MOON if a.blade else GOLD
	var tint := Color.WHITE
	if replay:
		tint = Color(1.15,1.16,1.9,.72) if a.dark else Color(1.7,1.27,.7,.72)
		if g.companion.flight>0. and g.mode=="play":
			var materialize:=1.-smoothstep(0.,.22,g.companion.flight)
			tint.a*=.33+.67*materialize
			glow(a.pos-Vector2(0,48),110.,Color(TEAL,sin(materialize*PI)*.86))
		glow(a.pos-Vector2(0,35),75,Color(TEAL,.51))
		sigil(a.pos-Vector2(0,104),a.dark)
	elif g.p.inv > 0 and int(g.elapsed*16)%2:
		tint.a = .52
	if a.pose[0] == "dash":
		for i in range(1,5):
			pose(HERO[style],motions,a.pose,a.pos-Vector2(a.face*i*22,2),a.face,.465,Color(color,.3/i))
	if a.pose[0] in ["light","heavy"]:
		blade_trail(a,color)
	pose(HERO[style],motions,a.pose,a.pos-Vector2(0,2),a.face,.465,tint)

func blade_trail(a:Dictionary, color:Color):
	# Track the projected tip of the Sunblade in each Blender pose. Keep the
	# luminous extension at the combat reach even on the short thrust frames.
	var clip:Array=motions.clips[a.pose[0]]
	var frame:=clampi(floori(a.pose[1]*clip.size()),0,clip.size()-1)
	if frame==0 or a.pose[1]>.81:return
	var anchor:Vector2=a.pos-Vector2(0,2)
	var origin:=Vector2(0,-40)
	var strength:=1. if a.active else .24
	draw_set_transform(anchor,0,Vector2(a.face,1))
	var last:=Vector2.ZERO
	for i in range(maxi(0,frame-4),frame+1):
		var tip:Array=motions.blade_tips[str(int(clip[i]))]
		var point:=Vector2(tip[0],tip[1])*.465
		var fade:=1.-(frame-i)*.19
		if last!=Vector2.ZERO and point.distance_to(last)>1.:
			draw_line(last,point,Color(color,strength*fade*.63),fade*10.,true)
			draw_line(last,point,Color(PAPER,strength*fade),2.,true)
		last=point
	if a.active:
		var extension:=origin+(last-origin).normalized()*(148. if a.blade else 114.)
		draw_line(last,extension,Color(color,.59),7.,true)
		draw_line(last,extension,PAPER,2.,true)
		glow(last,22.,Color(color,.72))
	draw_set_transform(Vector2.ZERO)

func down():
	for f in g.feedback.feathers:
		var opacity:float=1.-smoothstep(.14,.51,f.age)
		var tint:=Color(MOON if f.dark else GOLD,opacity*.87)
		draw_set_transform(f.pos,f.spin*f.age,Vector2(1.,.8))
		draw_colored_polygon(PackedVector2Array([Vector2(-8,0),Vector2(-1,-3),Vector2(4,-2),Vector2(7,0),Vector2(1,2)]),tint)
		draw_line(Vector2(-9,0),Vector2(6,0),Color(PAPER,opacity),1.,true)
	draw_set_transform(Vector2.ZERO)

func aftermath():
	for f in g.feedback.fallen:
		var progress:float=f.age/.54
		var at:Vector2=f.pos+Vector2(f.dir*26*progress,-13*sin(PI*progress))
		var data:Dictionary=cast[f.key]
		pose(CAST[style],data,["defeat",progress],at,f.face,f.height/data.pixels,Color(1.,1.,1.,1.-smoothstep(.46,1.,progress)))

func impacts():
	for ring in g.feedback.rings:
		var t:float=ring.age/(.43 if ring.perfect else .18)
		var tint:=Color(ring.hue,1.-t)
		var radius:float=ring.size*(1.-(1.-t)**3)
		glow(ring.pos,ring.size*1.38,tint)
		draw_circle(ring.pos,radius,tint,false,1.+2.*(1.-t),true)
		if ring.perfect:
			for i in 8:
				var ray:=Vector2.from_angle(i*PI/4)
				draw_line(ring.pos+ray*radius*.68,ring.pos+ray*radius*1.31,tint,2.,true)
				diamond(ring.pos+ray*radius,5.*(1.-t),tint)

func sigil(at: Vector2, dark: bool):
	var color := MOON if dark else GOLD
	draw_circle(at,15,INK)
	draw_circle(at,15,color,false,1.5,true)
	if dark:
		draw_circle(at,10,MOON)
		draw_circle(at+Vector2(4,-3),9,INK)
	else:
		draw_circle(at,5,GOLD)
		for i in 8:
			var ray := Vector2.from_angle(i*PI/4)
			draw_line(at+ray*8,at+ray*11,GOLD,2.)

func guard(e):
	var bat: bool = e.kind == "bat"
	var dormant: bool = bat and not g.p.dark
	var boss: bool = e.kind == "warden"
	var key: String = ("dusk" if g.p.dark else "dawn") if boss else e.kind
	var at: Vector2 = e.pos-Vector2(0,e.h*.5 if bat else 2)
	at.x += e.recoil*pow(clampf(e.flash/.13,0,1),2)
	var head: Vector2 = e.pos-Vector2(0,e.h+26)
	var tint := Color.WHITE
	if dormant:
		tint = Color(.09,.07,.17,.5)
		sigil(head,true)
	elif e.flash > 0:
		tint = Color(3,3,3)
	elif e.kind == "hunter" and g.p.dark:
		tint = Color(.9,.9,1.6)
	elif e.kind == "bellguard":
		if not g.p.dark:
			sigil(head+Vector2(40,0),true)
		else:
			tint = Color(.56,.92,1.6)
	if not dormant and e.phase in ["warn","attack"]:
		var warn: bool = e.phase == "warn"
		if warn:
			glow(head,28,Color(RED,.9))
			text("!",head.x,head.y,28)
		if e.move == "shot":
			var source: Vector2 = e.pos-Vector2(0,e.h*.57)
			glow(source,57,Color(RED,.7))
			if warn:
				draw_circle(source,6+28*e.timer/e.warning,PAPER,false,2.)
		elif e.move == "quake":
			for offset in e.QUAKE_OFFSETS:
				var x: float = e.target+offset
				var radius: float = e.QUAKE_RADIUS
				draw_rect(Rect2(x-radius,0,2*radius,e.home),Color(RED,.17+.26*(1-e.timer/e.warning)) if warn else Color(PAPER,.65))
				draw_line(Vector2(x,0),Vector2(x,e.home),RED if warn else PAPER,2. if warn else 12.)
				diamond(Vector2(x,e.home-10),7.,PAPER)
		else:
			var r: float = e.slam_radius()
			var bounds := Rect2(e.pos-Vector2(r,85),Vector2(2*r,85))
			if e.move == "rush":
				var far: float = e.rush_x(.38 if warn else e.timer)
				bounds = Rect2(e.pos-Vector2(0,e.h),Vector2(far-e.pos.x,e.h)).abs()
			draw_rect(bounds,Color(RED,.31) if warn else Color(PAPER,.62))
			draw_line(Vector2(bounds.position.x,bounds.end.y-3),bounds.end-Vector2(0,3),RED,4.)
	pose(CAST[style],cast[key],e.pose(),at,e.face,e.h/cast[key].pixels,tint)
	if e.phase == "sealed":
		var center: Vector2 = at-Vector2(0,85)
		draw_circle(center,104,Color(TEAL,.7),false,3.,true)
		for i in 6:
			diamond(center+Vector2.from_angle(i*PI/3+clock)*104,6.,TEAL)
	if not boss and e.hp < e.total and not dormant:
		var start: Vector2 = head+Vector2(-24,14)
		draw_rect(Rect2(start,Vector2(48,4)),INK)
		draw_rect(Rect2(start,Vector2(48.*e.hp/e.total,4)),RED)

func scenery():
	for i in 68:
		var dot := Vector2(fmod(i*173.+clock*(14+i%18),1320)-20,720-fmod(113.*i+clock*(11+i%15),720))
		draw_circle(dot,1.1+i%3*.29,Color(GOLD,.42+.23*sin(clock+i)))
	if not g.feather:
		var at: Vector2 = g.get_node("Feather").position + Vector2(0,sin(clock*3)*5)
		glow(at,48,Color(GOLD,.7))
		draw_set_transform(at,.53)
		draw_colored_polygon(PackedVector2Array([Vector2(0,-23),Vector2(8,-11),Vector2(7,1),Vector2(0,15),Vector2(-7,6),Vector2(-2,5),Vector2(-8,0),Vector2(-6,-13)]),PAPER)
		draw_line(Vector2(0,-13),Vector2(0,22),Color("a86620"),1.8)
		draw_set_transform(Vector2.ZERO)
	if g.crossing!=null:
		g.crossing.draw(self,g)
	elif g.unlocked():
		var at:Vector2=g.get_node("Overlook").position
		var color:=TEAL if g.at_overlook() else GOLD
		draw_set_transform(at,0,Vector2(1,.19))
		draw_circle(Vector2.ZERO,57.,color,false,3.,true)
		draw_set_transform(Vector2.ZERO)
		for i in 3:
			var point:=at+Vector2((i-1)*25,-90-i*9+4*sin(clock*3-i*.65))
			glow(point,45.,Color(color,.72))
			draw_circle(point,10.,INK)
			draw_circle(point,10.,color,false,1.6,true)
			diamond(point,6.,color)
	elif g.puzzle():
		for i in 2:
			var at: Vector2 = g.seals[i]-Vector2(0,6)
			var color := GOLD if i == 0 else MOON
			glow(at,108,Color(color,.83 if g.lit(i) else .34))
			draw_set_transform(at,0,Vector2(1,.25))
			draw_circle(Vector2.ZERO,64,PAPER if g.lit(i) else color,false,6.,true)
			draw_set_transform(Vector2.ZERO)
			sigil(at-Vector2(0,100),i==1)
			if g.lit(i):
				diamond(at-Vector2(0,125),6.,PAPER)

func hint() -> String:
	var shift := "LB" if g.pad else "L"
	var echo := "RB then X" if g.pad else "Q then J"
	if g.crossing!=null:return g.crossing.hint(g)
	if g.unlocked() and g.at_overlook():
		return ("Y" if g.pad else "E")+"    Whistle across worlds"
	if g.regent and g.regent.revive > 0:
		if g.regent.pools[int(g.p.dark)] == 0:
			return shift+"    Shift to strike the surviving Regent before the twin revives."
		return "Defeat the surviving Regent before the twin revives."
	if g.elapsed < g.until:
		return g.message
	if g.unlocked():
		return g.route
	if not g.puzzle():
		if g.regent:
			if g.regent.pools[int(g.p.dark)] == (0 if g.duet else 9):
				return shift+"    Shift to strike the other Regent."
			return "Dash out of the red columns. Your echo keeps its recorded blade."
		if not g.p.dark and g.guards.any(func(e): return e.kind in ["bat","bellguard"]):
			return shift+"    Shift to Dusk to strike moon-marked guards."
		if g.guards.any(func(e): return e.kind == "hunter"):
			return "The Hunter rushes in Dawn and fires in Dusk. Strike to reflect a shot."
		return "Strike incoming shots to reflect them. Dash through red warnings."
	if not g.tape.is_empty():
		return "Stay on your seal while the echo retraces your steps."
	for i in 2:
		if g.on_seal(g.p,i):
			if g.history.any(func(a): return g.on_seal(a,1-i)):
				return "Stay here. Press "+echo+" to replay your other voice."
			return "Run to the "+("right seal in Dusk" if i==0 else "left seal in Dawn")+".    "+shift+"   Shift"
	return "Stand on the left seal in Dawn or the right seal in Dusk. Your echo is recording."

func regent_hud():
	var boss = g.regent
	for i in 2:
		var x := 360+i*560
		var color := GOLD if i==0 else MOON
		var label := "DAWN" if i==0 else "DUSK"
		var hp: int = boss.pools[i]
		text(label+"  REGENT     %d / 18" % hp,x,646,15,color)
		draw_rect(Rect2(x-170,661,340,7),Color("263046"))
		draw_rect(Rect2(x-170,661,340.*hp/18,7),color)
		if not g.duet:
			diamond(Vector2(x,664),6.,PAPER)
		if i == int(g.p.dark):
			sigil(Vector2(x+(-198 if i==0 else 198),654),g.p.dark)
	if boss.revive>0:
		text("Revival in %d s" % ceili(boss.revive),640,654,20,RED)
	else:
		text("BREAK BOTH SEALS" if not g.duet else "FINAL DUET",640,654,14,TEAL)

func hud():
	for i in 6:
		var at := Vector2(44+i*28,47)
		diamond(at,12,GOLD)
		diamond(at,9,Color("e43e4d") if g.p.health>i else INK)
		if g.p.health>i:
			diamond(at-Vector2(2,2),3.5,PAPER)
	draw_rect(Rect2(32,72,164,5),INK)
	draw_rect(Rect2(32,72,164*g.p.charge,5),TEAL)
	text("REPRISE" if g.tape.size() else "ECHO  READY" if g.p.charge>=1 else "CHARGING",114,94,13,TEAL)
	sigil(Vector2(246,47),g.p.dark)
	text("DUSK" if g.p.dark else "DAWN",302,46,18,MOON if g.p.dark else GOLD)
	draw_rect(Rect2(230,72,102*clampf(1.-g.p.shift/.5,0,1),4),MOON if g.p.dark else GOLD)
	text("%02d    /    %02d" % [g.chapter,g.chapters] if g.chapters>1 else "ROOM  STUDY",640,27,14,GOLD)
	text(g.room_title,640,62,30)
	text("STUDIO" if style else "CEL",1080,48,15,DIM)
	text("FEATHERS   %d / %d" % [g.previous_feathers+int(g.feather),g.chapters],1190,48,15,GOLD)
	draw_rect(Rect2(0,631,1280,89),Color("04101ddc"))
	if g.regent and not g.puzzle():
		regent_hud()
		text(hint(),640,693,18,PAPER)
		return
	text(hint(),640,657,19,PAPER)
	if g.crossing!=null:
		text("Listen for the three notes." if not g.crossing.answering else "The ferry draws closer.",640,694,16,DIM)
		return
	text("Stick / D-pad   Move     A × 2   Jump     X   Strike     B   Dash     LB   Shift     RB   Echo     Y   Whistle     Menu   Pause" if g.pad else "A / D   Move     Space × 2   Jump     J   Strike     Shift   Dash     L   Shift     Q   Echo     E   Whistle     Esc   Pause",640,694,16,DIM)

func overlay():
	draw_rect(Rect2(0,0,1280,720),Color("04101cc9"))

	if g.mode == "echo":
		glow(Vector2(640,201),148,Color(TEAL,.22))
		Spirit.draw(self,Vector2(676,177),1,.98,clock*.82)
		text("An echo answers",640,306,44)
		ornament(357,153)
		for i in 2:
			var key: String = (["X","B"] if g.pad else ["J","K"])[i]
			var action := "Reprise" if i==0 else "Nightfall" if g.p.dark else "Shelter"
			var x := 470+i*340
			if i == g.selection:
				diamond(Vector2(x-125,422),6,GOLD)
				diamond(Vector2(x+125,422),6,GOLD)
			text(key+"   "+action,x,422,25,GOLD if i==g.selection else DIM)
		var info := "Replay %.1f seconds of movement, shifts and strikes." % (g.history.size()*g.STEP)
		if g.selection:
			info = "Strike nearby enemies and clear their shots." if g.p.dark else "Restore two hearts and clear enemy shots."
		text(info,640,511,20,TEAL)
		text("Menu    Cancel" if g.pad else "Esc    Cancel",640,603,16,DIM)
		return
	var last: bool = g.chapter == g.chapters
	var all_found: bool = g.previous_feathers+int(g.feather) == g.chapters
	var heading: String = {"pause":"Paused","dead":"Lost to the tide","clear":"Across the water" if g.p.dark else "Across the morning"}[g.mode]
	if g.mode=="clear" and last:
		heading = "Your echo answers" if g.chapters == 1 else "A whistle in reply" if all_found else "The ferry returns"
	text("D A W N     &     D U S K",640,123,17,GOLD)
	text(heading,640,203,64)
	ornament(269,217)
	if g.mode == "pause":
		text(g.room_title,640,322,29)
		if g.disconnected:
			text("Controller disconnected. Reconnect or press Enter to resume.",640,375,21,GOLD)
		else:
			text(g.intro,640,375,20,DIM)
		text("Stick   Move        A × 2   Jump        X   Strike        B   Dash" if g.pad else "A / D   Move        Space × 2   Jump        J   Strike        Shift   Dash",640,443,18)
		text("LB   Shift        RB   Echo        Y   Whistle        R3   Style" if g.pad else "L   Shift        Q   Echo        E   Whistle        V   Style",640,479,18)
	elif g.mode == "clear":
		text(g.memory_line if g.feather else "A golden feather still drifts above these roofs.",640,344,23,GOLD)
		if last and g.chapters>1:
			text("Two small voices carry over the water. This time, the boat turns back." if all_found else "Across the drowned city, a lantern stirs.",640,394,20,DIM)
		else:
			text(g.room_title,640,394,20,DIM)
		text("%.1f s     /     %d parries     /     %d hearts" % [g.elapsed,g.parries,g.p.health],640,450,19,TEAL)
	else:
		text("Dash through red warnings or reflect a shot with your blade.",640,382,22,DIM)
	var action := "Resume" if g.mode=="pause" else "Play again"
	if g.mode == "clear" and g.chapters>1:
		action = "Return to title" if last else "Continue"
	glow(Vector2(640,574),110,Color(GOLD,.1))
	text(("A" if g.pad else "Enter")+"     "+action,640,574,25,GOLD)
	if g.mode == "pause":
		var button: String = "D-pad down" if g.pad else "C"
		text(button+"    Shake and vibration    "+("On" if g.impacts else "Off"),640,623,15,DIM)
	var music := "Music "+("off" if g.audio.music_enabled else "on")
	if g.pad and g.mode == "pause":
		text("View    Fullscreen         Y    "+("Unmute" if g.muted else "Mute")+"         D-pad up    "+music+"         X    Restart",640,662,16,DIM)
	elif not g.pad:
		text("F    Fullscreen         M    "+("Unmute" if g.muted else "Mute")+"         N    "+music+"         R    Restart",640,662,15,DIM)

func title_screen():
	draw_texture_rect(COVER,Rect2(0,0,1280,720),false)
	for i in 56:
		var at := Vector2(fmod(i*191+clock*17,1280),720-fmod(i*97+clock*(13+i%18),720))
		draw_circle(at,1+i%3*.31,Color(GOLD,.46+.4*sin(i+clock)))
	for d in [-1,1]:
		draw_line(Vector2(282+d*86,158),Vector2(282+d*171,158),GOLD,1.)
		diamond(Vector2(282+d*171,158),4.,GOLD)
	text("W H E R E",282,158,22,GOLD)
	text("Dawn Echoes",282,237,74)
	text("D A W N     &     D U S K",282,321,18,GOLD)
	text(g.room_title if g.chapters == 1 else "Whistle across worlds.",282,410,30)
	text("Clear the roofs and listen for your echo." if g.chapters == 1 else "Follow your echo. Bring the ferry home.",282,458,18,DIM)
	for d in [-1,1]:
		diamond(Vector2(282+d*(119+6*sin(clock*3)),551),5.,GOLD)
	text("A    Begin" if g.pad else "Enter    Begin",282,550,24,GOLD)
	if g.pad:
		var device: String = Input.get_joy_name(g.active_pad)
		text(device if device else "Controller connected",282,614,16,TEAL)
	text("Menu   Controls in play" if g.pad else "Esc   Controls in play       F   Fullscreen",282,651,15,DIM)

func _draw():
	if not g.p:
		return
	if g.mode == "prologue":return
	if g.mode == "title":
		title_screen()
		return
	style = int(g.studio)
	scenery()
	aftermath()
	down()
	for e in g.guards:
		guard(e)
	for shot in g.shots:
		var tint := TEAL if shot.friendly else Color("ff51ef")
		glow(shot.pos,39,tint)
		draw_circle(shot.pos,11,tint)
		draw_circle(shot.pos,5,PAPER)
	if g.mode == "echo":
		for i in range(1,g.history.size()):
			draw_line(g.history[i-1].pos-Vector2(0,39),g.history[i].pos-Vector2(0,39),TEAL,3.)
		for i in range(0,g.history.size(),45):
			guardian(g.history[i],true)
	if g.ghost.size():
		guardian(g.ghost,true)
	var hero:Dictionary=g.p.snapshot(g.elapsed,g.jump_impulse)
	if g.crossing!=null:
		hero.pose=["listen",.13+.065*sin(clock*4.)]
	guardian(hero)
	g.companion.draw(self,g)
	impacts()
	for part in g.particles:
		draw_line(part.pos,part.pos-part.vel*.038,Color(part.color,part.life/.4),2.4)
	if g.mode == "play":
		draw_set_transform(-g.position)
		hud()
		if g.arrival_fade>0.:
			draw_rect(Rect2(0,0,1280,720),Color(INK,g.arrival_fade))
		draw_set_transform(Vector2.ZERO)
	elif g.mode != "dead" or g.p.death>.72:
		overlay()
