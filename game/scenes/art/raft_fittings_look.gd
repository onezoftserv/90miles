class_name RaftFittingsLook
extends Node2D
## The fittings drawn on a raft (island-stop task 3.6, art review finding 4), each from its own frame
## of the raft fittings sheet (art-balsa):
## - the toldo's tarp stretched on sticks over the middle of the deck;
## - the defensas' tube fenders on both edges (the right one mirrored);
## - the clavazón's nailed planks at the near corners;
## - lo-pesao's drum lashed at the stern and relleno-de-goma's tube under the bow.
## It reads its parent each frame: a beached Raft (its look stands bottom-centre on the raft's
## origin, so the 64x32 raft's centre is 16 px up, leaning toward land as the raft's look leans), or
## a Crossing (the deck's centre, nothing once
## it sank). Drawing only: it never writes the raft or the crossing, and each peer draws the
## fittings it holds. It names neither class, so loading it loads neither scene.

const NODE_NAME: StringName = &"FittingsLook"
const ART: SpriteFrames = preload("res://assets/art/structures/raft_fittings_frames.tres")
## Fitting id -> [its look in ART, its spots from the raft's centre]. A fitting with no entry draws
## nothing. (vela-de-lona's sail has no entry: at sea its mast point draws it.)
const PIECES: Dictionary = {
	&"raft_toldo": [&"toldo", [Vector2(0.0, -6.0)]],
	&"raft_defensas": [&"defensa", [Vector2(-30.0, 2.0), Vector2(30.0, 2.0)]],
	&"raft_clavazon": [&"clavazon", [Vector2(-18.0, 8.0), Vector2(18.0, 8.0)]],
	&"raft_tanque": [&"tanque", [Vector2(0.0, 10.0)]],
	&"raft_relleno": [&"relleno", [Vector2(0.0, -12.0)]],
}
## The looks drawn mirrored on the right of the deck.
const MIRRORED: Array[StringName] = [&"defensa"]
## A beached raft's centre from its origin.
const ISLAND_CENTER: Vector2 = Vector2(0.0, -16.0)

var _shown: Array[StringName] = []
var _sprites: Array[Sprite2D] = []


static func create() -> RaftFittingsLook:
	var look := RaftFittingsLook.new()
	look.name = NODE_NAME
	return look


func _process(_delta: float) -> void:
	step()


## Draws the fittings the parent has now.
func step() -> void:
	var source := get_parent()
	if source == null:
		return
	var fitted: Array[StringName] = []
	if source.has_method(&"deck_center"):
		position = source.call(&"deck_center")
		var vessel: Variant = source.get(&"integrity")
		if vessel is VesselIntegrity and (vessel as VesselIntegrity).intact():
			fitted.assign(source.get(&"fittings"))
	else:
		position = ISLAND_CENTER + _lean(source)
		if source.get(&"fittings") is Array:
			fitted.assign(source.get(&"fittings"))
	if fitted != _shown:
		_shown = fitted
		_rebuild()
	_ride(source)


# la-balsa-se-mece: at sea each piece goes with the planks under it (CrossingRide, asked by name); ashore
# nothing moves.
func _ride(source: Node) -> void:
	var ride: Node = source.get_node_or_null(^"Ride")
	for sprite: Sprite2D in _sprites:
		sprite.offset = ride.call(&"moved_at", position + sprite.position) if ride != null else Vector2.ZERO


# The beached raft leans toward land by its look offset (art-terrain-polish C14), read from the same
# terrain and data the raft's own look reads, so the fittings sit on the raft as it is drawn.
func _lean(source: Node) -> Vector2:
	if not source is Node2D:
		return Vector2.ZERO
	var session := CoopSession.of(source)
	var terrain: TerrainQuery = session.terrain if session != null else TerrainQuery.new()
	var cell := Vector2i(((source as Node2D).position / float(IslandLayout.TILE)).floor())
	return StructureArtData.standard().look_offset(StructureArt.KIND_RAFT, StructureArt.land_side(terrain, cell))


## The fitting frames on show, for tests.
func sprite_count() -> int:
	var count: int = 0
	for sprite: Sprite2D in _sprites:
		if sprite.visible:
			count += 1
	return count


func _rebuild() -> void:
	for sprite: Sprite2D in _sprites:
		sprite.queue_free()
	_sprites.clear()
	for id: StringName in _shown:
		var piece: Variant = PIECES.get(id)
		if not piece is Array:
			continue
		var look: StringName = (piece as Array)[0]
		var texture: Texture2D = PropLook.frame_of(ART, look)
		if texture == null:
			continue
		for spot: Variant in (piece as Array)[1]:
			var sprite := Sprite2D.new()
			sprite.texture = texture
			sprite.position = spot
			sprite.flip_h = MIRRORED.has(look) and (spot as Vector2).x > 0.0
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			add_child(sprite)
			_sprites.append(sprite)
