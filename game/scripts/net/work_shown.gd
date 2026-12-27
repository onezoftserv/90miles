class_name WorkShown
extends RefCounted
## faena-ajena (coop-networking "A teammate's work is shown"): what one player is working on, as every
## peer can see it. The host writes a player's timed hold (InteractionHold) as a short row on the
## player's state (`to_net`): the prompt id of the work, where the worked thing stands, the seconds held
## and the seconds the hold takes; an empty row when the player holds nothing timed. A client keeps the
## newest row it was sent (`take`) and runs the seconds on by its own clock between states, so a ring
## fills smoothly; the host's next state, or an empty row, puts it right. It is drawing only: nothing
## here changes the run, and a client never uses or finishes anything from it.

## A row is these four values, in this order; las-manos-en-la-obra: a craft at a bench has a fifth, the recipe
## being made, so every peer can show what it is.
const ROW_SIZE: int = 4
const CRAFT_ROW_SIZE: int = 5
## The time in a site worker's row, which has none of its own (a row's time is above 0).
const SITE_ROW_S: float = 1.0
## The longest prompt id a client takes (the ids are short words like `dig_cache_tool`).
const MAX_PROMPT_LENGTH: int = 32
## The longest hold a client takes, in seconds: a sanity bound on a host message, far above any hold.
const MAX_DURATION_S: float = 120.0
## Positions a client takes, in pixels either way: a sanity bound far beyond any island.
const MAX_COORDINATE_PX: float = 65536.0

## The work's prompt id (a WorkFxRow lists it when the work is labour), or empty when nothing is shown.
var prompt_id: StringName = &""
## Where the worked thing stood when the row was written, in world pixels.
var at: Vector2 = Vector2.ZERO
## Seconds held when the row was written, and the seconds the hold takes.
var progress_s: float = 0.0
var duration_s: float = 0.0
## las-manos-en-la-obra: the recipe being made at the bench, or empty.
var recipe_id: StringName = &""
## Local time in seconds; PlayerNet hands its own clock, tests their own.
var clock: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0
# When the row was taken, by `clock`.
var _taken_s: float = 0.0


## The seconds `by`'s timed press takes while `hold` is one under way: on a thing that still stands and is
## enabled, held for some time and not yet done; else 0.
static func under_way_s(hold: InteractionHold, by: Node) -> float:
	if hold == null or hold.completed or hold.progress_s <= 0.0:
		return 0.0
	var target: Interactable = hold.target
	if not is_instance_valid(target) or target.is_queued_for_deletion() or not target.enabled:
		return 0.0
	return target.hold_time_for(by)


static func hold_under_way(hold: InteractionHold, by: Node) -> bool:
	return under_way_s(hold, by) > 0.0


## The row the host writes for `by`'s `hold`: [prompt id, where the thing is nearest them, seconds held, seconds it
## takes], or [] when no timed press is under way.
static func to_net(hold: InteractionHold, by: Node) -> Array:
	if not hold_under_way(hold, by):
		return []
	var target: Interactable = hold.target
	return [target.prompt_id_for(by), target.spot_for((by as Node2D).global_position), hold.progress_s, target.hold_time_for(by)]


## las-manos-en-la-obra: the row the host writes while `crafter` makes something at a bench: BodyTask.BENCH, the
## bench's place, the seconds worked, the seconds it takes and the recipe. While it works a build's site: only
## that it does, and where (the site sends its own progress). [] when it does neither, or stands at one that waits.
static func craft_to_net(crafter: Crafter) -> Array:
	if crafter != null and crafter.works_site():
		return [BodyTask.SITE, crafter.work_at(), 0.0, SITE_ROW_S]
	var recipe: RecipeData = crafter.recipe_at_bench() if crafter != null else null
	var takes_s: float = crafter.bench_time_s() if recipe != null else 0.0
	if takes_s <= 0.0:
		return []
	return [BodyTask.BENCH, crafter.work_at(), minf(crafter.bench_worked_s(), takes_s), takes_s, String(recipe.id)]


## How far along `by`'s `hold` is, 0 to 1, or -1 when no timed press is under way.
static func hold_fraction(hold: InteractionHold, by: Node) -> float:
	if not hold_under_way(hold, by):
		return -1.0
	return clampf(hold.progress_s / hold.target.hold_time_for(by), 0.0, 1.0)


## True when `state` is a row a client may take: [] (nothing shown), or four values, or five with a recipe's id,
## of the right types, finite and within the bounds.
static func valid(state: Variant) -> bool:
	if not state is Array:
		return false
	var row: Array = state
	if row.is_empty():
		return true
	if row.size() != ROW_SIZE and row.size() != CRAFT_ROW_SIZE:
		return false
	if row.size() == CRAFT_ROW_SIZE and (not (row[ROW_SIZE] is StringName or row[ROW_SIZE] is String) or String(row[ROW_SIZE]).length() > MAX_PROMPT_LENGTH):
		return false
	if not (row[0] is StringName or row[0] is String) or not row[1] is Vector2:
		return false
	if not (row[2] is float or row[2] is int) or not (row[3] is float or row[3] is int):
		return false
	var id: String = String(row[0])
	if id.is_empty() or id.length() > MAX_PROMPT_LENGTH:
		return false
	var where: Vector2 = row[1]
	if not where.is_finite() or absf(where.x) > MAX_COORDINATE_PX or absf(where.y) > MAX_COORDINATE_PX:
		return false
	var held: float = float(row[2])
	var takes: float = float(row[3])
	if not is_finite(held) or not is_finite(takes):
		return false
	return takes > 0.0 and takes <= MAX_DURATION_S and held >= 0.0 and held <= takes


## Takes the host's newest row; a row that is not valid shows nothing.
func take(state: Variant) -> void:
	if not valid(state) or (state as Array).is_empty():
		clear()
		return
	var row: Array = state
	prompt_id = StringName(row[0])
	at = row[1]
	progress_s = float(row[2])
	duration_s = float(row[3])
	recipe_id = StringName(row[ROW_SIZE]) if row.size() == CRAFT_ROW_SIZE else &""
	_taken_s = clock.call()


## Shows nothing.
func clear() -> void:
	prompt_id = &""
	at = Vector2.ZERO
	progress_s = 0.0
	duration_s = 0.0
	recipe_id = &""


## True while a teammate's timed press is shown.
func active() -> bool:
	return duration_s > 0.0


## How far along the shown press is now, 0 to 1 (the seconds since the row run on by the local clock),
## or -1 when nothing is shown.
func fraction() -> float:
	if not active():
		return -1.0
	var since: float = maxf(float(clock.call()) - _taken_s, 0.0)
	return clampf((progress_s + since) / duration_s, 0.0, 1.0)
