class_name ToolVerb
extends Resource
## One verb a tool in hand gives on a kind of target (tool-verbs, player-movement "The tool in
## hand"): a row of game/resources/tool_verbs.tres. The tool is named by a capability, never by an
## item id, so a new blade or a new shovel needs no row and no script.

## The kind of target it works on (`Interactable.tool_kind`): &"palm", &"harvest", &"buried_cache".
@export var target_kind: StringName = &""
## What the item in hand must be able to do (`ItemData.capabilities`).
@export var capability: DataEnums.Capability = DataEnums.Capability.NONE
## The prompt id whose verb the HUD shows in place of the target's own ("Cavar" for "Escarbar");
## empty keeps the target's verb.
@export var prompt_id: StringName = &""
## Seconds the hold takes with the tool; below 0 the target's own hold times `hold_factor`.
@export var hold_time_s: float = -1.0
## Share of the target's own hold the tool leaves. A verb that only scales changes nothing on a
## target with no hold of its own: there is nothing to speed up, so the tool is not used.
@export var hold_factor: float = 1.0
## Uses the tool loses each time the verb is done. A row that only makes the target's own job
## quicker (prying a pick-up out) keeps 0: the item in hand must never wear by surprise.
@export var wear: int = 1
