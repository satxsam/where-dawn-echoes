@tool
extends Marker2D

# The node name is free for the designer. Duplicating a spawn keeps its type.
@export_enum("beetle", "bat", "bellguard", "hunter", "warden") var kind := "beetle":
	set(value):
		kind = value
		queue_redraw()

func _draw():
	if not Engine.is_editor_hint():
		return
	var atlas: Dictionary = preload("res://art/cast.json").data
	var actor: Dictionary = atlas["dawn" if kind == "warden" else kind]
	var height: float = {"beetle":47,"bat":56,"bellguard":92,"hunter":105,"warden":166}[kind]
	var scale_factor: float = height / actor.pixels
	var r: Array = actor.rects["1"]
	draw_set_transform(Vector2(0,-height*.5 if kind == "bat" else -2.),0,Vector2(-scale_factor,scale_factor))
	draw_texture_rect_region(preload("res://art/cast-cel.webp"),Rect2(r[4],r[5],r[2],r[3]),Rect2(r[0],r[1],r[2],r[3]))
	draw_set_transform(Vector2.ZERO)
