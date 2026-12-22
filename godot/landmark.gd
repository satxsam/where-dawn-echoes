@tool
extends Marker2D

# Preview the runtime anchors in the 2D editor without adding gameplay sprites.
func _draw():
	if not Engine.is_editor_hint():
		return
	match name:
		"Guardian":
			var data: Dictionary = preload("res://art/motions.json").data
			var r: Array = data.rects["1"]
			draw_set_transform(Vector2(0,-2),0,Vector2.ONE*.465)
			draw_texture_rect_region(preload("res://art/cel.webp"),Rect2(r[4],r[5],r[2],r[3]),Rect2(r[0],r[1],r[2],r[3]))
		"Overlook":
			for i in 3:
				draw_circle(Vector2(-22+i*22,-44-i*9),7,Color("a5ffe3"))
		"Feather":
			draw_set_transform(Vector2.ZERO,.53)
			draw_colored_polygon(PackedVector2Array([Vector2(0,-23),Vector2(8,-11),Vector2(7,1),Vector2(0,15),Vector2(-7,6),Vector2(-2,5),Vector2(-8,0),Vector2(-6,-13)]),Color("fff5db"))
			draw_line(Vector2(0,-13),Vector2(0,22),Color("a86620"),1.8)
		"DawnSeal","DuskSeal":
			var color := Color("ffda93") if name=="DawnSeal" else Color("bfafff")
			draw_set_transform(Vector2(0,-6),0,Vector2(1,.25))
			draw_circle(Vector2.ZERO,64,color,false,6.,true)
	draw_set_transform(Vector2.ZERO)
