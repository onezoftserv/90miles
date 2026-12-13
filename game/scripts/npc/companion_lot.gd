class_name CompanionLot
extends RefCounted
## dayana (npcs-dialogue "Companions"): which rescued balseros stand somewhere this run, and on which
## island. Pure: the run seed and the NPCs in, a plan out, the same on every call and every peer
## (sha256 of the seed and the NPC id, never `hash()` or the engine's random numbers).
##
## A companion takes part in the lot through its first ON_GENERATE spawn rule when that rule names
## no route (Papo's wreck is his own roll and stays out of the lot). Each one in the lot:
## - rolls its rule's `chance`;
## - picks one island of its rule's range, min_island to max_island (just min_island when there is
##   no upper bound), so it stands on one island of the run and not always on the first that fits.
## When none rolls, the one that came nearest (the lowest draw for its chance) stands anyway, so a
## run always meets at least one; at most MAX_PER_RUN stand, the nearest first. With Papo's wreck
## that makes 1 to 3 companions a run once the lot holds two.
## la-foto: a companion that joins only through one of its own favours (Ramón, for his son's photo)
## takes no part in the lot and does not count toward MAX_PER_RUN (`counts`).
## yunior: a companion whose rule has its own roll (`own_roll`) takes no part in the lot and does not
## count toward MAX_PER_RUN either: it rolls its own chance with the same draws and stands on one
## island of its range, or none (`own_island`).

## The design's budget: one to three companions a run (lot companions only; the wreck adds Papo).
const MAX_PER_RUN: int = 3
## The draw's precision: 15 hex digits of the digest, as the island seeds use.
const DIGITS: int = 15


## The plan of run `run_seed` over `npcs`: NPC id -> the island index it stands on. NPCs outside the
## lot are not in it.
static func plan(run_seed: int, npcs: Array[NpcData]) -> Dictionary[StringName, int]:
	var drawn: Array[Dictionary] = []
	for npc: NpcData in npcs:
		var rule := lot_rule(npc)
		if rule == null:
			continue
		var chance: float = clampf(rule.chance, 0.0, 1.0)
		var draw: float = draw_of(run_seed, npc.id, "lot")
		drawn.append({"id": npc.id, "rolled": draw < chance, "near": draw / chance if chance > 0.0 else INF, "island": island_of(run_seed, npc.id, rule)})
	drawn.sort_custom(_nearer)
	var found: Dictionary[StringName, int] = {}
	for entry: Dictionary in drawn:
		if entry["rolled"] and found.size() < MAX_PER_RUN:
			found[entry["id"]] = entry["island"]
	if found.is_empty() and not drawn.is_empty() and is_finite(drawn[0]["near"]):
		found[drawn[0]["id"]] = drawn[0]["island"]
	return found


## The plan of run `run_seed` over every NPC of `catalog`.
static func plan_for(run_seed: int, catalog: ContentCatalog) -> Dictionary[StringName, int]:
	var npcs: Array[NpcData] = []
	if catalog != null:
		for id: StringName in catalog.list_ids(&"npcs"):
			var npc := catalog.get_entry(&"npcs", id) as NpcData
			if npc != null:
				npcs.append(npc)
	return plan(run_seed, npcs)


## The rule through which `npc` takes part in the lot, or null: a companion's first ON_GENERATE
## rule, when it names no route (la-foto: and the companion does not join by a favour).
static func lot_rule(npc: NpcData) -> NpcSpawnRuleData:
	if npc == null or npc.companion == null or joins_by_favour(npc):
		return null
	for rule: NpcSpawnRuleData in npc.spawn_rules:
		if rule != null and rule.timing == NpcSpawnRuleData.Timing.ON_GENERATE:
			return rule if rule.route_id.is_empty() and not rule.own_roll else null
	return null


## yunior: the rule through which companion `npc` rolls on its own, or null: its first ON_GENERATE
## rule, when that rule has `own_roll` and names no route.
static func own_rule(npc: NpcData) -> NpcSpawnRuleData:
	if npc == null or npc.companion == null:
		return null
	for rule: NpcSpawnRuleData in npc.spawn_rules:
		if rule != null and rule.timing == NpcSpawnRuleData.Timing.ON_GENERATE:
			return rule if rule.route_id.is_empty() and rule.own_roll else null
	return null


## yunior: the island companion `npc` stands on in run `run_seed` by its own roll, or -1 when it
## has no such rule or its roll fails (sha256 of the seed, the id and "own", against the chance).
static func own_island(run_seed: int, npc: NpcData) -> int:
	var rule := own_rule(npc)
	if rule == null or draw_of(run_seed, npc.id, "own") >= clampf(rule.chance, 0.0, 1.0):
		return -1
	return island_of(run_seed, npc.id, rule)


## la-foto: whether `npc` joins the party only through one of its own favours: a favour whose rewards
## hold JOIN_PARTY naming it (or naming nobody). Such an NPC never joins on a talk.
static func joins_by_favour(npc: NpcData) -> bool:
	if npc == null:
		return false
	for quest: QuestData in npc.quests:
		if quest == null:
			continue
		for effect: EffectData in quest.rewards:
			if effect != null and effect.kind == EffectData.Kind.JOIN_PARTY and (effect.ref_id.is_empty() or effect.ref_id == npc.id):
				return true
	return false


## la-foto: whether `npc` counts toward the companions a run stands (MAX_PER_RUN): a companion that
## joins on a talk, Papo's wreck included; never one that joins by a favour, nor (yunior) one that
## rolls on its own.
static func counts(npc: NpcData) -> bool:
	return npc != null and npc.companion != null and not joins_by_favour(npc) and own_rule(npc) == null


## The island of `rule`'s range that NPC `id` stands on in run `run_seed`.
static func island_of(run_seed: int, id: StringName, rule: NpcSpawnRuleData) -> int:
	var low: int = maxi(rule.min_island, 1)
	if rule.max_island <= low:
		return low
	var span: int = rule.max_island - low + 1
	return low + int(draw_of(run_seed, id, "island") * float(span)) % span


## A number in [0, 1) from sha256("<run seed>|<npc id>|companion|<what>").
static func draw_of(run_seed: int, id: StringName, what: String) -> float:
	var digest: String = ("%d|%s|companion|%s" % [run_seed, id, what]).sha256_text()
	return float(digest.substr(0, DIGITS).hex_to_int()) / pow(16.0, DIGITS)


# Rolled first, then nearest, then by id (the sort is stable whatever the content order).
static func _nearer(a: Dictionary, b: Dictionary) -> bool:
	if a["rolled"] != b["rolled"]:
		return a["rolled"]
	if a["near"] != b["near"]:
		return a["near"] < b["near"]
	return String(a["id"]) < String(b["id"])
