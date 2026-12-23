class_name HoldSound
extends Resource
## las-manos-suenan: what a timed hold is heard doing, a row of HandSoundTuning: as it starts, again and again
## while it lasts, and as it is done. The knocks and scrapes of work that throws chips are WorkFx's own rows; this
## is for hands that do something else. Sound only.

# A table's typed rows array needs the row script to hold itself (see creature_post_rule.gd).
const SELF: Script = HoldSound

## The prompt ids (game/resources/hud_text.tres) of the holds it is for.
@export var prompt_ids: Array[StringName] = []
## Ids of the sound bank, each a one-shot or empty. A thing done at a tap has its done sound, or its tick with none.
@export var start_id: StringName = &""
@export var tick_id: StringName = &""
@export var done_id: StringName = &""
## Seconds between two ticks, the first of them this long after the start.
@export var tick_every_s: float = 1.0
