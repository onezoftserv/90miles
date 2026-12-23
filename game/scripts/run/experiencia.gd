class_name Experiencia
extends RefCounted
## la-experiencia (endings-progression "Experiencia levels"): the world eases a little after every
## lost run and tightens again after a landing. The level lives in this install's profile
## (Perfil.experiencia_level); the host's level is the run's (`GameState.experiencia_level`, set by
## the shell when the run is built, and sent to joiners in the world state). What a level does:
## - thirst and hunger drain x0.96 per level, compounding, never under x0.72 (`drain_factor`);
## - the downed timer and a solo last stand +5 s per level (`downed_bonus_s`);
## - the coast guard's loop +10 s per level (PatrolLoop.period_s reads the run's level);
## - every island of the journey lays a quarter more of its own driftwood and coconuts
##   (`island_extras`, sin-regalo: a share, so the late islands stay thin), never the secret cay;
## - the raft loses 5% less to every hit and 10% less to every landing per level, and the run's last bar,
##   which has wood but no rope, gets a quarter of a rope per level and player (la-mano-del-mar).
## Every number is in experiencia_tuning.tres. Works the same with exactly one player offline: the
## peer is the host and its profile is the run's.

const TUNING_PATH: String = "res://resources/experiencia_tuning.tres"
## The world-state key that carries the run's level to joiners.
const STATE_KEY: String = "experiencia"

static var _tuning: ExperienciaTuning = null


## The shipped tuning (loaded once).
static func tuning() -> ExperienciaTuning:
	if _tuning == null:
		_tuning = load(TUNING_PATH) as ExperienciaTuning
	return _tuning


## `level` held inside 0..max_level.
static func clamp_level(level: int, with: ExperienciaTuning = null) -> int:
	var t: ExperienciaTuning = with if with != null else tuning()
	return clampi(level, 0, t.max_level)


## The level after a run that ended at `level`: a landing takes levels away, anything else adds.
static func next_level(level: int, landed: bool, with: ExperienciaTuning = null) -> int:
	var t: ExperienciaTuning = with if with != null else tuning()
	var change: int = -t.levels_per_win if landed else t.levels_per_loss
	return clamp_level(level + change, t)


## The thirst and hunger drain factor at `level`.
static func drain_factor(level: int, with: ExperienciaTuning = null) -> float:
	var t: ExperienciaTuning = with if with != null else tuning()
	return maxf(pow(t.drain_factor_per_level, clamp_level(level, t)), t.min_drain_factor)


## The seconds `level` adds to the downed timer and to a solo last stand.
static func downed_bonus_s(level: int, with: ExperienciaTuning = null) -> float:
	var t: ExperienciaTuning = with if with != null else tuning()
	return t.downed_s_per_level * clamp_level(level, t)


## The seconds `level` adds to the coast guard's loop.
static func patrol_bonus_s(level: int, with: ExperienciaTuning = null) -> float:
	var t: ExperienciaTuning = with if with != null else tuning()
	return t.patrol_s_per_level * clamp_level(level, t)


## sin-regalo: the extra units each item gets on one island of the journey at `level`, from the
## island's own `stock` (item id -> the units it lays of it for this party at this stage): a share
## of it per level, rounded to the nearest unit. Empty at level 0; an item with no share, or that
## the island lays none of, gets none.
static func island_extras(level: int, stock: Dictionary[StringName, int], with: ExperienciaTuning = null) -> Dictionary[StringName, int]:
	var t: ExperienciaTuning = with if with != null else tuning()
	var extras: Dictionary[StringName, int] = {}
	for id: StringName in stock:
		var units: int = extra_units(level, id, stock[id], t)
		if units > 0:
			extras[id] = units
	return extras


## sin-regalo: the extra units of `item_id` that an island laying `units` of it gets at `level`.
static func extra_units(level: int, item_id: StringName, units: int, with: ExperienciaTuning = null) -> int:
	if units <= 0:
		return 0
	return roundi(units * island_share(level, item_id, with))


## sin-regalo: the share of its own `item_id` an island gains at `level` (0.375 at level 3).
static func island_share(level: int, item_id: StringName, with: ExperienciaTuning = null) -> float:
	var t: ExperienciaTuning = with if with != null else tuning()
	return float(t.island_share_per_level.get(item_id, 0.0)) * clamp_level(level, t)


## la-mano-del-mar: the units of each item the last bar gets at `level` for `players` (none at level 0).
static func last_bar_units(level: int, players: int, with: ExperienciaTuning = null) -> Dictionary[StringName, int]:
	var t: ExperienciaTuning = with if with != null else tuning()
	var units: Dictionary[StringName, int] = {}
	for id: StringName in t.last_bar_per_level:
		var count: int = roundi(maxf(t.last_bar_per_level[id], 0.0) * clamp_level(level, t)) * maxi(players, 1)
		if count > 0:
			units[id] = count
	return units


## la-mano-del-mar: what a hit takes off the shared raft at `level`, as a share of the usual.
static func raft_hit_factor(level: int, with: ExperienciaTuning = null) -> float:
	var t: ExperienciaTuning = with if with != null else tuning()
	return clampf(1.0 - t.raft_hit_less_per_level * clamp_level(level, t), 0.0, 1.0)


## la-mano-del-mar: what a landing wears off the raft at `level`, as a share of the usual.
static func raft_wear_factor(level: int, with: ExperienciaTuning = null) -> float:
	var t: ExperienciaTuning = with if with != null else tuning()
	return clampf(1.0 - t.raft_wear_less_per_level * clamp_level(level, t), 0.0, 1.0)


## The run's level: the host's, as the shell set it (0 outside a run).
static func run_level() -> int:
	return GameState.experiencia_level


## Puts the run's easing on `body`'s meters: the drain factor and the downed seconds. The shell
## calls it for every player that appears, on every peer (only the host's meters tick).
static func apply_to(body: PlayerBody, level: int = -1) -> void:
	if body == null or body.meters == null:
		return
	var at: int = run_level() if level < 0 else level
	body.meters.world_drain_factor = drain_factor(at)
	# los-puntos: a boost's downed seconds stay on top of the level's, whichever comes first.
	body.meters.downed_bonus_s = downed_bonus_s(at) + body.boost_downed_s
