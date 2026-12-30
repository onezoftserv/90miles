class_name EffectApplier
extends RefCounted
## Applies an EffectData to players. Interpreted: METER_ADD, CURE_STATUS, REVIVE, GIVE_ITEM, TAKE_ITEM,
## TAKE_ITEMS_WITH_CAPABILITY (every item with the capability but keepsakes; PARTY or ALL_PLAYERS takes
## from every player of the session), START_ROUTE, SET_FLAG and CLEAR_FLAG (the run flags in the
## session's RunRecord; nothing outside a session), NOISE and SMOKE (the world event bus), and
## TRAVEL_NEXT_ISLAND and TRAVEL_PREVIOUS_ISLAND (guardacostas-capture: the session's IslandTravel
## releases or restarts the party, on the host only), TEACH_RECIPE (recetas-de-oficio: the subject
## learns the recipe for this run, or with PARTY or ALL_PLAYERS every player of the session does),
## IDENTIFY_ITEM (fruta-roja: the party of the actor's session learns the plant `ref_id`),
## UNLOCK_KEEPSAKE (la-foto: the run flag `keepsake_<id>`, which opens that keepsake in every
## peer's profile when the run ends), and GRANT_ROUTE (las-nasas: the island the actor is on offers the
## route from now on, its carrier nearest the actor, carried by nobody by name; an NPC's favour grants it
## through the NPC keeper instead, which names him), and ADD_SKILL_LEVEL (la-leccion: each player it
## lands on, every player of the session for PARTY or ALL_PLAYERS, gains `amount` levels of `skill` at
## once, and with param `own` the skill becomes one of theirs for the run: Practica.teach, on the
## host), and REVEAL_ROUTES (la-gente-del-cayo: the
## routes of the actor's island nobody has found, up to `count`); any other kind is skipped with one warning. A METER_ADD whose target is NEARBY_PLAYERS
## (la-botija) lands on every living player within `radius_tiles` of the actor, each with its own limit
## claim, its conditions read over those players.
## Anything that restores hunger is a meal
## (survival-meters). An effect with delay_s waits in the subject's meters for that many seconds of
## their own time (frozen while they are out of play), then applies to them.

## The kinds apply_now interprets, as its match lists them; any other is skipped with one warning. The
## effect line (EffectLine.HANDLED) knows exactly these, and a test checks both lists against the
## match in this file, so a kind added there without being listed here fails it.
const INTERPRETED: Array[EffectData.Kind] = [
	EffectData.Kind.METER_ADD, EffectData.Kind.CURE_STATUS, EffectData.Kind.REVIVE,
	EffectData.Kind.GIVE_ITEM, EffectData.Kind.TAKE_ITEM, EffectData.Kind.START_ROUTE,
	EffectData.Kind.SET_FLAG, EffectData.Kind.CLEAR_FLAG, EffectData.Kind.NOISE, EffectData.Kind.SMOKE,
	EffectData.Kind.TAKE_ITEMS_WITH_CAPABILITY, EffectData.Kind.TRAVEL_NEXT_ISLAND,
	EffectData.Kind.TRAVEL_PREVIOUS_ISLAND, EffectData.Kind.APPLY_STATUS, EffectData.Kind.TEACH_RECIPE,
	EffectData.Kind.DECOY, EffectData.Kind.IDENTIFY_ITEM, EffectData.Kind.UNLOCK_KEEPSAKE,
	EffectData.Kind.GRANT_ROUTE, EffectData.Kind.ADD_SKILL_LEVEL,
	EffectData.Kind.DRAIN_MULTIPLIER, EffectData.Kind.REVEAL_ROUTES,
]

## la-misma-suerte: what they are called in the run's dice (RunDice), with the thing's id: the chance of an
## effect, and which of several outcomes.
const EFFECT_ACT: String = "effect:%s"
const GROUP_ACT: String = "group:%s"

## animo-tiers: the dice of a chance-gated APPLY_STATUS (and efecto-entero's roll groups), 0 to 1;
## a test replaces it.
static var roll: Callable = Callable()

static var _warned: Dictionary[int, bool] = {}


## `target` is who a USE_TARGET effect hits (the actor when there is none).
## efecto-entero "Rolled outcomes": `effects` with each roll group rolled once. The effects of one
## positive `roll_group` are exclusive outcomes weighted by their `chance`: one roll picks at most
## one of them (the weights' rest picks none). Effects with group 0 pass through in order; the kept
## outcome stands where the group's first effect stood.
## la-misma-suerte: `actor` does it with `thing` (an item's id, a piece's), whose dice are the run's (RunDice).
static func rolled(effects: Array[EffectData], actor: PlayerBody = null, thing: StringName = &"") -> Array[EffectData]:
	var picked: Dictionary[int, EffectData] = {}
	var rolled_groups: Dictionary[int, bool] = {}
	var of_thing: RandomNumberGenerator = null
	for effect: EffectData in effects:
		if effect == null or effect.roll_group <= 0 or rolled_groups.has(effect.roll_group):
			continue
		rolled_groups[effect.roll_group] = true
		if of_thing == null and not roll.is_valid():
			of_thing = RunDice.next(CoopSession.of(actor), actor, StringName(GROUP_ACT % thing))
		var dice: float = float(roll.call()) if roll.is_valid() else of_thing.randf()
		var reach: float = 0.0
		for other: EffectData in effects:
			if other == null or other.roll_group != effect.roll_group:
				continue
			reach += other.chance
			if dice < reach:
				picked[effect.roll_group] = other
				break
	var out: Array[EffectData] = []
	var placed: Dictionary[int, bool] = {}
	for effect: EffectData in effects:
		if effect == null:
			continue
		if effect.roll_group <= 0:
			out.append(effect)
		elif not placed.has(effect.roll_group):
			placed[effect.roll_group] = true
			if picked.has(effect.roll_group):
				out.append(picked[effect.roll_group])
	return out


# la-misma-suerte: the chance of one effect of `thing`, which `actor` used.
static func _dice(actor: PlayerBody, thing: StringName) -> float:
	return float(roll.call()) if roll.is_valid() else RunDice.next(CoopSession.of(actor), actor, StringName(EFFECT_ACT % thing)).randf()


## `thing`: what the effect is of (an item's id, a piece's), which names its dice.
static func apply(effect: EffectData, actor: PlayerBody, target: PlayerBody, thing: StringName = &"") -> void:
	if reaches_players_nearby(effect):
		_apply_to_players_nearby(effect, actor)
		return
	var subject: PlayerBody = _subject(effect, actor, target)
	# el-caserio (crafting-inventory "An effect's limit"): a limited effect lands only when its claim
	# holds (the grapefruit steak's morale, once a day); a refused claim skips only this effect.
	if not claimed(effect, subject):
		return
	if effect.delay_s > 0.0:
		subject.meters.delay_effect(effect, effect.delay_s)
		return
	apply_now(effect, actor, target, thing)


## la-botija (crafting-inventory "A meter effect for the players nearby"): whether `effect` is a meter
## effect for the players nearby, which `apply` lands on each of them on its own. Only METER_ADD is
## expanded: no other kind names that target, and each keeps its own subject rule.
static func reaches_players_nearby(effect: EffectData) -> bool:
	return effect != null and effect.kind == EffectData.Kind.METER_ADD and effect.target == EffectData.Target.NEARBY_PLAYERS


## la-botija: the living players of `actor`'s session within `radius_tiles` of it, the actor first and
## the rest in peer order; a rider out of play on the next island is not near. A body in no session is
## the only player nearby.
static func players_nearby(actor: PlayerBody, radius_tiles: float) -> Array[PlayerBody]:
	var near: Array[PlayerBody] = []
	if actor == null:
		return near
	near.append(actor)
	var session := CoopSession.of(actor)
	if session == null:
		return near
	var reach_px: float = radius_tiles * PlayerBody.TILE_SIZE
	for peer_id: int in session.peer_ids():
		var player := session.body(peer_id)
		if player == null or player == actor or not CoopSession.is_alive(player) or player.left_island:
			continue
		if actor.global_position.distance_to(player.global_position) <= reach_px:
			near.append(player)
	return near


## la-botija: whether a meter effect for the players nearby would land on `player` now by its
## conditions, read with `near` (the players nearby) as the party: a party-scoped background holds
## when one of them has it. Any other effect, or one with no conditions, holds.
static func holds_for(effect: EffectData, player: PlayerBody, near: Array[PlayerBody]) -> bool:
	if not reaches_players_nearby(effect) or effect.conditions.is_empty() or player == null:
		return true
	return ConditionCheck.all_hold(effect.conditions, player, near)


# la-botija: each living player within the effect's radius of the actor, the actor included, gains
# it on their own: its conditions are read over those players first (one who fails claims nothing),
# then their own claim of its limit, then its delay or the gain at once. On the host, where effects
# apply.
static func _apply_to_players_nearby(effect: EffectData, actor: PlayerBody) -> void:
	var near: Array[PlayerBody] = players_nearby(actor, effect.radius_tiles)
	for player: PlayerBody in near:
		if not holds_for(effect, player, near) or not claimed(effect, player):
			continue
		if effect.delay_s > 0.0:
			player.meters.delay_effect(effect, effect.delay_s)
		else:
			add_meter_to(effect, player.meters)


## el-caserio: whether `effect` may land on `subject` now under its `limit`, claimed in the session's
## run record with the sky's day (the host's record: effects land on the host). An effect with no limit,
## or a body under no session (a bare test body), always may.
static func claimed(effect: EffectData, subject: PlayerBody) -> bool:
	if effect == null or effect.limit == EffectData.Limit.NONE or subject == null:
		return true
	var session := CoopSession.of(subject)
	if session == null:
		return true
	if finds_no_room(effect, subject):
		return false
	var day: int = WeatherManager.sky.clock.day
	if not session.run_record.claim(limit_key(effect, subject), effect.limit, day):
		return false
	subject.meters.note_gain(number_of(effect), day if effect.limit == EffectData.Limit.ONCE_PER_DAY else SurvivalMeters.FOR_THE_RUN)
	return true


## lo-que-cuesta: whether `effect` is a gain at once that `subject` has no room for now. Its once a day is not
## spent on it: with the Ánimo full, the milordo's cheer waits for the next one that does some good.
static func finds_no_room(effect: EffectData, subject: PlayerBody) -> bool:
	if effect.kind != EffectData.Kind.METER_ADD or effect.meter == DataEnums.Meter.HUNGER or effect.amount <= 0.0 or effect.delay_s > 0.0 or effect.duration_s > 0.0:
		return false
	return subject.meters.room_for(effect.meter) < UseOutcome.MIN_CHANGE


## lo-que-dice-la-tarjeta: who `effect`, used now by `actor` on `target`, would land on: its subject, or
## each of the players nearby it is for, but for whoever has used up its limit. Every peer reads it (the
## meters' `gains_taken` is synced), so what is said is what the host gives.
static func lands_on(effect: EffectData, actor: PlayerBody, target: PlayerBody) -> Array[PlayerBody]:
	var subjects: Array[PlayerBody] = [_subject(effect, actor, target)]
	if reaches_players_nearby(effect):
		subjects = players_nearby(actor, effect.radius_tiles)
	return subjects.filter(func(player: PlayerBody) -> bool: return not had_already(effect, player))


## Whether anybody can still have `effect`, used now by `actor` on `target`: see `lands_on`.
static func still_to_be_had(effect: EffectData, actor: PlayerBody, target: PlayerBody) -> bool:
	return effect == null or effect.limit == EffectData.Limit.NONE or actor == null or not lands_on(effect, actor, target).is_empty()


## Whether `subject` has had `effect` as often as its limit lets them, for today or for the run.
static func had_already(effect: EffectData, subject: PlayerBody) -> bool:
	return subject != null and effect.limit != EffectData.Limit.NONE and subject.meters.had_gain(number_of(effect), WeatherManager.sky.clock.day)


## A number for `effect` that is the same on every peer and in a saved run: its resource path's hash.
static func number_of(effect: EffectData) -> int:
	return _named(effect).hash() & 0x7fffffff


## el-caserio: the run record's key of `effect` landing on `subject`: the effect by its resource path
## (its instance for an unsaved one) and the body, as a sighting's claim names the body.
static func limit_key(effect: EffectData, subject: PlayerBody) -> String:
	return "%s@%d" % [_named(effect), subject.get_instance_id()]


static func _named(effect: EffectData) -> String:
	return effect.resource_path if not effect.resource_path.is_empty() else "effect#%d" % effect.get_instance_id()


## Applies `effect` at once, whatever its delay (the meters call it when the delay is up).
static func apply_now(effect: EffectData, actor: PlayerBody, target: PlayerBody, thing: StringName = &"") -> void:
	var subject: PlayerBody = _subject(effect, actor, target)
	match effect.kind:
		EffectData.Kind.METER_ADD:
			_add_meter(effect, subject)
		EffectData.Kind.DRAIN_MULTIPLIER:
			# efecto-entero "Drain multipliers": the manchineel's thirst ×2 for 60 s.
			EffectApplier.subject_of(effect, actor, target).meters.boost_drain(effect.meter, effect.multiplier, effect.duration_s, effect.cause)
		EffectData.Kind.CURE_STATUS:
			subject.meters.set_status(effect.status, false)
		EffectData.Kind.APPLY_STATUS:
			_apply_status(effect, subject, actor, thing)
		EffectData.Kind.REVIVE:
			subject.meters.revive()
		EffectData.Kind.GIVE_ITEM:
			# lo-tuyo: what has no room is laid at the subject's feet, as an item's remainder is.
			var short: int = effect.count - subject.inventory.add(effect.ref_id, effect.count)
			if short > 0:
				subject.inventory.overflowed.emit(effect.ref_id, short, -1, -1.0)
		EffectData.Kind.TAKE_ITEM:
			subject.inventory.remove_id(effect.ref_id, effect.count, effect.sound_only)
		EffectData.Kind.TAKE_ITEMS_WITH_CAPABILITY:
			for player: PlayerBody in _players_hit(effect, subject):
				player.inventory.take_capability(effect.capability, DataEnums.ItemTag.KEEPSAKE)
		EffectData.Kind.TRAVEL_NEXT_ISLAND:
			_travel(actor, true)
		EffectData.Kind.TRAVEL_PREVIOUS_ISLAND:
			_travel(actor, false)
		EffectData.Kind.START_ROUTE:
			_start_route(effect, actor)
		EffectData.Kind.GRANT_ROUTE:
			_grant_route(effect, actor)
		EffectData.Kind.REVEAL_ROUTES:
			# la-gente-del-cayo: someone who knows the island shows its ways out (Yamilé).
			_reveal_routes(effect, actor)
		EffectData.Kind.SET_FLAG:
			_set_flag(effect, actor, true)
		EffectData.Kind.CLEAR_FLAG:
			_set_flag(effect, actor, false)
		EffectData.Kind.UNLOCK_KEEPSAKE:
			_unlock_keepsake(effect, actor)
		EffectData.Kind.NOISE:
			_make_noise(effect, actor)
		EffectData.Kind.SMOKE:
			_raise_smoke(actor)
		EffectData.Kind.DECOY:
			# bengala, la-chismosa: a flare thrown along the actor's facing, or (param "set") the
			# light in hand set down; the session's LightKeeper does it, on the host.
			LightKeeper.apply_decoy(effect, actor)
		EffectData.Kind.IDENTIFY_ITEM:
			# fruta-roja: a found text, a choice or a reward names the plant `ref_id` for the party.
			IdentifyKeeper.name_for(actor, effect.ref_id)
		EffectData.Kind.TEACH_RECIPE:
			for player: PlayerBody in _players_hit(effect, subject):
				var oficio := Oficio.of(player)
				if oficio == null:
					continue
				# el-manual "Te tiro un cabo": with param `lend` the recipe is lent for `count` makes.
				if effect.param == Oficio.LEND_PARAM:
					oficio.lend(effect.ref_id, effect.count)
				else:
					oficio.learn(effect.ref_id)
		EffectData.Kind.ADD_SKILL_LEVEL:
			# la-leccion: a teacher lifts a skill at once (Caridad's Navegación +2, her own for the run).
			for player: PlayerBody in _players_hit(effect, subject):
				var practica := Practica.of(player)
				if practica != null:
					practica.teach(effect.skill, roundi(effect.amount), effect.param == Practica.OWN_PARAM)
		_:
			_warn(effect.kind)


## Who `effect` lands on: the target for a USE_TARGET effect with one, else the actor.
static func subject_of(effect: EffectData, actor: PlayerBody, target: PlayerBody) -> PlayerBody:
	return _subject(effect, actor, target)


## A METER_ADD on `meters`: a hunger gain at once is a meal (eat, with its energy); anything else
## is added at once or spread over its duration, a loss of health recording the effect's cause
## (de-que-fue). UseOutcome's dry runs go through this too.
static func add_meter_to(effect: EffectData, meters: SurvivalMeters) -> void:
	if effect.meter == DataEnums.Meter.HUNGER and effect.amount > 0.0 and effect.duration_s <= 0.0:
		meters.eat(effect.amount)
	else:
		meters.add_over_time(effect.meter, effect.amount, effect.duration_s, effect.cause)


## cae-mal: the statuses APPLY_STATUS starts as a timed drain (SurvivalMeters.start_draining_status):
## bad food's poison, the guao's burn on the skin, an oyster's cut.
const DRAINING: Array[DataEnums.Status] = [DataEnums.Status.POISON, DataEnums.Status.SUNBURN, DataEnums.Status.BLEEDING]


# animo-tiers "Forced visions": APPLY_STATUS gives HALLUCINATING (the beach mushroom, rum), `count`
# being how many doses it takes (rum: the second swig) and `duration_s` how long the visions last.
# cae-mal: it starts POISON, SUNBURN and BLEEDING for `duration_s` (the status's tuned time when 0),
# draining `amount` health over it when the effect's meter is HEALTH. The effect's own conditions must
# hold for the subject (the oysters cut only bare hands) and its chance is rolled here. Every other
# status is still skipped with the one warning.
static func _apply_status(effect: EffectData, subject: PlayerBody, actor: PlayerBody, thing: StringName) -> void:
	if effect.status != DataEnums.Status.HALLUCINATING and not DRAINING.has(effect.status):
		_warn(effect.kind)
		return
	if not effect.conditions.is_empty() and not ConditionCheck.all_hold(effect.conditions, subject):
		return
	# A grouped outcome was rolled already, by `rolled`; its chance is its weight there.
	if effect.roll_group <= 0 and effect.chance < 1.0 and _dice(actor, thing) >= effect.chance:
		return
	if effect.status == DataEnums.Status.HALLUCINATING:
		subject.meters.take_vision_dose(effect.count, effect.duration_s)
		return
	var health_total: float = effect.amount if effect.meter == DataEnums.Meter.HEALTH else 0.0
	subject.meters.start_draining_status(effect.status, effect.duration_s, health_total)


static func _warn(kind: EffectData.Kind) -> void:
	if not _warned.has(kind):
		_warned[kind] = true
		push_warning("EffectApplier: kind %s is not built yet, skipped" % EffectData.Kind.keys()[kind])


# NOISE and SMOKE go to the session's world event bus (guardacostas-stealth), at the actor. The bus
# acts only on the host, which is where effects apply; a body in no session raises nothing.
static func _make_noise(effect: EffectData, actor: PlayerBody) -> void:
	var bus := WorldEvents.of(actor)
	if bus != null:
		bus.make_noise(actor.global_position, effect.radius_tiles, effect.ref_id if not effect.ref_id.is_empty() else &"effect")


static func _raise_smoke(actor: PlayerBody) -> void:
	var bus := WorldEvents.of(actor)
	if bus != null:
		bus.raise_smoke(actor.global_position, null)


# The players an item effect reaches: every player of the subject's session for PARTY and
# ALL_PLAYERS (the whole party is in a capture scene), else the subject alone.
static func _players_hit(effect: EffectData, subject: PlayerBody) -> Array[PlayerBody]:
	var hit: Array[PlayerBody] = []
	var session := CoopSession.of(subject)
	if session != null and (effect.target == EffectData.Target.PARTY or effect.target == EffectData.Target.ALL_PLAYERS):
		for peer_id: int in session.peer_ids():
			var player := session.body(peer_id)
			if player != null:
				hit.append(player)
	else:
		hit.append(subject)
	return hit


# The session's island keeper releases the party at the next island or restarts the previous one
# (it listens to party_travel_requested; naming IslandTravel here would load the island scene from
# inside the scripts that scene uses). Only the host moves the party; on a client, or outside a
# session, nothing happens.
static func _travel(actor: PlayerBody, onward: bool) -> void:
	var session := CoopSession.of(actor)
	if session == null or not session.multiplayer.is_server():
		return
	session.party_travel_requested.emit(onward)


static func _subject(effect: EffectData, actor: PlayerBody, target: PlayerBody) -> PlayerBody:
	return target if effect.target == EffectData.Target.USE_TARGET and target != null else actor


# Asks the island's routes to start `effect.ref_id` for the actor; they may refuse.
static func _start_route(effect: EffectData, actor: PlayerBody) -> void:
	var routes := actor.get_tree().get_first_node_in_group(IslandRoutes.GROUP) as IslandRoutes
	if routes != null:
		routes.start_for(routes.peer_of(actor), effect.ref_id)


# las-nasas: the island of the actor's session offers the route from now on, its carrier nearest the
# actor, carried by nobody by name (IslandRoutes.grant refuses on a client).
static func _grant_route(effect: EffectData, actor: PlayerBody) -> void:
	var session := CoopSession.of(actor)
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes if session != null else null
	if routes != null:
		routes.grant(effect.ref_id, &"", CreatureNav.cell_of(actor.global_position))


# la-gente-del-cayo: up to `effect.count` routes of the actor's island nobody has found are shown to the
# party (IslandRoutes.reveal_hidden does nothing on a client).
static func _reveal_routes(effect: EffectData, actor: PlayerBody) -> void:
	var session := CoopSession.of(actor)
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes if session != null else null
	if routes != null:
		routes.reveal_hidden(effect.count)


# Sets or clears the run flag `effect.ref_id` in the actor's session; a body in no session has no run.
# la-foto: a keepsake opened by a favour is the run flag `keepsake_<id>`; every peer opens it in its
# own profile at the run's end (RecuerdosKeeper.close_run). Nothing outside a session.
static func _unlock_keepsake(effect: EffectData, actor: PlayerBody) -> void:
	var session := CoopSession.of(actor)
	if session != null and not effect.ref_id.is_empty():
		session.run_record.set_flag(Recuerdos.unlock_flag(effect.ref_id))


static func _set_flag(effect: EffectData, actor: PlayerBody, on: bool) -> void:
	var session := CoopSession.of(actor)
	if session == null or effect.ref_id.is_empty():
		return
	if on:
		session.run_record.set_flag(effect.ref_id)
	else:
		session.run_record.clear_flag(effect.ref_id)


static func _add_meter(effect: EffectData, subject: PlayerBody) -> void:
	add_meter_to(effect, subject.meters)
