class_name WorkFxRow
extends Resource
## work-wobble: one material of the work tells, a row of res://resources/work_fx_tuning.tres. A hold
## or a build whose prompt id is listed here lands in this material: its chips take these colours
## and its tick is this sound of the bank. Drawing and sound only.

# A table's typed rows array needs the row script to hold itself (see creature_post_rule.gd).
const SELF: Script = WorkFxRow

## The material's name ("wood", "sand", "leaf"), told with each tick (WorkFx.ticked).
@export var id: StringName = &""
## The prompt ids (game/resources/hud_text.tres) of the work that lands in this material.
@export var prompt_ids: Array[StringName] = []
## The chips' colours, from the master palette; each chip takes one.
@export var colours: PackedColorArray = PackedColorArray()
## The sound bank id of the tick. Empty, or an id the bank does not list: no sound.
@export var sound_id: StringName = &""
