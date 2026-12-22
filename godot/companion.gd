extends RefCounted

# The spirit only observes the simulation. It never counts as a second body
# on a seal. Reprise still starts on its first recorded frame.
const SHEET := preload("res://art/story.webp")
var atlas:Dictionary = load("res://art/story.json").data
var pos:Vector2
var face := 1
var time := 0.
var state := "follow"
var puzzle_time := 0.
var perched := 0.
var flight := 0.
var departure:Vector2
var arrival:Vector2
var feather_time := 0.
var noticed := false

func _init(at:Vector2):
	pos=at+Vector2(-49,-106)

func reprise(at:Vector2):
	departure=pos
	arrival=at-Vector2(0,51)
	flight=.22
	perched=0.
	state="reprise"

func update(room, dt:float):
	if room.mode!="play":return
	var p=room.p
	time+=dt
	puzzle_time=puzzle_time+dt if room.puzzle() else 0.
	if room.crossing!=null:
		state="reply"
		flight=0.
		perched=0.
		face=-p.face
		var reply:Vector2=room.crossing.perch+Vector2(0,sin(time*4.)*7.)
		pos=pos.lerp(reply,1.-exp(-dt*6.))
		return
	if state=="reprise":
		flight=maxf(0.,flight-dt)
		if not room.ghost.is_empty():arrival=room.ghost.pos-Vector2(0,51)
		pos=departure.lerp(arrival,smoothstep(0.,.22,.22-flight))
		pos.y-=40.*sin(PI*flight/.22)
		if not room.tape.is_empty() or flight>0.:
			if flight==0. and not room.ghost.is_empty():
				pos=room.ghost.pos-Vector2(0,51)
			return
		state="follow"
	var target:Vector2=p.pos+Vector2(-53*p.face,-106+7*sin(time*3.))
	var speed:=7.
	face=p.face
	state="follow"
	var feather:Vector2=room.get_node("Feather").position
	var dist:float=(p.pos-Vector2(0,42)).distance_to(feather)
	if dist>294.:noticed=false
	if not room.feather and not noticed and dist<215.:
		noticed=true
		feather_time=1.56
	feather_time=maxf(0.,feather_time-dt)
	var danger=null
	for e in room.guards:
		if e.phase=="warn" and (e.kind!="bat" or p.dark) and (danger==null or e.timer<danger.timer):
			danger=e
	if p.dash>0:
		state="dash"
		speed=2.8
	elif danger!=null:
		state="watch"
		face=1 if danger.pos.x>p.pos.x else -1
		target=p.pos+Vector2(-face*36,-119+4*sin(time*22))
		speed=11.
	elif puzzle_time>5. and fmod(puzzle_time-5.,7.)<2.8:
		state="guide"
		var i:=1 if room.on_seal(p,0) else 0
		target=room.seals[i]+Vector2(44*sin(time*4.),-58+7*cos(time*5.))
		face=1 if pos.x<target.x else -1
		speed=4.8
	elif not room.feather and feather_time>0. and dist<245.:
		state="circle"
		var angle:float=(1.56-feather_time)*TAU
		target=feather+Vector2(cos(angle)*51,sin(angle)*29)
		face=1 if pos.x<target.x else -1
		speed=10.
	elif p.health<=2 and p.resting>.38:
		state="nuzzle"
		target=p.pos+Vector2(p.face*(-23.+5*sin(time*5)),-71+3*cos(time*5))
	elif p.resting>1.48 and p.listen<=0.:
		state="perch"
		target=p.pos+Vector2(-p.face*29,-57+sin(time*3.))
	target.x=clampf(target.x,22,1258)
	target.y=clampf(target.y,89,570)
	pos=pos.lerp(target,1.-exp(-speed*dt))
	var folding:=state in ["perch","nuzzle"] and pos.distance_to(target)<12.
	perched=move_toward(perched,1. if folding else 0.,dt*5.)

func draw(stage, room):
	if room.p.health<=0:return
	var alpha:float=.24+.76*room.p.charge
	if state=="reprise":
		if flight<=0.:return
		alpha=minf(1.,flight/.09)
		stage.draw_line(pos,arrival,Color("91ffe963"),2.,true)
		stage.glow(arrival,73.,Color(stage.TEAL,alpha*.52))
	var frame:=int(time*(24. if state in ["dash","watch"] else 16.))
	var scale_factor:=.258-.021*perched
	var tone:Color=stage.TEAL
	if state=="guide":tone=stage.MOON if room.on_seal(room.p,0) else stage.GOLD
	stage.glow(pos,49.,Color(tone,.55*alpha))
	if state=="guide":
		stage.draw_circle(pos,28.+3.*sin(time*4),Color(tone,.7),false,1.4,true)
	if state=="watch":
		stage.draw_arc(pos,25.,-2.,-.9,16,Color(stage.GOLD,alpha),1.6,true)
	if perched>.5:
		var r:Array=atlas.perch[int(time*5)%atlas.perch.size()]
		stage.draw_set_transform(pos,0,Vector2(face*scale_factor,scale_factor))
		stage.draw_texture_rect_region(SHEET,Rect2(r[4],r[5],r[2],r[3]),Rect2(r[0],r[1],r[2],r[3]),Color(Color.WHITE,alpha))
		stage.draw_set_transform(Vector2.ZERO)
	else:
		stage.pose(stage.CAST[stage.style],stage.cast.spirit,["travel",float(frame%16)/16.],pos,face,43./stage.cast.spirit.pixels,Color(Color.WHITE,alpha))
