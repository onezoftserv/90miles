class_name SmoulderRules
extends RefCounted
## smouldering-scrub: the pure rules of where and when a patch of scrub starts to smoke. The host's
## LightKeeper owns the clocks and the dice and asks these.

const NO_CELL: Vector2i = Vector2i(-1, -1)
const TILE: float = 16.0


## Whether the sky lets scrub catch now: midday, a weather at least `min_heat_mult` hot, and not
## one that puts fires out.
static func sky_allows(tuning: SmoulderTuning, midday: bool, weather: WeatherData) -> bool:
	if not midday:
		return false
	if weather == null:
		return true
	return weather.fire_extinguish_s < 0.0 and weather.heat_gain_mult >= tuning.min_heat_mult


## Whether `weather` puts a patch out.
static func is_wet(weather: WeatherData) -> bool:
	return weather != null and weather.fire_extinguish_s >= 0.0


## The cell a patch starts in, or NO_CELL: one of `tuning.terrain` at least `player_min_tiles` from
## every player (`players`, in tiles), preferring, in this order, cells within `near_fire_tiles` of a
## place a fire burned (`fires`, cells) and cells within `player_max_tiles` of a player; among the
## best group, picked by `rng`. The cells are read in row order, so one seed gives one cell.
static func pick(rng: RandomNumberGenerator, tuning: SmoulderTuning, cells: Dictionary[Vector2i, DataEnums.Terrain], fires: Array[Vector2i], players: Array[Vector2]) -> Vector2i:
	var keys: Array[Vector2i] = cells.keys()
	keys.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var groups: Array[Array] = [[], [], [], []]
	for cell: Vector2i in keys:
		if not tuning.terrain.has(cells[cell]):
			continue
		var centre := Vector2(cell) + Vector2(0.5, 0.5)
		var nearest: float = INF
		for player: Vector2 in players:
			nearest = minf(nearest, player.distance_to(centre))
		if nearest < tuning.player_min_tiles:
			continue
		var by_fire := false
		for fire: Vector2i in fires:
			by_fire = by_fire or (Vector2(fire) + Vector2(0.5, 0.5)).distance_to(centre) <= tuning.near_fire_tiles
		var in_view: bool = players.is_empty() or nearest <= tuning.player_max_tiles
		var rank: int = (0 if by_fire else 2) + (0 if in_view else 1)
		groups[rank].append(cell)
	for group: Array in groups:
		if not group.is_empty():
			return group[rng.randi_range(0, group.size() - 1)]
	return NO_CELL
