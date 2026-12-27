class_name BodyTask
extends RefCounted
## las-manos-en-la-obra D3: what a body's hands are on now, as this peer has it: the timed press itself where
## the world is authoritative (solo and on the host), the host's row on that player anywhere else
## (`WorkShown`), and the bench its craft runs at. Drawing reads it; it writes nothing.

## The prompt id a craft at a bench is shown under (WorkFxTuning lists its material).
const BENCH: StringName = &"bench_craft"
## The one the host's row has while a player works a build's site. No material: the site shows its own work.
const SITE: StringName = &"build_site_work"
## de-la-mano-al-sitio: the things that say themselves what whoever works on them looks at (`aim_from`): a raft, a site.
const LIES_LONG: StringName = &"lies_long"

## The work's prompt id, what the body looks at as it works (global pixels: where the worked thing stands, but for one
## that LIES_LONG), how long it takes and how far along it is (0 to 1), and the item being made, if it is a craft.
var prompt_id: StringName = &""
var at: Vector2 = Vector2.ZERO
## de-la-mano-al-sitio: where the worked thing itself stands (global pixels): whoever asks what is worked asks here.
var stands_at: Vector2 = Vector2.ZERO
var takes_s: float = 0.0
var fraction: float = 0.0
var recipe_id: StringName = &""


## `body`'s task now, or null with free hands.
static func of(body: PlayerBody) -> BodyTask:
	# Asked once a call: a net in hand looks at every creature for its verb.
	var hold_s: float = WorkShown.under_way_s(body.interaction_hold, body)
	var holds: bool = hold_s > 0.0
	# de-la-mano-al-sitio: at a site that waits for something there is nothing to strike.
	var crafts: bool = not holds and body.crafter != null and body.crafter.is_crafting() and (not body.crafter.is_at_site() or body.crafter.works_site())
	if not holds and not crafts and not body.work_shown.active():
		return null
	var task := BodyTask.new()
	if holds:
		var target: Interactable = body.interaction_hold.target
		task.prompt_id = target.prompt_id_for(body)
		task._aim(body, target.spot_for(body.global_position))
		task.takes_s = hold_s
		task.fraction = clampf(body.interaction_hold.progress_s / hold_s, 0.0, 1.0)
		return task
	if crafts:
		task.prompt_id = BENCH if body.crafter.recipe_at_bench() != null else &""
		task._aim(body, body.crafter.work_at())
		if task.prompt_id == BENCH:
			task.recipe_id = body.crafter.recipe_at_bench().id
			task.takes_s = body.crafter.bench_time_s()
			task.fraction = clampf(body.crafter.bench_worked_s() / maxf(task.takes_s, 0.001), 0.0, 1.0)
		return task
	task._aim(body, body.work_shown.at)
	if body.work_shown.prompt_id == SITE:
		# As where the work runs: the site's own bar says how far it is.
		return task
	task.prompt_id = body.work_shown.prompt_id
	task.takes_s = body.work_shown.duration_s
	task.fraction = body.work_shown.fraction()
	task.recipe_id = body.work_shown.recipe_id
	return task


# de-la-mano-al-sitio: `body` works on what stands at `spot`, and looks at it, worked out by each peer: at the spot
# itself, but for a thing drawn long and to one side of it.
func _aim(body: PlayerBody, spot: Vector2) -> void:
	stands_at = spot
	at = spot
	for node: Node in body.get_tree().get_nodes_in_group(LIES_LONG) if body.is_inside_tree() else []:
		var thing := node as Node2D
		if thing.multiplayer == body.multiplayer and thing.global_position.distance_to(spot) < 1.0:
			at = thing.call(&"aim_from", body.global_position)
			return


## de-la-mano-al-sitio: whether it is the building of `site`.
func is_on(site: BuildSite) -> bool:
	return prompt_id in [&"", SITE] and site.global_position.distance_to(stands_at) <= BuildSite.AT_PX


## Seconds of it done.
func done_s() -> float:
	return takes_s * fraction
