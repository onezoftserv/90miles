class_name CompanionState
extends RefCounted
## companion-badge: what a peer knows about one NPC travelling with the party, the data contract
## between whatever makes companions follow (not built yet) and the HUD's badges.
## A companion is any node in the group GROUP, inside the run's session, that answers
## `companion_state()` with this object or with its dictionary form (`to_dict`): the NPC's id, its
## health, thirst and hunger (la-jama) as the host last sent them, the ids of its active statuses (CompanionData
## .statuses) and whether it is alive. The host owns the numbers; a client only holds what it was
## sent. Nothing here changes the simulation.

## The group a node joins while it travels with the party.
const GROUP: StringName = &"party_companions"
## The method such a node answers.
const METHOD: StringName = &"companion_state"
const KEYS: Array[String] = ["npc_id", "health", "max_health", "thirst", "has_meters", "alive", "statuses", "flask", "afraid", "fled", "doses", "hunger"]
const FULL: float = 100.0
const NO_FLASK: float = -1.0
## alfredo: a companion with no daily dose.
const NO_DOSES: int = -1
## A sanity bound on a reported dose count.
const MAX_DOSES: int = 99

## The NpcData id (game/resources/npcs/<id>.tres).
var npc_id: StringName = &""
## Health, 0 to `max_health`.
var health: float = FULL
var max_health: float = FULL
## Thirst, 0 (parched) to 100, as the players' meter.
var thirst: float = FULL
## la-jama: hunger, 0 (starving) to 100, as the players' meter (an answer without it reads full).
var hunger: float = FULL
## False for a companion with no meters (an animal that only follows): the badge shows no bars.
var has_meters: bool = true
var alive: bool = true
## The ids of its active statuses, in the order they were added.
var statuses: Array[StringName] = []
## papo: how full its flask is, 0 to 1; NO_FLASK for a companion that carries none.
var flask: float = NO_FLASK
## el-chino: a lit fire near it at night frightens it (an answer without it is not afraid).
var afraid: bool = false
## tania: it ran into the water from a squad and waits to be talked back (an answer without it has
## not fled).
var fled: bool = false
## alfredo: how many of its daily doses it carries (his pills); NO_DOSES for one that takes none (an
## answer without it takes none).
var doses: int = NO_DOSES


## A state with the starting numbers of `npc` (full health at its cap, its initial statuses), or
## null for an NPC with no companion block.
static func starting(npc: NpcData) -> CompanionState:
	if npc == null or npc.companion == null:
		return null
	var state := CompanionState.new()
	state.npc_id = npc.id
	state.max_health = npc.companion.max_health
	state.health = npc.companion.max_health
	state.hunger = clampf(npc.companion.start_hunger, 0.0, FULL)
	state.has_meters = npc.companion.has_meters
	state.statuses.assign(npc.companion.initial_status_ids)
	state.flask = 1.0 if npc.companion.flask_max > 0.0 else NO_FLASK
	state.doses = maxi(npc.companion.daily_item_start, 0) if not npc.companion.daily_item_id.is_empty() else NO_DOSES
	return state


## The state a node answered, or null when it is neither a CompanionState nor a sound dictionary
## (a wrong type, no id, a number that is not finite).
static func from_variant(raw: Variant) -> CompanionState:
	if raw is CompanionState:
		return raw as CompanionState
	if not raw is Dictionary:
		return null
	var given: Dictionary = raw
	var id: Variant = given.get("npc_id")
	if not (id is StringName or id is String) or String(id).is_empty():
		return null
	var state := CompanionState.new()
	state.npc_id = StringName(id)
	for key: String in ["health", "max_health", "thirst", "flask", "hunger"]:
		if not given.has(key):
			continue
		var value: Variant = given[key]
		if not (value is float or value is int) or not is_finite(float(value)):
			return null
		state.set(key, float(value))
	for key: String in ["has_meters", "alive", "afraid", "fled"]:
		if given.has(key):
			if not given[key] is bool:
				return null
			state.set(key, given[key])
	if given.has("doses"):
		var count: Variant = given["doses"]
		if not (count is int or count is float) or not is_finite(float(count)):
			return null
		state.doses = clampi(int(count), NO_DOSES, MAX_DOSES)
	if given.has("statuses"):
		if not given["statuses"] is Array:
			return null
		for status: Variant in given["statuses"]:
			if not (status is StringName or status is String):
				return null
			state.statuses.append(StringName(status))
	state.max_health = maxf(state.max_health, 1.0)
	state.health = clampf(state.health, 0.0, state.max_health)
	state.thirst = clampf(state.thirst, 0.0, FULL)
	state.hunger = clampf(state.hunger, 0.0, FULL)
	state.flask = NO_FLASK if state.flask < 0.0 else minf(state.flask, 1.0)
	return state


## The state `node` reports, or null when it is not a companion (freed, no method, a bad answer).
static func of_node(node: Node) -> CompanionState:
	if not is_instance_valid(node) or node.is_queued_for_deletion() or not node.has_method(METHOD):
		return null
	return from_variant(node.call(METHOD))


func to_dict() -> Dictionary:
	return {"npc_id": npc_id, "health": health, "max_health": max_health, "thirst": thirst, "has_meters": has_meters, "alive": alive, "statuses": statuses.duplicate(), "flask": flask, "afraid": afraid, "fled": fled, "doses": doses, "hunger": hunger}


## Health as a share of its cap, 0 to 1.
func health_share() -> float:
	return clampf(health / maxf(max_health, 1.0), 0.0, 1.0)


func thirst_share() -> float:
	return clampf(thirst / FULL, 0.0, 1.0)


## la-jama: hunger as a share of full, 0 to 1.
func hunger_share() -> float:
	return clampf(hunger / FULL, 0.0, 1.0)


## alfredo: it takes a daily dose and carries none.
func out_of_doses() -> bool:
	return doses == 0


## papo: it carries a flask and the flask is dry.
func flask_empty() -> bool:
	return flask >= 0.0 and flask <= 0.0
