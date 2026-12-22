class_name SetPiecePeople
extends Node2D
## la-cola (art-pass "The people of a set piece"): a set piece's look made of people: figures from the
## balseros' looks standing round its site on every peer. `gone_on` names the choices that send them on
## their way. Drawing only: no talk point, no collision.

## The figures' looks (files of scenes/npc/looks), their places from the site in tiles and the animation
## each stands in, index by index.
@export var looks: Array[StringName] = []
@export var places: PackedVector2Array = PackedVector2Array()
@export var stances: Array[StringName] = []
## la-boda: the figures drawn mirrored, by index: they face left in a side stance.
@export var mirrored: Array[int] = []
## The choices after which nobody is left here.
@export var gone_on: Array[StringName] = []

## The figures standing.
var figures: Array[BalseroMate] = []


func _init() -> void:
	y_sort_enabled = true


func _ready() -> void:
	for at: int in mini(looks.size(), places.size()):
		var figure := BalseroMate.new()
		figure.setup(looks[at], at, places[at] * IslandLayout.TILE)
		add_child(figure)
		if at < stances.size():
			figure.stand(stances[at], mirrored.has(at))
		figures.append(figure)


## Every peer: the piece's state is `now` (empty while it is open).
func show_state(now: StringName) -> void:
	visible = not gone_on.has(now)
