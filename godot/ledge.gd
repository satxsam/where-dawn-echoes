@tool
extends Node2D

enum World { BOTH, DAWN, DUSK }
@export_range(90, 1280) var width := 240:
	set(value):
		width = value
		queue_redraw()
@export var world := World.BOTH:
	set(value):
		world = value
		queue_redraw()

var dusk := false:
	set(value):
		dusk = value
		queue_redraw()

func solid() -> bool:
	return world == World.BOTH or dusk == (world == World.DUSK)

func above(x: float) -> bool:
	return x >= position.x - 10 and x <= position.x + width + 10

func _draw():
	var color := Color("b5a5ff") if world == World.DUSK else Color("ffdc8a")
	var tint := Color("bbbaff") if world == World.DUSK else Color.WHITE
	if not solid():
		tint.a = 0.21
	var repeat_count := ceili(width / 700.0)
	var w := float(width) / repeat_count
	var h := clampf(w * .22, 58., 126.)
	for i in repeat_count:
		draw_texture_rect_region(preload("res://art/props.webp"), Rect2(w*i-2, -h*.284, w+4, h), Rect2(8,15,1520,329), tint)
	if world == World.BOTH:
		return
	if solid():
		draw_line(Vector2.ZERO, Vector2(width,0), color, 3.)
	else:
		draw_dashed_line(Vector2.ZERO, Vector2(width,0), color, 2., 10.)
	var center := Vector2(25,21)
	var ink := Color("081423")
	draw_circle(center, 15, ink)
	draw_circle(center, 15, color, false, 1.3, true)
	if world == World.DUSK:
		draw_circle(center, 10, color)
		draw_circle(center + Vector2(4,-3), 9, ink)
	else:
		draw_circle(center, 6, color)
		for i in 8:
			var ray := Vector2.from_angle(i*PI/4)
			draw_line(center + ray*8, center + ray*12, color, 2.)
