class_name CareStepData
extends DataPart
## wreck-repair: one step of a tended carrier's care, embedded in RouteData.care_steps: `count` units
## handed over one a use, each any one of `item_ids` from the user's own hands (the wreck's nails, its
## resin, then an oar or a fuel drum). The steps follow the route's own feeding, in order. los-remos:
## a step may take each unit in a hold of its own (`hold_s`: the rowboat's oars).

## Items that count for this step, any one of them a unit (an oar or a fuel drum).
@export var item_ids: Array[StringName] = []
## Units the step takes in all (the party's total, any player's hands).
@export var count: int = 1
## The HUD prompt while this step is the one being worked (hud_text verb and target).
@export var prompt_id: StringName = &""
## los-remos: seconds each unit of this step is held for (the rowboat's oars, shaped on the spot);
## 0 keeps the carrier's usual short hold (RouteSighting.HOLD_S). On a carrier whose care is a repair
## (`RouteData.care_is_repair`) a companion who mends faster shortens it, as it does the freeing.
@export var hold_s: float = 0.0


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"item_ids": &"items"}
