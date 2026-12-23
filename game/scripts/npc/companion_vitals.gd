class_name CompanionVitals
extends RefCounted
## papo (npcs-dialogue "Companions"): a companion's simplified meters, stepped by the host while it
## stands on an island with the party. Pure: a state, its flask and its NpcData's companion block in,
## the state and the flask out. Thirst drains at the players' base rate times the block's factor
## (Papo x1.5); at or under the block's line it takes a swig from the flask; at 0 thirst its health
## drains, above 0 it heals slowly; at 0 health it is dead. la-jama: hunger drains at the players'
## base rate times the block's share of a ration; at 0 hunger health drains and nothing heals; the
## hunger a food gives and the food a companion turns down are read from the item's own data.
## Nothing here knows of bodies or peers.

## The players' base thirst drain (survival-meters), which a companion's factor multiplies.
const SURVIVAL: SurvivalTuning = preload("res://resources/survival_tuning.tres")


## Steps `state` by `delta` seconds and returns the flask left (flask units, 0 to the block's
## `flask_max`). A dead state, or one with no meters, is left alone.
static func step(state: CompanionState, flask: float, block: CompanionData, delta: float) -> float:
	if state == null or block == null or not state.alive or not state.has_meters or delta <= 0.0:
		return flask
	state.thirst = maxf(state.thirst - SURVIVAL.thirst_per_s * block.thirst_drain_mult * delta, 0.0)
	state.hunger = maxf(state.hunger - SURVIVAL.hunger_per_s * maxf(block.consumption_mult, 0.0) * delta, 0.0)
	if block.flask_max > 0.0 and state.thirst <= block.flask_sip_below and flask > 0.0:
		var swig: float = minf(minf(block.flask_sip, flask), CompanionState.FULL - state.thirst)
		flask -= swig
		state.thirst += swig
	# la-jama: starving costs health and stops the healing; parched stacks on it.
	var starving: bool = state.hunger <= 0.0
	if starving:
		state.health = maxf(state.health - maxf(block.starved_health_per_s, 0.0) * delta, 0.0)
	if state.thirst <= 0.0:
		state.health = maxf(state.health - block.parched_health_per_s * delta, 0.0)
	elif not starving and not state.out_of_doses():
		# alfredo: out of his heart pills he does not heal by himself.
		state.health = minf(state.health + block.health_regen_per_s * delta, state.max_health)
	if state.health <= 0.0:
		state.alive = false
	state.flask = clampf(flask / block.flask_max, 0.0, 1.0) if block.flask_max > 0.0 else CompanionState.NO_FLASK
	return flask


## la-jama: the hunger `item` gives a player, which it gives a companion that eats it: the positive
## METER_ADD changes of HUNGER in its first use that has one. 0 for an item that is no food.
static func food_gain(item: ItemData) -> float:
	var use: ItemUseData = _food_use(item)
	if use == null:
		return 0.0
	var gain: float = 0.0
	for effect: EffectData in use.effects:
		if _feeds(effect):
			gain += effect.amount
	return gain


## la-jama: whether `item`'s food can poison or hurt whoever eats it: its food use applies a status
## (raw fish, raw crab) or lowers health. la-marea-roja: an effect gated on a run flag (the red
## tide's poison) counts only while `record` holds that flag; with no record it never counts.
## lo-que-dice-la-tarjeta: what comes out of a can is neither raw nor rotten nor unknown, so it is eaten
## as the player eats it, and what may be wrong with it is a player's risk.
static func harmful_food(item: ItemData, record: RunRecord = null) -> bool:
	var use: ItemUseData = _food_use(item)
	if use == null or ItemUser.opened_use(item) != null:
		return false
	for effect: EffectData in use.effects:
		if effect == null or not _flags_hold(effect, record):
			continue
		if effect.kind == EffectData.Kind.APPLY_STATUS:
			return true
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HEALTH and effect.amount < 0.0:
			return true
	return false


# Whether every FLAG_SET condition of `effect` holds in `record` (none: true).
static func _flags_hold(effect: EffectData, record: RunRecord) -> bool:
	for condition: ConditionData in effect.conditions:
		if condition == null or condition.kind != ConditionData.Kind.FLAG_SET:
			continue
		var set_now: bool = record != null and record.has_flag(condition.ref_id)
		if set_now == condition.negate:
			return false
	return true


# The first use of `item` that raises hunger, or null.
static func _food_use(item: ItemData) -> ItemUseData:
	if item == null:
		return null
	for use: ItemUseData in item.uses:
		if use == null:
			continue
		for effect: EffectData in use.effects:
			if _feeds(effect):
				return use
	return null


static func _feeds(effect: EffectData) -> bool:
	return effect != null and effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.HUNGER and effect.amount > 0.0


## The flask units one `item_id` pours in for this block, 0 for an item it does not take.
static func fill_of(block: CompanionData, item_id: StringName) -> float:
	if block == null or block.flask_max <= 0.0:
		return 0.0
	return maxf(block.flask_fills.get(item_id, 0.0), 0.0)


## The aura its body carries now: its fear aura while a fire frightens it (el-chino), the block's
## full or empty flask aura while alive (papo), else its own aura (dayana: company); none once dead.
## agua-pa-todos: a flask with no aura of its own (Dayana's, El Chino's) leaves the own aura on.
static func aura_of(state: CompanionState, block: CompanionData) -> StringName:
	if state == null or block == null or not state.alive:
		return &""
	if state.afraid and not block.fire_fear_aura_id.is_empty():
		return block.fire_fear_aura_id
	if block.flask_max > 0.0:
		# A flask with no aura of its own (2026-12-12: the five later companions) keeps the block's.
		var flask_aura: StringName = block.flask_empty_aura_id if state.flask_empty() else block.flask_full_aura_id
		if not flask_aura.is_empty():
			return flask_aura
	return block.aura_id


## dayana: its walk speed factor now: the block's, times each active status's (a broken ankle
## halves it).
static func walk_factor(state: CompanionState, block: CompanionData) -> float:
	if block == null:
		return 1.0
	var factor: float = block.walk_speed_mult
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		factor *= maxf(status.walk_speed_mult, 0.0)
	return factor


## dayana: whether it may run now: its block lets it, and no active status slows it.
static func can_run(state: CompanionState, block: CompanionData) -> bool:
	if block == null or not block.can_run:
		return false
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		if status.walk_speed_mult < 1.0:
			return false
	return true


## dayana: whether it must be carried on a crossing now (an active status says so): it cannot swim.
static func carried(state: CompanionState, block: CompanionData) -> bool:
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		if status.carried_on_crossings:
			return true
	return false


## tomas: whether an active status keeps it on the island of its own will (he asks to stay).
static func stays(state: CompanionState, block: CompanionData) -> bool:
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		if status.stays_behind:
			return true
	return false


## dayana: whether its skills work now: no active status turns them off.
static func skills_on(state: CompanionState, block: CompanionData) -> bool:
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		if status.disables_skills:
			return false
	return true


## yusnavy: whether an active status waits for a night's rest (his arm).
static func resting(state: CompanionState, block: CompanionData) -> bool:
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		if status.cured_by_night_rest:
			return true
	return false


## yusnavy: a night's rest: every active status a night's rest cures leaves `state`. True when one
## did.
static func rest_cures(state: CompanionState, block: CompanionData) -> bool:
	var cured: bool = false
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		if status.cured_by_night_rest:
			state.statuses.erase(status.id)
			cured = true
	return cured


## dayana: the first active status that `item_id` helps cure, or null.
static func status_cured_by(state: CompanionState, block: CompanionData, item_id: StringName) -> CompanionStatusData:
	for status: CompanionStatusData in CompanionNeed.active_statuses(state, block):
		if status.cure_item_ids.has(item_id):
			return status
	return null


## el-chino: whether a companion of `block` standing at `at` is frightened: it fears fire, it is
## night, and one of `fires` (the lit fires' positions) is within its fear range.
static func frightened(block: CompanionData, at: Vector2, night: bool, fires: Array[Vector2]) -> bool:
	if block == null or block.fire_fear_tiles <= 0.0 or not night:
		return false
	for fire: Vector2 in fires:
		if at.distance_to(fire) <= block.fire_fear_tiles * CreatureNav.TILE:
			return true
	return false


## dayana: the best `stat` ADD modifier of the block (0 with none), e.g. her HEAL_PER_NIGHT.
static func stat_add(block: CompanionData, stat: int) -> float:
	var best: float = 0.0
	if block == null:
		return best
	for modifier: ModifierData in block.modifiers:
		if modifier != null and modifier.stat == stat and modifier.op == ModifierData.Op.ADD:
			best = maxf(best, modifier.value)
	return best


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
