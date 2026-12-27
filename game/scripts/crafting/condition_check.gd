class_name ConditionCheck
extends RefCounted
## Tests a ConditionData against one player. Only the kinds crafting-inventory, the capture scene and
## the NPCs' talks need are interpreted (la-farera: NPC_IN_PARTY; el-canal-68: DISTANCE_BAND_IS); any other kind is false with one warning, so future data cannot crash
## a use. Item scopes are read as the player themself: pooled party inventories are not built yet.
##
## `party` (guardacostas-capture design.md §9) is the group a scene speaks to: PLAYERS_AT_LEAST counts
## it, PARTY-scoped BACKGROUND_PRESENT looks through it, and a node scoped ANY_PLAYER holds when some
## standing player of it (not downed, in a last stand or dead: one who can speak for the party) passes
## the node as the ACTOR. Without a party those read the actor's session (or the actor alone).

static var _warned: Dictionary[int, bool] = {}


static func all_hold(conditions: Array[ConditionData], actor: PlayerBody, party: Array[PlayerBody] = []) -> bool:
	return first_failing(conditions, actor, party) == null


## The first of `conditions` that does not hold for `actor`, or null when they all do (the HUD
## names the tool it lacks, inventory-hud "Refused uses").
static func first_failing(conditions: Array[ConditionData], actor: PlayerBody, party: Array[PlayerBody] = []) -> ConditionData:
	for condition: ConditionData in conditions:
		if not holds(condition, actor, party):
			return condition
	return null


static func holds(condition: ConditionData, actor: PlayerBody, party: Array[PlayerBody] = []) -> bool:
	if condition.scope == ConditionData.Scope.ANY_PLAYER:
		return (not passing_players(condition, party if not party.is_empty() else _session_party(actor)).is_empty()) != condition.negate
	return _evaluate(condition, actor, party) != condition.negate


## The standing players of `party`, in its order, for whom `condition` holds as the ACTOR (its own
## ANY_PLAYER scope read as ACTOR, its negate ignored): who may speak for the party (the la_captura
## plea's speaker).
static func passing_players(condition: ConditionData, party: Array[PlayerBody]) -> Array[PlayerBody]:
	var passing: Array[PlayerBody] = []
	for player: PlayerBody in party:
		if not is_instance_valid(player) or not can_speak(player):
			continue
		if _evaluate(condition, player, party):
			passing.append(player)
	return passing


## el-canal-68 (content-data "The distance band condition"): the distance band of the island `actor`'s
## session is on, a DataEnums.DistanceBand, as its island keeper answers it (IslandTravel.distance_band,
## found by that method: naming the keeper's class here would load in a cycle), or −1 with no session
## or no keeper, so no band holds.
static func distance_band_of(actor: Node) -> int:
	var session := CoopSession.of(actor) if actor != null else null
	if session == null:
		return -1
	for child: Node in session.get_children():
		if child.has_method(&"distance_band"):
			return child.call(&"distance_band")
	return -1


## el-escondite (content-data "The chain family condition"): the chain family (a
## DataEnums.ChainFamily) of the island the party is on, asked of the session's island keeper by its
## method's name (IslandTravel.chain_family, as distance_band is asked); -1 with no session or keeper.
static func chain_family_of(actor: Node) -> int:
	var session := CoopSession.of(actor) if actor != null else null
	if session == null:
		return -1
	for child: Node in session.get_children():
		if child.has_method(&"chain_family"):
			return child.call(&"chain_family")
	return -1


## gente-con-memoria (content-data "The island index condition"): which island of the journey (1-based) the
## party is on, or left when it is at sea (IslandTravel.journey_index, asked as chain_family is); -1 with no
## session or keeper.
static func journey_index_of(actor: Node) -> int:
	var session := CoopSession.of(actor) if actor != null else null
	if session == null:
		return -1
	for child: Node in session.get_children():
		if child.has_method(&"journey_index"):
			return child.call(&"journey_index")
	return -1


## la-luz-de-caridad (content-data "The chain variant condition"): the variant of its chain the island the
## party is on is (IslandTravel.chain_variant, asked as chain_family is); &"" on a standard island and
## with no session or keeper.
static func chain_variant_of(actor: Node) -> StringName:
	var session := CoopSession.of(actor) if actor != null else null
	if session == null:
		return &""
	for child: Node in session.get_children():
		if child.has_method(&"chain_variant"):
			return child.call(&"chain_variant")
	return &""


## los-recuerdos-que-faltan: whether `player` has `perk`, by their background (the Músico plays songs)
## or by a keepsake they carry (the casete does it for them).
static func has_perk(player: PlayerBody, perk: DataEnums.Perk) -> bool:
	if player == null or perk == DataEnums.Perk.NONE:
		return false
	var background := GameState.content.get_entry(&"backgrounds", player.background_id) as BackgroundData if not player.background_id.is_empty() else null
	if background != null and background.perks.has(perk):
		return true
	for keepsake: KeepsakeData in Recuerdos.carried(player):
		if keepsake.granted_perks.has(perk) and all_hold(keepsake.perk_conditions, player):
			return true
	return false


## A player who can speak for the party: standing, so not downed, in a last stand or dead.
static func can_speak(player: PlayerBody) -> bool:
	return player.meters == null or not (player.meters.downed or player.meters.last_stand or player.meters.dead)


static func _evaluate(condition: ConditionData, actor: PlayerBody, party: Array[PlayerBody] = []) -> bool:
	var inventory := actor.inventory
	var K := ConditionData.Kind
	match condition.kind:
		K.ALL_OF:
			for child: DataPart in condition.children:
				if not holds(child as ConditionData, actor, party):
					return false
			return true
		K.ANY_OF:
			for child: DataPart in condition.children:
				if holds(child as ConditionData, actor, party):
					return true
			return false
		K.BACKGROUND_PRESENT:
			if condition.scope == ConditionData.Scope.PARTY and not party.is_empty():
				for player: PlayerBody in party:
					if is_instance_valid(player) and player.background_id == condition.ref_id:
						return true
				return false
			return actor.background_id == condition.ref_id
		K.PERK_PRESENT:
			# los-recuerdos-que-faltan: a perk of the background or of a keepsake carried, read as above.
			if condition.scope == ConditionData.Scope.PARTY and not party.is_empty():
				for player: PlayerBody in party:
					if is_instance_valid(player) and has_perk(player, condition.perk):
						return true
				return false
			return has_perk(actor, condition.perk)
		K.FLAG_SET:
			var session := CoopSession.of(actor)
			return session != null and not condition.ref_id.is_empty() and session.run_record.has_flag(condition.ref_id)
		K.RETURNING:
			# te-conozco: the actor met NPC `ref_id` in at least `amount` runs before this one.
			return actor.known_by.get(condition.ref_id, 0) >= maxi(roundi(condition.amount), 1)
		K.LANDED_WITH:
			# en-la-cosa: the actor reached Florida with NPC `ref_id` in at least `amount` runs before this one.
			return actor.landed_with.get(condition.ref_id, 0) >= maxi(roundi(condition.amount), 1)
		K.TALKED_TO:
			return _has_talked(actor, condition.ref_id)
		K.NPC_IN_PARTY:
			return _companion_with(actor, condition.ref_id)
		K.HAS_ITEM:
			return inventory.count_id(condition.ref_id, condition.sound_only) >= maxi(roundi(condition.amount), 1)
		K.HAS_ITEM_TAG:
			return inventory.count_tag(condition.item_tag) >= maxi(roundi(condition.amount), 1)
		K.HAS_CAPABILITY:
			return inventory.capability_slot(condition.capability) >= 0
		K.LIT_FIRE_NEARBY:
			return _fire_within(actor, condition.radius_tiles * PlayerBody.TILE_SIZE)
		K.WEATHER_IS:
			return actor.climate.weather_id == condition.ref_id
		K.METER_AT_LEAST:
			return actor.meters.value(condition.meter) >= condition.amount
		K.STATUS_ACTIVE:
			return actor.meters.has_status(condition.status)
		K.WEATHER_IS_CLEAR:
			return _weather_is_clear(actor.climate.weather_id)
		K.DAY_PHASE_IS, K.TIME_IN_PHASE:
			return clock_holds(condition, actor.climate)
		K.STRUCTURE_BUILT:
			return _structure_built(actor, condition.ref_id)
		K.STRUCTURE_FITTED:
			return _structure_fitted(actor, condition.ref_id)
		K.BINOCULARS_SEE:
			return binoculars_see(actor.climate, actor.inventory)
		K.ITEM_IN_HAND:
			return in_hand(actor, condition.ref_id, maxi(roundi(condition.amount), 1))
		K.SKILL_AT_LEAST:
			return _skill_level(actor, condition.skill) >= roundi(condition.amount)
		K.PLAYERS_AT_LEAST:
			if not party.is_empty():
				return party.size() >= roundi(condition.amount)
			return actor.get_tree().get_nodes_in_group(PlayerBody.GROUP).size() >= roundi(condition.amount)
		K.DISTANCE_BAND_IS:
			return distance_band_of(actor) == int(condition.band)
		K.CHAIN_FAMILY_IS:
			return chain_family_of(actor) == int(condition.chain_family)
		K.ISLAND_INDEX_AT_LEAST:
			return journey_index_of(actor) >= maxi(roundi(condition.amount), 1)
		K.BEACON_LIT:
			# la-candela-del-farallon (content-data "The beacon condition"): the island's cliff-fire keeper.
			return CandelaKeeper.lit_on(CoopSession.of(actor))
		K.POWER_NEARBY:
			# las-rarezas (content-data "Power nearby"): the session's heavy finds, as the radio reads them.
			var finds: HeavyLoads = HeavyLoads.of(CoopSession.of(actor))
			return finds != null and not finds.loads_near(actor.global_position, condition.ref_id, condition.radius_tiles * PlayerBody.TILE_SIZE).is_empty()
		K.CHAIN_VARIANT_IS:
			return not condition.ref_id.is_empty() and chain_variant_of(actor) == condition.ref_id
	if not _warned.has(condition.kind):
		_warned[condition.kind] = true
		push_warning("ConditionCheck: kind %s is not built yet, treated as false" % ConditionData.Kind.keys()[condition.kind])
	return false


## dolphins, fishing-boat: whether a DAY_PHASE_IS or TIME_IN_PHASE `condition` holds on `climate`'s
## clock (its negate ignored, as `_evaluate`). TIME_IN_PHASE holds in `phase` while the seconds into it
## are in [window_s.x, window_s.y); a negative bound counts back from the phase's end. False for any
## other kind or with no climate.
static func clock_holds(condition: ConditionData, climate: ClimateState) -> bool:
	if climate == null or climate.phase != condition.phase:
		return false
	if condition.kind == ConditionData.Kind.DAY_PHASE_IS:
		return true
	if condition.kind != ConditionData.Kind.TIME_IN_PHASE:
		return false
	var start: float = DayClock.PHASE_STARTS[condition.phase]
	var end: float = DayClock.PHASE_STARTS[condition.phase + 1] if condition.phase + 1 < DayClock.PHASE_STARTS.size() else DayClock.DAY_S
	var length: float = end - start
	var into: float = climate.time_of_day_s - start
	var from_s: float = condition.window_s.x + length if condition.window_s.x < 0.0 else condition.window_s.x
	var to_s: float = condition.window_s.y + length if condition.window_s.y < 0.0 else condition.window_s.y
	return into >= from_s and into < to_s


## los-encargos: whether `actor` holds at least `count` of item `id` in hand (its selected slot,
## ToolVerbs.held_slot); a stack packed in another slot does not count.
static func in_hand(actor: PlayerBody, id: StringName, count: int = 1) -> bool:
	if actor == null or actor.inventory == null or id.is_empty():
		return false
	var slot: int = ToolVerbs.held_slot(actor)
	if slot == ToolVerbs.NO_SLOT:
		return false
	var held: InventorySlot = actor.inventory.slots[slot]
	return held.item_id == id and held.count >= count


## las-prendas: whether a player with `inventory` sees out through binoculars under `climate`
## (WeatherData.binoculars, the only binocular rule): CLEAR yes, BLOCKED no, GLARE (the scorching
## calm's sun on the water) only outside the 10:00-16:00 midday or with GLARE_PROTECTION worn (the
## sunglasses work only on the face, equipment). An unknown weather reads as clear.
static func binoculars_see(climate: ClimateState, inventory: Inventory) -> bool:
	if climate == null:
		return true
	var weather := GameState.content.get_entry(&"weather", climate.weather_id) as WeatherData
	if weather == null:
		return true
	match weather.binoculars:
		WeatherData.Optics.BLOCKED:
			return false
		WeatherData.Optics.GLARE:
			return not climate.midday or (inventory != null and inventory.capability_slot(DataEnums.Capability.GLARE_PROTECTION) >= 0)
	return true


## Whether the weather `weather_id` is a clear one (WeatherData.is_clear); unknown ids are not.
static func weather_is_clear(weather_id: StringName) -> bool:
	return _weather_is_clear(weather_id)


static func _weather_is_clear(weather_id: StringName) -> bool:
	var weather := GameState.content.get_entry(&"weather", weather_id) as WeatherData
	return weather != null and weather.is_clear


# A finished structure of recipe `recipe_id` stands on the island (it joined STRUCTURE_GROUP).
static func _structure_built(actor: PlayerBody, recipe_id: StringName) -> bool:
	for node: Node in actor.get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		if node.get_meta(&"recipe_id", &"") == recipe_id:
			return true
	return false


# tarp-sail: a structure on the island (a raft) carries the fitting `fitting_id` (its `fittings`).
static func _structure_fitted(actor: PlayerBody, fitting_id: StringName) -> bool:
	for node: Node in actor.get_tree().get_nodes_in_group(PlayerBody.STRUCTURE_GROUP):
		var fitted: Variant = node.get(&"fittings")
		if fitted is Array and (fitted as Array).has(fitting_id):
			return true
	return false


# gulf-stream: the actor's level of `skill` by practice (la-practica), 0 with none.
static func _skill_level(actor: PlayerBody, skill: DataEnums.Skill) -> int:
	var practica := Practica.of(actor)
	return practica.level(skill) if practica != null else 0


static func _fire_within(actor: PlayerBody, within_px: float) -> bool:
	for node: Node in actor.get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and actor.global_position.distance_to(fire.global_position) <= within_px:
			return true
	return false


# lo-que-acaba-de-pasar: whether `actor` has talked to the NPC `id` this run, on the host (the keeper of who met whom).
static func _has_talked(actor: PlayerBody, id: StringName) -> bool:
	var keeper: NpcKeeper = NpcKeeper.of(CoopSession.of(actor))
	return keeper != null and keeper.talks.has(id) and keeper.has_talked(id, actor)


# la-farera (npcs-dialogue "A companion with the party"): whether companion `id` travels with the
# party on `actor`'s island: a node of the companions' group inside the actor's session reports it,
# alive (the companion badges' contract, CompanionState). A companion left behind or gone with its
# island is in no group here; one not yet joined stands as a plain NPC.
static func _companion_with(actor: PlayerBody, id: StringName) -> bool:
	var session := CoopSession.of(actor)
	if session == null or id.is_empty() or not actor.is_inside_tree():
		return false
	for node: Node in actor.get_tree().get_nodes_in_group(CompanionState.GROUP):
		if not session.is_ancestor_of(node):
			continue
		var state := CompanionState.of_node(node)
		if state != null and state.npc_id == id and state.alive:
			return true
	return false


# The players of the actor's session, in peer order; the actor alone outside a session.
static func _session_party(actor: PlayerBody) -> Array[PlayerBody]:
	var session := CoopSession.of(actor)
	var found: Array[PlayerBody] = []
	if session == null:
		found.append(actor)
		return found
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player != null:
			found.append(player)
	return found
