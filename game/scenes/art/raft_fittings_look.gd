class_name RaftFittingsLook
extends Node2D
## The fittings drawn on a raft (island-stop task 3.6, art review finding 4), each from its own frame
## of the raft fittings sheet (art-balsa):
## - the toldo's canvas on four sticks, over the crew's heads;
## - the defensas' old tyres hung on both edges (the right one mirrored);
## - the clavazón's nailed planks at the near corners;
## - lo-pesao's drum lashed at the stern and relleno-de-goma's tube under the bow.
## la-balsa-de-verdad: the toldo and the tube under the bow stand behind the deck (BEHIND), so a swimmer
## north of it is seen before them.
## It reads its parent each frame: a beached Raft (the middle of the raft's own picture, which stands
## bottom-centre on the raft's origin and leans toward land), or a Crossing (the deck's centre, nothing once
## it sank). Drawing only: it never writes the raft or the crossing, and each peer draws the
## fittings it holds. It names neither class, so loading it loads neither scene.

const NODE_NAME: StringName = &"FittingsLook"
const ART: SpriteFrames = preload("res://assets/art/structures/raft_fittings_frames.tres")
## Fitting id -> [its look in ART, its spots from the raft's centre]. A fitting with no entry draws
## nothing. (vela-de-lona's sail has no entry: at sea its mast point draws it.)
const PIECES: Dictionary = {
	&"raft_toldo": [&"toldo", [Vector2(0.0, -37.0)]],
	&"raft_defensas": [&"defensa", [Vector2(-40.0, -5.0), Vector2(40.0, -5.0)]],
	&"raft_clavazon": [&"clavazon", [Vector2(-26.0, 13.0), Vector2(26.0, 13.0)]],
	&"raft_tanque": [&"tanque", [Vector2(0.0, 20.0)]],
	&"raft_relleno": [&"relleno", [Vector2(0.0, -24.0)]],
}
## The looks drawn mirrored on the right of the deck.
const MIRRORED: Array[StringName] = [&"defensa"]
## The looks drawn behind the deck, and how far under the rest: beneath the crossing's deck (-20) and a
## swimmer under its edge (-21), over the sea and its swell (-25). The toldo stands behind the sail's cloth
## (SailPoint.CLOTH_Z, -23) and the tube before it, so a sail set, furled or in rags is never hidden.
const BEHIND: Dictionary[StringName, int] = {&"toldo": -5, &"relleno": -3}
## Over a beached raft and under whoever is on it (StructureLook.UNDERFOOT_Z).
const ISLAND_Z: int = -2

var _shown: Array[StringName] = []
var _sprites: Array[Sprite2D] = []
# como-lo-traes: the first drawn row of `_sprites`, from the raft's middle.
var _sprites_top: float = INF
# la-balsa-con-nombre: what the players fly, where the fittings stand.
var _flags: RaftFlagsLook = RaftFlagsLook.create()


static func create() -> RaftFittingsLook:
	var look := RaftFittingsLook.new()
	look.name = NODE_NAME
	return look


func _ready() -> void:
	add_child(_flags)


func _process(delta: float) -> void:
	step()
	_open(delta)


## Draws the fittings the parent has now.
func step() -> void:
	var source := get_parent()
	if source == null:
		return
	var fitted: Array[StringName] = []
	if source.has_method(&"deck_center"):
		position = source.call(&"deck_center")
		var vessel: Variant = source.get(&"integrity")
		_flags.visible = vessel is VesselIntegrity and (vessel as VesselIntegrity).intact()
		if vessel is VesselIntegrity and (vessel as VesselIntegrity).intact():
			fitted.assign(source.get(&"fittings"))
	else:
		position = _island_center(source)
		z_index = ISLAND_Z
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
	for pole: AnimatedSprite2D in _flags.get_children():
		pole.offset = (ride.call(&"moved_at", position + pole.position) if ride != null else Vector2.ZERO) - RaftFlagsLook.FOOT
	for sprite: Sprite2D in _sprites:
		sprite.offset = ride.call(&"moved_at", position + sprite.position) if ride != null else Vector2.ZERO


# At sea the awning goes see-through while something comes down behind it (ClothSight).
func _open(delta: float) -> void:
	var source := get_parent()
	if source == null or not source.has_method(&"deck_center"):
		return
	for sprite: Sprite2D in _sprites:
		if sprite.z_index == BEHIND[&"toldo"]:
			sprite.modulate.a = ClothSight.step(sprite.modulate.a, ClothSight.hides(source, sprite.global_transform * sprite.get_rect()), delta)


# The middle of a beached raft's picture: it leans toward land by its look offset (art-terrain-polish C14),
# read from the same terrain and data the raft's own look reads, so the fittings sit on the raft as it is
# drawn.
func _island_center(source: Node) -> Vector2:
	var data := StructureArtData.standard()
	var size: Vector2 = data.raft.get_frame_texture(StructureArt.RAFT_WHOLE, 0).get_size()
	var side: int = 0
	var drop: float = 0.0
	if source is Node2D:
		var session := CoopSession.of(source)
		var terrain: TerrainQuery = session.terrain if session != null else TerrainQuery.new()
		var cell := Vector2i(((source as Node2D).position / float(IslandLayout.TILE)).floor())
		side = StructureArt.land_side(terrain, cell)
		drop = StructureArt.land_drop(terrain, cell, side)
	return StructureArt.frame_offset(size) + size / 2.0 + data.look_offset(StructureArt.KIND_RAFT, side) + Vector2(0.0, drop)


## de-la-mano-al-sitio: where the pieces of the fitting `id` stand on a beached raft, from its origin: the foot of each
## picture; none for a fitting that is not drawn there.
func feet_of(id: StringName) -> Array[Vector2]:
	var feet: Array[Vector2] = []
	var piece: Variant = PIECES.get(id)
	var texture: Texture2D = PropLook.frame_of(ART, (piece as Array)[0]) if piece is Array else null
	if texture == null:
		return feet
	var middle: Vector2 = _island_center(get_parent())
	for spot: Vector2 in (piece as Array)[1]:
		feet.append((middle + spot + Vector2(0.0, texture.get_height() / 2.0)).round())
	return feet


## The fitting frames on show, for tests.
func sprite_count() -> int:
	var count: int = 0
	for sprite: Sprite2D in _sprites:
		if sprite.visible:
			count += 1
	return count


## como-lo-traes: the first row drawn here, in the raft's pixels: the awning's, or of what a player flies; INF with
## nothing on the raft. Asked ashore, where nothing rides.
func top() -> float:
	var highest: float = _sprites_top
	for pole: Node2D in _flags.get_children():
		highest = minf(highest, pole.position.y - RaftFlagsLook.FOOT.y)
	return position.y + highest


func _rebuild() -> void:
	for sprite: Sprite2D in _sprites:
		sprite.queue_free()
	_sprites.clear()
	_sprites_top = INF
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
			sprite.z_index = BEHIND.get(look, 0)
			add_child(sprite)
			_sprites.append(sprite)
			_sprites_top = minf(_sprites_top, (spot as Vector2).y - texture.get_height() / 2.0 + texture.get_image().get_used_rect().position.y)
	# The poles stand on the near edge of the deck, in front of the tarp.
	move_child(_flags, -1)
