class_name PryData
extends DataPart
## la-trocha-y-el-alicate (island-generation "Nails pried from the freighter"): what a POI holds that a
## tool pries out (PoiData.pry): the freighter hull's rusted deck plates, nailed down. A PrySpot fitting
## stands on the POI; a player with a tool in hand whose verb fits `tool_kind` (the pliers' PRY_NAILS,
## a row of tool_verbs.tres: the hold, the wear and the prompt) takes `per_pull` of `item_id` a pull,
## `pulls` times a stay; bare hands get nothing. Every number of it is here, the tool's in its row.
## Its words are HUD text keys (`pry_nails`, `pry_no_tool`, `pry_stripped`, with the POI's labels).

## The item a pull gives (nails).
@export var item_id: StringName = &""
## Units a pull gives.
@export var per_pull: int = 2
## Pulls a stay; after the last the spot is stripped for the rest of the stay.
@export var pulls: int = 4
## el-casco-por-dentro: the spot of the chain's hull plan it stands on (HullPlanData.spots); empty, or on
## an island without a ship: the POI's own cell.
@export var spot: StringName = &""
## The kind of target the tool verb table names (`ToolVerb.target_kind`): the tool that pries it.
@export var tool_kind: StringName = &"nail_plate"


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"item_id": &"items"}
