extends Node2D

# This layer sits between Sky and Platforms. The water samples only scenery,
# never combat warnings, the player's silhouette, or the HUD.
enum Place { WALK, ROOKERY, CHOIR, FERRY, BELFRY }
@export var place := Place.WALK
@export_range(0.,1.5,.05) var parallax := 1.
@export_range(0.,1.5,.05) var weather := 1.
const BOAT := preload("res://godot/ferry.svg")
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
	# Windows below the flood line disappear into the reflection.
	for i in 9:
		var x := float(i*167-49)+offset
		if i in [1,4,7]:continue
		var y := 483.+sin(i*2.41)*32.
		var apex:=Vector2(x+72,y-63.-(i%3)*32.)
		var wall:=Color("24293a").lerp(Color("0e1d2f"),night)
		var trim:=Color("7b5947").lerp(Color("395063"),night)
		draw_rect(Rect2(x,y-4,155,160),wall)
		var left:=Vector2(x-11,y)
		var right:=Vector2(x+165,y)
		polygon([left,apex,right],INK)
		polygon([left,apex,Vector2(x+72,y)],wall)
		for k in 6:
			var h:=k/7.
			draw_line(left.lerp(apex,h),right.lerp(apex,h),Color("54637144"),2.)
		draw_polyline(PackedVector2Array([left,apex,right]),trim,3.,true)
		draw_line(apex,apex-Vector2(0,35),INK,3.)
		draw_circle(apex-Vector2(0,25),4,trim)
		draw_rect(Rect2(x+114,y-69,19,52),INK)
		draw_rect(Rect2(x+111,y-73,25,6),trim)
		if i%3==2:
			draw_circle(Vector2(x+72,y-29),16,trim)
			draw_circle(Vector2(x+72,y-29),14,INK)
			for k in 6:
				draw_circle(Vector2(x+72,y-29)+Vector2.from_angle(k*TAU/6.)*8,3.3,trim)
		else:
			for j in [-1,0,1]:
				var sill:=Vector2(x+72+j*22,y-18)
				draw_rect(Rect2(sill-Vector2(6,23),Vector2(12,27)),INK)
				draw_circle(sill-Vector2(0,23),6,INK)
		for j in 5:
			var corner:=Vector2(x+14+j*28,y+20)
			var lit:=(i*3+j)%5==0
			var color:=Color("e1a154") if lit else INK
			draw_circle(corner+Vector2(7,0),7,color)
			draw_rect(Rect2(corner,Vector2(14,46)),color)
			draw_line(corner+Vector2(0,13),corner+Vector2(14,13),wall,3.)
			draw_line(corner+Vector2(7,-6),corner+Vector2(7,46),wall,2.)
			if lit:halo(corner,46,Color("ffbc7344"))
		draw_line(left,right,trim,4.)
		draw_line(left+Vector2.DOWN*6,right+Vector2.DOWN*6,INK,3.)
		halo(Vector2(x,493),163,Color("91aebc44"))
	var anchor:=Vector2(-75.+offset,172)
	rope(anchor,anchor+Vector2(602,-58),106.)
	rope(anchor+Vector2(602,-58),anchor+Vector2(732,-240),-55.)
	for i in 9:
		var t:=.14+i*.075
		var a:=anchor+Vector2(t*602,424*t*(1.-t)-58*t)
		var height:=42.+21.*sin(i*4.)
		var hem:=a+Vector2(11.+8.*sin(elapsed*2.+i),height)
		var seam:=Vector2(32,32*((424-848*t)-58)/602)
		polygon([a,a+seam,hem+seam,hem+Vector2(15,3),hem],Color("963d3d") if i%3==0 else Color("e7c894"))
		draw_line(hem+Vector2.UP*6,hem+seam+Vector2.UP*6,Color("69434599"),2.)

func rookery():
	var origin:=Vector2(640+offset,235)
	for i in 3:
		var a:=origin+Vector2(-782,i*120-186)
		rope(a,a+Vector2(1570,52),135.+i*24,4.)
	var age:=elapsed-startled
	for i in 124:
		var row:=i%3
		var t:=.05+.9*fmod(i*.618,1.)
		var home:=origin+Vector2(-782+1570*t,row*120-191+52*t+4*t*(1-t)*(135.+row*24))
		var flight:=clampf((age-.001*absf(home.x-flock_center)-.04*(i%5))*.74,0.,1.)
		var distance:=flight*(1.-smoothstep(3.5,6.,age))
		var wing:=sin(elapsed*(8.+i%7)+i)
		var at:=home+Vector2(signf(home.x-flock_center)*(190.+i%15*11),-130.-i%9*36+18*sin(i+elapsed*2))*distance
		var tint:=Color("131b2a") if i%9 else Color("f4dfae")
		draw_circle(at,3.+i%3,tint)
		if distance>.02:
			var tip:=Vector2(11,wing*10)
			draw_polyline(PackedVector2Array([at+Vector2(-tip.x,tip.y),at+Vector2(-5,wing*7-3),at,at+Vector2(5,wing*7-3),at+tip]),tint,2.2,true)
		else:
			draw_circle(at+Vector2(2,-4),2.5,tint)

func choir():
	for side in [-1,1]:
		var origin:=Vector2(640+side*456+offset*.45,187)
		for i in 5:
			var a:=origin+Vector2(i*20-40,0)
			var b:=a+Vector2(-side*(300+sin(elapsed*.6+i)*21),455)
			var hue:Color=[Color("ffb362"),Color("8be3ef"),Color("f099c6")][i%3]
			polygon([a,a+Vector2.RIGHT*13,b+Vector2.RIGHT*78,b],Color(hue,.05+.019*sin(elapsed+i)))
		halo(origin,132,Color("827bef40"))
	# Light spills through the surviving panes of the painted rose window.
	var rose:=Vector2(617.+offset*.68,118)
	for i in 16:
		var ray:=Vector2.from_angle(TAU*i/16)
		if i in [4,5,6,13]:continue
		var tint:=Color("92dcff") if i%2 else Color("ffa69b")
		halo(rose+ray*61,37,Color(tint,.26+.08*sin(elapsed*1.3+i)))
	halo(rose,130,Color("b4d9ff54"))
	for i in 21:
		var t:=fmod(elapsed*(.36+.015*i)+i*.61,1.)
		var x:=fmod(i*307.+64,1280.)+offset
		var y:=minf(553.,75.+810.*t*t)
		if y<553:
			draw_line(Vector2(x,y-11),Vector2(x,y),Color("bbecffad"),1.3)
		else:
			draw_set_transform(Vector2(x,551),0,Vector2(1,.17))
			draw_circle(Vector2.ZERO,1.+(t-.76)*88.,Color("c6ffff80"),false,2.)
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
	draw_texture_rect(BOAT,Rect2(-344,-269,688,280),false,Color.WHITE.lerp(Color("9fbbd5"),night))
	draw_set_transform(Vector2.ZERO)
	for x in [-228,215]:
		lantern(at+Vector2(x,-190).rotated(tilt)*.89,56,.72)
	halo(at+Vector2(-18,-122),108,Color("ffd29331"))
	for i in 8:
		var w:=fmod(elapsed*.25+i*.13,1.)
		halo(at+Vector2(120+126*w,-208-143*w),32+58*w,Color("dee6ec",.22*(1.-w)))

func gear(at:Vector2,r:float,angle:float):
	var metal:=Color("102332")
	draw_set_transform(at,angle)
	for i in 32:
		var u:=Vector2.from_angle(i*TAU/32.)
		var v:=u.orthogonal()
		polygon([u*(r-4)-v*12,u*(r+21)-v*9,u*(r+21)+v*9,u*(r-4)+v*12],metal)
		if i%4==0:
			draw_line(Vector2.ZERO,u*r,metal,23.)
			draw_line(u*31,u*(r-28),Color("684b3c"),3.)
	draw_circle(Vector2.ZERO,r-14,metal,false,30.,true)
	draw_circle(Vector2.ZERO,r-5,Color("956c46"),false,3.,true)
	draw_circle(Vector2.ZERO,40,metal)
	draw_circle(Vector2.ZERO,30,BRASS,false,4.)
	for i in 16:
		draw_circle(Vector2.from_angle(i*TAU/16)*(r-16),3.,BRASS)
	draw_set_transform(Vector2.ZERO)

func belfry():
	for side in [-1,1]:
		gear(Vector2(640+side*683+offset,235),218.,side*elapsed*.087)
	var pulse:=fmod(elapsed,10.)
	if pulse>8. and pulse<8.35:
		var power:=(1.-(pulse-8.)/.35)*weather
		var point:=Vector2(795,0)
		for i in 12:
			var end:=point+Vector2(sin(i*17.)*45-13,29)
			draw_line(point,end,Color("bde7ff",power),3.)
			point=end
		halo(Vector2(765,135),510,Color("cbe6ff",.37*power))

func _draw():
	if game.mode=="title":return
	match place:
		Place.WALK: walk()
		Place.ROOKERY: rookery()
		Place.CHOIR: choir()
		Place.FERRY: ferry()
		Place.BELFRY: belfry()
	if place in [Place.FERRY,Place.BELFRY]:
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
