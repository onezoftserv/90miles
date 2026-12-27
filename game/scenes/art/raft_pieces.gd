class_name RaftPieces
extends Node2D
## What lies in the raft's site (ultima-vuelta): the raft drawn in the sand with a place for each thing it
## asks for, and each thing that was put in, lying in its place: a tube on the west side, a coil of rope on
## the east, the boards one over the other between them. Whoever comes back with a board sees at once what is
## still missing. A party's raft asks for more than it has places: the first places then hold two or three,
## one on top of the other, so an empty place always says that something is missing. A child of the site's
## look, which WorkFx wobbles with it; drawing only.

## The whole raft's things, in the order they are drawn: a board nearer the viewer covers the one behind.
const ORDER: Array[StringName] = [&"inner_tube", &"driftwood", &"rope"]
## How far over the one under it the next in the same place lies.
const ON_TOP := Vector2(1.0, -3.0)

## How many of each item lie in it now.
var lying: Dictionary[StringName, int] = {}
var _heaps: Dictionary[StringName, PackedInt32Array] = {}
var _corner := Vector2.ZERO
var _data: StructureArtData = StructureArtData.standard()


## Shows what is in the site, by item id, of what it asks for in all; `at` is the top left of its frame.
func show_what_is_in(deposited: Dictionary[StringName, int], asked: Dictionary[StringName, int], at: Vector2) -> void:
	visible = true
	var heaps: Dictionary[StringName, PackedInt32Array] = {}
	for id: StringName in ORDER:
		lying[id] = clampi(deposited.get(id, 0), 0, asked.get(id, 0))
		heaps[id] = heaped(lying[id], asked.get(id, 0), _data.site_places[id].size())
	if heaps != _heaps or at != _corner:
		_heaps = heaps
		_corner = at
		queue_redraw()


## How many lie at each of `places` when `count` of the `asked` are in: a place is filled before the next is
## begun, and the last of all fills the last place.
static func heaped(count: int, asked: int, places: int) -> PackedInt32Array:
	var heaps := PackedInt32Array()
	var left: int = count
	for at: int in places:
		var holds: int = asked / places + int(at < asked % places)
		heaps.append(clampi(left, 0, holds))
		left -= heaps[at]
	return heaps


## de-la-mano-al-sitio: where `count` more of `id` come to lie on `had` of the `asked`, from the look: the middle of the
## places they fill; Vector2.INF for a thing with none.
func middle_of(id: StringName, had: int, count: int, asked: int, at: Vector2) -> Vector2:
	if not ORDER.has(id) or count <= 0:
		return Vector2.INF
	var places: PackedVector2Array = _data.site_places[id]
	var before: PackedInt32Array = heaped(had, asked, places.size())
	var after: PackedInt32Array = heaped(had + count, asked, places.size())
	var sum := Vector2.ZERO
	var filled: int = 0
	for index: int in places.size():
		for level: int in range(before[index], after[index]):
			sum += places[index] + ON_TOP * level
			filled += 1
	return (at + sum / filled).round() if filled > 0 else Vector2.INF


func _draw() -> void:
	draw_texture(_data.site_plan, _corner)
	for id: StringName in ORDER:
		var frames: Vector2i = _data.site_piece_frames[id]
		var size: Vector2 = _data.site_piece_size
		for at: int in range(_data.site_places[id].size() - 1, -1, -1):
			for level: int in _heaps[id][at]:
				var piece: int = (at + level * 2) % frames.y
				var from := Rect2(Vector2((frames.x + piece) * size.x, 0.0), size)
				var middle: Vector2 = _corner + _data.site_places[id][at] + ON_TOP * level
				draw_texture_rect_region(_data.site_pieces, Rect2(middle - size / 2.0, size), from)
