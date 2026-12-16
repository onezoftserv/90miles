class_name JabaTuning
extends Resource
## jaba-amarra: every number and id of one kind of sealed bundle: the jaba's in
## game/resources/jaba_tuning.tres, the cooler's in game/resources/nevera_tuning.tres (la-nevera).
## An item that is a bundle names its kind (`ItemData.bundle_kind`); one that names none is the jaba's.

const PATH: String = "res://resources/jaba_tuning.tres"
## la-nevera: the most stacks a kind may hold, what a replicated bundle is read up to
## (`Inventory.BUNDLE_NET_MAX`; kept here so the content check reads no inventory script).
const STACKS_MAX: int = 8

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
## the gulls out, not the heat; the cooler's lid halves it).
@export var spoil_factor: float = 1.0
## la-nevera: the HudText prompt ids of putting a stack on the open one and of tying (closing) it,
## and the refusal line of an opening that would bring nothing out.
@export var put_prompt_id: StringName = &"jaba_put"
@export var tie_prompt_id: StringName = &"jaba_tie"
@export var no_room_refusal_id: StringName = &"jaba_no_room"

static var _standard: JabaTuning = null


## The shipped numbers.
static func standard() -> JabaTuning:
	if _standard == null:
		_standard = load(PATH) as JabaTuning
	return _standard
