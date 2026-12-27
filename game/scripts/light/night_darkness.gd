class_name NightDarkness
extends CanvasLayer
## la-chismosa (weather-daynight "Night darkness"): at night this peer's screen is dark away from
## light. Clear: a few tiles round the local player (eyes used to the dark), every lit fire's pool,
## every lit lamp, torch, raft lamp and flare (LightSpot), every lit window (WindowLights). It sits above the world and below the
## HUD, reads positions this peer already has and writes nothing: the host's rules never ask what a
## player could see, so a player may still pick up what they cannot see. Drawing only.
## mar-de-luna: a rider at sea has a moonlit night (`sea_darkness`, `sea_night_sight_tiles`), and what
## comes down the lanes (rocks, debris, floating pieces), the cutter's hull and beam and the last
## crossing's shore lights glint through it, so a night crossing can be read. The island's night is
## unchanged.
## que-se-lea: what is said is heard, not seen: the dark leaves the plate of every speech bubble clear.
## cual-es-cual: it says whom it `hides`, for the names over the friends' heads (HardToSee).
## se-te-ve-en-el-cuerpo: who dies at night is still seen. With the run over, the screen stays as dark and the circle
## round them as clear as they were until the shell has closed on them; where the others play on, the circle goes
## down in steps, and then the dark lifts for who watches, as before.

const SHADER_PATH: String = "res://scripts/light/night_darkness.gdshader"
const MAX_LIGHTS: int = 32
## SpeechBubble.GROUP, by name: this script is loaded before the bubbles' scene.
const SAID_GROUP: StringName = &"speech_bubbles"
const MAX_SAID: int = 8
const TILE: float = 16.0
## Above the world (0), below the run's HUD (3).
const LAYER: int = 1
## la-candela-viva: how far a flare in the air opens the night round it.
const FLYING_PX: float = 22.0
## la-noche-no-parpadea: after the camera, the bodies and what they say have moved in this frame, or a line's
## first picture is dark and its plate is followed a step behind.
const PRIORITY: int = 10
const GROUP: StringName = &"night_darkness"
## cual-es-cual: who stands in a dark of this much is not made out. The moonlit sea is never as dark.
const HIDES_FROM: float = 0.5

var tuning: LightTuning = LightTuning.standard()
var session: CoopSession = null
var sky: WorldSky = null
## How dark the screen is now, 0 to `tuning.darkness`.
var level: float = 0.0
# ultima-vuelta: this peer's player has been on it once: the first picture is as dark as the clock says, and only
# what changes afterwards comes little by little. A run begins at dawn, and it used to open light, go dark and
# clear again.
var _begun: bool = false

# se-te-ve-en-el-cuerpo: the player this peer had alive last, the vessel they rode, how long they have been dead
# with the run going on, and how much of their own sight is drawn.
var _mine: PlayerBody = null
var _mine_rode: Crossing = null
var _dead_s: float = 0.0
var _sight_share: float = 1.0

# la-candela-viva: the clear places as they are drawn, opening and closing over a moment; and, from the last
# `world_lights`, how deep each light's edge breathes and where its lights end and the sea's glints begin.
var _ease: NightEase = NightEase.new()
var _breaths: PackedByteArray = []
var _lights_end: int = 0
# cual-es-cual: what was clear in the last frame drawn (drawn_lights).
var _lit: Array[Vector3] = []
var _rect: ColorRect = ColorRect.new()
var _material: ShaderMaterial = ShaderMaterial.new()


static func make(for_session: CoopSession) -> NightDarkness:
	var made := NightDarkness.new()
	made.session = for_session
	return made


func _init() -> void:
	name = &"NightDarkness"
	add_to_group(GROUP)
	layer = LAYER
	process_priority = PRIORITY
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.color = Color.WHITE
	_rect.visible = false
	add_child(_rect)


## cual-es-cual: the darkness of `for_session`'s screen, or null.
static func of(for_session: CoopSession) -> NightDarkness:
	if for_session == null or not for_session.is_inside_tree():
		return null
	for node: Node in for_session.get_tree().get_nodes_in_group(GROUP):
		if (node as NightDarkness).session == for_session:
			return node as NightDarkness
	return null


func _ready() -> void:
	_material.shader = load(SHADER_PATH) as Shader
	_rect.material = _material
	if sky == null:
		sky = WeatherManager.sky


func _process(delta: float) -> void:
	var body: PlayerBody = _local_body()
	# cual-es-cual: whoever has landed and watches a friend still at sea sees the sea's night, as that friend does.
	var watching: bool = body != null and body.left_island and is_instance_valid(session) and is_instance_valid(session.watched)
	var crossing: Crossing = ridden(session.watched if watching else body)
	var target: float = target_darkness(crossing != null)
	if body == null:
		target = level if _over() else 0.0
	var rate: float = tuning.darkness / tuning.fade_s if tuning.fade_s > 0.0 else INF
	level = move_toward(level, target, rate * delta) if _begun or body == null else target
	_begun = _begun or body != null
	if body != null:
		_mine = body
		_mine_rode = crossing
		_dead_s = 0.0
		_sight_share = 1.0
	elif is_instance_valid(_mine) and _mine.is_inside_tree() and _mine.meters.dead:
		if not _over():
			_dead_s += EarClock.s(delta)
			_sight_share = ceilf(clampf(1.0 - _dead_s / maxf(tuning.last_light_s, 0.001), 0.0, 1.0) * LightEase.STEPS) / LightEase.STEPS
		body = _mine if _sight_share > 0.0 else null
		crossing = _mine_rode if is_instance_valid(_mine_rode) else null
	_rect.visible = level > 0.0
	if not _rect.visible:
		return
	var to_screen: Transform2D = get_viewport().get_canvas_transform()
	_lit = drawn_lights(delta, body, crossing)
	var packed: PackedVector3Array = screen_lights(_lit, to_screen, get_viewport().get_visible_rect())
	var count: int = packed.size()
	packed.resize(MAX_LIGHTS)
	_material.set_shader_parameter(&"darkness", level)
	_material.set_shader_parameter(&"count", count)
	_material.set_shader_parameter(&"lights", packed)
	_material.set_shader_parameter(&"edge_px", tuning.edge_tiles * TILE * to_screen.get_scale().x)
	_material.set_shader_parameter(&"steps", float(maxi(tuning.edge_steps, 1)))
	var plates: PackedVector4Array = said_plates()
	var said_count: int = plates.size()
	plates.resize(MAX_SAID)
	var tails: PackedVector3Array = said_tails()
	tails.resize(MAX_SAID)
	_material.set_shader_parameter(&"said_count", said_count)
	_material.set_shader_parameter(&"tails", tails)
	var seen: PackedFloat32Array = said_seen()
	seen.resize(MAX_SAID)
	_material.set_shader_parameter(&"said_seen", seen)
	_material.set_shader_parameter(&"said", plates)
	_material.set_shader_parameter(&"view_size", get_viewport().get_visible_rect().size)


## de-una-pantalla-a-otra: what a fade covered comes up as dark as its hour too, as a run's first picture does
## (DayNightTint.snap): no night is seen falling behind it.
func settle() -> void:
	_begun = false


## que-se-lea: the plates of what is said in this session as they are drawn now, in screen pixels (left, top,
## right, bottom), MAX_SAID at most.
func said_plates() -> PackedVector4Array:
	var plates := PackedVector4Array()
	for bubble: CanvasItem in _said():
		var plate: Rect2 = bubble.call(&"plate_rect")
		plates.append(Vector4(plate.position.x, plate.position.y, plate.end.x, plate.end.y))
	return plates


## por-encima-de-lo-dicho: the tail of each of those plates (SpeechBubble.tail_shape), in the same order, so
## the dark clears the tail and not the strip of ground beside it.
func said_tails() -> PackedVector3Array:
	var tails := PackedVector3Array()
	for bubble: CanvasItem in _said():
		tails.append(bubble.call(&"tail_shape"))
	return tails


## la-noche-no-parpadea: how much of the dark each of those plates holds off, in the same order: all of it while
## the line is there, and less as it fades, or every line ended in a window of daylight. It lets go faster
## than the plate does, because the ground behind shows through it by then.
func said_seen() -> PackedFloat32Array:
	var seen := PackedFloat32Array()
	for bubble: CanvasItem in _said():
		seen.append(bubble.modulate.a * bubble.modulate.a)
	return seen


# The speech bubbles of this session on show, MAX_SAID at most.
func _said() -> Array[CanvasItem]:
	var found: Array[CanvasItem] = []
	for node: Node in get_tree().get_nodes_in_group(SAID_GROUP):
		var bubble := node as CanvasItem
		if found.size() >= MAX_SAID:
			break
		if bubble == null or not bubble.is_visible_in_tree() or bubble.get_viewport() != get_viewport() or CoopSession.of(bubble) != session:
			continue
		found.append(bubble)
	return found


## How dark this peer's screen is heading for now: as much of the night's darkness (at sea the moonlit
## `sea_darkness`) as the clock has brought down (NightFall), 0 by day.
func target_darkness(at_sea: bool) -> float:
	if sky == null:
		return 0.0
	return (tuning.sea_darkness if at_sea else tuning.darkness) * NightFall.share(sky.clock, tuning)


## mar-de-luna: the crossing `body`'s player rides now, or null (on an island, waiting ashore, none).
func ridden(body: PlayerBody) -> Crossing:
	if body == null or session == null or not is_instance_valid(session):
		return null
	return Crossing.ridden_by(session, session.peer_of(body))


## la-candela-viva: what is clear as it is drawn, `delta` seconds on (INF: settled): `world_lights`, each light
## opening and closing over a moment, its edge breathing with its flame; the player's own sight and the sea's
## glints as they are.
func drawn_lights(delta: float, body: PlayerBody, crossing: Crossing = null) -> Array[Vector3]:
	var lights: Array[Vector3] = world_lights(body, crossing)
	# A flare in the air opens the night round itself, not yet where it will burn.
	for spot: LightSpot in LightSpot.all(session):
		var there: Vector2 = FlareLook.in_the_air(spot)
		var i: int = lights.find(Vector3(spot.global_position.x, spot.global_position.y, spot.light_radius_tiles * TILE)) if there != Vector2.INF else -1
		if i >= 0:
			lights[i] = Vector3(there.x, there.y, FLYING_PX)
	var lingering: Array[Vector3] = []
	for spot: LightSpot in LightSpot.lingering(session):
		lingering.append(Vector3(spot.global_position.x, spot.global_position.y, spot.light_radius_tiles * TILE))
	var own: int = 1 if body != null and is_instance_valid(body) else 0
	return _ease.step(delta, lights, own, _lights_end, _breaths, lingering)


## What is clear now, in world pixels: (x, y, radius) for the local player's own night sight (at sea
## the moonlit one), each lit fire and each lit light of the session, then what glints on the sea of
## `crossing`.
func world_lights(body: PlayerBody, crossing: Crossing = null) -> Array[Vector3]:
	var found: Array[Vector3] = []
	_breaths = []
	if body != null and is_instance_valid(body):
		_breaths.append(0)
		var sight: float = tuning.sea_night_sight_tiles if crossing != null else tuning.night_sight_tiles
		if sky != null:
			sight = NightFall.sight_tiles(sky.clock, tuning, sight, TILE)
		var here: Vector2 = body.global_position + body.drawn_off
		found.append(Vector3(here.x, here.y, roundf(sight * TILE * _sight_share) if _sight_share < 1.0 else sight * TILE))
	if is_inside_tree():
		var fire_tiles: float = tuning.fire_light_tiles
		if fire_tiles <= 0.0 and body != null and is_instance_valid(body):
			fire_tiles = body.meters.tuning.company_radius_tiles
		for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
			if not is_instance_valid(node) or not node is Node2D or node is SmoulderPatch:
				continue
			var at: Vector2 = (node as Node2D).global_position
			found.append(Vector3(at.x, at.y, fire_tiles * TILE))
			_breaths.append(2)
		for spot: LightSpot in LightSpot.all(session):
			if spot.drowned():
				continue
			_breaths.append(0 if spot.source == LightSpot.Source.FIXED else 1)
			var lit: Vector2 = spot.global_position + spot.drawn_off()
			found.append(Vector3(lit.x, lit.y, spot.light_radius_tiles * TILE))
		# hay-gente: lit windows and the lighthouse's lantern.
		for node: Node in get_tree().get_nodes_in_group(WindowLights.GROUP):
			found.append_array(node.call(&"glints"))
	_lights_end = found.size()
	# mar-de-luna: the glints last, so the shader's cap drops a glint before a fire or a lamp.
	if crossing != null:
		found.append_array(sea_glints(crossing, tuning))
	return found


## mar-de-luna: `lights` (world px) as the shader takes them: in screen px through `to_screen`, only
## those whose pool reaches `view`, at most MAX_LIGHTS, in their order.
static func screen_lights(lights: Array[Vector3], to_screen: Transform2D, view: Rect2) -> PackedVector3Array:
	var packed := PackedVector3Array()
	var scale: float = to_screen.get_scale().x
	for light: Vector3 in lights:
		if packed.size() >= MAX_LIGHTS:
			break
		var at: Vector2 = to_screen * Vector2(light.x, light.y)
		var radius: float = light.z * scale
		if radius <= 0.0 or not view.grow(radius).has_point(at):
			continue
		packed.append(Vector3(at.x, at.y, radius))
	return packed


## mar-de-luna: what glints on `crossing`'s sea, in world pixels (x, y, radius): each rock, debris and
## floating piece on the sea, its half width plus `glint_tiles`, then the cutter's hull and beam and
## the last crossing's shore lights this peer sees (la-farera: and Caridad's beam on a lit Strait).
static func sea_glints(crossing: Crossing, light_tuning: LightTuning) -> Array[Vector3]:
	var found: Array[Vector3] = []
	if crossing == null or crossing.plan == null or crossing.finished:
		return found
	var to_world: Transform2D = (crossing.get_parent() as Node2D).global_transform if crossing.get_parent() is Node2D else Transform2D.IDENTITY
	var hits := CrossingHits.of(crossing)
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat == null or not crossing.beat_shown(beat) or not crossing.beat_on_sea(beat):
			continue
		# la-ultima-mirada: where it is drawn, as long as it is: one that has struck goes on beside its own way.
		var off: Vector2 = hits.drawn_off(crossing, beat) if hits != null else Vector2.ZERO
		if off == Vector2.INF:
			continue
		var at: Vector2 = to_world * (crossing.beat_center(beat) + off)
		found.append(Vector3(at.x, at.y, (crossing.beat_width_tiles(beat) * 0.5 + light_tuning.glint_tiles) * TILE))
	for child: Node in crossing.get_children():
		if child is CrossingCutterLook:
			found.append_array((child as CrossingCutterLook).glints(light_tuning.beam_glint_step_tiles))
		elif child is FalseShoreView:
			found.append_array((child as FalseShoreView).glints(light_tuning.glint_tiles * TILE))
		elif child is FaroBeamView:
			found.append_array((child as FaroBeamView).glints(light_tuning.beam_glint_step_tiles))
	return found


## cual-es-cual: whether whoever stands at `point` (world px) is lost in the dark this peer draws now.
func hides(point: Vector2) -> bool:
	return level >= HIDES_FROM and level * shade_at(point, _lit, tuning.edge_tiles * TILE, tuning.edge_steps) >= HIDES_FROM


## How dark a world point is for `lights`, 0 (clear) to 1 (as dark as it gets): the shader's rule,
## for a test.
static func shade_at(point: Vector2, lights: Array[Vector3], edge_px: float, steps: int) -> float:
	var lit: float = 0.0
	for light: Vector3 in lights:
		lit = maxf(lit, clampf((light.z - point.distance_to(Vector2(light.x, light.y))) / maxf(edge_px, 0.001), 0.0, 1.0))
	var count: float = float(maxi(steps, 1))
	return 1.0 - ceilf(lit * count) / count


# Whether the run is over for everybody: the shell closes on what is on the screen now.
func _over() -> bool:
	return session != null and is_instance_valid(session) and session.run_over


func _local_body() -> PlayerBody:
	if session == null or not is_instance_valid(session) or not session.is_inside_tree():
		return null
	var body := session.body(session.multiplayer.get_unique_id())
	return body if body != null and is_instance_valid(body) and not body.meters.dead else null
