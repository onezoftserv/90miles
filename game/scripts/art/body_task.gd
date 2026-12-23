class_name BodyTask
extends RefCounted
## las-manos-en-la-obra D3: what a body's hands are on now, as this peer has it: the timed press itself where
## the world is authoritative (solo and on the host), the host's row on that player anywhere else
## (`WorkShown`), and the bench its craft runs at. Drawing reads it; it writes nothing.

## The prompt id a craft at a bench is shown under (WorkFxTuning lists its material).
const BENCH: StringName = &"bench_craft"
## The one the host's row has while a player works a build's site. No material: the site shows its own work.
const SITE: StringName = &"build_site_work"

## The work's prompt id, where the worked thing stands (global pixels), how long it takes and how far along
## it is (0 to 1), and the item being made, if it is a craft.
var prompt_id: StringName = &""
var at: Vector2 = Vector2.ZERO
var takes_s: float = 0.0
var fraction: float = 0.0
var recipe_id: StringName = &""


## `body`'s task now, or null with free hands.
static func of(body: PlayerBody) -> BodyTask:
	# Asked once a call: a net in hand looks at every creature for its verb.
	var hold_s: float = WorkShown.under_way_s(body.interaction_hold, body)
	var holds: bool = hold_s > 0.0
	var crafts: bool = not holds and body.crafter != null and body.crafter.is_crafting()
	if not holds and not crafts and not body.work_shown.active():
		return null
	var task := BodyTask.new()
	if holds:
		var target: Interactable = body.interaction_hold.target
		task.prompt_id = target.prompt_id_for(body)
		task.at = target.spot_for(body.global_position)
		task.takes_s = hold_s
		task.fraction = clampf(body.interaction_hold.progress_s / hold_s, 0.0, 1.0)
		return task
	if crafts:
		task.prompt_id = BENCH if body.crafter.recipe_at_bench() != null else &""
		task.at = body.crafter.work_at()
		if task.prompt_id == BENCH:
			task.recipe_id = body.crafter.recipe_at_bench().id
			task.takes_s = body.crafter.bench_time_s()
			task.fraction = clampf(body.crafter.bench_worked_s() / maxf(task.takes_s, 0.001), 0.0, 1.0)
		return task
	task.at = body.work_shown.at
	if body.work_shown.prompt_id == SITE:
		# As where the work runs: the site's own bar says how far it is.
		return task
	task.prompt_id = body.work_shown.prompt_id
	task.takes_s = body.work_shown.duration_s
	task.fraction = body.work_shown.fraction()
	task.recipe_id = body.work_shown.recipe_id
	return task


## Seconds of it done.
func done_s() -> float:
	return takes_s * fraction
