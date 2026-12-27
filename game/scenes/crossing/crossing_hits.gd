class_name CrossingHits
extends Node2D
## la-balsa-se-mece (art-pass "Blows and what they throw up"): what the vessel suffers when something strikes it:
## a rock, debris, a waterspout, a squall's blow, the big swell, a shark. The hull recoils (CrossingRide), water
## and splinters fly (SeaThrows), the local player's camera shakes (ScreenShake), and a rock goes round the hull
## or debris comes apart at its bow (BlowPath). Every peer sees it from what it has: the plan, the clock, the
## vessel's place, its integrity. Whoever comes in later is shown nothing that is over. Drawing only.
## `Hits` in crossing.tscn, at z -17: over the deck, its mast and its fittings, under the riders.

## Something struck a hull, or a wave broke over it, at `at` (session coordinates). For sound. `kind` is one of
## the names below.
signal struck(kind: StringName, at: Vector2)

const ROCK: StringName = &"rock"
const DEBRIS: StringName = &"debris"
const SPOUT: StringName = &"spout"
const SQUALL: StringName = &"squall"
const SWELL: StringName = &"swell"
## A shark, the tiger, anything that hurts the vessel with no beat of the sea's to show for it.
const BITE: StringName = &"bite"

## Before the ride, which it knocks.
const PRIORITY: int = CrossingRide.PRIORITY - 1
## The integrity lost at once that is a blow and not a leak.
const DROP: float = 2.5
## A blow already shown explains what the hull loses for this long after (the host's word of it comes later).
const EXPLAINED_S: float = 1.3
## A clock that jumps farther than this in a frame is one just received, not time gone by.
const JUMP_S: float = 0.6
## The wash of a wave over the planks: seconds, and px a second.
const WASH_S: float = 0.6
const WASH_PX_S: float = 130.0
const FOAM: Color = Color("cbdbfc")
const FOAM_THIN: Color = Color("8fe0f0")


## A rock or debris that struck a hull: which, on which side it goes round, how far it was held off.
class Strike:
	extends RefCounted
	var hull: int = 0
	var side: float = 1.0
	var held: float = 0.0
	## Px it lay aside of its own place as it struck: a piece that only grazed.
	var aside: float = 0.0


## The camera's kick for each kind.
const KICKS: Dictionary[StringName, float] = {ROCK: 0.75, DEBRIS: 0.45, SPOUT: 0.7, SQUALL: 0.7, SWELL: 0.65, BITE: 0.55}

## The splashes (6 frames of 48x36 and 5 of 24x20) and the splinters (3 kinds, 4 turns each, 8x8).
@export var splash_texture: Texture2D
@export var small_splash_texture: Texture2D
@export var splinter_texture: Texture2D

var throws: SeaThrows = SeaThrows.new()

# Beat index -> its strike.
var _strikes: Dictionary[int, Strike] = {}
var _last_s: float = NAN
# Hull -> its integrity last frame, and until when a blow explains its losses.
var _values: Dictionary[int, float] = {}
var _explained: Dictionary[int, float] = {}
# The washes under way: [the hull, the way it runs, its age].
var _washes: Array[Array] = []
var _washed: int = -1


func _init() -> void:
	process_priority = PRIORITY
	add_to_group(&"art_view")


func _ready() -> void:
	throws.splash_art = splash_texture
	throws.small_art = small_splash_texture
	throws.chip_art = splinter_texture


func _process(delta: float) -> void:
	step(delta)


## The blows of `crossing`, or null (a crossing built without its looks).
static func of(crossing: Crossing) -> CrossingHits:
	return crossing.get_node_or_null(^"Hits") as CrossingHits if crossing != null else null


## How far from its own place beat `beat` (a rock or debris) is drawn now. la-balsa-de-verdad: a hull's picture
## is wider than its deck in the rules, so what the rules let by is drawn clear of the picture as it goes past.
func shift_of(crossing: Crossing, beat: CrossingBeat) -> Vector2:
	var index: int = crossing.plan.index_of(beat)
	var since: float = crossing.elapsed_s - beat.time_s
	var x: float = crossing.beat_center(beat).x
	var half: float = crossing.beat_width_tiles(beat) * Crossing.TILE_PX / 2.0
	if _strikes.has(index) and since >= -JUMP_S:
		var strike: Strike = _strikes[index]
		var rect: Rect2 = CrossingRide.drawn_rect(crossing, mini(strike.hull, _hulls(crossing) - 1))
		var clear: float = rect.size.x / 2.0 + half + BlowPath.CLEAR_PX
		var shift: Vector2 = BlowPath.glance(maxf(since, 0.0), strike.side, x - rect.get_center().x, clear, strike.held)
		shift.x = strike.side * maxf(absf(shift.x), strike.aside)
		return shift.round()
	return Vector2(_aside(crossing, beat, since), 0.0 if since > 0.0 else -_held(crossing, beat, since)).round()


## la-ultima-mirada: how far from its own place what beat `beat` brings is drawn now, whatever it is, with the sea's slide
## after a shove. INF when nothing of it is left to see: driftwood that came apart.
func drawn_off(crossing: Crossing, beat: CrossingBeat) -> Vector2:
	var since: float = crossing.elapsed_s - beat.time_s
	if beat.kind == CrossingBeat.Kind.DEBRIS and has_struck(crossing, beat) and since >= BlowPath.APART_S:
		return Vector2.INF
	var off := Vector2(CrossingRide.slip_px(crossing), 0.0)
	if beat.kind == CrossingBeat.Kind.FLOTSAM:
		off.x += aside_of(crossing, crossing.beat_center(beat).x, crossing.beat_width_tiles(beat) * Crossing.TILE_PX / 2.0, since)
	elif not beat.is_waterspout() and not beat.is_sargassum():
		off += shift_of(crossing, beat)
	return off


## Whether beat `beat` struck a hull on this player's screen, and since when its picture has come apart.
func has_struck(crossing: Crossing, beat: CrossingBeat) -> bool:
	return _strikes.has(crossing.plan.index_of(beat))


## One frame: the beats whose time has just come, the blows no beat explains, what flies.
func step(delta: float) -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null or crossing.plan == null:
		return
	# The host's own margin (Crossing.advance): a blow shows in the frame in which it counts.
	var now: float = crossing.elapsed_s + Crossing.EPSILON_S
	if not is_nan(_last_s) and now >= _last_s and now - _last_s <= JUMP_S:
		for item: RefCounted in crossing.plan.events:
			var beat := item as CrossingBeat
			if beat.time_s > _last_s and beat.time_s <= now:
				_meet(crossing, beat)
		_look_for_blows(crossing)
	_last_s = now
	_read_values(crossing)
	_step_washes(delta)
	throws.drift_px = crossing.tuning.scroll_tiles_per_s * Crossing.TILE_PX * crossing.route.speed_multiplier
	if throws.step(delta):
		queue_redraw()


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null:
		return
	for wash: Array in _washes:
		_draw_wash(crossing, wash[0], wash[1], wash[2])
	throws.draw(self, -global_position)


# A beat's time has come: what it does to the vessel, if it meets it.
func _meet(crossing: Crossing, beat: CrossingBeat) -> void:
	match beat.kind:
		CrossingBeat.Kind.ROCK, CrossingBeat.Kind.DEBRIS:
			_meet_lane(crossing, beat)
		CrossingBeat.Kind.SQUALL:
			for index: int in _hulls(crossing):
				if _was_afloat(index):
					_blow(crossing, index)
		CrossingBeat.Kind.SWELL:
			var way: float = -1.0 if beat.side() == CrossingBeat.Side.EAST else 1.0
			for index: int in _hulls(crossing):
				if _was_afloat(index):
					_break_over(crossing, index, way)


func _meet_lane(crossing: Crossing, beat: CrossingBeat) -> void:
	var span: Vector2 = crossing.vessel_span_tiles()
	if span.x <= 0.0 or absf(beat.lane - crossing.steer.position - span.y) >= span.x + crossing.beat_width_tiles(beat) * 0.5 - Crossing.EPSILON_S:
		return
	var x: float = crossing.beat_center(beat).x
	var hull: int = CrossingRide.hull_at(crossing, Vector2(x, 0.0))
	if hull < 0 or not _was_afloat(hull):
		return
	var weed := CrossingWeed.of(crossing)
	if beat.is_sargassum():
		# A mat strikes nothing: it takes hold (CrossingWeed).
		if weed != null:
			weed.catch_on(hull, beat.time_s)
		return
	var rect: Rect2 = CrossingRide.hull_rect(crossing, hull)
	var apart: float = x - rect.get_center().x
	var index: int = crossing.plan.index_of(beat)
	var side: float = signf(apart) if absf(apart) >= 1.0 else (1.0 if index % 2 == 0 else -1.0)
	var kind: StringName = SPOUT if beat.is_waterspout() else (ROCK if beat.kind == CrossingBeat.Kind.ROCK else DEBRIS)
	var shown: Rect2 = CrossingRide.drawn_rect(crossing, hull)
	var edge: float = maxf(rect.size.x / 2.0 - 8.0, 2.0)
	var at := Vector2(rect.get_center().x + clampf(apart, -edge, edge), CrossingArt.bow_y(crossing, rect, clampf(apart, -edge, edge)) + 3.0)
	if kind != SPOUT:
		var strike := Strike.new()
		strike.hull = hull
		strike.side = side
		strike.held = _held(crossing, beat, 0.0)
		strike.aside = absf(_aside(crossing, beat, 0.0))
		_strikes[index] = strike
	var ride := CrossingRide.of(crossing)
	var way: int = -int(side)
	match kind:
		ROCK:
			throws.splash(at)
			throws.splash(at + Vector2(-side * 14.0, 2.0), true, 0.08, side > 0.0)
			throws.splinters(at, 8, -side, index)
			_knock(ride, hull, ride.tuning.knock_rock if ride != null else [], way)
		DEBRIS:
			throws.splash(at, true)
			throws.splinters(at, 5, -side, index)
			_knock(ride, hull, ride.tuning.knock_debris if ride != null else [], way)
		SPOUT:
			for place: Vector2 in [Vector2(shown.position.x + 6.0, shown.end.y - 6.0), Vector2(shown.end.x - 6.0, shown.end.y - 4.0), at]:
				throws.splash(place, false, 0.09 * float(place.x > at.x), place.x > at.x)
			_washes.append([hull, float(way), 0.0])
			_knock(ride, hull, ride.tuning.knock_spout if ride != null else [], way)
	_explain(hull, crossing.elapsed_s)
	shake(crossing, hull, KICKS[kind])
	struck.emit(kind, at)


# A squall's blow on hull `index`: spray over its windward side, the hull thrown to lee.
func _blow(crossing: Crossing, index: int) -> void:
	var rect: Rect2 = CrossingRide.drawn_rect(crossing, index)
	var ride := CrossingRide.of(crossing)
	throws.splash(Vector2(rect.position.x + 3.0, rect.position.y + 14.0))
	throws.splash(Vector2(rect.position.x + 2.0, rect.end.y - 3.0), true, 0.08)
	if rect.size.x > Crossing.TILE_PX * 2.0:
		throws.splash(Vector2(rect.position.x + 20.0, rect.position.y + 4.0), true, 0.16)
	_washes.append([index, 1.0, 0.0])
	_knock(ride, index, ride.tuning.knock_squall if ride != null else [], 1)
	_explain(index, crossing.elapsed_s)
	shake(crossing, index, KICKS[SQUALL])
	struck.emit(SQUALL, rect.get_center())


# The big swell breaks over hull `index` and runs across it `way`; its ride is CrossingRide's own.
func _break_over(crossing: Crossing, index: int, way: float) -> void:
	var rect: Rect2 = CrossingRide.drawn_rect(crossing, index)
	var x: float = rect.get_center().x - way * (rect.size.x / 2.0 - 2.0)
	throws.splash(Vector2(x, rect.end.y - 6.0), false, 0.0, way < 0.0)
	throws.splash(Vector2(x, rect.position.y + 12.0), false, 0.08, way < 0.0)
	throws.splash(Vector2(x + way * 12.0, rect.end.y - 1.0), true, 0.16)
	_washes.append([index, way, 0.0])
	_explain(index, crossing.elapsed_s)
	shake(crossing, index, KICKS[SWELL])
	struck.emit(SWELL, Vector2(x, rect.get_center().y))


# What a hull lost at once that nothing above explains: something bit it or rammed it.
func _look_for_blows(crossing: Crossing) -> void:
	for index: int in _hulls(crossing):
		var lost: float = _values.get(index, 0.0) - _value(crossing, index)
		if lost < DROP or crossing.elapsed_s < _explained.get(index, -INF):
			continue
		var rect: Rect2 = CrossingRide.hull_rect(crossing, index)
		var ride := CrossingRide.of(crossing)
		var way: int = 1
		for spot: Vector2 in crossing.fins.values():
			way = -1 if spot.x > rect.get_center().x else 1
		_knock(ride, index, ride.tuning.knock_shark if ride != null else [], way)
		if crossing.is_board_route():
			# A board pays for a rock that the row met elsewhere: its own splinters say which one did.
			throws.splinters(Vector2(rect.get_center().x, rect.position.y + 6.0), 4, 0.0, index + floori(crossing.elapsed_s * 10.0))
		_explain(index, crossing.elapsed_s)
		shake(crossing, index, KICKS[BITE])
		struck.emit(BITE, rect.get_center())


# How far a piece is held off the hull its lane meets, `since` its time. Its waterline lies half a tile south of
# its beat (CrossingArt.hazard_look), and that is what touches the bow.
func _held(crossing: Crossing, beat: CrossingBeat, since: float) -> float:
	var hull: int = _nears(crossing, beat, since)
	if hull < 0:
		return 0.0
	var deck: Rect2 = CrossingRide.hull_rect(crossing, hull)
	# The nearest of it to the vessel's middle is what touches.
	var aside: float = maxf(absf(crossing.beat_center(beat).x - deck.get_center().x) - crossing.beat_width_tiles(beat) * Crossing.TILE_PX / 2.0, 0.0)
	var reach: float = deck.get_center().y - CrossingArt.bow_y(crossing, deck, aside)
	return BlowPath.held_px(since, _overlap(crossing, beat, hull), reach + Crossing.TILE_PX / 2.0 - BlowPath.TOUCH_PX)


# How far aside of its own place a piece the rules let by, or that only grazes, is drawn, `since` its time: so
# far that it goes clear of the hull's picture.
func _aside(crossing: Crossing, beat: CrossingBeat, since: float) -> float:
	var hull: int = _nears(crossing, beat, since)
	if hull < 0:
		return 0.0
	var rect: Rect2 = CrossingRide.drawn_rect(crossing, hull)
	var apart: float = crossing.beat_center(beat).x - rect.get_center().x
	var clear: float = rect.size.x / 2.0 + crossing.beat_width_tiles(beat) * Crossing.TILE_PX / 2.0 + BlowPath.CLEAR_PX
	return BlowPath.aside_px(since, _overlap(crossing, beat, hull), apart, clear)


## How far aside of its place something that only floats by (flotsam, another raft, a sight) is drawn, its middle at
## `x` and `half_px` wide each way, `since` the time it is level with the vessel: clear of the hull's picture, or
## it would go under the planks and nobody could take it out of the water. None beside boards or swimmers.
func aside_of(crossing: Crossing, x: float, half_px: float, since: float) -> float:
	if crossing.is_board_route() or since < -BlowPath.APPROACH_S or since > BlowPath.BY_S or crossing.vessel_span_tiles().x <= 0.0:
		return 0.0
	if not _vessel(crossing, 0).intact() and not _was_afloat(0):
		return 0.0
	var rect: Rect2 = CrossingRide.drawn_rect(crossing, 0)
	var apart: float = x - rect.get_center().x
	return roundf(BlowPath.aside_px(since, 0.0, apart if absf(apart) >= 1.0 else 1.0, rect.size.x / 2.0 + half_px + BlowPath.CLEAR_PX))


# The afloat hull a piece comes near or goes by, `since` its time, or -1.
func _nears(crossing: Crossing, beat: CrossingBeat, since: float) -> int:
	if beat.is_waterspout() or beat.is_sargassum() or since < -BlowPath.APPROACH_S or since > BlowPath.BY_S:
		return -1
	var hull: int = CrossingRide.hull_at(crossing, Vector2(crossing.beat_center(beat).x, 0.0))
	if hull < 0 or crossing.vessel_span_tiles().x <= 0.0 or not _vessel(crossing, hull).intact() and not _was_afloat(hull):
		return -1
	return hull


# How far the rules' lane of a piece covers the rules' deck of hull `hull`, in px.
func _overlap(crossing: Crossing, beat: CrossingBeat, hull: int) -> float:
	var rect: Rect2 = CrossingRide.hull_rect(crossing, hull)
	return BlowPath.overlap_px(crossing.beat_center(beat).x - rect.get_center().x, crossing.beat_width_tiles(beat) * Crossing.TILE_PX / 2.0, rect.size.x / 2.0)


func _knock(ride: CrossingRide, index: int, table: Array[Vector3i], way: int) -> void:
	if ride != null:
		ride.knock(index, table, way)


## Shakes the local player's camera, when they are of this crossing: a blow on their own board in full, on
## another's by half.
static func shake(crossing: Crossing, index: int, amount: float) -> void:
	if not crossing.is_inside_tree() or crossing.session() == null:
		return
	var own: int = crossing.multiplayer.get_unique_id()
	var body: PlayerBody = crossing.body_of(own) if crossing.peers().has(own) else null
	var camera := body.get_node_or_null(NodePath(ScreenShake.NODE_NAME)) as ScreenShake if body != null else null
	if camera == null:
		return
	var other: bool = crossing.is_board_route() and crossing.peers().find(own) != index
	# A squall and the swell strike every board at once: one kick.
	camera.kick(maxf(amount * (0.5 if other else 1.0) - camera.trauma, 0.0))


func _explain(index: int, now: float) -> void:
	_explained[index] = now + EXPLAINED_S


func _hulls(crossing: Crossing) -> int:
	return crossing.peers().size() if crossing.is_board_route() else 1


func _vessel(crossing: Crossing, index: int) -> VesselIntegrity:
	return crossing.vessel_of(crossing.peers()[index]) if crossing.is_board_route() else crossing.integrity


func _value(crossing: Crossing, index: int) -> float:
	var vessel: VesselIntegrity = _vessel(crossing, index)
	return vessel.value if vessel != null and vessel.intact() else 0.0


func _read_values(crossing: Crossing) -> void:
	for index: int in _hulls(crossing):
		_values[index] = _value(crossing, index)


# Whether hull `index` floated last frame: the host may have broken it in the very step that is shown now.
func _was_afloat(index: int) -> bool:
	return _values.get(index, 0.0) > 0.0


func _step_washes(delta: float) -> void:
	if _washes.is_empty():
		return
	for wash: Array in _washes:
		wash[2] = float(wash[2]) + delta
	_washes = _washes.filter(func(wash: Array) -> bool: return float(wash[2]) < WASH_S)
	queue_redraw()


# A sheet of water running over the planks: a ragged edge of foam and the drops after it.
func _draw_wash(crossing: Crossing, index: int, way: float, age: float) -> void:
	if index >= _hulls(crossing) or not _vessel(crossing, index).intact():
		return
	var rect: Rect2 = CrossingRide.drawn_rect(crossing, index)
	var run: float = floorf(age / SeaThrows.STEP_S) * SeaThrows.STEP_S * WASH_PX_S
	var half: float = rect.size.x / 2.0 - 4.0
	for row: int in floori((rect.size.y - 6.0) / 2.0):
		var y: float = rect.position.y + 1.0 + row * 2.0
		var ragged: float = SeaThrows.share_of(index, row, 7) * 9.0
		for part: int in 3:
			var along: float = run - ragged - part * (7.0 + ragged)
			if along < 0.0 or along > half * 2.0:
				continue
			var x: float = rect.get_center().x + way * (along - half)
			var at: Vector2 = (Vector2(x, y) + CrossingRide.at(crossing, Vector2(x, y)) - global_position).round()
			var long: float = 4.0 if part == 0 else 2.0
			draw_rect(Rect2(at - Vector2(long / 2.0, 0.0), Vector2(long, 2.0 if part == 0 else 1.0)), FOAM if part < 2 else FOAM_THIN)
