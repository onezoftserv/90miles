class_name RaidDirector
extends RefCounted
## Host only: runs the island's night raid (island-threats "La cangrejera") for its CreatureSpawner,
## from ThreatTuning. It digs the island's one nest where the tuning's rule says (in scrub, away
## from the landing; none on the islands before `first_raid_index`). Each night it waits a rolled
## delay (WAITING), then brings the wave out at the nest, standing still for the warning (WARNING:
## the raiders are in GATHER, which is all a client needs to show the warning), then releases it
## (RAID) and calls it home when `raid_length_s` is over or the night ends. The wave is counted when
## the warning starts: the party's living players, each discounted while standing with a teammate,
## at the island's ramp stage, plus the nest's growth. A night that ends grows the nest by one; a
## kick (Nest) sets it back. The rolls come from a stream seeded with the run seed and the island,
## so a run repeats. Nothing here names a creature: the ids are the tuning's.
## nido-bajo-agua: a nest under water sends nothing out, and a wave whose nest goes under is called off.
## ni-los-cangrejos: while one of the tuning's den weathers blows (the hurricane) the wait stands still, a wave
## at the nest goes in and one that is out is called home.

enum Stage {
	IDLE,
	WAITING,
	WARNING,
	RAID,
}

## Dry cells this far round the nest are where the wave gathers.
const GATHER_RING_TILES: int = 2
## With nobody alive on the island the warning is put off by this long.
const RETRY_S: float = 5.0

var tuning: ThreatTuning = preload("res://resources/threat_tuning.tres")
var spawner: CreatureSpawner = null
## The island's number in the run (1-based) and its ramp stage.
var index: int = 1
var ramp_stage: int = 0
var state: Stage = Stage.IDLE
## The nest creature, or null on an island without one.
var nest: Creature = null
## Seconds until the state's next step: the warning's start, the wave's release, the call home.
var left_s: float = 0.0
## The size the last wave was counted at.
var last_wave: int = 0
## landing-grace: host seconds this director has run, which is the time since the party's landing
## (an island's director is made when the island is set up for them).
var age_s: float = 0.0

var _raiders: Array[Node2D] = []
var _night: bool = false
var _called_home: bool = false
var _stream: RandomNumberGenerator = null


## The raid's dice for `run_seed` on the island `layout_id`: seeded with the first 15 hex digits of
## sha256("<run seed>|<layout id>|raid").
static func raid_stream(run_seed: int, layout_id: StringName) -> RandomNumberGenerator:
	var stream := RandomNumberGenerator.new()
	stream.seed = ("%d|%s|raid" % [run_seed, layout_id]).sha256_text().substr(0, 15).hex_to_int()
	return stream


## Where `rules` puts the nest on `built`, or (-1, -1) when the island has no cell for one: a free
## land cell of the first listed terrain that has one, no water beside it, walked at least
## `nest_min_landing_tiles` from the landing, the one whose walked distance is nearest
## `nest_landing_tiles` (reading order on a tie). Pure: the same cell on every run of a layout.
static func nest_cell(built: IslandLayout, rules: ThreatTuning) -> Vector2i:
	var origin: Vector2i = built.solo_spawn
	if origin.x < 0 and not built.landing_cells().is_empty():
		origin = built.landing_cells()[0]
	if origin.x < 0:
		return Vector2i(-1, -1)
	var taken: Dictionary[Vector2i, bool] = _taken(built)
	var walked: Dictionary[Vector2i, int] = built.walk_distances_from(origin)
	for kind: DataEnums.Terrain in rules.nest_terrain:
		var best := Vector2i(-1, -1)
		var best_gap: int = -1
		for cell: Vector2i in walked:
			if built.terrain.cells.get(cell, DataEnums.Terrain.DEEP) != kind or taken.has(cell):
				continue
			if walked[cell] < rules.nest_min_landing_tiles or _by_water(built, cell):
				continue
			var gap: int = absi(walked[cell] - rules.nest_landing_tiles)
			var first: bool = best_gap < 0 or gap < best_gap
			if first or (gap == best_gap and (cell.y < best.y or (cell.y == best.y and cell.x < best.x))):
				best = cell
				best_gap = gap
		if best_gap >= 0:
			return best
	return Vector2i(-1, -1)


## Reads the spawner's island. Nothing is placed until `place_nest`.
func setup(of_spawner: CreatureSpawner, island_index: int, stage: int) -> void:
	spawner = of_spawner
	index = island_index
	ramp_stage = stage
	_stream = raid_stream(spawner.world.island_run_seed, spawner.layout.id)


## Host: digs the island's nest, once. No nest on a grace island, an off-graph island, or one with
## no cell for it.
func place_nest() -> void:
	if nest != null or not tuning.has_raid(index) or spawner.layout.off_graph:
		return
	var data: CreatureData = spawner.world.creature_data(tuning.nest_creature_id)
	var cell: Vector2i = nest_cell(spawner.built, tuning)
	if data == null or cell.x < 0:
		return
	nest = spawner.session.spawn_creature(data, CreatureNav.center_of(cell))
	if nest != null:
		nest.world = spawner.world
		nest.nest = nest.position
		nest.advance(0.0)


## The nest's brain, or null.
func nest_brain() -> Nest:
	return nest.brain as Nest if is_instance_valid(nest) else null


## nido-bajo-agua: the sea lies on the nest and found it no dry ground near (TideKeeper moves it while there
## is any): the last tide over the final bar.
func is_drowned() -> bool:
	return spawner != null and is_instance_valid(nest) and not CreatureNav.is_open(spawner.nav.dry(), CreatureNav.cell_of(nest.position))


## The wave's raiders still out.
func raiders() -> Array[Creature]:
	var found: Array[Creature] = []
	for node: Node2D in _raiders:
		if is_instance_valid(node) and not node.is_queued_for_deletion():
			found.append(node as Creature)
	return found


## Nights the nest has grown.
func nights() -> int:
	var brain := nest_brain()
	return brain.nights if brain != null else 0


## A day phase began (the spawner tells it): a night arms the raid; the night's end calls the wave
## home and grows the nest.
func on_phase(phase: DataEnums.DayPhase) -> void:
	var night: bool = tuning.raid_phases.has(phase)
	if night == _night:
		return
	_night = night
	var brain := nest_brain()
	if brain == null:
		return
	if night:
		if state == Stage.IDLE:
			state = Stage.WAITING
			left_s = _stream.randf_range(tuning.night_delay_s.x, tuning.night_delay_s.y)
			# landing-grace: a party that has just landed gets the rest of its grace first.
			left_s = maxf(left_s, tuning.landing_grace_s - age_s)
		return
	match state:
		Stage.WAITING:
			state = Stage.IDLE
		Stage.WARNING:
			_clear()
			state = Stage.IDLE
		Stage.RAID:
			_call_home()
	brain.grow()
	if state != Stage.IDLE:
		brain.stir()


## One host tick.
func step(delta: float) -> void:
	age_s += maxf(delta, 0.0)
	if nest_brain() == null:
		return
	# nido-bajo-agua: a nest the sea lies on keeps its crabs in as a hurricane does.
	var kept_in: bool = _kept_in() or is_drowned()
	match state:
		Stage.WAITING:
			# sueno-acumulado: a sleeping nest sends nothing out; the wait goes on when it wakes.
			if nest.asleep or kept_in:
				return
			left_s -= delta
			if left_s <= 0.0:
				_warn()
		Stage.WARNING:
			if kept_in:
				_clear()
				state = Stage.WAITING
				left_s = tuning.night_delay_s.x
				return
			left_s -= delta
			if left_s <= 0.0:
				_release()
		Stage.RAID:
			left_s -= delta
			if (left_s <= 0.0 or kept_in) and not _called_home:
				_call_home()
			_collect()


# ni-los-cangrejos: a weather blows that no crab comes out in: there is no fire then to stand by, and no water.
func _kept_in() -> bool:
	if spawner == null or spawner.world == null:
		return false
	var weather: WeatherData = spawner.world.weather()
	return weather != null and tuning.den_weather_ids.has(weather.id)


# The wave comes out at the nest and stands there for the warning.
func _warn() -> void:
	var players: Array[PlayerBody] = _players()
	var data: CreatureData = spawner.world.creature_data(tuning.raid_creature_id)
	if players.is_empty() or data == null:
		left_s = RETRY_S
		return
	var positions: Array[Vector2] = []
	for body: PlayerBody in players:
		positions.append(body.global_position)
	last_wave = tuning.wave(ramp_stage, tuning.grouped_flags(positions), nights())
	var spots: Array[Vector2] = _gather_spots()
	for i: int in last_wave:
		var raider := spawner.session.spawn_creature(data, spots[i % spots.size()])
		if raider == null:
			continue
		raider.world = spawner.world
		raider.nest = nest.position
		var brain := raider.brain as NightRaid
		if brain != null:
			brain.quarry = players[i % players.size()]
		raider.advance(0.0)
		_raiders.append(raider)
	nest_brain().stir()
	_called_home = false
	state = Stage.WARNING
	left_s = tuning.warning_for(ramp_stage)


# The living players on this island: the world's, without another session's bodies (in one process
# only the tests' harness has those).
func _players() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for body: PlayerBody in spawner.world.players():
		var theirs := CoopSession.of(body)
		if theirs == null or theirs == spawner.session:
			found.append(body)
	return found


func _release() -> void:
	for raider: Creature in raiders():
		var brain := raider.brain as NightRaid
		if brain != null:
			brain.release()
	state = Stage.RAID
	left_s = tuning.raid_length_s


func _call_home() -> void:
	_called_home = true
	for raider: Creature in raiders():
		var brain := raider.brain as NightRaid
		if brain != null:
			brain.call_home()


# Raiders that got home leave the island; when none is out the raid is over.
func _collect() -> void:
	for raider: Creature in raiders():
		var brain := raider.brain as NightRaid
		if brain == null or brain.gone:
			_remove(raider)
	if raiders().is_empty():
		_raiders.clear()
		state = Stage.IDLE
		var brain := nest_brain()
		if brain != null:
			brain.settle()


func _clear() -> void:
	for raider: Creature in raiders():
		_remove(raider)
	_raiders.clear()
	var brain := nest_brain()
	if brain != null:
		brain.settle()


func _remove(raider: Creature) -> void:
	raider.get_parent().remove_child(raider)
	raider.queue_free()


# The dry cells round the nest, nearest first, shuffled within the ring by the raid's stream; the
# nest's own cell when it has none.
func _gather_spots() -> Array[Vector2]:
	var home: Vector2i = CreatureNav.cell_of(nest.position)
	var dry: AStarGrid2D = spawner.nav.dry()
	var cells: Array[Vector2i] = []
	for dy: int in range(-GATHER_RING_TILES, GATHER_RING_TILES + 1):
		for dx: int in range(-GATHER_RING_TILES, GATHER_RING_TILES + 1):
			var cell := home + Vector2i(dx, dy)
			if cell != home and CreatureNav.is_open(dry, cell) and spawner.world.fire_covering(CreatureNav.center_of(cell)) == null:
				cells.append(cell)
	var spots: Array[Vector2] = []
	while not cells.is_empty():
		spots.append(CreatureNav.center_of(cells.pop_at(_stream.randi_range(0, cells.size() - 1))))
	if spots.is_empty():
		spots.append(nest.position)
	return spots


static func _taken(built: IslandLayout) -> Dictionary[Vector2i, bool]:
	var taken: Dictionary[Vector2i, bool] = {built.solo_spawn: true, built.workbench: true, built.raft_site: true, built.chest: true}
	var lists: Array[Array] = [built.coop_spawns, built.palms, built.tide_pools, built.drink_spots, built.hut_cells]
	for list: Array in lists:
		for cell: Vector2i in list:
			taken[cell] = true
	for entries: Array in [built.pickups, built.signs, built.decor, built.creature_posts]:
		for entry: Dictionary in entries:
			taken[entry["cell"]] = true
	return taken


static func _by_water(built: IslandLayout, cell: Vector2i) -> bool:
	for step: Vector2i in CreatureNav.STEPS_8:
		if TerrainQuery.is_water(built.terrain.terrain_at(cell + step)):
			return true
	return false
