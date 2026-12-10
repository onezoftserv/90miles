class_name JabaTuning
extends Resource
## jaba-amarra: every number and id of the sealed bundle, in game/resources/jaba_tuning.tres.

const PATH: String = "res://resources/jaba_tuning.tres"

## The sealed bundle's item, and the recipe of the open one laid on the ground.
@export var bundle_item_id: StringName = &"jaba_amarrada"
@export var open_recipe_id: StringName = &"jaba_abierta"
## Stacks one bundle holds.
@export var max_stacks: int = 4
## Seconds interact is held to tie it up.
@export var tie_hold_s: float = 2.0
## What is left in the slot when the last stack comes out (the cloth; the rope stays in the knots).
@export var leaves_item_id: StringName = &"cloth"
## An item with one of these tags never goes in.
@export var refused_tags: Array[DataEnums.ItemTag] = []
## How fast food tied up inside turns, against food carried loose: 1 is the same pace (a rag keeps
## the gulls out, not the heat).
@export var spoil_factor: float = 1.0

static var _standard: JabaTuning = null


## The shipped numbers.
static func standard() -> JabaTuning:
	if _standard == null:
		_standard = load(PATH) as JabaTuning
	return _standard
