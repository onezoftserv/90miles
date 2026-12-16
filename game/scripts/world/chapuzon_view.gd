class_name ChapuzonView
extends Node2D
## el-chapuzon (art-pass "The crew in the water's look", design D4 and D9): the anchored boat's crew as
## this peer draws them, while its keeper says they are in the water (Chapuzon.crew_in_water: anchored,
## not over, the boat's state ANCHORED). Each swimmer is a soldier of the guard's looks
## (GuardacostasArt.soldier_looks, dealt in crew order) composed like a player (LookComposer), in the swim
## pose facing the way it swims (PlayerPose), cut at the water line like a swimming player and ringed by
## the swim ring, at its place from the shared island clock (Chapuzon.swimmer_px). Over the water and the
## ground, under the bodies and the boat. Drawing only: it reads its keeper and changes nothing.

const NAME: StringName = &"Look"
const RING_FRAMES: SpriteFrames = preload("res://assets/art/fx/swim_ring.tres")
const RING_ANIMATION: StringName = &"swim"
## The ring's top-left from its middle row's centre (as Look/SwimRing's offset in player_look.tscn).
const RING_OFFSET: Vector2 = Vector2(-10.0, -2.0)
## Over the water and the ground, under the bodies.
const SWIM_Z: int = -1

var keeper: Chapuzon = null
## The swimmers drawn on the last frame (tests read it).
var drawn: int = 0
## Each swimmer's frames, composed on first use.
var _frames: Array[SpriteFrames] = []
var _water_line_y: float = 4.0
var _clock_s: float = 0.0


func _init() -> void:
	name = NAME
	z_index = SWIM_Z


## Draws `of_keeper`'s crew.
func bind(of_keeper: Chapuzon) -> void:
	keeper = of_keeper
	var art: BodyArt = BodyArt.standard()
	if art != null:
		var frame_top: int = art.feet_y - art.feet_row - 1
		_water_line_y = float(art.water_row + frame_top + art.swim_drop_px)


func _process(delta: float) -> void:
	_clock_s += delta
	visible = is_instance_valid(keeper) and keeper.crew_in_water()
	if visible:
		queue_redraw()


## The facing row a swimmer heading along `heading` shows: the larger axis wins, a tie faces sideways.
static func dir_of(heading: Vector2) -> Facing.Dir:
	if absf(heading.x) >= absf(heading.y):
		return Facing.Dir.RIGHT if heading.x >= 0.0 else Facing.Dir.LEFT
	return Facing.Dir.DOWN if heading.y > 0.0 else Facing.Dir.UP


func _draw() -> void:
	drawn = 0
	if not is_instance_valid(keeper) or not keeper.crew_in_water():
		return
	var now: float = keeper.island_clock_s()
	for i: int in keeper.radii.size():
		var at: Vector2 = keeper.swimmer_px(i, now)
		if not at.is_finite():
			continue
		_draw_swimmer(i, at, dir_of(keeper.swimmer_heading(i, now)))
		drawn += 1


func _draw_swimmer(index: int, at: Vector2, dir: Facing.Dir) -> void:
	var frames: SpriteFrames = _frames_of(index)
	var animation: StringName = PlayerPose.animation(PlayerPose.Pose.SWIM, dir)
	if frames != null and frames.has_animation(animation) and frames.get_frame_count(animation) > 0:
		var count: int = frames.get_frame_count(animation)
		var frame: int = int(floorf(_clock_s * PlayerPose.SWIM_FPS + float(index))) % count
		var texture: Texture2D = frames.get_frame_texture(animation, frame)
		if texture != null:
			var offset: Vector2 = PlayerPose.sprite_offset(PlayerPose.Pose.SWIM)
			var shown_rows: float = clampf(_water_line_y - offset.y, 0.0, texture.get_size().y)
			var flip: bool = PlayerPose.flip_h(PlayerPose.Pose.SWIM, dir, Facing.Dir.RIGHT)
			draw_set_transform(at, 0.0, Vector2(-1.0, 1.0) if flip else Vector2.ONE)
			draw_texture_rect_region(texture, Rect2(offset, Vector2(texture.get_size().x, shown_rows)), Rect2(Vector2.ZERO, Vector2(texture.get_size().x, shown_rows)))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var ring_count: int = RING_FRAMES.get_frame_count(RING_ANIMATION)
	if ring_count > 0:
		var speed: float = RING_FRAMES.get_animation_speed(RING_ANIMATION)
		var ring: Texture2D = RING_FRAMES.get_frame_texture(RING_ANIMATION, int(floorf(_clock_s * speed + float(index))) % ring_count)
		if ring != null:
			draw_texture(ring, at + Vector2(0.0, _water_line_y) + RING_OFFSET)


# Swimmer `index`'s composed frames: the guard's looks dealt in crew order.
func _frames_of(index: int) -> SpriteFrames:
	while _frames.size() <= index:
		_frames.append(null)
	if _frames[index] == null:
		var art: GuardacostasArt = GuardacostasArt.standard()
		if art == null or art.soldier_looks.is_empty():
			return null
		_frames[index] = LookComposer.compose(art.soldier_looks[index % art.soldier_looks.size()]).frames
	return _frames[index]
