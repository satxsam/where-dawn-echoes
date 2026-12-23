@tool
extends Node2D

enum Surface { CHOIR, ROOF, WHARF, SEAWALL }
const SHORE := preload("res://art/shore.png")
# Crops start at the collision lip. Keep the scale of tiles and beams
# consistent across short floating ledges and the full-width ground.
const STRIPS := [Rect2(), Rect2(17,144,1502,125), Rect2(17,480,1502,92), Rect2(17,778,1502,122)]
@export var surface := Surface.CHOIR:
	set(value):
		surface = value
		queue_redraw()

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
	if surface == Surface.CHOIR:
		var count := ceili(width / 700.0)
		var w := float(width) / count
		var h := clampf(w * .22, 58., 126.)
		for i in count:
			draw_texture_rect_region(preload("res://art/props.webp"), Rect2(w*i-2, -h*.284, w+4, h), Rect2(8,15,1520,329), tint)
	else:
		var strip: Rect2 = STRIPS[surface]
		var count := ceili(width / 480.)
		var w := float(width) / count
		strip.size.x = minf(strip.size.x,w*3.3)
		var h := w * strip.size.y / strip.size.x
		if dusk:
			tint *= Color("99afd1")
		for i in count:
			draw_texture_rect_region(SHORE,Rect2(w*i,-1,w,h),strip,tint)
		if solid():
			draw_line(Vector2.ZERO, Vector2(width,0),Color("fee9be") if not dusk else Color("bfd6ff"),2.,true)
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
