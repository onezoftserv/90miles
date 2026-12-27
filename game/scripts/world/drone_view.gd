class_name DroneView
extends Node
## el-dron (design D8, D9; audio "The drone's buzz"): this peer's drawing and sound of the drone its
## keeper flies. Its body is drawn `altitude_px` above the point under it, over everything on the island
## but the rain, its rotors turning; its shadow lies on the ground at that point; its lamp blinks red on
## a sky layer, so it shows at night when the body is dark; after a wave seen two lamps stay lit, green, and it
## dips. Its buzz is asked of the audio service each frame at a level set by the distance from this
## peer's own player to the point under it, from its side of the screen, and silenced when the pass is
## over or the view leaves. Drawing and sound only: it writes nothing.

const NAME: StringName = &"DroneView"
const BUZZ: StringName = &"drone_buzz"
const TILE: float = 16.0
## The sprite sheet's frame (two frames side by side, the rotors turning).
const FRAME := Vector2i(32, 20)
const FRAMES: int = 2
const FRAME_S: float = 0.08
## Over everything on the island but the rain (RainOverlay is 10); the shadow under the bodies.
const BODY_Z: int = 9
const SHADOW_Z: int = -1
## The sky layer of the light (the lightning's).
const SKY_LAYER: int = 2
## Where the light sits on the body, from the point the body is drawn at (its bottom middle).
const LIGHT_OFFSET := Vector2(0.0, -14.0)
const RED := Color(1.0, 0.2, 0.15, 1.0)
const GREEN := Color(0.35, 1.0, 0.4, 1.0)
## sin-fiarse-del-color: one lamp that blinks while it looks, and two that stay lit once it has seen a wave; the dark round
## each keeps it in sight over the sand.
const LAMP_PX: float = 2.0
const LAMP_GAP_PX: float = 2.0
## Half the screen's width in pixels, for the buzz's side.
const HALF_VIEW_PX: float = 320.0

var keeper: DroneKeeper = null
var tuning: DroneTuning = null
## Where the buzz goes: the AudioManager service unless a test hands its own.
var audio: Node = null
## Seconds since the view began, for the rotors and the light.
var clock_s: float = 0.0
## Seconds since a wave was seen on this peer, below 0 before.
var seen_s: float = -1.0
## The level and side the buzz was last asked for (tests).
var buzz_level: float = 0.0
var buzz_side: float = 0.0

var _sprite: Texture2D = null
var _shadow_texture: Texture2D = null
var _body: Node2D = null
var _shadow: Node2D = null
var _sky: CanvasLayer = null
var _light: Node2D = null


func _init() -> void:
	name = NAME


## Draws and plays `of_keeper`'s drone.
func bind(of_keeper: DroneKeeper) -> void:
	keeper = of_keeper
	tuning = of_keeper.tuning if of_keeper.tuning != null else DroneTuning.standard()
	_sprite = tuning.sprite
	_shadow_texture = tuning.shadow
	_shadow = Node2D.new()
	_shadow.name = &"Shadow"
	_shadow.z_index = SHADOW_Z
	_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shadow.draw.connect(_draw_shadow)
	add_child(_shadow)
	_body = Node2D.new()
	_body.name = &"Body"
	_body.z_index = BODY_Z
	_body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_body.draw.connect(_draw_body)
	add_child(_body)
	_sky = CanvasLayer.new()
	_sky.name = &"Sky"
	_sky.layer = SKY_LAYER
	_sky.follow_viewport_enabled = true
	add_child(_sky)
	_light = Node2D.new()
	_light.name = &"Light"
	_light.draw.connect(_draw_light)
	_sky.add_child(_light)
	if not keeper.seen.is_connected(_on_seen):
		keeper.seen.connect(_on_seen)


func _process(delta: float) -> void:
	step(delta)


func _exit_tree() -> void:
	_ask_buzz(0.0, buzz_side)


## `delta` seconds of drawing and sound.
func step(delta: float) -> void:
	clock_s += delta
	if seen_s >= 0.0:
		seen_s += delta
	if _body != null:
		_body.queue_redraw()
		_shadow.queue_redraw()
		_light.queue_redraw()
	var ground: Vector2 = keeper.ground() if is_instance_valid(keeper) else Vector2.INF
	if ground == Vector2.INF:
		_ask_buzz(0.0, buzz_side)
		return
	var near: Vector2 = _own_player_at()
	if near == Vector2.INF:
		_ask_buzz(0.0, buzz_side)
		return
	_ask_buzz(buzz_level_at(near.distance_to(ground) / TILE), clampf((ground.x - near.x) / HALF_VIEW_PX, -1.0, 1.0))


## The buzz's level for a drone `tiles` away from this peer's player: full within the near tiles,
## nothing beyond the far ones, a straight fade between.
func buzz_level_at(tiles: float) -> float:
	var near: float = tuning.buzz_near_tiles
	var far: float = maxf(tuning.buzz_far_tiles, near + 0.01)
	if tiles <= near:
		return 1.0
	if tiles >= far:
		return 0.0
	return 1.0 - (tiles - near) / (far - near)


## Pixels the body is drawn above the point under it now: its altitude, less the dip after a wave seen.
func altitude_now() -> float:
	var alt: float = tuning.altitude_px
	if seen_s >= 0.0 and seen_s < tuning.seen_dip_s and tuning.seen_dip_s > 0.0:
		alt -= tuning.seen_dip_px * sin(PI * seen_s / tuning.seen_dip_s)
	return alt


## Whether the light is on now (half of each blink; all the time once it has answered).
func light_on() -> bool:
	if HurtCues.reduce_flashes or (is_instance_valid(keeper) and keeper.answered):
		return true
	var blink: float = maxf(tuning.blink_s, 0.05)
	return fposmod(clock_s, blink) < blink * 0.5


func _on_seen() -> void:
	seen_s = 0.0


func _own_player_at() -> Vector2:
	var session := CoopSession.of(keeper) if is_instance_valid(keeper) else null
	if session == null or not session.is_inside_tree():
		return Vector2.INF
	var ear: Variant = EarSpot.at(session, session.multiplayer.get_unique_id())
	return session.to_local(ear as Vector2) if ear != null else Vector2.INF


func _ask_buzz(level: float, side: float) -> void:
	var out: Node = audio if is_instance_valid(audio) else AudioManager
	if not is_equal_approx(side, buzz_side) and level > 0.0 and out.has_method(&"set_loop_pan"):
		out.call(&"set_loop_pan", BUZZ, side)
		buzz_side = side
	if is_equal_approx(level, buzz_level):
		return
	buzz_level = level
	if out.has_method(&"set_loop_level"):
		out.call(&"set_loop_level", BUZZ, level)


func _draw_shadow() -> void:
	var ground: Vector2 = keeper.ground() if is_instance_valid(keeper) else Vector2.INF
	if ground == Vector2.INF:
		return
	if _shadow_texture != null:
		var size: Vector2 = _shadow_texture.get_size()
		_shadow.draw_texture(_shadow_texture, (ground - size * 0.5).floor())
	else:
		_shadow.draw_rect(Rect2((ground - Vector2(6.0, 3.0)).floor(), Vector2(12.0, 6.0)), Color(0.0, 0.0, 0.0, 0.3))


func _draw_body() -> void:
	var ground: Vector2 = keeper.ground() if is_instance_valid(keeper) else Vector2.INF
	if ground == Vector2.INF:
		return
	var foot: Vector2 = (ground - Vector2(0.0, altitude_now())).floor()
	var frame: int = posmod(floori(clock_s / FRAME_S), FRAMES)
	var at: Vector2 = foot - Vector2(float(FRAME.x) * 0.5, float(FRAME.y))
	if _sprite != null:
		_body.draw_texture_rect_region(_sprite, Rect2(at, Vector2(FRAME)), Rect2(Vector2(frame * FRAME.x, 0), Vector2(FRAME)))
	else:
		_body.draw_rect(Rect2(at + Vector2(6.0, 6.0), Vector2(12.0, 6.0)), Color(0.9, 0.9, 0.9, 1.0))


func _draw_light() -> void:
	var ground: Vector2 = keeper.ground() if is_instance_valid(keeper) else Vector2.INF
	if ground == Vector2.INF or not light_on():
		return
	var at: Vector2 = (ground - Vector2(0.0, altitude_now()) + LIGHT_OFFSET).floor()
	for lamp: Rect2 in lamps():
		_light.draw_rect(Rect2(at + lamp.position, lamp.size).grow(1.0), HudStyle.OUTLINE)
	for lamp: Rect2 in lamps():
		_light.draw_rect(Rect2(at + lamp.position, lamp.size), GREEN if keeper.answered else RED)


## Its lamps, from the point the light sits at: one, or two side by side once it has answered.
func lamps() -> Array[Rect2]:
	var size := Vector2(LAMP_PX, LAMP_PX)
	if not is_instance_valid(keeper) or not keeper.answered:
		return [Rect2(Vector2(-1.0, 0.0), size)]
	return [Rect2(Vector2(-LAMP_PX - LAMP_GAP_PX * 0.5, 0.0), size), Rect2(Vector2(LAMP_GAP_PX * 0.5, 0.0), size)]
