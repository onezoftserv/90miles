class_name BalseroMate
extends Node2D
## los-otros-balseros (art-pass "The other balseros' look"): one of a group of other balseros besides
## the one who talks, a child of that one's NpcBody on every peer. It has no talk point of its own, no
## collision and no place in the players' group, but the camp's talk answers where it stands while it is home
## (TalkPoint), on the host too: its position is not only drawing. The host says when it walks and along what
## path (BalserosKeeper.walk); each peer walks it alone, so nothing is synced while it goes. What its body does
## with itself is PersonLife's (la-gente-tambien): the people of a set piece are the same figures.

## con-quien-hablas: the trees open round one of them as round any person (GrowthView.GROUPS names it).
const GROUP: StringName = &"balsero_mates"
const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")
const NAME_FORMAT: String = "Mate%d"
const TILE: float = 16.0
## la-gente-tambien: what it brings back is held in its hands: over the belly from the front, before it from
## the side, hidden by its back from behind. It goes down with the step of the walk.
const CARRY_FRONT: Vector2 = Vector2(0.0, -6.0)
const CARRY_SIDE: Vector2 = Vector2(6.0, -7.0)
const CARRY_LOW_FRAMES: Array[int] = [0, 3]
## Set down, it falls this far in this long.
const DROP_PX: float = 8.0
const DROP_S: float = 0.15
## con-algo-en-la-mano: this near its place it is there.
const HOME_PX: float = 2.0
const FIGURE_OFFSET: Vector2 = Vector2(-16.0, -27.0)

## Its look id.
var look_id: StringName = &""
var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
## The icon of what it carries back.
var carried: Sprite2D = Sprite2D.new()
## la-gente-tambien: what its body does (null for a look there is none of), and what it is told to be at
## (BodyGesture's WORK, TALK...).
var life: PersonLife = null
var doing: StringName = &""
## la-gente-tambien: the figure is drawn this much lower (a nod), whether it keeps what it carries where its
## walk ends (it goes on out of sight), and how long it has been going out.
var sink_px: float = 0.0
var keeps: bool = false
var gone_s: float = 0.0
# con-algo-en-la-mano: its place in the camp, in its parent's space.
var _home: Vector2 = Vector2.ZERO
# The walk under way, in its parent's space, the next point of it and its speed.
var _path: PackedVector2Array = PackedVector2Array()
var _next: int = 0
var _speed_px: float = 0.0
var _drop_s: float = -1.0


func _init() -> void:
	add_to_group(GROUP)


func setup(of_look: StringName, index: int, at: Vector2) -> void:
	look_id = of_look
	name = NAME_FORMAT % index
	position = at
	_home = at
	var shadow := SHADOW.instantiate() as DropShadow
	shadow.position = PersonLife.SHADOW
	add_child(shadow)
	sprite.name = "Sprite"
	sprite.centered = false
	sprite.offset = FIGURE_OFFSET
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.sprite_frames = NpcLookData.frames_of(look_id)
	sprite.add_to_group(&"art_view")
	add_child(sprite)
	carried.name = "Carried"
	carried.position = CARRY_FRONT
	carried.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	carried.add_to_group(&"art_view")
	add_child(carried)
	if sprite.sprite_frames != null:
		life = PersonLife.new(hash("%s%d" % [look_id, index]), sprite.sprite_frames)
		life.company = true
		life.facing.observe(position, 0.0)
		life.draw_on(sprite)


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


## Walks along `path` (its parent's space) at `tiles_s`, with `icon` in its hands (null: nothing).
func walk(path: PackedVector2Array, tiles_s: float, icon: Texture2D) -> void:
	_path = path
	_next = 0
	_speed_px = tiles_s * TILE
	carried.texture = icon
	_drop_s = -1.0


## la-cola: it rests in `animation`; la-boda: facing left (the side frames mirrored) when `mirrored`.
func stand(animation: StringName, mirrored: bool = false) -> void:
	if life == null:
		return
	life.rest_in(animation, mirrored)
	life.draw_on(sprite)


func _process(delta: float) -> void:
	# On its way it goes on, seen or not: where it stands is asked for on the host.
	if is_walking() or is_visible_in_tree():
		step(delta)


## One frame: its walk, and what its body does.
func step(delta: float) -> void:
	var walked: bool = is_walking()
	var budget: float = _speed_px * delta
	while budget > 0.0 and is_walking():
		var to_go: Vector2 = _path[_next] - position
		if to_go.length() <= budget:
			budget -= to_go.length()
			position = _path[_next]
			_next += 1
		else:
			position += to_go.normalized() * budget
			budget = 0.0
	if life == null:
		return
	life.loaded = carried.texture != null and (is_walking() or keeps)
	if walked and not is_walking():
		# It is there: what it brought is set down.
		life.facing.halt()
		_drop_s = 0.0 if carried.texture != null and not keeps else -1.0
	life.step(delta, position, self, doing)
	life.draw_on(sprite, Vector2(0.0, sink_px))
	_hold(delta)


# What it carries, in its hands or on its way down from them.
func _hold(delta: float) -> void:
	if carried.texture == null:
		return
	var way: Facing.Dir = life.facing.dir
	var at: Vector2 = CARRY_FRONT
	if way == Facing.Dir.LEFT or way == Facing.Dir.RIGHT:
		at = Vector2(-CARRY_SIDE.x if way == Facing.Dir.LEFT else CARRY_SIDE.x, CARRY_SIDE.y)
	carried.show_behind_parent = way == Facing.Dir.UP
	if _drop_s >= 0.0:
		_drop_s += delta
		if _drop_s >= DROP_S:
			carried.texture = null
			_drop_s = -1.0
			return
		at.y += roundf(DROP_PX * (_drop_s / DROP_S) * (_drop_s / DROP_S))
	elif life.facing.moving() and not CARRY_LOW_FRAMES.has(life.frame):
		at.y -= 1.0
	carried.position = at
