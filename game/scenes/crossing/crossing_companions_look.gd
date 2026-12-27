class_name CrossingCompanionsLook
extends Node2D
## a-bordo: the companions aboard a crossing, drawn (drawing only; it reads its parent crossing and the
## run's companion keeper every frame, so a client and a late joiner draw what the host sent them).
## A companion that boarded with this crossing's riders (CompanionKeeper.aboard_with) is drawn in its
## composed look (NpcLookData): seated at a seat spot near the ends of an intact shared deck, clear of the
## riders' spots in its middle; on a swimmers' route, a board route or once the deck is broken it swims, cut
## at the water line like a swimming player, beside the riders east of the deck. Nothing is drawn once the
## crossing has ended. The keeper is found by its group, never by its class (the import loads in a cycle).
## la-gente-tambien: what each one does with itself there is AboardLife's.
## se-habla-a-bordo: a companion drawn here can say something (SeaTalkKeeper). The HUD's call windows find
## this node by SPEAKERS_GROUP and ask it whose riders hear it and where the words go: under the vessel,
## where nothing comes from, on the side the speaker sits, or under a swimmer.

## A companion went from the breaking deck into the water: the sound's moment.
signal fell_in(id: StringName)

## Over the deck and its fittings (z -20 and -19), under the riders.
const LOOK_Z: int = -18
## The seats on the deck, from its centre (px), in order: the two ends first, then behind them a row up. cual-es-cual:
## out where the outer two of a party of four, who start 17 px from the middle, hide nobody's face.
const SEATS: Array[Vector2] = [Vector2(-28.0, 7.0), Vector2(28.0, 7.0), Vector2(-29.0, -10.0), Vector2(29.0, -10.0)]
## Swimmers beside the riders: the first this far east of the hull as drawn (or of the sea's centre), the rest
## this far apart.
const SWIM_FROM_PX: float = 18.0
const SWIM_STEP_PX: float = 16.0
const SEATED: StringName = &"sit_down"
const SWIMMING: StringName = &"stroke_up"
## In the water they swim on the spot to keep up with the vessel: the strokes' frames, their pace on the
## crossing's clock, and how far apart two swimmers' strokes are.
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
## la-gente-tambien: NPC id -> what it does with itself.
var lives: Dictionary[StringName, AboardLife] = {}
var _water: ShaderMaterial = null


func _init() -> void:
	z_index = LOOK_Z
	# The one in the nearer row covers the one behind.
	y_sort_enabled = true
	add_to_group(&"art_view")
	add_to_group(SPEAKERS_GROUP)


func _ready() -> void:
	# A swimmer is cut at the line a swimming player is (PlayerLook), one material for them all.
	var art: BodyArt = BodyArt.standard()
	var water_line_y: float = art.water_line_y() if art != null else 0.0
	_water = ShaderMaterial.new()
	_water.shader = WATER_LINE_SHADER
	_water.set_shader_parameter(&"water_line_y", water_line_y)


func _process(delta: float) -> void:
	step(delta)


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
	var east: float = CrossingRide.sides(crossing, crossing.deck_rect()).end.x if crossing.integrity.has_integrity() and not crossing.is_board_route() else centre.x
	if crossing.is_board_route():
		for peer: int in crossing.peers():
			east = maxf(east, CrossingRide.sides(crossing, crossing.deck_rect_of(peer)).end.x)
	return Vector2(east + SWIM_FROM_PX + SWIM_STEP_PX * index, centre.y)


## Draws the companions aboard as they are now, `delta` seconds after the last frame.
func step(delta: float = 0.0) -> void:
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
		var doing: AboardLife = lives.get(id)
		sprite.visible = doing != null
		if doing == null:
			continue
		doing.step(delta, crossing, index, spot(crossing, index, on_deck), on_deck)
		if doing.keeps_up:
			doing.life.animation = SWIMMING
			doing.life.frame = posmod(floori(crossing.elapsed_s * STROKE_FPS) + index * STROKES_APART, STROKES)
			doing.life.mirror = false
		doing.life.draw_on(sprite)
		var at: Vector2 = doing.at
		if on_deck:
			sprite.material = null
			sprite.offset = PlayerPose.OFFSET + CrossingRide.at(crossing, at)
		else:
			sprite.material = _water
			sprite.offset = PlayerPose.OFFSET
		sprite.global_position = at.round() + doing.life.rise
		if doing.fell:
			BeastFx.stamp(sprite, sprite.position, BeastFx.Kind.SPLASH)
			fell_in.emit(id)


func _sprite_for(id: StringName) -> Sprite2D:
	if sprites.has(id):
		return sprites[id]
	var sprite := Sprite2D.new()
	sprite.name = String(id)
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	sprites[id] = sprite
	var frames: SpriteFrames = NpcLookData.frames_of(id)
	if frames != null:
		lives[id] = AboardLife.new(id, frames)
	return sprite

