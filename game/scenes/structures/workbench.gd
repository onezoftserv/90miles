class_name Workbench
extends Node2D
## A flat rock or a wreck table the level places (crafting-inventory "Workbench"): a player
## within 1 tile can craft workbench recipes here, or place the site of a build-site structure.
## It only marks the spot; Crafter and the session do the work. Its Interactable is made here, so
## every `Workbench.new()` has one: the HUD opens the crafting list when the local player's press
## lands on it, and on the host the press changes nothing (nothing listens to `interacted`).

const INTERACTABLE_NAME: StringName = &"Interactable"
const PROMPT_ID: StringName = &"workbench"
## a-la-primera: the table is drawn 40 px wide; this much to each side of its middle is still the bench.
const HALF_WIDTH_PX: float = 16.0

var interactable: Interactable = Interactable.new()


func _init() -> void:
	interactable.name = INTERACTABLE_NAME
	interactable.hold_time_s = 0.0
	interactable.prompt_id = PROMPT_ID
	interactable.half_width_px = HALF_WIDTH_PX
	add_child(interactable)
	# Drawing only (art-pass "Camp structures"; design.md T7): every bench made with new() has it.
	add_child(StructureLook.create())


## a-la-primera: whether a player at `from` (global) is still at the bench, at any spot of its width.
func in_reach(from: Vector2) -> bool:
	return interactable.width_distance(from) <= PlayerBody.HOLD_REACH_PX


## The same for a bench that stands at `bench_at`, from where its place is all that is known.
static func reaches(bench_at: Vector2, from: Vector2) -> bool:
	var off: Vector2 = from - bench_at
	off.x = signf(off.x) * maxf(absf(off.x) - HALF_WIDTH_PX, 0.0)
	return off.length() <= PlayerBody.HOLD_REACH_PX
