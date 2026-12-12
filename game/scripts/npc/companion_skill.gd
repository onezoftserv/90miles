class_name CompanionSkill
extends RefCounted
## papo (npcs-dialogue "Companions"): what a companion's skill does to the work round it, read from
## the companion bodies standing in the world (the `party_companions` group) of the same peer
## (`multiplayer`), alive, within their block's skill range. Every peer reads the same synced
## bodies, so the HUD's ring and the host's work agree. Kept apart from the keeper and the body
## (it reads them by their fields), so the crafting and route scripts that ask it load nothing of
## the run's NPCs.


## How much faster `recipe` goes for a worker at `worker`: the best work factor of a companion near
## it (CompanionVitals.work_factor; 1 with none).
static func work_factor_at(worker: Node2D, recipe: RecipeData) -> float:
	var best: float = 1.0
	for block: CompanionData in blocks_near(worker):
		best = maxf(best, CompanionVitals.work_factor(block, recipe))
	return best


## The best REPAIR_SPEED of a companion near `at` (the wreck's bailing), 1 with none.
static func repair_factor_at(at: Node2D) -> float:
	var best: float = 1.0
	for block: CompanionData in blocks_near(at):
		best = maxf(best, CompanionVitals.stat_factor(block, ModifierData.Stat.REPAIR_SPEED))
	return best


## The companion blocks of the living companion bodies of `at`'s peer within each one's skill
## range of it.
static func blocks_near(at: Node2D) -> Array[CompanionData]:
	var found: Array[CompanionData] = []
	if at == null or not at.is_inside_tree():
		return found
	for node: Node in at.get_tree().get_nodes_in_group(CompanionState.GROUP):
		var body := node as Node2D
		if body == null or body.is_queued_for_deletion() or body.multiplayer != at.multiplayer:
			continue
		var npc := body.get(&"data") as NpcData
		if npc == null or npc.companion == null or not body.get(&"alive"):
			continue
		if body.global_position.distance_to(at.global_position) <= npc.companion.skill_range_tiles * CreatureNav.TILE:
			found.append(npc.companion)
	return found
