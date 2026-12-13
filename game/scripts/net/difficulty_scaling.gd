class_name DifficultyScaling
extends RefCounted
## Co-op and ramp scaling for one island (la-travesia "Per head" and "The ramp"; replaces the
## coop-networking ×0.8 resources and extra patrols, which nothing read): the one rule for what an
## island holds and what the raft asks, from the number of living, connected players and the
## island's Journey.stage. One player (solo, or the last survivor of a party) at stage 0 gets the
## base numbers: solo has no tuning of its own. CoopSession.island_difficulty() counts the players;
## the island reads the result when it lays its pick-ups, palms and raft site. Numbers are in
## res://resources/party_tuning.tres.

## Living, connected players counted (at least 1).
var players: int = 1
## Players past the first.
var extra_players: int = 0
## Multiplier on island consumables: 1 + `consumable_per_extra_player` (party_tuning.tres) per extra player.
var consumable_multiplier: float = 1.0

var _tuning: PartyTuning


static func for_players(count: int, tuning: PartyTuning = null) -> DifficultyScaling:
	var scaling := DifficultyScaling.new()
	scaling._tuning = tuning if tuning != null else PartyTuning.standard()
	scaling.players = maxi(count, 1)
	scaling.extra_players = scaling.players - 1
	scaling.consumable_multiplier = 1.0 + scaling._tuning.consumable_per_extra_player * scaling.extra_players
	return scaling


## The share of consumables and water an island at ramp `stage` keeps: 1 up to the tuning's stage,
## then `thin_per_stage` less per stage, never under `thin_floor_share` (el-recorte: 0.3 a stage from
## stage 1, down to a fifth, which holds from stage 3; la-sequia's was 0.2 a stage).
func thin(stage: int) -> float:
	return maxf(1.0 - _tuning.thin_per_stage * maxi(stage - _tuning.thin_after_stage, 0), maxf(_tuning.thin_floor_share, 0.0))


## The units of a consumable (coconuts, a food pick-up) an island that holds `base` of it gives this
## party at `stage`: base × the multiplier × the thinning, rounded half up, never below the floor
## while `base` is above 0.
func consumables(base: int, stage: int = 0) -> int:
	return _floored(base, float(base) * consumable_multiplier * thin(stage))


## The cups a water source of `base` cups gives this party at `stage`: one more per extra player
## (the reef's seep: 2, 3, 4, 5), thinned and floored like consumables.
func water_cups(base: int, stage: int = 0) -> int:
	return _floored(base, float(base + _tuning.water_cups_per_extra_player * extra_players) * thin(stage))


## What the raft's build asks more of for this party, by item id (nothing for one player).
func raft_extra() -> Dictionary[StringName, int]:
	var more: Dictionary[StringName, int] = {}
	for id: StringName in _tuning.raft_extra_inputs:
		if extra_players > 0 and _tuning.raft_extra_inputs[id] > 0:
			more[id] = _tuning.raft_extra_inputs[id] * extra_players
	return more


## `recipe` as this party builds it: its inputs plus `raft_extra`, the extra units asked by the last
## stage that lists the item (the raft's rail). The recipe itself for one player or a recipe that is
## not a vessel build.
func crewed(recipe: RecipeData) -> RecipeData:
	var more: Dictionary[StringName, int] = raft_extra()
	if recipe == null or more.is_empty() or recipe.output_kind != RecipeData.OutputKind.VESSEL:
		return recipe
	var scaled := recipe.duplicate() as RecipeData
	scaled.inputs = recipe.inputs.duplicate()
	var stages: Array[BuildStageData] = []
	for stage: BuildStageData in recipe.stages:
		var copy := stage.duplicate() as BuildStageData
		copy.inputs = stage.inputs.duplicate()
		stages.append(copy)
	scaled.stages = stages
	for id: StringName in more:
		if not scaled.inputs.has(id):
			continue
		scaled.inputs[id] += more[id]
		for index: int in range(stages.size() - 1, -1, -1):
			if stages[index].inputs.has(id):
				stages[index].inputs[id] += more[id]
				break
	return scaled


func _floored(base: int, scaled: float) -> int:
	if base <= 0:
		return 0
	return maxi(floori(scaled + 0.5 + 0.000001), _tuning.thin_floor_units)
