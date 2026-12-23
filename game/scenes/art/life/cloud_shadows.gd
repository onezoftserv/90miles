class_name CloudShadows
extends LifePart
## la-tierra-viva: the shadows of the small clouds a fair wind carries, crossing the ground and the shallows
## to the east. A pure function of the day clock and the place, so every peer sees the same cloud over the
## same palm. All day in the trade wind; a few on a calm morning or afternoon; none in the heavy sun of
## midday (the calm sky that burns has no cloud to hide it), in dead air, in fog, at night, nor under a
## storm or its warning, whose own shade comes over the ground then. They tell nobody anything: a cloud's
## shadow is no shade to rest in, so it is faint and never stops. Not a pass over the screen: a few pictures.

## The hours of the day clock with no cloud in a calm: the midday heat.
const HEAVY_SUN: Vector2 = Vector2(120.0, 300.0)

var _from: Vector2i = Vector2i.ZERO
var _span: Vector2i = Vector2i.ZERO
var _index: int = 0
var _thick: float = 0.0
var _still: bool = false


## The share of the sky's blocks with a cloud in `weather` at `time_s`; 0 for none.
static func thickness(rules: SmallLifeTuning, weather: WeatherCycle, phase: DataEnums.DayPhase, time_s: float) -> float:
	if weather == null or weather.current == null or phase == DataEnums.DayPhase.NIGHT or LifeSeen.is_rough(weather):
		return 0.0
	if not weather.current.is_clear or weather.current.breath <= 0.0:
		return 0.0
	if weather.current.sails_work:
		return rules.cloud_share_wind
	return 0.0 if time_s >= HEAVY_SUN.x and time_s < HEAVY_SUN.y else rules.cloud_share_calm


func wanted(seen: LifeSeen) -> bool:
	var now: float = thickness(tuning, seen.weather, seen.phase, seen.time_s)
	# What it was stays while it fades.
	if now > 0.0 and now != _thick and (share == 0 or _thick == 0.0):
		_thick = now
	return now > 0.0 and now == _thick


func pace() -> float:
	return 30.0


func advance(_delta: float, seen: LifeSeen) -> bool:
	var block: Vector2 = tuning.cloud_block_px
	var gone: int = floori(seen.time_s * tuning.cloud_px_s)
	var index: int = gone / int(block.x)
	position = Vector2(float(gone % int(block.x)), 0.0)
	# In the island's coordinates: an island never moves, and every peer's is at the same place.
	var from := Vector2i((seen.view.position / block).floor()) - Vector2i.ONE
	var span := Vector2i((seen.view.end / block).floor()) + Vector2i.ONE - from
	if from == _from and span == _span and index == _index and seen.still == _still:
		return false
	_from = from
	_span = span
	_index = index
	_still = seen.still
	return true


## The cloud of the sky's block `at`: (which picture, its place in the block), or (-1, ...) for none.
func cloud(at: Vector2i) -> Vector3i:
	var around: int = int(DayClock.DAY_S * tuning.cloud_px_s / tuning.cloud_block_px.x)
	var roll: int = TerrainArt.mix32(posmod(at.x, around) * 73856093 ^ at.y * 19349663 ^ 0xC10D)
	if float(posmod(roll, 1000)) >= _thick * 1000.0:
		return Vector3i(-1, 0, 0)
	var size: Vector2i = Vector2i(tuning.cloud_art.get_size()) / Vector2i(tuning.cloud_kinds, 1)
	var room: Vector2i = Vector2i(tuning.cloud_block_px) - size
	return Vector3i(posmod(roll >> 10, tuning.cloud_kinds), posmod(roll >> 12, room.x), posmod(roll >> 5, room.y))


func _draw() -> void:
	if tuning == null or tuning.cloud_art == null:
		return
	var size: Vector2 = tuning.cloud_art.get_size() / Vector2(float(tuning.cloud_kinds), 1.0)
	var tint := Color(1.0, 1.0, 1.0, faded(tuning.cloud_alpha_still if _still else tuning.cloud_alpha))
	for row: int in _span.y:
		for column: int in _span.x:
			var at: Vector2i = _from + Vector2i(column, row)
			var one: Vector3i = cloud(at - Vector2i(_index, 0))
			if one.x >= 0:
				var place: Vector2 = Vector2(at) * tuning.cloud_block_px + Vector2(float(one.y), float(one.z))
				draw_texture_rect_region(tuning.cloud_art, Rect2(place, size), Rect2(Vector2(float(one.x) * size.x, 0.0), size), tint)
