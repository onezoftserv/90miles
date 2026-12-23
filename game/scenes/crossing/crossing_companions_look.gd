class_name CrossingCompanionsLook
extends Node2D
## a-bordo: the companions aboard a crossing, drawn (drawing only; it reads its parent crossing and the
## run's companion keeper every frame, so a client and a late joiner draw what the host sent them).
## A companion that boarded with this crossing's riders (CompanionKeeper.aboard_with) is drawn in its
## composed look (NpcLookData): seated (`crouch_down`) at a seat spot near the ends of an intact
## shared deck, clear of the riders' spots in its middle; on a swimmers' route, a board route or once
## the deck is broken it swims (`stroke_up`, its strokes and a 1 px bob on the crossing clock, cut at the
## water line like a swimming player that keeps up) beside the riders east of the deck. Nothing is drawn once
## the crossing has ended. The keeper is found by its group, never by its class (the import loads in a cycle).
## se-habla-a-bordo: a companion drawn here can say something (SeaTalkKeeper). The HUD's call windows find
## this node by SPEAKERS_GROUP and ask it whose riders hear it and where the words go: under the vessel,
## where nothing comes from, on the side the speaker sits, or under a swimmer.

## Over the deck and its fittings (z -20 and -19), under the riders.
const LOOK_Z: int = -18
## The seats on the deck, from its centre (px), in order: the two ends first, then beside them a row up.
const SEATS: Array[Vector2] = [Vector2(-24.0, 3.0), Vector2(24.0, 3.0), Vector2(-18.0, -5.0), Vector2(18.0, -5.0)]
## Swimmers beside the riders: the first this far east of the deck (or of the sea's centre), the rest
## this far apart.
const SWIM_FROM_PX: float = 12.0
const SWIM_STEP_PX: float = 14.0
const SEATED: StringName = &"crouch_down"
const SWIMMING: StringName = &"stroke_up"
const BOB_S: float = 0.5
## del-agua-a-la-balsa: the frames of its strokes, their pace, and how far apart two swimmers' strokes are.
const STROKES: int = 4
const STROKE_FPS: float = 4.0
const STROKES_APART: int = 3
const KEEPERS_GROUP: StringName = &"companion_keepers"
const SPEAKERS_GROUP: StringName = &"sea_speakers"
## A swimmer's words start this far under the line it swims at.
const SWIMMER_UNDER_PX: float = 4.0
const WATER_LINE_SHADER: Shader = preload("res://scenes/art/waterline.gdshader")

## NPC id -> its sprite, for every companion drawn now.
var sprites: Dictionary[StringName, Sprite2D] = {}
var _water: ShaderMaterial = null


func _init() -> void:
	z_index = LOOK_Z
	add_to_group(&"art_view")
	add_to_group(SPEAKERS_GROUP)


func _ready() -> void:
	# A swimmer is cut at the line a swimming player is (PlayerLook), one material for them all.
	var water_line_y: float = 0.0
	var art: BodyArt = BodyArt.standard()
	if art != null:
		var frame_top: int = art.feet_y - art.feet_row - 1
		water_line_y = float(art.water_row + frame_top + art.swim_drop_px)
	_water = ShaderMaterial.new()
	_water.shader = WATER_LINE_SHADER
	_water.set_shader_parameter(&"water_line_y", water_line_y)


func _process(_delta: float) -> void:
	step()


## The companions drawn now, in seat order.
func shown() -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in sprites:
		if sprites[id].visible:
			found.append(id)
	return found


## Whether companion `id` is drawn seated on the deck (false while it swims or is not drawn).
func seated(id: StringName) -> bool:
	return sprites.has(id) and sprites[id].visible and sprites[id].material == null


## Whether the player of `peer` rides with the companions drawn here.
func heard_by(peer: int) -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and not crossing.finished and crossing.peers().has(peer)


## Where the words of `sprite` start, from its feet (px): down past the vessel's edge as it is drawn from a seat on it, and
## out to the side of the vessel it sits on (x: -1 west, 1 east; a swimmer swims east of it).
func words_from(sprite: Node2D) -> Vector2:
	var crossing := get_parent() as Crossing
	if crossing == null or not sprite is Sprite2D or (sprite as Sprite2D).material != null:
		return Vector2(1.0, SWIMMER_UNDER_PX)
	return Vector2(-1.0 if sprite.global_position.x < crossing.deck_center().x else 1.0, CrossingRide.sides(crossing, crossing.deck_rect()).end.y - sprite.global_position.y)


## The companions aboard `crossing` as this peer's keeper has them, in the order they joined.
static func aboard(crossing: Crossing) -> Array[StringName]:
	var found: Array[StringName] = []
	if crossing == null or crossing.finished or not crossing.is_inside_tree():
		return found
	for node: Node in crossing.get_tree().get_nodes_in_group(KEEPERS_GROUP):
		if node.multiplayer == crossing.multiplayer and not node.is_queued_for_deletion() and node.has_method(&"aboard_with"):
			found.assign(node.call(&"aboard_with", crossing.peers()))
			break
	return found


## Where the companion in place `index` is drawn on `crossing`, feet first (absolute px): a deck seat
## while `on_deck`, else in the water beside the riders.
static func spot(crossing: Crossing, index: int, on_deck: bool) -> Vector2:
	var centre: Vector2 = crossing.deck_center()
	if on_deck:
		return centre + SEATS[index % SEATS.size()]
	var east: float = crossing.deck_rect().end.x if crossing.integrity.has_integrity() and not crossing.is_board_route() else centre.x
	if crossing.is_board_route():
		for peer: int in crossing.peers():
			east = maxf(east, crossing.deck_rect_of(peer).end.x)
	return Vector2(east + SWIM_FROM_PX + SWIM_STEP_PX * index, centre.y)


## Draws the companions aboard as they are now.
func step() -> void:
	var crossing := get_parent() as Crossing
	var ids := aboard(crossing)
	for id: StringName in sprites:
		if not ids.has(id):
			sprites[id].visible = false
	if ids.is_empty():
		return
	var on_deck: bool = crossing.route != null and crossing.integrity.intact() and not crossing.route.riders_swim and not crossing.is_board_route()
	for index: int in ids.size():
		var id: StringName = ids[index]
		var sprite := _sprite_for(id)
		var stroke: int = posmod(floori(crossing.elapsed_s * STROKE_FPS) + index * STROKES_APART, STROKES)
		var texture: Texture2D = NpcLookData.pose_frame_of(id, SEATED) if on_deck else NpcLookData.pose_frame_of(id, SWIMMING, stroke)
		sprite.texture = texture
		sprite.visible = texture != null
		var at: Vector2 = spot(crossing, index, on_deck)
		if on_deck:
			sprite.material = null
			sprite.offset = PlayerPose.OFFSET + CrossingRide.at(crossing, at)
		else:
			sprite.material = _water
			sprite.offset = PlayerPose.OFFSET + Vector2(0.0, PlayerPose.SWIM_DROP_PX)
			if fmod(crossing.elapsed_s + index * BOB_S * 0.5, BOB_S * 2.0) < BOB_S:
				at.y -= 1.0
		sprite.global_position = at.round()


func _sprite_for(id: StringName) -> Sprite2D:
	if sprites.has(id):
		return sprites[id]
	var sprite := Sprite2D.new()
	sprite.name = String(id)
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	sprites[id] = sprite
	return sprite

