extends Node

# Order is editable in the Inspector. Each PackedScene also runs on its own.
@export var rooms: Array[PackedScene]
@export var show_prologue := true
var current
var audio := preload("res://godot/soundscape.gd").new()
var index := 0
var feathers := 0

func _ready():
	add_child(audio)
	open_room(0)

func open_room(number: int):
	var next = rooms[number].instantiate()
	next.audio = audio
	var device: int = current.active_pad if current != null else -1
	var switching := current != null
	if current != null:
		next.studio = current.studio
		next.impacts = current.impacts
		next.muted = current.muted
		next.consumed = current.consumed.duplicate()
		remove_child(current)
		current.queue_free()
	index = number
	current = next
	current.chapter = index + 1
	current.show_prologue = show_prologue and index==0
	current.chapters = rooms.size()
	current.previous_feathers = feathers
	current.continued.connect(advance, CONNECT_DEFERRED | CONNECT_ONE_SHOT)
	add_child(current)
	if switching:
		current.active_pad = device
	if index > 0:
		current.mode = "play"

func advance():
	feathers += int(current.feather)
	if index + 1 == rooms.size():
		feathers = 0
		open_room(0)
	else:
		open_room(index+1)
