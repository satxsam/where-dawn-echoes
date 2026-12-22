extends RefCounted

# The call takes its own three beats. The player can queue a world shift
# during that phrase or take as long as they like afterwards.
const ONSETS := [.02,.48,.85]
const CALL_LENGTH := 1.78
var elapsed := 0.
var requested := false
var answering := false
var dark: bool
var last_memory: bool
var perch: Vector2

func _init(room):
	dark=room.p.dark
	last_memory=room.chapters>1 and room.chapter==room.chapters and room.previous_feathers+int(room.feather)==room.chapters
	var p=room.p
	p.face=1 if p.pos.x<640. else -1
	perch=p.pos+Vector2(p.face*254,-105)
	p.running=false
	p.swing=0.
	p.reload=0.
	p.dash=0.
	p.land=0.
	p.listen=0.
	room.clear_echo()
	room.sound("whistle")

func advance(room, dt:float, shift:bool):
	elapsed+=dt
	room.p.shift=maxf(0.,room.p.shift-dt)
	if not answering:
		requested=requested or shift
		if elapsed>=CALL_LENGTH and requested:
			answering=true
			elapsed=0.
			room.p.dark=not dark
			room.p.shift=.50
			room.change_world(true)
			room.sound("homeward" if last_memory else "reply")
	elif elapsed>=(4.6 if last_memory else 2.13):
		room.mode="clear"

func hint(room) -> String:
	var key: String="LB" if room.pad else "L"
	var other: String="Dawn" if dark else "Dusk"
	if answering:return "Two voices carry over the water." if last_memory else "Your echo answers in "+other+"."
	if requested:return "Listen for the reply in "+other+"…"
	return key+"    Shift to "+other+" to hear your echo answer."

func draw(stage,room):
	var from:Vector2=room.p.pos+Vector2(room.p.face*31,-60)
	var to:Vector2=perch+Vector2(0,sin(elapsed*4)*7)
	var color:Color=stage.MOON if dark else stage.GOLD
	var n:float=elapsed
	if answering:
		color=stage.TEAL
		if last_memory and n>=2.26:
			n-=2.26
			color=stage.GOLD
		else:
			var swap:=from
			from=to
			to=swap
	stage.glow(to,78.,Color(color,.27))
	for i in 3:
		var at:=from.lerp(to,(i+1.)/4.)-Vector2(0,17+i*9)
		var age:float=n-ONSETS[i]
		var tint:Color=color if age>=0. else stage.DIM
		stage.draw_circle(at,9.,stage.INK)
		stage.draw_circle(at,9.,tint,false,1.5,true)
		if age>=0.:
			stage.glow(at,31.,Color(tint,.75))
			stage.diamond(at,5.,stage.PAPER)
			if age<.53:
				stage.draw_circle(at,11.+45*age,Color(tint,1.-age/.53),false,1.8,true)
	var wait:bool=not answering and elapsed>CALL_LENGTH
	if wait:
		stage.sigil(perch-Vector2(0,55),not dark)
	var connect:=clampf(n/1.28,0.,1.)
	if connect<1.:
		var note:=from.lerp(to,connect)-Vector2(0,34*sin(PI*connect))
		stage.glow(note,38.,color)
		stage.diamond(note,5.,stage.PAPER)
