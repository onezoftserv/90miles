class_name BalseroMate
extends Node2D
## los-otros-balseros (art-pass "The other balseros' look"): one of a group of other balseros besides
## the one who talks, a child of that one's NpcBody on every peer. It has no talk point of its own, no
## collision and no place in the players' group, but the camp's talk answers where it stands while it is home
## (TalkPoint), on the host too: its position is not only drawing. The host says when it walks and along what
## path (BalserosKeeper.walk); each peer walks it alone, so nothing is synced while it goes.

## con-quien-hablas: the trees open round one of them as round any person (GrowthView.GROUPS names it).
const GROUP: StringName = &"balsero_mates"
const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")
const NAME_FORMAT: String = "Mate%d"
const TILE: float = 16.0
## con-algo-en-la-mano: this near its place it is there.
const HOME_PX: float = 2.0
## What it brings back is drawn over its hands.
const CARRY_OFFSET: Vector2 = Vector2(0.0, -6.0)
const FIGURE_OFFSET: Vector2 = Vector2(-16.0, -27.0)

## Its look id.
var look_id: StringName = &""
var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
## The icon of what it carries back.
var carried: Sprite2D = Sprite2D.new()
# con-algo-en-la-mano: its place in the camp, in its parent's space.
var _home: Vector2 = Vector2.ZERO
# The walk under way, in its parent's space, the next point of it and its speed.
var _path: PackedVector2Array = PackedVector2Array()
var _next: int = 0
var _speed_px: float = 0.0


func _init() -> void:
	add_to_group(GROUP)


func setup(of_look: StringName, index: int, at: Vector2) -> void:
	look_id = of_look
	name = NAME_FORMAT % index
	position = at
	_home = at
	add_child(SHADOW.instantiate())
	sprite.name = "Sprite"
	sprite.centered = false
	sprite.offset = FIGURE_OFFSET
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.sprite_frames = NpcLookData.frames_of(look_id)
	sprite.add_to_group(&"art_view")
	add_child(sprite)
	carried.name = "Carried"
	carried.position = CARRY_OFFSET
	carried.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	carried.add_to_group(&"art_view")
	add_child(carried)
	_play(Vector2.ZERO)


## con-algo-en-la-mano: whether it stands in its own place in the camp.
func is_home() -> bool:
	return position.distance_to(_home) < HOME_PX


func is_walking() -> bool:
	return _next < _path.size()


## con-algo-en-la-mano: where it is and what is left of its walk, in its parent's space.
func way_left() -> PackedVector2Array:
	var way: PackedVector2Array = _path.slice(_next)
	way.insert(0, position)
	return way


## Walks along `path` (its parent's space) at `tiles_s`, showing `icon` over its hands (null: nothing).
func walk(path: PackedVector2Array, tiles_s: float, icon: Texture2D) -> void:
	_path = path
	_next = 0
	_speed_px = tiles_s * TILE
	carried.texture = icon


## la-cola: it stands in `animation` until it walks; la-boda: facing left (the side frames mirrored)
## when `mirrored`.
func stand(animation: StringName, mirrored: bool = false) -> void:
	sprite.flip_h = mirrored
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(animation):
		sprite.play(animation)


func _process(delta: float) -> void:
	step(delta)


## One frame's walk.
func step(delta: float) -> void:
	if not is_walking():
		return
	var budget: float = _speed_px * delta
	var way: Vector2 = Vector2.ZERO
	while budget > 0.0 and is_walking():
		var to_go: Vector2 = _path[_next] - position
		if to_go.length() <= budget:
			budget -= to_go.length()
			position = _path[_next]
			_next += 1
		else:
			position += to_go.normalized() * budget
			budget = 0.0
		if to_go != Vector2.ZERO:
			way = to_go
	if not is_walking():
		carried.texture = null
		way = Vector2.ZERO
	_play(way)


# The walk frames of the way it goes (left is the side frames mirrored), standing with none.
func _play(way: Vector2) -> void:
	if sprite.sprite_frames == null:
		return
	var animation: StringName = &"idle_down"
	if way != Vector2.ZERO:
		if absf(way.x) >= absf(way.y):
			animation = &"walk_side"
		else:
			animation = &"walk_down" if way.y > 0.0 else &"walk_up"
	sprite.flip_h = animation == &"walk_side" and way.x < 0.0
	if sprite.sprite_frames.has_animation(animation) and (sprite.animation != animation or not sprite.is_playing()):
		sprite.play(animation)
