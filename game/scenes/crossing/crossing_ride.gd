class_name CrossingRide
extends Node
## la-balsa-se-mece (art-pass "The vessel rides the sea"): where the vessel, and everything on it, is drawn
## from its place now. `at(point)` is the one answer the deck, the boards, the mast and its sail, the stove, the
## fittings, the leaks, the companions and the riders all take, so nothing on the planks ever floats off them:
## the swell of the sea there is (RideMotion), the big swell passing under, and the recoil of a blow
## (CrossingHits calls `knock`). It works it out from the crossing's clock and plan, which every peer has;
## nothing is sent, nothing rolled, and no body, point or rect of the crossing ever moves.
## It also keeps how the sea is drawn sideways: `slip_tiles`, what is left of the big swell's shove, so the
## water slides to where the host has put the vessel instead of jumping there, and the vessel's track over the
## water, which the wake trails along. `Ride` in crossing.tscn, before every other look.

## Before anything that reads it in the same frame, a player's look included.
const PRIORITY: int = -20
## A shove farther than this in one frame is the big swell's, not a paddle's.
const JUMP_TILES: float = 0.7
## Seconds round a swell's landing in which such a jump is its shove.
const JUMP_WINDOW_S: float = 1.5
## Seconds round a swell's landing in which it may be under some hull: it takes three to run along four boards.
const SWELL_WINDOW_S: float = 6.0
## The track kept: a place every so often, this many of them.
const TRACK_STEP_S: float = 0.0625
const TRACK_STEPS: int = 24
## Px round a deck in which a rider on it still rides it.
const ABOARD_SLACK_PX: float = 6.0
## A swimmer this far from a deck is drawn in their own place (`beside`), and one at its edge this far out of
## the hull's picture: hands on it.
const BESIDE_PX: float = 48.0
const HOLD_PX: float = 4.0
## tendio-en-la-arena: whoever lies in the water there is as long as a person is tall, so they drift this much farther out,
## the whole of them and the foam round them off the hull, and take this long.
const LIES_PX: float = 14.0
const LIES_S: float = 0.35

var tuning: RideTuning = RideTuning.standard()
## How far the sea is still drawn from where the vessel is, in tiles east (the drawn place less the real one).
var slip_tiles: float = 0.0

# One entry a hull: the shared deck, or each rider's board in slot order.
var _moved: PackedVector2Array = PackedVector2Array()
var _rolls: PackedInt32Array = PackedInt32Array()
var _waters: PackedInt32Array = PackedInt32Array()
var _afloat: Array[bool] = []
# Hull -> [its knock's table, the way it is pushed (-1, 0, 1), when].
var _knocks: Dictionary[int, Array] = {}
# Hull -> when it came up again.
var _rose: Dictionary[int, float] = {}
var _last_lateral: float = NAN
var _slip_from: float = 0.0
var _slip_age_s: float = 0.0
var _track: PackedFloat32Array = PackedFloat32Array()
var _track_left_s: float = 0.0
var _riding: Array[PlayerLook] = []
# Rider -> whether they are in the sea; the dead stay where they died.
var _at_sea: Dictionary[int, bool] = {}
# Rider -> how much of LIES_PX they have drifted out, 0 to 1.
var _lies: Dictionary[int, float] = {}
# Rider in the water -> how far off their place they were drawn last, and what is left of a jump they did not make: a
# vessel that breaks, or floats again, lets go of them little by little.
var _drawn_off: Dictionary[int, Vector2] = {}
var _left: Dictionary[int, Vector2] = {}
# Which vessels float, a bit each.
var _floats: int = 0


func _init() -> void:
	process_priority = PRIORITY
	add_to_group(&"art_view")


func _process(delta: float) -> void:
	step(delta)


func _exit_tree() -> void:
	for look: PlayerLook in _riding:
		if is_instance_valid(look):
			look.ride_px = Vector2.ZERO
			look.beside_px = Vector2.ZERO
	_riding.clear()


## The ride of `crossing`, or null (a crossing built without its looks).
static func of(crossing: Crossing) -> CrossingRide:
	return crossing.get_node_or_null(^"Ride") as CrossingRide if crossing != null else null


## How far a thing standing on the planks at `point` (session coordinates) is drawn from its place now, in
## whole pixels.
static func at(crossing: Crossing, point: Vector2) -> Vector2:
	var ride := of(crossing)
	return ride.moved_at(point) if ride != null else Vector2.ZERO


## How far east of its place the sea, and all that floats on it, is drawn now, in whole pixels.
static func slip_px(crossing: Crossing) -> float:
	var ride := of(crossing)
	return -roundf(ride.slip_tiles * Crossing.TILE_PX) if ride != null else 0.0


## The vessel's place over the water as it is drawn: its lateral position with what is left of a shove, and
## its drift, in tiles east.
static func drawn_lateral(crossing: Crossing) -> float:
	var ride := of(crossing)
	return crossing.steer.position + crossing.drift.offset_tiles + (ride.slip_tiles if ride != null else 0.0)


## One frame: the sea's step, the blows under way, the riders carried along.
func step(delta: float) -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null:
		return
	_step_slip(crossing, delta)
	_step_track(crossing, delta)
	_step_hulls(crossing)
	_carry_riders(crossing, delta)


## The hulls there are: one shared deck, or a board a rider.
func hulls() -> int:
	return _moved.size()


## How far hull `index` is drawn from its place at its middle, and how far it is rolled.
func moved(index: int) -> Vector2:
	return _moved[index] if index >= 0 and index < _moved.size() else Vector2.ZERO


func roll(index: int) -> int:
	return _rolls[index] if index >= 0 and index < _rolls.size() else 0


## How far the water itself is lifted under hull `index`: 0 but for the big swell.
func water_px(index: int) -> int:
	return _waters[index] if index >= 0 and index < _waters.size() else 0


## `at`, for one who already holds the ride.
func moved_at(point: Vector2) -> Vector2:
	var crossing := get_parent() as Crossing
	var index: int = hull_at(crossing, point)
	if index < 0 or index >= _moved.size():
		return Vector2.ZERO
	var rect: Rect2 = drawn_rect(crossing, index)
	var share: float = (point.x - rect.get_center().x) / (rect.size.x / 2.0)
	return _moved[index] + Vector2(0.0, RideMotion.column_px(_rolls[index], share))


## The hull nearest `point`: 0 for a shared deck, a rider's slot on a board route.
static func hull_at(crossing: Crossing, point: Vector2) -> int:
	if not crossing.is_board_route():
		return 0
	var best: int = -1
	var best_px: float = INF
	for index: int in crossing.peers().size():
		var gap: float = absf(hull_rect(crossing, index).get_center().x - point.x)
		if gap < best_px:
			best = index
			best_px = gap
	return best


## Hull `index` as its picture has it in the water (CrossingArt.drawn_hull): bigger than the deck the rules
## know, whose rect is `hull_rect`.
static func drawn_rect(crossing: Crossing, index: int) -> Rect2:
	return CrossingArt.drawn_hull(crossing, hull_rect(crossing, index))


## del-agua-a-la-balsa: the sides of the vessel on `deck` as they are drawn, where whoever hangs on it holds and gets
## over: its picture's to the east, the west and the south, and the deck's own to the north, where a swimmer goes
## under it.
static func sides(crossing: Crossing, deck: Rect2) -> Rect2:
	var hull: Rect2 = CrossingArt.drawn_hull(crossing, deck)
	return Rect2(hull.position.x, deck.position.y, hull.size.x, hull.end.y - deck.position.y)


## The deck hull `index` is in the rules: where riders stand and lanes are counted.
static func hull_rect(crossing: Crossing, index: int) -> Rect2:
	return crossing.deck_rect_of(crossing.peers()[index]) if crossing.is_board_route() else crossing.deck_rect()


## la-balsa-de-verdad: how far from `point` whoever is in the water beside the vessel of `peer` is drawn, in whole
## pixels. A hull's picture reaches past the deck the rules know, so at the deck's edge a swimmer is drawn at
## the picture's, holding on to it, and little by little at their own place as they swim off. One who lies there
## is farther out. Nothing to the north, where they go under it.
static func beside(crossing: Crossing, peer: int, point: Vector2) -> Vector2:
	var ride := of(crossing)
	return (_beside(crossing, peer, point, ride._lies.get(peer, 0.0) if ride != null else 0.0) + (ride._left.get(peer, Vector2.ZERO) if ride != null else Vector2.ZERO)).round()


static func _beside(crossing: Crossing, peer: int, point: Vector2, lies: float) -> Vector2:
	var vessel: VesselIntegrity = crossing.vessel_of(peer)
	var deck: Rect2 = crossing.deck_rect_of(peer)
	var swims: Vector2 = _beside_own(crossing, deck, point, 0.0 if crossing.is_board_route() else LIES_PX * lies) if vessel != null and vessel.intact() else Vector2.ZERO
	if crossing.is_board_route() and lies > 0.0:
		swims.x = lerpf(swims.x, _between_boards(crossing, deck, point), lies)
	return swims


# How far off its place a swimmer is drawn beside the vessel on `deck`, `farther` out from its sides than one who holds on.
static func _beside_own(crossing: Crossing, deck: Rect2, point: Vector2, farther: float) -> Vector2:
	var hull: Rect2 = CrossingArt.drawn_hull(crossing, deck)
	var off := Vector2(maxf(absf(point.x - deck.get_center().x) - deck.size.x / 2.0, 0.0), maxf(maxf(deck.position.y - point.y, point.y - deck.end.y), 0.0))
	var near := Vector2(clampf(1.0 - off.x / BESIDE_PX, 0.0, 1.0), clampf(1.0 - off.y / BESIDE_PX, 0.0, 1.0))
	# On the deck's own span it grows from the middle to the side, and from the bow to the stern.
	var along := Vector2(clampf((point.x - deck.get_center().x) / (deck.size.x / 2.0), -1.0, 1.0), clampf((point.y - deck.position.y) / deck.size.y, 0.0, 1.0))
	var past := Vector2((hull.size.x - deck.size.x) / 2.0 + HOLD_PX + farther, hull.end.y - deck.end.y)
	return past * along * near.x * near.y


# cada-uno-en-su-sitio: how far sideways whoever lies in the water at `point` of a row of boards is drawn: in the middle
# between two that float side by side, whoever rides those, and as far off one with nothing afloat next to it. Over a
# board it goes from one side to the other as its rider would. `deck` is any board of the row.
static func _between_boards(crossing: Crossing, deck: Rect2, point: Vector2) -> float:
	var apart: float = Crossing.BOARD_STEP_TILES * Crossing.TILE_PX
	var half: float = deck.size.x / 2.0
	var west: float = -INF
	var east: float = INF
	for peer: int in crossing.peers():
		if crossing.vessel_of(peer).intact():
			var middle: float = crossing.deck_rect_of(peer).get_center().x
			if middle <= point.x:
				west = maxf(west, middle)
			else:
				east = minf(east, middle)
	var off: float = _off_board(point.x - west, half, apart) - _off_board(east - point.x, half, apart)
	if east - west <= apart + 1.0:
		var gap: float = clampf(point.x, west + half, east - half)
		off = ((west + east) / 2.0 - gap) * minf(minf(point.x - west, east - point.x) / half, 1.0)
	return off * clampf(1.0 - maxf(maxf(deck.position.y - point.y, point.y - deck.end.y), 0.0) / BESIDE_PX, 0.0, 1.0)


# The same off one board, `gap` px from its middle.
static func _off_board(gap: float, half: float, apart: float) -> float:
	return (apart / 2.0 - half) * clampf(gap / half, 0.0, 1.0) * clampf(1.0 - (gap - half) / BESIDE_PX, 0.0, 1.0)


## A blow lands on hull `index`: it recoils by `table` (RideTuning's), pushed `way` (-1 west, 1 east, 0 only down).
func knock(index: int, table: Array[Vector3i], way: int) -> void:
	var crossing := get_parent() as Crossing
	if crossing != null:
		_knocks[index] = [table, way, crossing.elapsed_s]


## How far, in whole pixels, the vessel's track over the water runs from it `behind_px` astern: where the water
## there was when the vessel passed over it. 0 on a straight course.
func track_px(behind_px: float) -> int:
	var crossing := get_parent() as Crossing
	if _track.is_empty() or crossing == null or crossing.tuning == null:
		return 0
	var speed: float = maxf(crossing.tuning.scroll_tiles_per_s * Crossing.TILE_PX * crossing.route.speed_multiplier, 1.0)
	var place: float = behind_px / speed / TRACK_STEP_S
	var index: int = clampi(floori(place), 0, _track.size() - 1)
	var next: int = mini(index + 1, _track.size() - 1)
	return roundi((lerpf(_track[index], _track[next], clampf(place - index, 0.0, 1.0)) - _track[0]) * Crossing.TILE_PX)


func _step_hulls(crossing: Crossing) -> void:
	var count: int = crossing.peers().size() if crossing.is_board_route() else 1
	if _moved.size() != count:
		_moved.resize(count)
		_rolls.resize(count)
		_waters.resize(count)
		_afloat.resize(count)
		_afloat.fill(true)
	var hit_s: float = crossing.plan.squall_hit_s() if crossing.plan != null else -1.0
	var blow_s: float = crossing.tuning.squall_blow_s
	var now: float = crossing.elapsed_s
	var most: Vector2i = tuning.most_of(int(crossing.route.vessel))
	# The big swell and a blow roll a hull a pixel more than its sea does; a board rolls for nothing.
	var most_roll: int = most.y + 1 if most.y > 0 else 0
	var table: Array[Vector2i] = RideMotion.waves(now, hit_s, blow_s, windy(crossing), tuning)
	var cycle: float = RideMotion.cycles(now, hit_s, blow_s, tuning)
	for index: int in count:
		var sea: Vector2i = RideMotion.step_of(table, cycle + index * tuning.board_phase, most)
		var swell: Vector2i = _swell(crossing, hull_rect(crossing, index).get_center().x)
		var blow: Vector3 = _blow(index, now)
		# On the big swell the hull goes with the water; the sea's own small waves are lost under it.
		var rise: int = sea.x if swell == Vector2i.ZERO else 0
		var rolled: int = (sea.y if swell == Vector2i.ZERO else swell.y) + int(blow.z)
		_waters[index] = swell.x
		_moved[index] = Vector2(blow.x, swell.x + rise + blow.y + _rising(crossing, index, now))
		_rolls[index] = clampi(rolled, -most_roll, most_roll)


## Whether the weather has got this crossing's sea up by itself: a wind, a storm or a norte.
func windy(crossing: Crossing) -> bool:
	var sky: WorldSky = WeatherManager.sky
	if sky == null:
		return false
	var weather: WeatherData = sky.weather.current if sky.weather != null else null
	# The crossing's own squall is in its plan, which says more exactly when it blows.
	if weather != null and weather.id == &"squall" and crossing.plan != null and crossing.plan.squall_hit_s() >= 0.0:
		return false
	return sky.norte > 0 or (weather != null and weather.sea_pace >= tuning.rough_sea_pace)


# The step of whatever big swell passes under a hull whose middle is at `x`, toward the side it goes to. It
# reaches the boards one after another, la-ultima-mirada: the first of the row as it lands.
func _swell(crossing: Crossing, x: float) -> Vector2i:
	if crossing.plan == null or crossing.swell == null:
		return Vector2i.ZERO
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.kind != CrossingBeat.Kind.SWELL or absf(crossing.elapsed_s - beat.time_s) > SWELL_WINDOW_S:
			continue
		var way: float = -1.0 if beat.side() == CrossingBeat.Side.EAST else 1.0
		var late_s: float = _from_first(crossing, x, way) / CrossingSwellLook.speed_px(crossing, beat) if crossing.is_board_route() else 0.0
		var step_now: Vector2i = RideMotion.swell_step(crossing.elapsed_s - beat.time_s - late_s, tuning)
		if step_now != Vector2i.ZERO:
			return Vector2i(step_now.x, step_now.y * int(way))
	return Vector2i.ZERO


# How far a crest that runs `way` goes on from the first board of the row to the one whose middle is at `x`.
static func _from_first(crossing: Crossing, x: float, way: float) -> float:
	var first: float = x * way
	for index: int in crossing.peers().size():
		first = minf(first, hull_rect(crossing, index).get_center().x * way)
	return x * way - first


func _blow(index: int, now: float) -> Vector3:
	if not _knocks.has(index):
		return Vector3.ZERO
	var entry: Array = _knocks[index]
	var table: Array[Vector3i] = entry[0]
	# A client's clock may be set back a moment by the host's.
	var since: float = maxf(now - float(entry[2]), 0.0)
	if since >= table.size() * tuning.knock_step_s:
		_knocks.erase(index)
		return Vector3.ZERO
	var step_now: Vector3i = RideMotion.knock_step(table, since, tuning)
	var way: int = entry[1]
	return Vector3(step_now.x * way, step_now.y, -step_now.z * way)


# A raft lashed together again comes up out of the water.
func _rising(crossing: Crossing, index: int, now: float) -> int:
	var vessel: VesselIntegrity = crossing.vessel_of(crossing.peers()[index]) if crossing.is_board_route() else crossing.integrity
	var afloat: bool = vessel != null and vessel.intact()
	if afloat and not _afloat[index] and vessel.refloated:
		_rose[index] = now
	_afloat[index] = afloat
	if not _rose.has(index):
		return 0
	var step_now: int = floori(maxf(now - _rose[index], 0.0) / tuning.rise_step_s)
	if step_now >= tuning.rise.size():
		_rose.erase(index)
		return 0
	return tuning.rise[step_now]


# The big swell's shove moves the vessel at once on the host; the sea is drawn sliding there.
func _step_slip(crossing: Crossing, delta: float) -> void:
	var lateral: float = crossing.steer.position
	if not is_nan(_last_lateral) and absf(lateral - _last_lateral) > JUMP_TILES and _swell_landing(crossing):
		_slip_from = slip_tiles + _last_lateral - lateral
		_slip_age_s = 0.0
	_last_lateral = lateral
	if _slip_from == 0.0:
		return
	var left: float = 1.0 - clampf(_slip_age_s / maxf(tuning.slip_s, 0.01), 0.0, 1.0)
	slip_tiles = _slip_from * left * left * left
	if left <= 0.0:
		_slip_from = 0.0
		slip_tiles = 0.0
	_slip_age_s += delta


func _swell_landing(crossing: Crossing) -> bool:
	if crossing.plan == null:
		return false
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.kind == CrossingBeat.Kind.SWELL and absf(crossing.elapsed_s - beat.time_s) <= JUMP_WINDOW_S:
			return true
	return false


func _step_track(crossing: Crossing, delta: float) -> void:
	var here: float = drawn_lateral(crossing)
	if _track.is_empty():
		_track.resize(TRACK_STEPS)
		_track.fill(here)
	_track_left_s -= delta
	while _track_left_s <= 0.0:
		_track_left_s += TRACK_STEP_S
		_track.insert(0, here)
		_track.resize(TRACK_STEPS)
	_track[0] = here


# Everybody on the planks is drawn with them; whoever swims goes up and down with the big swell alone, as it gets to them.
func _carry_riders(crossing: Crossing, delta: float) -> void:
	var now: Array[PlayerLook] = []
	var floats: int = 0
	for index: int in crossing.peers().size():
		floats |= int(crossing.vessel_of(crossing.peers()[index]).intact()) << index
	var changed: bool = floats != _floats
	_floats = floats
	for peer: int in crossing.peers():
		var body := crossing.body_of(peer)
		var look := body.get_node_or_null(^"Look") as PlayerLook if body != null else null
		if look == null:
			continue
		var state: Crossing.Rider = crossing.rider_state(peer)
		look.ride_px = Vector2.ZERO
		look.beside_px = Vector2.ZERO
		var at_sea: bool = _is_at_sea(crossing, peer, body)
		var lies: bool = at_sea and look.water != null and look.water.lying.floats()
		_lies[peer] = move_toward(_lies.get(peer, 0.0), 1.0 if lies else 0.0, delta / LIES_S) if at_sea else 0.0
		var swims: bool = (state == Crossing.Rider.IN_WATER or (state == Crossing.Rider.DEAD and at_sea)) and crossing.sea_rect().has_point(body.global_position)
		if swims:
			_let_go(crossing, peer, body.global_position, changed, delta)
			look.beside_px = beside(crossing, peer, body.global_position)
			look.ride_px = Vector2(0.0, _swell(crossing, body.global_position.x).x) + look.beside_px
		elif state != Crossing.Rider.IN_WATER and crossing.deck_rect_of(peer).grow(ABOARD_SLACK_PX).has_point(body.global_position):
			look.ride_px = moved_at(body.global_position) if crossing.vessel_of(peer).intact() else Vector2.ZERO
		if not swims:
			_drawn_off.erase(peer)
			_left.erase(peer)
		now.append(look)
	for look: PlayerLook in _riding:
		if is_instance_valid(look) and not now.has(look):
			look.ride_px = Vector2.ZERO
			look.beside_px = Vector2.ZERO
	_riding = now


# What is left of the last vessel that let go of `peer`, in the water at `point`: when which ones float has `changed`, all
# there was between where they were drawn and where they are to be, and less and less after it.
func _let_go(crossing: Crossing, peer: int, point: Vector2, changed: bool, delta: float) -> void:
	var to: Vector2 = _beside(crossing, peer, point, _lies[peer])
	if changed and _drawn_off.has(peer):
		_left[peer] = _drawn_off[peer] - to
	else:
		_left[peer] = (_left.get(peer, Vector2.ZERO) as Vector2).move_toward(Vector2.ZERO, LIES_PX / LIES_S * delta)
	_drawn_off[peer] = to + _left[peer]


## Every peer: rider `old_peer` came back as `new_peer`, and is drawn where they were.
func rebind(old_peer: int, new_peer: int) -> void:
	for kept: Dictionary in [_at_sea, _lies, _drawn_off, _left]:
		PeerBook.move(kept, old_peer, new_peer)


# Whether `peer` is in the sea and not on their vessel. The dead stay where they died; whose vessel broke under them has
# no deck to lie on; and one first seen dead, or that a raft comes up under, is in the sea unless they lie on the deck.
func _is_at_sea(crossing: Crossing, peer: int, body: PlayerBody) -> bool:
	var state: Crossing.Rider = crossing.rider_state(peer)
	if state != Crossing.Rider.DEAD:
		_at_sea[peer] = state == Crossing.Rider.IN_WATER and not crossing.has_come_aboard(peer)
	elif not crossing.vessel_of(peer).intact():
		_at_sea.erase(peer)
		return true
	elif not _at_sea.has(peer):
		_at_sea[peer] = not crossing.deck_rect_of(peer).has_point(body.global_position)
	return _at_sea[peer]
