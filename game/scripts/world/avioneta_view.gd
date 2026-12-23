class_name AvionetaView
extends Node
## la-avioneta (design D6; audio "The patrol plane's engine"): this peer's drawing and sound of the plane
## its keeper flies: the plane `altitude_px` above the point under it, over everything on the island but
## the rain, its propellers turning, its wings rocking once it has seen someone; the box under its
## parachute; a shadow on the ground under each. Its engine is asked of the audio service each frame by
## the distance from this peer's own player, from its side of the screen, and silenced when it is gone or
## the view leaves. Drawing and sound only: it writes nothing.

const NAME: StringName = &"AvionetaView"
const ENGINE: StringName = &"plane_engine"
const TILE: float = 16.0
const FRAME := Vector2i(96, 64)
const FRAMES: int = 2
const SHADOW_HALF: Vector2 = Vector2(34.0, 6.0)
const FRAME_S: float = 0.05
## Over everything on the island but the rain (RainOverlay is 10); the shadows under the bodies.
const BODY_Z: int = 9
const SHADOW_Z: int = -1
## One rock of the wings, and one swing of the parachute (seconds, pixels).
const ROCK_PERIOD_S: float = 0.7
const SWING_PERIOD_S: float = 2.0
const SWING_PX: float = 3.0
## Half the screen's width in pixels, for the engine's side.
const HALF_VIEW_PX: float = 320.0

var keeper: AvionetaKeeper = null
var tuning: AvionetaTuning = null
## Where the engine goes: the AudioManager service unless a test hands its own.
var audio: Node = null
var clock_s: float = 0.0
## Seconds since it saw the party on this peer, below 0 before.
var seen_s: float = -1.0
## The level and side the engine was last asked for (tests).
var engine_level: float = 0.0
var engine_side: float = 0.0

var _body: Node2D = null
var _shadow: Node2D = null


func _init() -> void:
	name = NAME


func bind(of_keeper: AvionetaKeeper) -> void:
	keeper = of_keeper
	tuning = of_keeper.tuning if of_keeper.tuning != null else AvionetaTuning.standard()
	_shadow = _layer(&"Shadow", SHADOW_Z, _draw_shadow)
	_body = _layer(&"Body", BODY_Z, _draw_body)
	if not keeper.saw.is_connected(_on_saw):
		keeper.saw.connect(_on_saw)


func _layer(layer_name: StringName, z: int, draws: Callable) -> Node2D:
	var node := Node2D.new()
	node.name = layer_name
	node.z_index = z
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.draw.connect(draws)
	add_child(node)
	return node


func _process(delta: float) -> void:
	step(delta)


func _exit_tree() -> void:
	_ask_engine(0.0, engine_side)


func step(delta: float) -> void:
	clock_s += delta
	if seen_s >= 0.0:
		seen_s += delta
	if _body != null:
		_body.queue_redraw()
		_shadow.queue_redraw()
	var ground: Vector2 = _ground()
	var near: Vector2 = _own_player_at()
	if ground == Vector2.INF or near == Vector2.INF:
		_ask_engine(0.0, engine_side)
		return
	_ask_engine(engine_level_at(near.distance_to(ground) / TILE), clampf((ground.x - near.x) / HALF_VIEW_PX, -1.0, 1.0))


## The engine's level for a plane `tiles` away from this peer's player: full within the near tiles,
## nothing beyond the far ones, a straight fade between.
func engine_level_at(tiles: float) -> float:
	return 1.0 - clampf(inverse_lerp(tuning.engine_near_tiles, maxf(tuning.engine_far_tiles, tuning.engine_near_tiles + 0.01), tiles), 0.0, 1.0)


## Radians its wings are rocked now.
func rock_now() -> float:
	if seen_s < 0.0 or seen_s >= tuning.rock_s:
		return 0.0
	return tuning.rock_rad * sin(TAU * seen_s / ROCK_PERIOD_S)


## Pixels the box hangs above where it lands now, or -1 when none is in the air.
func box_height() -> float:
	var share: float = keeper.flight.fall_share(keeper.flown_s) if is_instance_valid(keeper) and keeper.flying() else -1.0
	return tuning.altitude_px * (1.0 - share) if share >= 0.0 and share < 1.0 else -1.0


func _on_saw() -> void:
	seen_s = 0.0


func _ground() -> Vector2:
	return keeper.ground() if is_instance_valid(keeper) else Vector2.INF


func _own_player_at() -> Vector2:
	var session := CoopSession.of(keeper) if is_instance_valid(keeper) else null
	if session == null or not session.is_inside_tree():
		return Vector2.INF
	var ear: Variant = EarSpot.at(session, session.multiplayer.get_unique_id())
	return session.to_local(ear as Vector2) if ear != null else Vector2.INF


func _ask_engine(level: float, side: float) -> void:
	var out: Node = audio if is_instance_valid(audio) else AudioManager
	if not is_equal_approx(side, engine_side) and level > 0.0 and out.has_method(&"set_loop_pan"):
		out.call(&"set_loop_pan", ENGINE, side)
		engine_side = side
	if is_equal_approx(level, engine_level):
		return
	engine_level = level
	if out.has_method(&"set_loop_level"):
		out.call(&"set_loop_level", ENGINE, level)


func _draw_shadow() -> void:
	var ground: Vector2 = _ground()
	if ground == Vector2.INF or tuning.shadow == null:
		return
	var size: Vector2 = tuning.shadow.get_size()
	# barcos-de-verdad: as long as the plane that throws it; the box's is the drop shadow's own.
	HullShadow.draw_on(_shadow, ground, SHADOW_HALF)
	if box_height() >= 0.0:
		_shadow.draw_texture_rect(tuning.shadow, Rect2((keeper.flight.point - size * 0.25).floor(), (size * 0.5).floor()), false)


func _draw_body() -> void:
	var ground: Vector2 = _ground()
	if ground == Vector2.INF:
		return
	var height: float = box_height()
	if height >= 0.0 and tuning.parachute != null:
		var hung: Vector2 = tuning.parachute.get_size()
		var swing: float = SWING_PX * sin(TAU * clock_s / SWING_PERIOD_S)
		_body.draw_texture(tuning.parachute, (keeper.flight.point + Vector2(swing - hung.x * 0.5, -height - hung.y)).floor())
	if tuning.sprite == null:
		return
	var frame: int = posmod(floori(clock_s / FRAME_S), FRAMES)
	# Drawn with its nose toward +x; flying west it is mirrored.
	_body.draw_set_transform((ground - Vector2(0.0, tuning.altitude_px)).floor(), rock_now(), Vector2(float(keeper.flight.way), 1.0))
	_body.draw_texture_rect_region(tuning.sprite, Rect2(-Vector2(FRAME) * 0.5, Vector2(FRAME)), Rect2(Vector2(frame * FRAME.x, 0), Vector2(FRAME)))
	_body.draw_set_transform(Vector2.ZERO)
