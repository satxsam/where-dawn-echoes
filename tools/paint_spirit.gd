extends SceneTree
# Offline renderer for the echo. Work in a 320 x 256 cell with the shoulder
# near the pivot. Bake the layers together so fading never shows hidden seams.
const SIZE := Vector2i(320,256)
const COLS := 8
const ROWS := 6
const HEADER := """<svg width="320" height="256" viewBox="-210 -132 320 256" xmlns="http://www.w3.org/2000/svg">
<defs>
 <linearGradient id="plume" x2="0.3" y2="1">
  <stop stop-color="#92fff0"/><stop offset=".55" stop-color="#49b1b8"/><stop offset="1" stop-color="#266887"/>
 </linearGradient>
 <linearGradient id="train" x1="1" y1="0" x2="0" y2=".8">
  <stop stop-color="#246783"/><stop offset=".52" stop-color="#3893a2"/><stop offset="1" stop-color="#97eeda"/>
 </linearGradient>
 <linearGradient id="snow" x1="1" y1="0" x2="0" y2=".58">
  <stop stop-color="#f1fff3"/><stop offset=".42" stop-color="#b6fff1"/><stop offset="1" stop-color="#4dbcc5"/>
 </linearGradient>
 <linearGradient id="silk" x1="1" y1="0" x2="0" y2=".2">
  <stop stop-color="#c8fff1"/><stop offset=".3" stop-color="#53d8ce"/><stop offset=".76" stop-color="#2a92a7"/><stop offset="1" stop-color="#7de9dc"/>
 </linearGradient>
</defs>
<g stroke-linejoin="round" stroke-linecap="round">
"""
var svg: String

func pt(v: Vector2) -> String:
	return "%.2f %.2f " % [v.x,v.y]

func path(shape: String, fill: String, edge: String="none", weight:=1.0):
	svg+='<path d="%s" fill="%s" stroke="%s" stroke-width="%.2f"/>' % [shape,fill,edge,weight]

# Each feather has a bowed shaft, tapered vanes and a thin lit leading edge.
func feather(a:Vector2, tip:Vector2, breadth:float, bow:float, fill:String, edge:String):
	var d:=tip-a
	var n:=Vector2(-d.y,d.x).normalized()
	var mid:=a+d*.51+n*bow
	var left:=mid+n*breadth
	var right:=mid-n*breadth
	var rim:="M"+pt(a+n*breadth*.29)+"Q"+pt(left+n*breadth*.32)+pt(tip)
	path(rim+"Q"+pt(right-n*breadth*.32)+pt(a-n*breadth*.32)+"Z",fill,"#296582",1.65)
	path(rim,"none",edge,1.95)
	path("M"+pt(a+d*.19)+"Q"+pt(mid)+pt(tip-d*.15),"none","#b3ffef",.82)

func wing(phase:float, fold:float, far:bool):
	# The leading joint starts the upstroke. The long primaries follow it.
	var stroke:=sin(phase)
	var flex:=sin(phase-.68)
	var reach:=cos(phase)
	var lift:=.86 if far else 1.0
	var root:=Vector2(14,-5)
	var wrist:=Vector2(-45-9*reach,6+lift*35*stroke)
	wrist=wrist.lerp(Vector2(-12,16),fold)
	var outline:="#70c6c8" if far else "#afffef"
	for i in range(6,-1,-1):
		var t:=i/6.
		var rise:=lift*(52*stroke+40*flex)
		var tip:=Vector2(-144+87*t+10*reach, rise*(1.-.66*t)+t*51+6)
		if far:tip+=Vector2(20,-24)
		tip=tip.lerp(Vector2(-39+44*t,73-33*t),fold)
		var base:=wrist.lerp(root,.07+.8*t)
		feather(base,tip,15.-3.*fold,12.+t*4,"url(#train)" if far else "url(#plume)",outline)
	for i in range(5,-1,-1):
		var t:=i/5.
		var tip:=wrist.lerp(root,.78*t)+Vector2(-42+12*t, lift*flex*20+17*t)
		tip=tip.lerp(Vector2(-24+29*t,46-15*t),fold)
		feather(root,tip,13.-2*fold,11.,"#368398" if far else "url(#train)",outline)
	feather(root,wrist+Vector2(-12,0),16.,11.,"url(#plume)",outline)

func scarf(phase:float,fold:float):
	# Two silk strips with a travelling wave. Their roots stay pinned under the face.
	for tail in 2:
		var upper:=""
		var lower:=""
		var shine:=""
		for i in 33:
			var t:=i/32.
			var wave:=sin(phase-6.7*t+tail*1.22)
			var x:=17.-t*(196.-tail*47.)*(1.-.60*fold)
			var y:=-8.-sin(PI*t)*13.+wave*(6.+15*t)+tail*12*t
			y=lerpf(y,-9.+60*t+wave*5*t,fold)
			var w:=(9.+3.*cos(t*9.-phase))*(1.-pow(t,7))*(1.-.22*tail)
			upper+=pt(Vector2(x,y-w))
			lower=pt(Vector2(x,y+w))+lower
			shine+=pt(Vector2(x,y-w*.64))
		path("M"+upper+lower+"Z","url(#silk)","#9af8eb",1.7)
		path("M"+shine,"none","#cbfff3",.98)

func mask_shape(phase:float,fold:float):
	var nod:=3.*sin(phase+.5)+fold*6.*cos(phase)
	svg+='<g transform="rotate(%.2f 21 -14)">' % nod
	# The swept crown and single eye follow the owl on the cover.
	path("M-11 -36 Q-12 -60 19 -62 Q49 -63 58 -38 Q62 -23 46 -10 L41 -2 L24 -10 L0 -6Z","url(#snow)","#d6fff3",2.2)
	for j in range(4,-1,-1):
		var end:=Vector2(-55+j*4,-73+j*15+3*sin(phase+.28*j))
		end.x+=fold*19
		feather(Vector2(25,-51+j*8),end,10.+j*.8,-13.,"url(#snow)","#d1fff2")
	path("M10 -49 Q28 -69 51 -47 Q57 -40 58 -30 L48 -20 L47 -10 Q27 -7 15 -24 L17 -21 Q8 -34 10 -49","url(#snow)")
	path("M56 -36 Q69 -31 69 -25 L55 -26 L49 -21 Z","#8de2df","#dafff6",1.6)
	path("M26 -52 Q46 -43 54 -33 Q53 -24 43 -24 Q32 -24 26 -52Z","#67bbbf")
	var blink:=maxf(0.,cos(phase)-.91)/.09 if fold>.8 else 0.
	svg+='<g transform="translate(42 -36) scale(1 %.3f)">' % (1.-blink*.92)
	path("M-10 -11 Q4 -8 10 2 Q10 12 2 11 Q-9 9 -10 -11Z","#0b2844","#e9fff6",1.4)
	svg+='<circle cx="3" cy="-1" r="2.6" fill="#faffee"/></g></g>'

func paint(phase:float,fold:float)-> Image:
	svg=HEADER
	wing(phase,fold,true)
	for i in range(5,-1,-1):
		var end:=Vector2(-131+i*19,49+sin(i*.62)*28.+7.*sin(phase-.17*i))
		end=end.lerp(Vector2(-45+i*9,66-i*3),fold)
		feather(Vector2(13,-4),end,18,14,"url(#train)","#89ded7")
	path("M-49 9 Q-15 -16 18 -28 L46 -9 Q43 32 0 48 L3 37 L-30 52 L-21 32 L-56 34Z","url(#plume)","#abfcec",2.1)
	wing(phase,fold,false)
	mask_shape(phase,fold)
	scarf(phase,fold)
	path("M-10 -21 Q24 -26 45 -8 L41 2 Q16 -12 -14 -3 Q10 -14 29 -9 Q12 -19 -10 -21Z","url(#silk)","#defdf0",2)
	svg+="</g></svg>"
	var image:=Image.new()
	var err:=image.load_svg_from_string(svg,2.)
	assert(err==OK)
	image.resize(SIZE.x,SIZE.y,Image.INTERPOLATE_LANCZOS)
	return image

func _initialize():
	var atlas:=Image.create_empty(SIZE.x*COLS,SIZE.y*ROWS,false,Image.FORMAT_RGBA8)
	for i in COLS*ROWS:
		var phase:=TAU*(i%32)/32. if i<32 else TAU*(i-32)/16.
		var frame:=paint(phase,0. if i<32 else 1.)
		var bounds:=frame.get_used_rect()
		if bounds.position.x<2 or bounds.position.y<2 or bounds.end.x>=SIZE.x-2 or bounds.end.y>=SIZE.y-2:
			push_error("Clipped silhouette at %d %s" % [i,bounds])
			quit(1)
			return
		atlas.blit_rect(frame,Rect2i(Vector2i.ZERO,SIZE),Vector2i(i%COLS,floori(float(i)/COLS))*SIZE)
	if atlas.save_png("res://art/echo-flight.png")!=OK:
		quit(1)
		return
	print("Baked 32 flight and 16 resting poses.")
	quit()
