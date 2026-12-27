class_name Shoals
extends LifePart
## la-tierra-viva: small dark fish in the open shallows, a few to a shoal. A shoal drifts about its own bit
## of water and stops; a player who wades near scatters it, each fish its own way, and it gathers again on
## the far side. Now and then one comes up to the top and leaves a ring. Drawn under the sand and the foam,
## so a fish is never on land. Only a player scares them: a fish says nothing of a shark or a patrol.

## A shoal scattered from under a player (global pixels), for a sound.
signal scattered(at: Vector2)

enum Mood { DRIFT, REST, DART, GATHER }

const FRAME: Vector2i = Vector2i(14, 5)
const RING_FRAMES: int = 3
const RING_STEP_S: float = 0.2
## How far from its home a shoal goes, in tiles, and how near a new place it has arrived.
const ROAM_TILES: int = 3
const FLED_TILES: int = 5
const NEAR_PX: float = 2.0
const QUICK_PACE: float = 30.0


class Shoal:
	var home: Vector2i = Vector2i.ZERO
	var at: Vector2 = Vector2.ZERO
	var aim: Vector2 = Vector2.ZERO
	var mood: Mood = Mood.REST
	var left_s: float = 0.0
	var fish: PackedVector2Array = PackedVector2Array()
	## Where each swims in the shoal, and the way it darts.
	var place: PackedVector2Array = PackedVector2Array()
	var way: PackedVector2Array = PackedVector2Array()
	var rise_in_s: float = 0.0
	var ring_at: Vector2 = Vector2.INF
	var ring_s: float = 0.0


var shoals: Array[Shoal] = []

var _ground: LifeGround = null
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _quick: bool = false
var _shown: Array[Shoal] = []


func lay(ground: LifeGround) -> void:
	shoals.clear()
	_shown.clear()
	_ground = ground
	if ground == null:
		return
	_dice.seed = ground.key
	for cell: Vector2i in ground.scatter(ground.shallows, tuning.shoal_block_tiles, tuning.shoal_share, 0x51F1):
		var shoal := Shoal.new()
		shoal.home = cell
		shoal.at = LifeGround.centre(cell)
		shoal.aim = shoal.at
		shoal.left_s = _dice.randf_range(0.0, 3.0)
		shoal.rise_in_s = _dice.randf_range(0.0, tuning.rise_s.y)
		for index: int in _dice.randi_range(tuning.shoal_fish.x, tuning.shoal_fish.y):
			var place := Vector2(_dice.randf_range(-10.0, 10.0), _dice.randf_range(-6.0, 6.0))
			shoal.place.append(place)
			shoal.fish.append((shoal.at + place).round())
			shoal.way.append(Vector2.RIGHT if _dice.randf() < 0.5 else Vector2.LEFT)
		shoals.append(shoal)


# They go deep while a storm blows; a warned one does not reach them yet.
func wanted(seen: LifeSeen) -> bool:
	return seen.weather == null or seen.weather.current == null or not seen.weather.current.is_storm


func pace() -> float:
	return QUICK_PACE if _quick else 10.0


func advance(delta: float, seen: LifeSeen) -> bool:
	var changed: bool = false
	_quick = false
	var shown: Array[Shoal] = []
	for shoal: Shoal in shoals:
		# Its place, or its fish: a scared shoal's place is where it is going.
		if not seen.near_view(shoal.at) and not seen.near_view(shoal.fish[0]):
			continue
		shown.append(shoal)
		changed = _step(shoal, delta, seen) or changed
	changed = changed or shown != _shown
	_shown = shown
	return changed


func _step(shoal: Shoal, delta: float, seen: LifeSeen) -> bool:
	var scare: Vector2 = LifeSeen.nearest(seen.players, shoal.at, tuning.fish_scare_px)
	if scare != Vector2.INF and shoal.mood != Mood.DART and shoal.mood != Mood.GATHER:
		_scatter(shoal, scare)
	shoal.left_s -= delta
	match shoal.mood:
		Mood.REST:
			if shoal.left_s <= 0.0:
				shoal.aim = _place_near(shoal, ROAM_TILES, Vector2.INF)
				shoal.mood = Mood.DRIFT
		Mood.DRIFT:
			shoal.at = shoal.at.move_toward(shoal.aim, tuning.fish_px_s * delta)
			if shoal.at.distance_to(shoal.aim) < NEAR_PX:
				shoal.mood = Mood.REST
				shoal.left_s = _dice.randf_range(1.5, 5.0)
		Mood.DART:
			if shoal.left_s <= 0.0:
				shoal.mood = Mood.GATHER
				shoal.left_s = 2.5
		Mood.GATHER:
			if shoal.left_s <= 0.0:
				shoal.mood = Mood.REST
				shoal.left_s = _dice.randf_range(1.0, 3.0)
	_quick = _quick or shoal.mood == Mood.DART or shoal.mood == Mood.GATHER
	var moved: bool = _swim(shoal, delta)
	return _rise(shoal, delta) or moved


# Every fish toward its own place in the shoal (or straight away from the scare), a little apart in time.
func _swim(shoal: Shoal, delta: float) -> bool:
	var moved: bool = false
	for index: int in shoal.fish.size():
		var was: Vector2 = shoal.fish[index]
		var now: Vector2 = was
		if shoal.mood == Mood.DART:
			now += shoal.way[index] * tuning.dart_px_s * delta * clampf(shoal.left_s / tuning.dart_s + 0.3, 0.3, 1.0)
		else:
			var pace_px: float = tuning.gather_px_s if shoal.mood == Mood.GATHER else tuning.fish_px_s * (1.2 + 0.2 * float(index % 3))
			var goal: Vector2 = shoal.at + shoal.place[index]
			now = was.move_toward(goal, pace_px * delta)
			if now.distance_squared_to(was) > 0.01:
				shoal.way[index] = (now - was).normalized()
		shoal.fish[index] = now
		moved = moved or now.round() != was.round()
	return moved


func _scatter(shoal: Shoal, scare: Vector2) -> void:
	for index: int in shoal.fish.size():
		var away: Vector2 = shoal.fish[index] - scare
		away = away.normalized() if away != Vector2.ZERO else Vector2.RIGHT
		shoal.way[index] = away.rotated(_dice.randf_range(-0.9, 0.9))
	shoal.mood = Mood.DART
	shoal.left_s = tuning.dart_s
	shoal.at = _place_near(shoal, FLED_TILES, scare)
	shoal.aim = shoal.at
	scattered.emit(to_global(shoal.fish[0]))


# An open bit of water near its home; away from `scare`, the farthest of a few.
func _place_near(shoal: Shoal, reach: int, scare: Vector2) -> Vector2:
	var best: Vector2 = shoal.at
	var most: float = -1.0
	for attempt: int in 8:
		var cell: Vector2i = shoal.home + Vector2i(_dice.randi_range(-reach, reach), _dice.randi_range(-reach, reach))
		if not _ground.is_shallow(cell):
			continue
		var at: Vector2 = LifeGround.centre(cell)
		if scare == Vector2.INF:
			return at
		if at.distance_to(scare) > most:
			most = at.distance_to(scare)
			best = at
	return best


# The ring a fish leaves when it comes up.
func _rise(shoal: Shoal, delta: float) -> bool:
	if shoal.ring_at != Vector2.INF:
		var was: int = floori(shoal.ring_s / RING_STEP_S)
		shoal.ring_s += delta
		var now: int = floori(shoal.ring_s / RING_STEP_S)
		if now >= RING_FRAMES:
			shoal.ring_at = Vector2.INF
		return now != was
	shoal.rise_in_s -= delta
	if shoal.rise_in_s > 0.0 or shoal.mood == Mood.DART or shoal.fish.is_empty():
		return false
	shoal.rise_in_s = _dice.randf_range(tuning.rise_s.x, tuning.rise_s.y)
	shoal.ring_at = shoal.fish[_dice.randi_range(0, shoal.fish.size() - 1)].round()
	shoal.ring_s = 0.0
	return true


func _draw() -> void:
	var colour := Color(tuning.fish_colour, faded(tuning.fish_alpha))
	var tail := Color(tuning.fish_colour, faded(tuning.fish_alpha * 0.5))
	for shoal: Shoal in _shown:
		for index: int in shoal.fish.size():
			var at: Vector2 = shoal.fish[index].round()
			var go: Vector2 = shoal.way[index]
			# Seen from above and the front, one that swims up or down is shorter.
			var along: bool = absf(go.x) * 2.0 >= absf(go.y)
			draw_rect(Rect2(at - Vector2(1.0, 0.0), Vector2(3.0, 1.0)) if along else Rect2(at, Vector2(1.0, 2.0)), colour)
			if along:
				draw_rect(Rect2(at - Vector2(signf(go.x) * 2.0, 0.0), Vector2.ONE), tail)
		if shoal.ring_at != Vector2.INF and tuning.ring_art != null:
			var frame: int = floori(shoal.ring_s / RING_STEP_S)
			draw_texture_rect_region(tuning.ring_art, Rect2(shoal.ring_at - Vector2(7.0, 2.0), Vector2(FRAME)), Rect2(Vector2(float(frame * FRAME.x), 0.0), Vector2(FRAME)), Color(1.0, 1.0, 1.0, faded(0.75)))
