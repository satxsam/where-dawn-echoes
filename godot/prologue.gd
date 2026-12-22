extends Node2D

# World and Front draw on opposite sides of Tide's screen-space reflection.
# AnimationPlayer owns the clock, so scrubbing the timeline also moves the rain.
signal finished
const SHEET := preload("res://art/story.webp")
const DAY := preload("res://art/harbor-dawn.png")
const CITY := preload("res://art/harbor-dusk.png")
const COVER := preload("res://art/answer.png")
const BOAT := preload("res://godot/ferry.svg")
const PROPS := preload("res://art/props.webp")
const INK := Color("050e19")
const LIGHT := Color("fff3cd")
const GOLD := Color("ffd285")
const JADE := Color("94ffe5")
var seconds := 0.
var atlas:Dictionary = load("res://art/story.json").data
var face := SystemFont.new()
var glow := GradientTexture2D.new()
var room
@onready var front:Node2D = $Front

func _ready():
	face.font_names = PackedStringArray(["Georgia","Times New Roman","DejaVu Serif"])
	var gradient:=Gradient.new()
	gradient.offsets=PackedFloat32Array([0,.32,1])
	gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.37),Color.TRANSPARENT])
	glow.width=192
	glow.height=192
	glow.gradient=gradient
	glow.fill=GradientTexture2D.FILL_RADIAL
	glow.fill_from=Vector2(.5,.5)
	glow.fill_to=Vector2(1.,.5)
	front.draw.connect(foreground)
	$Timeline.animation_finished.connect(func(_clip): finished.emit())
	$Timeline.play("Three notes")
	set_levels()
	if room==null or room.audio.playback:
		$Strings.play()
		$Calls.play()
	update_shot()

func set_levels():
	var sound:bool=room==null or not room.muted
	$Calls.volume_linear = 1. if sound else 0.
	$Strings.volume_linear = 1. if sound and (room==null or room.audio.music_enabled) else 0.

func _process(_dt):
	set_levels()
	update_shot()

func update_shot():
	$Tide.visible=seconds>=6.2 and seconds<19.3
	$Tide.position.y=lerpf(628.,413.,smoothstep(6.2,12.9,seconds))
	$Tide.size.y=720.-$Tide.position.y
	$Tide.material.set_shader_parameter("seconds",seconds)
	queue_redraw()
	front.queue_redraw()

func _exit_tree():
	$Calls.stop()
	$Strings.stop()

func halo(layer:Node2D, at:Vector2, radius:float, color:Color):
	layer.draw_texture_rect(glow,Rect2(at-Vector2.ONE*radius,Vector2.ONE*radius*2),false,color)

func actor(clip:String, at:Vector2, index:int, factor:float, direction:=1, opacity:=1.):
	var frames:Array=atlas[clip]
	var r:Array=frames[clampi(index,0,frames.size()-1)]
	draw_set_transform(at,0,Vector2(factor*direction,factor))
	draw_texture_rect_region(SHEET,Rect2(r[4],r[5],r[2],r[3]),Rect2(r[0],r[1],r[2],r[3]),Color(Color.WHITE,opacity))
	draw_set_transform(Vector2.ZERO)

func skyline(tex:Texture2D, zoom:float, drift:Vector2, tint:=Color.WHITE):
	var size:=Vector2(1280,720)*zoom
	draw_texture_rect(tex,Rect2(Vector2(640,360)-size*.5+drift,size),false,tint)

func roof(center:Vector2, size:float, tint:Color):
	draw_set_transform(center,0,Vector2.ONE*size)
	draw_colored_polygon(PackedVector2Array([Vector2(-334,0),Vector2(334,0),Vector2(530,315),Vector2(-530,315)]),tint.darkened(.62))
	# Offset rows of clay tiles grow towards the viewer.
	for row in 9:
		var y:=row*34.
		var width:=26.+row*1.62
		var end:=334.+y*.62
		for i in range(-14,14):
			var x:=i*width+(row%2)*width*.5
			if absf(x)>end-6:continue
			var shade:=.73+.14*sin(i*38.2+row*73.6)
			var tile:=PackedVector2Array([Vector2(x-width*.46,y),Vector2(x+width*.46,y),Vector2(x+width*.49,y+24),Vector2(x,y+32),Vector2(x-width*.49,y+24)])
			draw_colored_polygon(tile,tint.darkened(1.-shade+row*.044))
			draw_polyline(PackedVector2Array([tile[4],tile[3],tile[2]]),Color("ffb36b51"),1.2,true)
			draw_line(tile[0]+Vector2(3,4),tile[4]+Vector2(4,-4),Color("f599642f"),2.)
	for side in [-1,1]:
		var top:=Vector2(side*329,0)
		var bottom:=Vector2(side*522,315)
		draw_line(top,bottom,tint.darkened(.44),24.,true)
		draw_line(top,bottom,tint.lightened(.15),2.,true)
	draw_rect(Rect2(-340,-10,680,14),tint.darkened(.16))
	for x in range(-340,340,34):
		draw_line(Vector2(x,-8),Vector2(x,4),tint.darkened(.52),2.)
	draw_line(Vector2(-340,-9),Vector2(340,-9),Color("f2b87fbe"),2.,true)
	draw_set_transform(Vector2.ZERO)

func notes(at:Vector2, start:float, color:Color, dir:float):
	for delay in [0.,.46,.83]:
		var t:float=seconds-start-delay
		if t<0 or t>1.:continue
		var p:=at+Vector2(dir*57.*t,-24*t)
		halo(self,p,38.,Color(color,.65*(1.-t)))
		var angle:=0. if dir>0 else PI
		draw_arc(p,9.+33.*t,angle-.79,angle+.72,24,Color(color,(1.-t)*.96),3.,true)

func rooftop():
	var zoom:=smoothstep(0,6.2,seconds)
	skyline(DAY,1.19+.06*zoom,Vector2(-91.-18*zoom,-22),Color("ffddb0"))
	halo(self,Vector2(633,248),420,Color("ffbe6788"))
	var ledge:=Vector2(640,460+zoom*20)
	roof(ledge,1.44+.14*zoom,Color("863e36"))
	var left:=ledge-Vector2(132.+zoom*21,3.)
	var right:=ledge+Vector2(132.+zoom*21,-3.)
	actor("red",left,posmod(int((seconds-1.18)*8.),24),.92+zoom*.12)
	actor("sea",right,posmod(int((seconds-3.84)*8.),24),.76+zoom*.10,-1)
	notes(left+Vector2(84,-149),1.18,GOLD,1.)
	notes(right+Vector2(-66,-119),3.84,JADE,-1.)

func flood():
	var u:=smoothstep(6.2,12.9,seconds)
	skyline(DAY,1.19,Vector2(-58+84*u,-39))
	skyline(CITY,1.19,Vector2(-58+84*u,-39),Color(1,1,1,.23+.77*u))
	draw_rect(Rect2(0,0,1280,720),Color(.03,.1,.18,.24+.25*u))
	for i in 3:
		var x:=i*551.+6.+66.*u
		var y:=314.+57.*u if i==1 else 407.+44.*sin(1.81*i)+75.*u
		roof(Vector2(x,y),.72,Color("38354c"))
		var post:=Vector2(x+86,y)
		draw_line(post,post-Vector2(0,131),INK,7.)
		draw_line(post-Vector2(12,121),post-Vector2(-62,121),INK,6.)
		var lamp:=post+Vector2(49+7*sin(i+seconds*2.),-79)
		draw_line(post+Vector2(49,-121),lamp,INK,2.)
		draw_rect(Rect2(lamp-Vector2(14,19),Vector2(28,38)),INK)
		draw_rect(Rect2(lamp-Vector2(8,12),Vector2(16,24)),GOLD)
		halo(self,lamp,105.,Color("ffba51ac"))
	var child:=Vector2(546.+66*u,314.+57.*u)
	actor("sea",child,posmod(int(seconds*8.),24),.46,-1)
	notes(child-Vector2(43,79),8.15,JADE,-1.)

func crossing():
	var u:=smoothstep(12.9,19.3,seconds)
	skyline(CITY,1.41,Vector2(174.-119.*u,-138.),Color("7993ad"))
	draw_rect(Rect2(0,0,1280,720),Color("1227388f"))
	var at:=Vector2(434.+496.*u,417+4*sin(seconds*2.))
	var size:=.98-.56*u
	draw_set_transform(at,.012*sin(seconds*1.4),Vector2.ONE*size)
	draw_texture_rect(BOAT,Rect2(-344,-269,688,280),false,Color.WHITE.lerp(Color("7589a7"),u))
	draw_set_transform(Vector2.ZERO)
	halo(self,at+Vector2(-17,-115)*size,109*size,Color("ffcc7788"))
	for i in 9:
		halo(self,Vector2(i*211.-300.+190*u,366+sin(i*26.)*53.),353,Color(.33,.49,.6,.24+.24*u))

func meeting():
	var u:=smoothstep(19.3,26.7,seconds)
	skyline(CITY,1.38-.2*u,Vector2(79.-31.*u,-94.+32*u),Color("8293b6"))
	draw_rect(Rect2(0,0,1280,720),Color("06122463"))
	var ledge:=Vector2(768-52*u,537)
	draw_texture_rect_region(PROPS,Rect2(ledge.x-640,457,1400,301),Rect2(8,15,1520,329))
	var emerge:=smoothstep(21.28,22.99,seconds)
	var owl:=Vector2(315+195.*emerge,271+sin(seconds*3.6)*12.)
	var turn:=smoothstep(22.72,23.55,seconds)
	actor("listen",ledge,roundi(7*turn),1.19-.16*u,1)
	halo(self,owl,158,Color(JADE,.58*emerge))
	actor("spirit",owl,int(seconds*17)%16,.59,1,emerge)
	notes(owl+Vector2(32,-7),22.83,JADE,1.)

func home():
	var u:=smoothstep(26.7,32.,seconds)
	skyline(COVER,1.08-.08*u,Vector2(-24.+24.*u,22.-22.*u))

func _draw():
	if seconds<6.2:rooftop()
	elif seconds<12.9:flood()
	elif seconds<19.3:crossing()
	elif seconds<26.7:meeting()
	else:home()

func caption(line:String, y:float, size:int, alpha:float, color:=LIGHT, center:=640.):
	var pos:=Vector2(center-.5*face.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,y)
	front.draw_string(face,pos+Vector2(0,3),line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(INK,.92*alpha))
	front.draw_string(face,pos,line,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color,alpha))

func feather():
	var u:=smoothstep(13.6,17.8,seconds)
	var at:=Vector2(333+137*u+58*sin(u*TAU),98+318*u)
	halo(front,at,54,Color(GOLD,.62))
	if u<1.:
		front.draw_set_transform(at,.64*sin(u*TAU*2)+u)
		front.draw_colored_polygon(PackedVector2Array([Vector2(0,-27),Vector2(10,-10),Vector2(6,3),Vector2(0,17),Vector2(-8,6),Vector2(-3,3),Vector2(-10,-5)]),GOLD)
		front.draw_line(Vector2(0,-19),Vector2(0,26),LIGHT,2.,true)
	else:
		var ripple:=seconds-17.8
		front.draw_set_transform(at,0,Vector2(1,.21))
		front.draw_circle(Vector2.ZERO,6.+ripple*91,Color(GOLD,maxf(0.,1.-ripple)),false,3.,true)
	front.draw_set_transform(Vector2.ZERO)

func foreground():
	var t:=seconds
	var rain:=smoothstep(5.3,8.7,t)*(1.-smoothstep(16.,19.,t))
	for i in int(259*rain):
		var pt:=Vector2(fposmod(i*139.-t*178,1310.),fmod(i*307.+t*672,720.))
		front.draw_line(pt,pt+Vector2(-6,25),Color("ceeaff6d"),1.1,true)
	if t>=13.6 and t<19.3:feather()
	for i in 46:
		var at:=Vector2(fposmod(i*191.+t*(7+i%19),1280.),720-fmod(i*113.+t*(10+i%13),720.))
		front.draw_circle(at,1.+i%3*.49,Color(GOLD,(1.-rain)*(.43+.31*sin(t+i))))
	front.draw_rect(Rect2(0,0,1280,62),INK)
	front.draw_rect(Rect2(0,595,1280,125),INK)
	for line in [
		[.39,5.93,"My brother and I could whistle our address."],
		[6.57,9.7,"When the streets went under, we climbed onto the roofs."],
		[9.82,12.76,"We took turns calling the ferry."],
		[13.33,18.31,"I heard him calling until morning."],
		[19.69,22.49,"Years later, I still whistled it."],
		[27.,31.71,"Whistle in one world. Listen in the other."]]:
		if t>=line[0] and t<line[1]:
			caption(line[2],655,29,smoothstep(line[0],line[0]+.42,t)*(1.-smoothstep(line[1]-.38,line[1],t)))
	if t>26.7:
		var a:=smoothstep(27.48,28.62,t)
		caption("W H E R E",241,24,a,GOLD,265.)
		caption("Dawn Echoes",331,69,a,LIGHT,265.)
	var fade:=maxf(1.-smoothstep(0.,.5,t),smoothstep(31.27,32.,t))
	for cut in [6.2,12.9,19.3,26.7]:
		fade=maxf(fade,1.-smoothstep(0.,.36 if cut!=19.3 else .86,absf(t-cut)))
	front.draw_rect(Rect2(0,0,1280,720),Color(INK,fade))
	if room!=null:
		front.draw_string(ThemeDB.fallback_font,Vector2(1132,693),"A / Menu   Skip" if room.pad else "Enter / Esc   Skip",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("92aaba"))
