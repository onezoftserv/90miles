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
## las-cosas-del-caserio: what they brought (an arch, a table, their jugs), each standing bottom-centre
## on its place from the site in tiles, sorted by its foot with the figures and the players.
@export var things: Array[Texture2D] = []
@export var thing_places: PackedVector2Array = PackedVector2Array()
## The choices after which nobody is left here, and nothing of theirs.
@export var gone_on: Array[StringName] = []

## A thing's foot is this far under the point it sorts by, as a figure's is.
const FOOT_PX: float = 5.0
## Loaded and not named: SeeThrough knows the players, whose scripts reach this one.
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"

## The figures standing, and what they brought.
var figures: Array[BalseroMate] = []
var props: Array[Sprite2D] = []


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
	for at: int in mini(things.size(), thing_places.size()):
		var prop := Sprite2D.new()
		prop.name = "Thing%d" % at
		prop.texture = things[at]
		prop.centered = false
		prop.offset = StructureArt.frame_offset(things[at].get_size()) + Vector2(0.0, FOOT_PX)
		prop.position = thing_places[at] * IslandLayout.TILE
		prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		prop.add_to_group(&"art_view")
		add_child(prop)
		props.append(prop)
		# los-trastos-del-monte: an arch hides whoever walks behind it, and opens for them.
		(load(SEE_THROUGH_PATH) as GDScript).call(&"over", prop)


## Every peer: the piece's state is `now` (empty while it is open).
func show_state(now: StringName) -> void:
	visible = not gone_on.has(now)
