extends RefCounted
# The same shoulder pivot is used in the prologue, Echo menu and room.
# Rebuild the transparent frames with tools/paint_spirit.gd.
const SHEET := preload("res://art/echo-flight.png")
const CELL := Vector2(320,256)
const PIVOT := Vector2(210,132)

static func draw(canvas: CanvasItem, at: Vector2, face: int, size: float, cycle: float, opacity:=1., resting:=false):
	var frame := 32+floori(fposmod(cycle,1.)*16) if resting else floori(fposmod(cycle,1.)*32)
	var source := Rect2(Vector2(frame%8, floorf(frame/8.))*CELL,CELL)
	canvas.draw_set_transform(at,0,Vector2(face,1)*size)
	canvas.draw_texture_rect_region(SHEET,Rect2(-PIVOT,CELL),source,Color(Color.WHITE,opacity))
	canvas.draw_set_transform(Vector2.ZERO)
