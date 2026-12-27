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


## dayana: the health a full night's rest beside a companion who heals gives a player at `at`: the
## best HEAL_PER_NIGHT of a companion near it (0 with none).
static func heal_per_night_at(at: Node2D) -> float:
	var best: float = 0.0
	for block: CompanionData in blocks_near(at):
		best = maxf(best, CompanionVitals.stat_add(block, ModifierData.Stat.HEAL_PER_NIGHT))
	return best


## vale-la-pena: the health a second a companion near `at` gives back to a player awake there: the best
## one's (0 with none).
static func tends_at(at: Node2D) -> float:
	var best: float = 0.0
	for block: CompanionData in blocks_near(at):
		best = maxf(best, block.tends_health_per_s)
	return best


## vale-la-pena: the blocks of the companions aboard with any of `peers`, as `at`'s peer has them (the
## companion keeper, found by its group). A status that turns a companion's skills off is not known at sea.
static func blocks_aboard(at: Node, peers: Array[int]) -> Array[CompanionData]:
	var found: Array[CompanionData] = []
	if at == null or not at.is_inside_tree():
		return found
	for node: Node in at.get_tree().get_nodes_in_group(&"companion_keepers"):
		if node.multiplayer != at.multiplayer or node.is_queued_for_deletion() or not node.has_method(&"aboard_with"):
			continue
		for id: StringName in node.call(&"aboard_with", peers):
			var npc := GameState.content.get_entry(&"npcs", id) as NpcData
			if npc != null and npc.companion != null:
				found.append(npc.companion)
		break
	return found


## no-vas-solo: whether `at`'s peer has a companion aboard with `peer` who is company to them
## (CompanionKeeper.company_aboard).
static func company_aboard(at: Node, peer: int) -> bool:
	if at == null or not at.is_inside_tree():
		return false
	for node: Node in at.get_tree().get_nodes_in_group(&"companion_keepers"):
		if node.multiplayer == at.multiplayer and not node.is_queued_for_deletion() and node.has_method(&"company_aboard"):
			return node.call(&"company_aboard", peer)
	return false


## vale-la-pena: the seconds an open leak on a shared deck waits for the companions `blocks` aboard to plug
## it: the quickest one's, 0 when none does.
static func plug_wait(blocks: Array[CompanionData]) -> float:
	var best: float = 0.0
	for block: CompanionData in blocks:
		if block.plugs_leak_s > 0.0 and (best <= 0.0 or block.plugs_leak_s < best):
			best = block.plugs_leak_s
	return best


## vale-la-pena: what the landing's wear is multiplied by with the companions `blocks` aboard: the best
## one's factor, never above 1.
static func landing_wear(blocks: Array[CompanionData]) -> float:
	var best: float = 1.0
	for block: CompanionData in blocks:
		best = minf(best, maxf(block.landing_wear_factor, 0.0))
	return best


## el-chino: the `stat` modifiers of the companions near `at` (his PATROL_SPOT_TIME for the spot
## meter's Stealth seam, SpotMeter.stealth_bonus_s); the best one per companion.
static func modifiers_near(at: Node2D, stat: int) -> Array[ModifierData]:
	var found: Array[ModifierData] = []
	for block: CompanionData in blocks_near(at):
		var best: ModifierData = null
		for modifier: ModifierData in block.modifiers:
			if modifier != null and modifier.stat == stat and (best == null or modifier.value > best.value):
				best = modifier
		if best != null:
			found.append(best)
	return found


## alfredo: whether a companion near `at` identifies plants (what a player beside him sees is named
## for the party: IdentifyKeeper's sight check). False for a null or detached node.
static func identifies_at(at: Node2D) -> bool:
	for block: CompanionData in blocks_near(at):
		if block.abilities.has(CompanionData.Ability.IDENTIFY_PLANTS):
			return true
	return false


## The companion blocks of the living companion bodies of `at`'s peer within each one's skill
## range of it, whose skills work now (dayana: no active status turns them off).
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
		if not CompanionVitals.skills_on(CompanionState.of_node(body), npc.companion):
			continue
		if body.global_position.distance_to(at.global_position) <= npc.companion.skill_range_tiles * CreatureNav.TILE:
			found.append(npc.companion)
	return found
