class_name LyingWater
extends Node2D
## se-te-ve-en-el-cuerpo (art-pass "Whoever lies over water lies in it"): the water round somebody who lies: how
## much of the figure it covers, the foam round it and its slow bob. A child of the look, under its figure; BodyWater
## steps it. The head rests lower than the chest in the lying picture and the legs hang, so the line across it goes in
## three steps: it takes no more than the near cheek, half the chest and the whole of the legs. Read from the ground or
## the crossing every peer has; it moves no body. Drawing only.

## The water over the figure when it floats, in px of `depth`, and the most of it over the chest (above the line at the
## head) and over the near cheek.
const FULL: int = WaterTuning.SWIM_SINK
const CHEST_PX: int = 4
const CHEEK_PX: int = 3
## Who lies in water this deep for a wader (WadeDepth) floats: a body on its back needs less than a standing one.
const AT_LEAST: int = 2
const PER_WADE_PX: int = 2
## How fast the tide goes over it, and how fast it is dragged in or out, in px of depth a second.
const TIDE_PX_S: float = 10.0
const DRAGGED_PX_S: float = 40.0
## From this depth on it bobs, a px up and down at the pace of a swimmer who treads water, and foam goes round it.
const AFLOAT: int = 7
## The foam: half the oval's width and height, where its middle is from the feet line's, the dashes along it, their
## steps a second (the swim ring's), and its far and near colours (swim_ring.png's).
const HALF: Vector2i = Vector2i(18, 6)
const MIDDLE: Vector2 = Vector2(-1.0, -1.0)
const DASH: int = 5
const DASH_DRAWN: int = 3
const FPS: float = 4.0
const FAR: Color = Color("cbdbfc")
const NEAR: Color = Color.WHITE
## What cuts a companion's figure: the players' own, with nothing of its colours changed.
const LOOK: Shader = preload("res://scenes/art/player_look.gdshader")
const RAMPS: Texture2D = preload("res://assets/art/palette/player_ramps.png")

## How deep the figure lies now, 0 (dry) to FULL.
var depth: float = 0.0
## Whether it went into the water in this step: a splash, and a sound.
var splashed: bool = false
var _seen_up: bool = false
var _lay: bool = false
var _at_sea: bool = false
# The vessel broke under who died: one that floats again is asked afresh.
var _sunk: bool = false
var _rode: bool = false
var _clock_s: float = 0.0
var _side: float = 1.0
var _drawn: Array = []
var _own: ShaderMaterial = null

static var _oval: PackedVector2Array = []


func _init() -> void:
	name = &"LyingWater"
	show_behind_parent = true
	visible = false


## One frame of `body`, which `lies` or not; `crossing` is the one it rides, or null.
func step(delta: float, body: PlayerBody, crossing: Crossing, lies: bool) -> void:
	splashed = false
	_clock_s += delta
	if not lies:
		depth = 0.0
		_lay = false
		_seen_up = true
		_at_sea = false
		_sunk = false
		return
	var there: float = float(_depth_of(body, crossing))
	if not _lay:
		depth = there
		splashed = _seen_up and there > 0.0
	elif crossing != null:
		# Off a vessel there is no shore to go down from, nor to come up by: hauled out, they are dry on the planks. A
		# joiner may have had the body before the crossing: that is no going in.
		splashed = _rode and there > depth
		depth = there
	else:
		depth = move_toward(depth, there, delta * (DRAGGED_PX_S if body.movement_state == MovementStep.Move.DRAGGED else TIDE_PX_S))
	_lay = true
	_rode = crossing != null


## Whether there is water over it now.
func wet() -> bool:
	return _lay and depth >= 1.0


## Whether it floats.
func floats() -> bool:
	return _lay and depth >= AFLOAT


## Puts the lying figure of `look` at its depth, once its pose is drawn.
func place(look: PlayerLook, material: ShaderMaterial) -> void:
	var shown: bool = wet() and look.sprite.visible
	visible = shown and floats()
	if material != null:
		material.set_shader_parameter(&"lying_water", _cuts(look.sprite.flip_h) if shown else Vector3.ZERO)
		if shown:
			material.set_shader_parameter(&"water_line_on", true)
	if not shown:
		return
	look.shadow.visible = false
	look.sprite.offset.y = PlayerPose.sprite_offset(PlayerPose.Pose.DOWNED).y + _lower()
	_foam_at(look.acts.aside, look.sprite.flip_h)


## One frame of a companion who lies dead `there` px deep, drawn by `sprite`, with the line their feet had `line_y` under
## its place. Whether there is water over them.
func still(delta: float, there: int, sprite: Sprite2D, line_y: float) -> bool:
	_clock_s += delta
	depth = move_toward(depth, float(there), delta * TIDE_PX_S) if _lay else float(there)
	_lay = true
	visible = floats()
	if not wet():
		sprite.material = null
		return false
	if _own == null:
		_own = ShaderMaterial.new()
		_own.shader = LOOK
		_own.set_shader_parameter(&"ramps", RAMPS)
		_own.set_shader_parameter(&"slot_row", 0)
		_own.set_shader_parameter(&"water_line_on", true)
	sprite.material = _own
	sprite.offset.y += _lower()
	_own.set_shader_parameter(&"water_line_y", line_y)
	_own.set_shader_parameter(&"lying_water", _cuts(sprite.flip_h))
	_foam_at(sprite.position, sprite.flip_h)
	return true


# How much lower than on the ground it is drawn: up to its near cheek in the water, and up and down with the bob.
func _lower() -> float:
	return minf(floorf(depth), CHEEK_PX) - (1.0 if bobs_up() else 0.0)


# The foam round the figure, which lies at `at`, its head to the `left` or to the right.
func _foam_at(at: Vector2, left: bool) -> void:
	_side = -1.0 if left else 1.0
	position = at + Vector2(MIDDLE.x * _side, MIDDLE.y)
	var now: Array = [floori(_clock_s * FPS) % DASH, visible]
	if now != _drawn:
		_drawn = now
		queue_redraw()


## How deep somebody lies where a wader is `sink` px deep.
static func deep(sink: int) -> int:
	return clampi(sink * PER_WADE_PX + AT_LEAST, 1, FULL)


## Whether the bob has it a px higher now.
func bobs_up() -> bool:
	return floats() and floori(_clock_s * PlayerPose.FLOAT_FPS) % 2 == 1


# What the shader cuts by: the side the head lies to, and how much higher than at the head the line is over the chest and
# over the legs.
func _cuts(left: bool) -> Vector3:
	var covered: float = floorf(depth)
	return Vector3(-1.0 if left else 1.0, minf(covered, CHEST_PX), covered)


# How deep the figure of `body` would lie where it is drawn now: one who was dragged lies off their place.
func _depth_of(body: PlayerBody, crossing: Crossing) -> int:
	if crossing != null:
		var peer: int = crossing.peer_of(body)
		match crossing.rider_state(peer):
			Crossing.Rider.IN_WATER:
				_at_sea = not crossing.has_come_aboard(peer)
			Crossing.Rider.DEAD:
				# With no deck left it is in the water. Else it stays where it died, and one first seen dead, or that a raft
				# comes up under, is in the water unless it lies on the deck.
				if not crossing.vessel_of(peer).intact():
					_sunk = true
					return FULL
				if not _lay or _sunk:
					_at_sea = not crossing.deck_rect_of(peer).has_point(body.global_position)
				_sunk = false
			_:
				_at_sea = false
		return FULL if _at_sea else 0
	var off: Vector2 = DragLook.off_of(body)
	if not TerrainQuery.is_water(body.terrain.terrain_at(Vector2i(((body.position + off) / PlayerBody.TILE_SIZE).floor()))):
		return 0
	return deep(WadeDepth.sink_at(body.terrain, body.global_position + off, WaterTuning.standard()))


func _draw() -> void:
	var oval: PackedVector2Array = _points()
	var turned: int = floori(_clock_s * FPS) % DASH
	for index: int in oval.size():
		if (index + turned) % DASH < DASH_DRAWN:
			draw_rect(Rect2(oval[index], Vector2.ONE), FAR if oval[index].y < 0.0 else NEAR)


# The pixels of the oval in order round it, each once.
static func _points() -> PackedVector2Array:
	if _oval.is_empty():
		var seen: Dictionary[Vector2, bool] = {}
		for step_at: int in 360:
			var at: Vector2 = (Vector2.from_angle(deg_to_rad(step_at)) * Vector2(HALF)).round()
			if not seen.has(at):
				seen[at] = true
				_oval.append(at)
	return _oval
