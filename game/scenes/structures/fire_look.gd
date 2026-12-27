class_name FireLook
extends Node2D
## la-candela-viva (art-pass "Flames are the brightest thing at night", "A fire says how it burns",
## "Smoke tells the truth", "A fire dies"): the living part of a fire's look, a child of its StructureLook,
## which keeps the wood and the light. It draws the flame over the wood in its own colours whatever the night
## is, low when the fire burns low, leaping when it is fed, struggling in a rain that will put it out; the
## embers that go out one by one; sparks; and its smoke: a tall column where the patrol's rule makes the fire
## be seen from the sea, a short wisp where it does not. Everything is read from what this peer already has
## (`lit`, `low`, the ground, the weather). Drawing only.

## It reached a moment of its life on this peer (FireLife.Stage: CATCHING, FED, LOW, EMBERS and the rest), not
## told for a fire that was already so when this peer first drew it.
signal stage_reached(stage: int)

const TILE: float = 16.0
## The flames of the lit fire's sheet, in an uneven order and pace (eighths of a second): it never beats.
const FLAMES: PackedInt32Array = [0, 1, 1, 2, 0, 3, 3, 1, 3, 2, 2, 1, 0, 2, 3, 1, 2, 0, 0, 3, 1, 2, 3]
const FLAME_FPS: float = 8.0
const LOW_FPS: float = 6.0
const TICK_FPS: float = 12.0
## The rows of the fire's picture that are wood, and where they stand over its foot.
const WOOD_ROWS: Rect2 = Rect2(0.0, 11.0, 16.0, 5.0)
const HALF_WIDTH: float = 8.0
## Where a dead fire's wood still glows, in its picture's pixels; the last two are drawn burning in it.
const EMBERS: Array[Vector2i] = [
	Vector2i(4, 12), Vector2i(12, 13), Vector2i(6, 13), Vector2i(11, 12), Vector2i(7, 14), Vector2i(10, 12),
	Vector2i(4, 13), Vector2i(11, 14), Vector2i(5, 14), Vector2i(8, 13), Vector2i(9, 14),
]
const DRAWN_BURNING: int = 9
const EMBER_GLOW_PX: float = 20.0
## A spark: how often one jumps, how long it lives and how high it goes.
const SPARK_EVERY_S: float = 0.8
const SPARK_S: float = 0.55
const SPARK_RISE_PX: float = 17.0
const FED_SPARKS: int = 7
## Seconds of light left in a rain that puts fires out, as shares of what it takes: the flame spits, then is
## half as high, then a tongue.
const WET_MID: float = 0.4
const WET_LOW: float = 0.75
## The smoke: seen from the sea, short, and somebody else's signal (height, puffs in the air, seconds).
const SEEN_SMOKE: Vector3 = Vector3(56.0, 8.0, 3.0)
const SHORT_SMOKE: Vector3 = Vector3(18.0, 3.0, 1.8)
const SIGNAL_SMOKE: Vector3 = Vector3(78.0, 10.0, 3.4)
const SMOKE_FROM_PX: float = 15.0
const LOW_SMOKE_FROM_PX: float = 10.0
## La humareda's keeper, by name: its script loads the session's, which loads this one.
const SIGNAL_KEEPER: NodePath = ^"Humareda"
const WEATHER: StringName = &"weather"

var life: FireLife = FireLife.new()
var smoke: SmokeColumn = SmokeColumn.new()
## The light its StructureLook gives it, which dies down after a fire whose node is gone at once.
var pool: PointLight2D = null
## The share of the seconds a rain takes to put it out that it has burnt in it.
var wet_share: float = 0.0

var _sprite: AnimatedSprite2D = null
var _flame: Node2D = Node2D.new()
var _clock_s: float = 0.0
var _wet_s: float = 0.0
var _shown: Array = []
# Tiles to the sea, asked once for each ground: a fire does not move, but a peer that joins has the island it
# started on until the host's comes.
var _to_sea: float = -1.0
var _roofed: bool = false
var _rule: PatrolData = null
# The ground it burns on, so a fire that goes with its island does not smoke on the next one; and whether its
# island was left, which a client's copy may outlive by some frames.
var _ground: TerrainQuery = null
var _left_behind: bool = false
var _told: bool = false
var _went_out: bool = false


func _init() -> void:
	name = &"Flames"
	add_to_group(&"art_view")
	add_to_group(WindowLights.GROUP)
	_flame.material = CandelaArt.bright()
	_flame.draw.connect(_draw_flame)
	add_child(_flame)
	smoke.feeding = false
	add_child(smoke)


## Follows the wood drawn by `sprite`, a child beside it in the same look.
static func over(sprite: AnimatedSprite2D) -> FireLook:
	var look := FireLook.new()
	look._sprite = sprite
	sprite.add_sibling(look)
	look.tree_exiting.connect(look._on_leaving)
	return look


## Draws `fire` as it is, `delta` seconds on (INF: settled, with no moment left half way). Called by the
## fire's look once its wood is shown.
func follow(fire: Fire, delta: float) -> void:
	_hear_of_travel(fire)
	var before: bool = life.burning()
	var stage: int = life.stage
	# de-la-mano-al-sitio: it leaps when the wood is in it, not while that is still on its way.
	life.step(delta, fire.lit, fire.low or PutFly.landed(fire, &"", 1) == 0)
	if life.stage != stage and not is_inf(delta):
		stage_reached.emit(life.stage)
	if not is_inf(delta):
		_clock_s += delta
		_soak(fire, delta)
	if fire.lit:
		_went_out = false
	elif before and not is_inf(delta):
		_went_out = true
		FireOut.show_at(self, Vector2.ZERO, false, wet_share > 0.0)
	position = _sprite.position
	_pace(fire, delta)
	_feed_smoke(fire, delta)
	var now: Array = [picture(), picture_frame(), life.stage, _sprite.frame, _tick()]
	if now != _shown:
		_shown = now
		_flame.queue_redraw()
		queue_redraw()


## The flame drawn now: &"" for the fire's own sheet (or for none), else an animation of CandelaArt.
func picture() -> StringName:
	if not life.burning():
		return &""
	if wet_share >= WET_LOW:
		return &"flame_low"
	match life.stage:
		FireLife.Stage.CATCHING:
			return &"flame_low" if life.age_s < FireLife.CATCH_S * 0.45 else &"flame_mid"
		FireLife.Stage.SINKING:
			return &"flame_mid"
		FireLife.Stage.LOW:
			return &"flame_low"
		FireLife.Stage.FED:
			return &"flame_mid" if life.age_s < 0.09 else &"flame_high"
	return &"flame_mid" if wet_share >= WET_MID else &""


func picture_frame() -> int:
	var name_now: StringName = picture()
	if name_now.is_empty():
		return 0
	var fps: float = LOW_FPS if name_now == &"flame_low" else FLAME_FPS
	return posmod(floori(_clock_s * fps) + _odd(), CandelaArt.frame_count(name_now))


## The share of the fire's light it gives now.
func light() -> float:
	var share: float = life.light(HurtCues.reduce_flashes)
	if wet_share >= WET_LOW:
		return minf(share, 0.45)
	return minf(share, 0.7) if wet_share >= WET_MID else share


## What of the night its embers open round them while they last (as a window's, WindowLights.glints): a glow to
## find it by, no light. A fire that burns opens its own.
func glints() -> Array[Vector3]:
	var found: Array[Vector3] = []
	if life.stage == FireLife.Stage.EMBERS and is_visible_in_tree():
		var left: float = 1.0 - life.age_s / FireLife.EMBERS_S
		found.append(Vector3(global_position.x, global_position.y - 4.0, roundf(EMBER_GLOW_PX * ceilf(left * 3.0) / 3.0)))
	return found


## How a fire at this place smokes now: seen from the sea by the patrol's own rule or not.
func seen_from_sea(fire: Fire) -> bool:
	var session := CoopSession.of(fire)
	if session == null:
		return false
	var ground: TerrainQuery = SmokeTell.as_built(session.terrain)
	if _to_sea < 0.0 or (ground != _ground and not _left_behind and not WorldEvents.is_leaving(fire)):
		_rule = PatrolData.new()
		_ground = ground
		var at: Vector2 = fire.global_position / TILE
		var cell := Vector2i(floori(at.x), floori(at.y))
		_to_sea = SmokeTell.sea_tiles(session.terrain, cell, _rule.smoke_shore_tiles_day)
		_roofed = _ground.is_roofed(cell)
	return SmokeTell.seen_at(_to_sea, _roofed, session.climate.phase, _rule)


# Once: from here on it knows when its island is left (told on every peer; a peer that joins gets the host's
# island without it).
func _hear_of_travel(fire: Fire) -> void:
	if _told:
		return
	var session := CoopSession.of(fire)
	if session != null:
		_told = true
		session.island_travel_requested.connect(_on_island_left)


func _on_island_left(_island_id: StringName, _arrivals: Dictionary, _raft_integrity: float, _index: int, _island_hash: String) -> void:
	_left_behind = true


# --- each step ----------------------------------------------------------------------------------

# The lit sheet's frames come in an uneven order, a fire's own by its place, so no two beat as one. Only
# while time runs: a look settled at once keeps the sheet's own pace.
func _pace(fire: Fire, delta: float) -> void:
	if is_inf(delta) or not fire.lit:
		_sprite.speed_scale = 1.0
		return
	_sprite.speed_scale = 0.0
	var beat: int = posmod(floori(_clock_s * FLAME_FPS) + _odd() * 5, FLAMES.size())
	var frame: int = FLAMES[beat]
	if _sprite.frame != frame and frame < _sprite.sprite_frames.get_frame_count(_sprite.animation):
		_sprite.frame = frame


# How long it has burnt in a rain that puts fires out, as the host counts it (Fire._rained_out).
func _soak(fire: Fire, delta: float) -> void:
	var needs: float = _douses_in_s(fire)
	_wet_s = _wet_s + delta if needs >= 0.0 and life.burning() else 0.0
	if not life.burning():
		wet_share = wet_share if needs >= 0.0 else 0.0
	else:
		wet_share = 0.0 if needs < 0.0 else (1.0 if needs <= 0.0 else clampf(_wet_s / needs, 0.0, 1.0))


# Seconds the weather over it takes to put a fire out, below 0 for a weather that does not.
func _douses_in_s(fire: Fire) -> float:
	var session := CoopSession.of(fire)
	if session == null or session.climate == null or session.climate.weather_id.is_empty():
		return -1.0
	if not GameState.content.has_entry(WEATHER, session.climate.weather_id):
		return -1.0
	return (GameState.content.get_entry(WEATHER, session.climate.weather_id) as WeatherData).fire_extinguish_s


func _feed_smoke(fire: Fire, delta: float) -> void:
	if is_inf(delta):
		return
	var seen: bool = life.burning() and seen_from_sea(fire)
	# The rain beats a wisp down; a column that gives the fire away stands until the fire is out.
	smoke.feeding = life.burning() and (seen or wet_share <= 0.0)
	if not smoke.feeding:
		return
	var low: bool = life.stage == FireLife.Stage.LOW or wet_share >= WET_MID
	var signal_fire: bool = seen and _is_signal(fire)
	var size: Vector3 = SIGNAL_SMOKE if signal_fire else (SEEN_SMOKE if seen else SHORT_SMOKE)
	smoke.tone = SmokeColumn.Tone.DARK if signal_fire else SmokeColumn.Tone.PALE
	smoke.height_px = size.x
	smoke.count = int(size.y)
	smoke.life_s = size.z
	# A low fire's smoke is as high (the rule sees it as before) and thinner.
	smoke.thin = (1 if seen else 2) if low else (0 if seen else 1)
	smoke.foot = Vector2(0.0, -(LOW_SMOKE_FROM_PX if low else SMOKE_FROM_PX))


# Whether this is the fire somebody else lit on the far point (Humareda, on every peer).
func _is_signal(fire: Fire) -> bool:
	var session := CoopSession.of(fire)
	var keeper: Node = session.get_node_or_null(SIGNAL_KEEPER) if session != null else null
	var at: Variant = keeper.get(&"fire_px") if keeper != null else null
	return at is Vector2 and (at as Vector2).distance_to(session.to_local(fire.global_position)) <= 1.0


# The fire's node goes: a fogatica leaves nothing, so what is seen of its end stands by itself. A fire that
# goes with its island (or with the whole run) ends without a sign. The smoke that stood over it climbs out and
# its light dies down, as they do over a fire whose wood is left.
func _on_leaving() -> void:
	if _left_behind or not (life.burning() or _went_out and life.age_s < 0.3) or _clock_s <= 0.0:
		return
	var session := CoopSession.of(self)
	if session == null or WorldEvents.is_leaving(session):
		return
	var light: PointLight2D = FireOut.light_like(pool) if is_instance_valid(pool) and pool.visible else null
	FireLook._show_end.call_deferred(session.get_instance_id(), session.to_local(global_position), _ground, wet_share > 0.0, smoke.last_puffs(), light)


# By the session's number: it may be gone by the time this runs.
static func _show_end(session_id: int, at: Vector2, ground: TerrainQuery, in_rain: bool, column: SmokeColumn, light: PointLight2D) -> void:
	var session := instance_from_id(session_id) as CoopSession
	var out: FireOut = null
	if session != null and session.is_inside_tree() and not _moved_on(session, ground):
		out = FireOut.show_at(session, at, true, in_rain)
	if out == null:
		if column != null:
			column.free()
		if light != null:
			light.free()
		return
	if column != null:
		out.take_smoke(column)
	if light != null:
		out.take_light(light)
	# The island may change under it on this very frame: a fire left behind is not one that went out.
	for frame: int in 2:
		await session.get_tree().process_frame
		if not is_instance_valid(out) or not is_instance_valid(session) or not session.is_inside_tree():
			return
	if _moved_on(session, ground):
		out.queue_free()


# Whether the session stands on other ground than the fire burned on.
static func _moved_on(session: CoopSession, ground: TerrainQuery) -> bool:
	return ground == null or SmokeTell.as_built(session.terrain) != ground


# --- the drawing --------------------------------------------------------------------------------

func _tick() -> int:
	return floori(_clock_s * TICK_FPS) if life.stage != FireLife.Stage.COLD else 0


# A number of its own from its place, so that two fires do not burn as one.
func _odd() -> int:
	var cell := Vector2i((global_position / TILE).floor()) if is_inside_tree() else Vector2i.ZERO
	return CandelaArt.scatter(cell.x * 131 + cell.y * 17, 8)


# In the dark with everything else: the wood under a flame that is not the sheet's, and wood gone cold.
func _draw() -> void:
	var own_flame: bool = not picture().is_empty()
	_sprite.self_modulate = Color(1.0, 1.0, 1.0, 0.0) if own_flame else Color.WHITE
	if own_flame:
		draw_texture_rect_region(_wood(), Rect2(-HALF_WIDTH, -WOOD_ROWS.size.y, WOOD_ROWS.size.x, WOOD_ROWS.size.y), WOOD_ROWS)
	elif not life.burning():
		for i: int in range(DRAWN_BURNING, EMBERS.size()):
			if not _glows(i):
				draw_rect(Rect2(_ember_at(i), Vector2.ONE), CandelaArt.COLD)
	if life.burning() and wet_share > 0.0:
		_draw_spits()


func _draw_flame() -> void:
	if not life.burning():
		for i: int in EMBERS.size():
			if _glows(i):
				var bright: bool = HurtCues.reduce_flashes or CandelaArt.scatter(i * 31 + floori(_clock_s * 1.5), 3) > 0
				_flame.draw_rect(Rect2(_ember_at(i), Vector2.ONE), CandelaArt.FLAME if bright else CandelaArt.EDGE)
		return
	var own: StringName = picture()
	if own.is_empty():
		_flame.draw_texture(FlameMask.flame(_wood()), _sprite.offset)
	else:
		_flame.draw_texture_rect_region(FlameMask.flame(_wood()), Rect2(-HALF_WIDTH, -WOOD_ROWS.size.y, WOOD_ROWS.size.x, WOOD_ROWS.size.y), WOOD_ROWS)
		CandelaArt.draw(_flame, own, picture_frame(), Vector2.ZERO)
	_draw_sparks()


# The fire's own picture now.
func _wood() -> Texture2D:
	return _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)


# One spark now and then, and a handful at once when it is fed.
func _draw_sparks() -> void:
	if life.stage == FireLife.Stage.FED:
		for i: int in FED_SPARKS:
			_draw_spark(i * 3 + 1, life.age_s - float(i) * 0.04)
	elif life.stage == FireLife.Stage.WHOLE and wet_share <= 0.0:
		var number: int = floori(_clock_s / SPARK_EVERY_S)
		_draw_spark(number + _odd(), _clock_s - float(number) * SPARK_EVERY_S - 0.08 * CandelaArt.scatter(number, 4))


func _draw_spark(number: int, age_s: float) -> void:
	if age_s < 0.0 or age_s >= SPARK_S:
		return
	var t: float = age_s / SPARK_S
	var side: float = float(CandelaArt.scatter(number, 9) - 4)
	var at := Vector2(side * (0.5 + t) + smoke.lean * 6.0 * t, -9.0 - SPARK_RISE_PX * (1.0 - (1.0 - t) * (1.0 - t))).round()
	_flame.draw_rect(Rect2(at, Vector2.ONE), CandelaArt.HEART if t < 0.35 else (CandelaArt.FLAME if t < 0.75 else CandelaArt.EDGE))


# The rain on it: white specks that jump off the wood.
func _draw_spits() -> void:
	for i: int in (3 if wet_share >= WET_MID else 2):
		var beat: float = _clock_s * 2.5 + float(i) * 0.37
		var t: float = fposmod(beat, 1.0)
		var number: int = floori(beat) * 3 + i
		if t < 0.6:
			var at := Vector2(float(CandelaArt.scatter(number, 11) - 5), -6.0 - 10.0 * t).round()
			draw_rect(Rect2(at, Vector2.ONE if t > 0.3 else Vector2(1.0, 2.0)), Color("#ffffff") if t < 0.3 else Color("#cbdbfc"))


# Whether ember `i` still glows: they go out one by one, the last near the end; none in the settled cold.
func _glows(i: int) -> bool:
	if life.stage != FireLife.Stage.EMBERS:
		return false
	return life.age_s < FireLife.EMBERS_S * (0.25 + 0.75 * float(EMBERS.size() - i) / float(EMBERS.size()))


func _ember_at(i: int) -> Vector2:
	return _sprite.offset + Vector2(EMBERS[i])
