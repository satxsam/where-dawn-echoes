extends Node2D

# This layer sits between Sky and Platforms. The water samples only scenery,
# never combat warnings, the player's silhouette, or the HUD.
enum Place { WALK, ROOKERY, CHOIR, FERRY, TIDE_GATE }
@export var place := Place.WALK
@export_range(0.,1.5,.05) var parallax := 1.
@export_range(0.,1.5,.05) var weather := 1.
const BOAT := preload("res://art/ferry.png")
const INK := Color("091826")
const BRASS := Color("bd9054")
const LIGHT := Color("ffdc83")
var elapsed := 0.
var night := 0.
var offset := 0.
var surface: ColorRect
var startled := -10.
var flock_center := 0.
var glow: GradientTexture2D
var last_player
@onready var game = get_parent()

func _ready():
	# Blur only the distant painting. Keep playable silhouettes at full resolution.
	game.get_node("Sky").texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	game.get_node("Sky").material.set_shader_parameter("district",place)
	glow = game.get_node("Stage").glow_tex
	if place in [Place.WALK,Place.CHOIR,Place.FERRY]:
		var level := 468. if place == Place.FERRY else (553. if place == Place.CHOIR else 510.)
		surface = ColorRect.new()
		surface.position = Vector2(-10,level)
		surface.size = Vector2(1300,640-level)
		surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var shader := ShaderMaterial.new()
		shader.shader = preload("res://godot/tide.gdshader")
		surface.material = shader
		add_child(surface)

func _process(dt):
	if game.mode == "title":
		return
	if game.p != last_player:
		last_player = game.p
		startled = -10.
	if game.mode != "pause":
		elapsed += dt
	game.get_node("Sky").material.set_shader_parameter("seconds",elapsed)
	night = move_toward(night,float(game.p.dark),dt*2.75)
	var target: float = (640.-game.p.pos.x)*.081*parallax
	offset = lerpf(offset,target,1.-exp(-dt*5.))
	if surface:
		surface.material.set_shader_parameter("night",night)
		surface.material.set_shader_parameter("seconds",elapsed)
	if place == Place.ROOKERY and elapsed-startled > 6.:
		if (game.p.pos.x>305 and game.p.pos.x<925) or game.p.shift>.38:
			startled = elapsed
			flock_center = game.p.pos.x
	queue_redraw()

func halo(at:Vector2, size:float, color:Color):
	draw_texture_rect(glow,Rect2(at-Vector2.ONE*size,Vector2.ONE*size*2),false,color)

func polygon(points:Array, color:Color):
	draw_colored_polygon(PackedVector2Array(points),color)

func rope(a:Vector2,b:Vector2,sag:float,thickness:=3.):
	var path := PackedVector2Array()
	for i in 25:
		var t:=i/24.
		path.append(a.lerp(b,t)+Vector2.DOWN*4*sag*t*(1.-t))
	draw_polyline(path,INK,thickness,true)
	draw_polyline(path,Color("b3916c92"),1.,true)

func lantern(at:Vector2, length:float, scale_factor:float):
	var sway:=.125*sin(elapsed*1.43+at.x)
	var tip:=at+Vector2.DOWN.rotated(sway)*length
	draw_line(at,tip,INK,3.,true)
	halo(tip,scale_factor*(87.+6.*sin(elapsed*6.)),Color("ff9c3891"))
	draw_set_transform(tip,sway,Vector2.ONE*scale_factor)
	polygon([Vector2(-17,-13),Vector2(0,-29),Vector2(17,-13),Vector2(11,18),Vector2(0,29),Vector2(-11,18)],INK)
	draw_rect(Rect2(-8,-11,16,25),LIGHT)
	draw_line(Vector2(0,-12),Vector2(0,14),BRASS,2.)
	draw_line(Vector2(-14,-13),Vector2(14,-13),BRASS,3.)
	draw_set_transform(Vector2.ZERO)

func walk():
	# The near washing and mooring posts move faster than the distant town.
	for i in 5:
		var x:=i*342.-38.+offset
		var top:=Vector2(x,455.+sin(i*2.4)*24.)
		draw_rect(Rect2(top-Vector2(8,0),Vector2(16,108)),Color("152432"))
		draw_rect(Rect2(top-Vector2(11,3),Vector2(22,7)),BRASS)
		if i<4:
			rope(top+Vector2(0,10),Vector2(x+342,465.+sin((i+1)*2.4)*24.),29.)
	var anchor:=Vector2(-75.+offset,172)
	rope(anchor,anchor+Vector2(602,-58),106.)
	rope(anchor+Vector2(602,-58),anchor+Vector2(732,-240),-55.)
	# The folds share a breeze but each hem trails its pegs by a different amount.
	for i in 9:
		var t:=.14+i*.075
		var at:=anchor+Vector2(t*602,424*t*(1.-t)-58*t)
		var seam:=Vector2(32,32*((424-848*t)-58)/602)
		var height:=42.+21.*sin(i*4.)
		var dye:=Color("a94e42") if i%3==0 else Color("dfc199")
		dye=dye.lerp(dye*Color("7394be"),night)
		var phase:=elapsed*2.2-i*.86
		var last:=at
		var drift:=9.+8.*sin(phase)
		var hem:=at+Vector2(drift,height)
		for j in range(1,13):
			var u:=j/12.
			var pleat:=sin(15.*u+phase*.26)
			var top:=at+seam*u+Vector2.DOWN*2.*sin(PI*u)
			var end:=top+Vector2(drift+u*2.*cos(phase),height+sin(6*u)*1.2)
			var shade:=.17+.14*pleat+.07*sin(u*32.+i)
			var mid:=last.lerp(hem,.60)+Vector2.RIGHT*(4.+3.*sin(phase+.8))
			var next:=top.lerp(end,.60)+Vector2.RIGHT*(4.+3.*sin(phase+.8))
			polygon([last,top,next,mid],dye.darkened(shade+.06))
			polygon([mid,next,end,hem],dye.darkened(shade))
			draw_line(hem.lerp(mid,.17),end.lerp(next,.17),Color("47284083"),1.4,true)
			draw_line(hem,end,dye.lightened(.16),1.,true)
			last=top
			hem=end
		for peg in [at,at+seam]:
			draw_line(peg-Vector2(1,4),peg+Vector2(1,5),Color("744739"),3.,true)
			draw_line(peg-Vector2(2,4),peg+Vector2(0,3),BRASS,1.,true)

func rookery():
	var origin:=Vector2(640+offset,235)
	for i in 3:
		var a:=origin+Vector2(-782,i*120-186)
		rope(a,a+Vector2(1570,52),135.+i*24,4.)
	var age:=elapsed-startled
	for i in 72:
		var row:=i%3
		var t:=.05+.9*fmod(i*.618,1.)
		var home:=origin+Vector2(-782+1570*t,row*120-191+52*t+4*t*(1-t)*(135.+row*24))
		var flight:=clampf((age-.001*absf(home.x-flock_center)-.04*(i%5))*.74,0.,1.)
		var distance:=flight*(1.-smoothstep(3.5,6.,age))
		var wing:=sin(elapsed*(8.+i%7)+i)
		var at:=home+Vector2(signf(home.x-flock_center)*(190.+i%15*11),-130.-i%9*36+18*sin(i+elapsed*2))*distance
		var tint:=Color("131b2ac0") if i%9 else Color("f4dfaea3")
		tint.a*=smoothstep(83.,151.,at.y)
		draw_circle(at,3.+i%3,tint)
		if distance>.02:
			var tip:=Vector2(11,wing*10)
			draw_polyline(PackedVector2Array([at+Vector2(-tip.x,tip.y),at+Vector2(-5,wing*7-3),at,at+Vector2(5,wing*7-3),at+tip]),tint,2.2,true)
		else:
			draw_circle(at+Vector2(2,-4),2.5,tint)

func choir():
	# The missing panes belong to Dusk. Only the water moves in this room.
	for i in 10:
		var t:=fmod(elapsed*(.36+.015*i)+i*.61,1.)
		var x:=fmod(i*307.+64,1280.)+offset
		var y:=minf(553.,75.+810.*t*t)
		if y<553:
			draw_line(Vector2(x,y-11),Vector2(x,y),Color("bbecff70"),1.3)
		else:
			draw_set_transform(Vector2(x,551),0,Vector2(1,.17))
			draw_circle(Vector2.ZERO,1.+(t-.76)*88.,Color("c6ffff4a"),false,2.)
	draw_set_transform(Vector2.ZERO)

func ferry():
	for i in 4:
		var x:=i*403.-8.+offset*.65
		if i in [1,2]:continue
		draw_rect(Rect2(x,282,16,235),INK)
		draw_line(Vector2(x-5,285),Vector2(x+22,285),BRASS,5.)
		rope(Vector2(x,304),Vector2(x+410*(1 if i==0 else -1),304),89.)
	var at:=Vector2(627+offset+13*sin(elapsed*.37),472+4*sin(elapsed*1.4))
	var tilt:=.012*sin(elapsed*1.84)
	draw_set_transform(at,tilt,Vector2.ONE*.89)
	draw_texture_rect(BOAT,Rect2(-344,-269,688,280),false,Color("c2b3ae").lerp(Color("8397b8"),night))
	draw_set_transform(Vector2.ZERO)
	for x in [-228,215]:
		lantern(at+Vector2(x,-190).rotated(tilt)*.89,56,.72)
	halo(at+Vector2(-18,-122),108,Color("ffd29331"))
	for i in 8:
		var w:=fmod(elapsed*.25+i*.13,1.)
		halo(at+Vector2(120+126*w,-208-143*w),32+58*w,Color("dee6ec",.22*(1.-w)))

func tide_gate():
	# Artwork anchors in normalized sky coordinates, with the same pan as shift.gdshader.
	var pan: float = (game.p.pos.x-640.)*.055
	var phrase = game.crossing
	if phrase == null: return
	var reply: bool = phrase.answering
	var t: float = phrase.elapsed
	if reply and phrase.last_memory and t >= 2.26:
		t -= 2.26
		reply = false
	var anchor:=Vector2(.8065,.38) if reply else Vector2(.21,.403)
	var lamp:=anchor*Vector2(1380,780)-Vector2(50.+pan,42.)
	var tint:=Color("99fff7") if reply else LIGHT
	var power:=0.
	for onset in phrase.ONSETS:
		var age: float=t-onset
		if age>=0.:
			power=maxf(power,1.-smoothstep(0.,.45,age))
	if power<=0.:return
	halo(lamp, 115.+power*40., Color(tint,.62*power))
	halo(lamp, 36. if reply else 65., Color(tint,power))
	if reply:
		draw_rect(Rect2(lamp-Vector2(10,4),Vector2(20,8)),Color("eafff8",power))
		draw_line(lamp-Vector2(74,0),lamp+Vector2(74,0),Color(tint,.62*power),1.8,true)
	else:
		for side in [-1,1]:
			draw_rect(Rect2(lamp+Vector2(side*17-14,-23),Vector2(28,48)),Color(tint,power*.48))
		draw_circle(lamp+Vector2(4,4),6.,Color("fff7d6",power))


func _draw():
	if game.mode=="title":return
	match place:
		Place.WALK: walk()
		Place.ROOKERY: rookery()
		Place.CHOIR: choir()
		Place.FERRY: ferry()
		Place.TIDE_GATE: tide_gate()
	if place == Place.FERRY:
		for i in int(140*weather):
			var at:=Vector2(fposmod(i*139.-elapsed*152,1310.),fmod(i*307.+elapsed*548,646.))
			draw_line(at,at+Vector2(-6,21),Color("bae8ff54"),1.)
	if place == Place.FERRY or place == Place.WALK:
		for i in 8:
			var fog:=Vector2(i*202-60+36*sin(elapsed*.45+i),460.+28*sin(i*13.1))
			halo(fog,216,Color("f2ba8d32").lerp(Color("72aebe35"),night))
	if place not in [Place.FERRY,Place.WALK]:return
	for side in [-1,1]:
		var a:=Vector2(640+side*583+offset*.48,0)
		rope(a+Vector2(side*195,-78),a-Vector2(side*225,37),106.,6.)
		lantern(a+Vector2(0,46),99.+side*22.,.88)
