class_name CompanionVitals
extends RefCounted
## papo (npcs-dialogue "Companions"): a companion's simplified meters, stepped by the host while it
## stands on an island with the party. Pure: a state, its flask and its NpcData's companion block in,
## the state and the flask out. Thirst drains at the players' base rate times the block's factor
## (Papo x1.5); at or under the block's line it takes a swig from the flask; at 0 thirst its health
## drains, above 0 it heals slowly; at 0 health it is dead. Nothing here knows of bodies or peers.

## The players' base thirst drain (survival-meters), which a companion's factor multiplies.
const SURVIVAL: SurvivalTuning = preload("res://resources/survival_tuning.tres")


## Steps `state` by `delta` seconds and returns the flask left (flask units, 0 to the block's
## `flask_max`). A dead state, or one with no meters, is left alone.
static func step(state: CompanionState, flask: float, block: CompanionData, delta: float) -> float:
	if state == null or block == null or not state.alive or not state.has_meters or delta <= 0.0:
		return flask
	state.thirst = maxf(state.thirst - SURVIVAL.thirst_per_s * block.thirst_drain_mult * delta, 0.0)
	if block.flask_max > 0.0 and state.thirst <= block.flask_sip_below and flask > 0.0:
		var swig: float = minf(minf(block.flask_sip, flask), CompanionState.FULL - state.thirst)
		flask -= swig
		state.thirst += swig
	if state.thirst <= 0.0:
		state.health = maxf(state.health - block.parched_health_per_s * delta, 0.0)
	else:
		state.health = minf(state.health + block.health_regen_per_s * delta, state.max_health)
	if state.health <= 0.0:
		state.alive = false
	state.flask = clampf(flask / block.flask_max, 0.0, 1.0) if block.flask_max > 0.0 else CompanionState.NO_FLASK
	return flask


## The flask units one `item_id` pours in for this block, 0 for an item it does not take.
static func fill_of(block: CompanionData, item_id: StringName) -> float:
	if block == null or block.flask_max <= 0.0:
		return 0.0
	return maxf(block.flask_fills.get(item_id, 0.0), 0.0)


## The aura its body carries now: the block's full or empty aura while alive, none once dead or
## for a companion with no flask.
static func aura_of(state: CompanionState, block: CompanionData) -> StringName:
	if state == null or block == null or not state.alive or block.flask_max <= 0.0:
		return &""
	return block.flask_empty_aura_id if state.flask_empty() else block.flask_full_aura_id


## How much faster `recipe` is worked beside a companion whose block is `block`: its REPAIR_SPEED
## for a mend, its BUILD_SPEED for a raft built or fitted, multiplied (1 for anything else: a bench
## craft, a structure, a block with no such modifier).
static func work_factor(block: CompanionData, recipe: RecipeData) -> float:
	if block == null or recipe == null:
		return 1.0
	var stat: int = -1
	match recipe.output_kind:
		RecipeData.OutputKind.VESSEL_REPAIR:
			stat = ModifierData.Stat.REPAIR_SPEED
		RecipeData.OutputKind.VESSEL, RecipeData.OutputKind.VESSEL_UPGRADE:
			stat = ModifierData.Stat.BUILD_SPEED
	return stat_factor(block, stat)


## The product of the block's MULTIPLY modifiers of `stat` (1 with none).
static func stat_factor(block: CompanionData, stat: int) -> float:
	var factor: float = 1.0
	if block == null or stat < 0:
		return factor
	for modifier: ModifierData in block.modifiers:
		if modifier != null and modifier.stat == stat and modifier.op == ModifierData.Op.MULTIPLY and modifier.value > 0.0:
			factor *= modifier.value
	return factor
