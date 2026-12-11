class_name Experiencia
extends RefCounted
## la-experiencia (endings-progression "Experiencia levels"): the world eases a little after every
## lost run and tightens again after a landing. The level lives in this install's profile
## (Perfil.experiencia_level); the host's level is the run's (`GameState.experiencia_level`, set by
## the shell when the run is built, and sent to joiners in the world state). What a level does:
## - thirst and hunger drain x0.97 per level, compounding, never under x0.76 (`drain_factor`);
## - the downed timer and a solo last stand +5 s per level (`downed_bonus_s`);
## - the coast guard's loop +10 s per level (PatrolLoop.period_s reads the run's level);
## - one more driftwood and one more coconut on every island of the journey (`island_extras`),
##   never on the secret cay.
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


## The extra units each item gets on one island of the journey at `level` (empty at level 0).
static func island_extras(level: int, with: ExperienciaTuning = null) -> Dictionary[StringName, int]:
	var t: ExperienciaTuning = with if with != null else tuning()
	var extras: Dictionary[StringName, int] = {}
	var at: int = clamp_level(level, t)
	if at <= 0:
		return extras
	for id: StringName in t.island_extra_items:
		extras[id] = t.island_extra_items[id] * at
	return extras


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
