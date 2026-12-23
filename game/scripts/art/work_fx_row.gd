class_name WorkFxRow
extends Resource
## work-wobble: one material of the work tells, a row of res://resources/work_fx_tuning.tres. A hold
## or a build whose prompt id is listed here lands in this material: its chips take these colours
## and its tick is this sound of the bank. Drawing and sound only.

# A table's typed rows array needs the row script to hold itself (see creature_post_rule.gd).
const SELF: Script = WorkFxRow

## The material's name ("wood", "sand", "leaf"), told with each tick (WorkFx.ticked). Two rows may share one: a
## build is wood as a take-down is, and sounds by turns.
@export var id: StringName = &""
## The prompt ids (game/resources/hud_text.tres) of the work that lands in this material.
@export var prompt_ids: Array[StringName] = []
## The chips' colours, from the master palette; each chip takes one.
@export var colours: PackedColorArray = PackedColorArray()
## The sound bank id of the tick. Empty, or an id the bank does not list: no sound.
@export var sound_id: StringName = &""
## los-rincones: a long job's ticks by turns, one a tick and from the top again (saw the wood, knock it into place,
## nail it), instead of the one `sound_id` thirty times over. Empty: `sound_id` alone. Every id is the bank's.
@export var phrase: Array[StringName] = []


## The sound of a job's `tick`th tick, from 0.
func sound_at(tick: int) -> StringName:
	return phrase[posmod(tick, phrase.size())] if not phrase.is_empty() else sound_id
