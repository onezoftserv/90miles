class_name Objective
extends RefCounted
## hud-clarity, ui-shell "Objective row" and the requirements after it: the local player's current
## goal as one line. It reads only state every peer holds: the level's raft site or built raft by
## name and the carriers somebody has begun to tend (never another build site, nothing secret), the synced deposits and progress, the local
## body's synced inventory, whether the local player has left on a crossing, the climate and the
## patrol boats. Steps, in the order they are decided:
##   FALLEN     en-el-suelo: the local player lies on the ground: what gets them up, and the seconds left. With
##              a teammate standing "En el suelo: pide agua · 72 s"; with nobody to help and a cup of their
##              own "En el suelo: tómate algo · 9 s", without one "En el suelo y sin na' que tomar · 9 s"; at
##              sea, where nobody drinks, "Sin fuerzas: aguanta hasta tierra · 60 s".
##   CAPTIVE    uno-se-apura: the guard has this player: "¡Que te venga a soltar Papo!", or where nobody can (hauled
##              aboard the boat, no friend free) "Te agarró la guardia: aguanta".
##   AT_SEA     the local player left: "Aguanta hasta tierra". al-caido-lo-suyo: with a friend on the ground out there,
##              what they will need: "Al llegar, agua pa' Papo · 60 s" (RAISE).
##   WATCHED    al-caido-lo-suyo: whoever died watches a friend who is on the ground: "Papo 'tá en el suelo · 9 s".
##   AHEAD      they are across and the rest is not: "En la orilla. Esperando a: chela".
##   STORM_*    lo-que-hace-el-jefe: the storm key's hurricane is warned or blowing. A built raft not tied:
##              "Amarra la balsa ya". Out in the open with the storm near or in: "Busca techo al norte".
##              Sheltered then: "Aguanta aquí a que pase". Before that the goals below go on, and a
##              raft ready to leave reads "Espera que pase el ciclón", for the sea is closed.
##   RAISE      de-a-dos: a friend is on the ground and this player is the one to go: "Dale agua a Papo · 80 s",
##              or "Búscale agua a Papo · 80 s" with none in the bag. la-cama-de-verdad: it comes before STORM_*
##              while the hurricane is only announced, and while it blows when the friend lies under cover and the
##              drink is in the bag.
##   FREE       a friend is held ashore, by the dinghy or on the way to it: "Suelta a Yuni sin guardia al lao". After
##              RAISE, whose friend has a clock.
##   MEND       the raft is built and too worn to set out on (its launch is refused or warned):
##              "Remienda la balsa: 18/100" (primero-remienda). sin-soga-pero-zarpa: one that may leave
##              with a warning is let go where the island has nothing to mend it with (`mend_first`).
##   WAIT_DARK  the raft is built and a patrol boat would see the launch: "Espera la noche pa' zarpar".
##   LAUNCH     the raft is built: the island's launch line, else "Zarpa pa'l norte".
##   WAY_FIX    la-otra-salida: no raft begun, and another way off already worked on (the stranded launch
##              bailed out, La Vieja cut loose): what it still takes, "La lancha: 1/4 clavos", or with that
##              in hand "Lleva to' pa' la lancha". Its cell leads the arrow.
##              A friend with all of it: "Otros traen lo que falta".
##   WAY_LEAVE  no raft that can leave, and such a way ready: "Vete en la lancha".
##   GATHER     the first input, in recipe order, the site and the bag still lack: "Arma la balsa: 0/6 madera".
##              On a staged site, only what the stage being worked still needs (primera-hora), the
##              same items the site's prompt names: "Arma la balsa: 0/2 cámaras" before any wood.
##              entre-todos: what standing teammates on the island carry counts too, so two players
##              never fetch the same wood.
##              cada-cual-lo-suyo: on a staged site the first of the party reads what the stage lacks and
##              each of the others a different thing the rest of the build does.
##   DELIVER    everything is in hand: "Lleva to' pa' la balsa".
##   AWAITED    everything is in the teammates' hands, nothing in this player's: "Otros traen lo que falta",
##              or with one friend "Papo trae lo que falta".
##   WORK       everything is in: "Dale a la balsa: 40%".
##   NONE       no raft site on this level: the row hides.

enum Step { NONE, AT_SEA, WAIT_DARK, LAUNCH, GATHER, DELIVER, WORK, AWAITED, MEND, STORM_TIE, STORM_ROOF, STORM_HOLD, STORM_WAIT, FALLEN, RAISE, WAY_FIX, WAY_LEAVE, CAPTIVE, FREE, AHEAD, WATCHED }

const RAFT_SITE_NAME: NodePath = ^"RaftSite"
const RAFT_NAME: NodePath = ^"Raft"
const ROUTES_NAME: NodePath = ^"Routes"
## The place in the party of whoever died and looks on: nobody's, so no share of what the raft lacks is theirs.
const LOOKS_ON: int = -1
## What a mend is tied with, the recipe that braids one, and the mechanic's mend, which takes neither.
const ROPE: StringName = &"rope"
const DRIFTWOOD: StringName = &"driftwood"
const BRAID: StringName = &"rope_braid"
const CAULK: StringName = &"raft_calafateo"


## no-ha-pasado: the steps that are about getting under cover: the arrow to the raft waits meanwhile.
const SHELTER_STEPS: Array[Step] = [Step.STORM_ROOF, Step.STORM_HOLD]


## A goal: its step and the line the row shows ("" for NONE).
class Goal:
	var step: Step = Step.NONE
	var line: String = ""
	## cada-cual-lo-suyo: GATHER's thing by its short name ("sogas"), else "".
	var thing: String = ""
	## Where the arrow leads instead of the raft: no-ha-pasado's nearest cell under cover for STORM_ROOF,
	## la-otra-salida's other way off. NO_CELL when there is none or no need of one.
	var cell: Vector2i = TerrainQuery.NO_CELL
	## la-cama-de-verdad: RAISE's friend, and whether what stands them up is already in the bag.
	var friend: PlayerBody = null
	var has_cup: bool = false

	func _init(goal_step: Step = Step.NONE, goal_line: String = "") -> void:
		step = goal_step
		line = goal_line


## en-el-suelo: the goal of a player on the ground, or null for one on their feet, dead or a captive.
static func fallen(session: CoopSession, peer: int, text: HudText, locale: String) -> Goal:
	var body := session.body(peer)
	if body == null or body.captive or body.meters.dead or not (body.meters.downed or body.meters.last_stand):
		return null
	# al-caido-lo-suyo: across already the count stands still until the others land. Whoever the patrol took is not.
	if body.left_island:
		return null if body.taken else Goal.new(Step.FALLEN, text.objective_line(&"down_across", locale))
	var key: StringName = &"fallen_wait"
	if session.has_left(peer):
		key = &"fallen_sea"
	elif UsePlan.may_stand_self(body, session):
		key = &"fallen_drink" if UsePlan.cup_slot(body) >= 0 else &"fallen_dry"
	return Goal.new(Step.FALLEN, text.objective_line(key, locale) % ceili(maxf(body.meters.downed_time_left_s, 0.0)))


## uno-se-apura: the goal of a captive, or null. With no friend free the guards' scene is on its way.
static func caught(session: CoopSession, peer: int, text: HudText, locale: String) -> Goal:
	var body := session.body(peer)
	if body == null or not body.captive or body.meters.dead or session.off_island(peer):
		return null
	var free: Array[int] = hands(session)
	if free.is_empty() or not body.can_be_freed():
		return Goal.new(Step.CAPTIVE, text.objective_line(&"caught_aboard", locale))
	return Goal.new(Step.CAPTIVE, text.objective_line(&"caught", locale) % session.player_name(free[0]))


## uno-se-apura: the goal of everybody free while the guard holds a friend ashore, or null: the first of them by
## peer id, so the row does not change as anybody walks.
static func free_friend(session: CoopSession, peer: int, text: HudText, locale: String) -> Goal:
	if not hands(session).has(peer):
		return null
	var peers: Array[int] = session.peer_ids()
	peers.sort()
	for other: int in peers:
		var friend := session.body(other)
		if friend != null and friend.can_be_freed() and not friend.meters.dead and not session.is_dropped(other):
			var goal := Goal.new(Step.FREE, text.objective_line(&"free", locale) % session.player_name(other))
			goal.friend = friend
			return goal
	return null


## al-caido-lo-suyo: at sea nobody drinks: whoever is on their feet out there reads that a friend is down, how long
## they have and what to land with. Null with nobody down off the island, for whoever is dead themself, and where the
## crossing ends the run.
static func raise_on_landing(session: CoopSession, peer: int, text: HudText, locale: String) -> Goal:
	var own := session.body(peer)
	if own == null or own.meters.dead or own.captive or ComeBack.ends_here(session):
		return null
	var worst: PlayerBody = null
	var named: int = 0
	for other: int in session.peer_ids():
		var friend := session.body(other)
		if other == peer or not session.off_island(other) or friend.captive or friend.taken or friend.meters.dead or not friend.meters.downed or session.is_dropped(other):
			continue
		if worst == null or friend.meters.downed_time_left_s < worst.meters.downed_time_left_s:
			worst = friend
			named = other
	if worst == null:
		return null
	return Goal.new(Step.RAISE, text.objective_line(&"raise_sea", locale) % [session.player_name(named), ceili(maxf(worst.meters.downed_time_left_s, 0.0))])


## al-caido-lo-suyo: what whoever died reads of the friend they watch, or null: that they are on the ground, or that the
## sea is what is left. With their friend about the raft's errands they read of those, as the party's news and never as
## an order (`HudText.for_watcher`).
static func watching(session: CoopSession, text: HudText, locale: String) -> Goal:
	if not is_instance_valid(session.watched) or session.watched.captive:
		return null
	var other: int = session.peer_of(session.watched)
	var meters: SurvivalMeters = session.watched.meters
	if (meters.downed or meters.last_stand) and not meters.dead:
		return Goal.new(Step.WATCHED, text.objective_line(&"watched_down", locale) % [session.player_name(other), ceili(maxf(meters.downed_time_left_s, 0.0))])
	return Goal.new(Step.AT_SEA, text.objective_line(&"at_sea", locale)) if session.has_left(other) else null


## de-a-dos: the goal of whoever goes to a friend on the ground, or null: with nobody down, or when others go.
## Whoever has the least time left comes first, and each gets a friend of their own while there are enough on
## their feet: somebody with a drink before somebody without; of those with one the nearest, of those without
## by their place at the raft. While a hurricane blows, a friend who lies out in it is passed over and takes nobody's
## cup. The row is where a new player reads that a drink is what stands a friend up. lo-que-se-dice-y-lo-que-hay: on the
## journey's last island there is none to look for, and it says so.
static func raise(session: CoopSession, peer: int, text: HudText, locale: String) -> Goal:
	var free: Array[int] = hands(session)
	if not free.has(peer):
		return null
	var fallen_ones: Array[int] = []
	var storm: HurricaneKeeper = HurricaneKeeper.of(session)
	var blows: bool = storm != null and storm.is_blowing() and session.terrain != null
	for other: int in session.peer_ids():
		var friend := session.body(other)
		if friend != null and not friend.captive and not friend.meters.dead and friend.meters.downed and not session.off_island(other):
			if not blows or session.terrain.is_sheltered(friend.cell()):
				fallen_ones.append(other)
	fallen_ones.sort_custom(func(one: int, two: int) -> bool:
		var one_s: float = session.body(one).meters.downed_time_left_s
		var two_s: float = session.body(two).meters.downed_time_left_s
		return one_s < two_s or (one_s == two_s and one < two))
	for other: int in fallen_ones:
		if free.is_empty():
			return null
		var friend := session.body(other)
		var goes: int = free[0]
		for hand: int in free:
			if _goes_before(session, hand, goes, friend):
				goes = hand
		if goes == peer:
			var cup: bool = UsePlan.friend_cup_slot(session.body(peer), friend) >= 0
			var key: StringName = &"raise"
			if not cup:
				key = &"raise_none" if Journey.is_last(ConditionCheck.journey_index_of(session.body(peer))) else &"raise_dry"
			var goal := Goal.new(Step.RAISE, text.objective_line(key, locale) % [session.player_name(other), ceili(maxf(friend.meters.downed_time_left_s, 0.0))])
			goal.friend = friend
			goal.has_cup = cup
			return goal
		free.erase(goes)
	return null


# Whether `one` goes to `friend` before `other`: whoever has the drink; of two who have it the nearer; of two who
# have not, by their place at the raft, so nobody's row changes as they walk off to look for water.
static func _goes_before(session: CoopSession, one: int, other: int, friend: PlayerBody) -> bool:
	var has: bool = UsePlan.friend_cup_slot(session.body(one), friend) >= 0
	if has != (UsePlan.friend_cup_slot(session.body(other), friend) >= 0):
		return has
	if not has:
		return seat_of(session, one) < seat_of(session, other)
	var spot: Vector2 = friend.global_position
	return session.body(one).global_position.distance_squared_to(spot) < session.body(other).global_position.distance_squared_to(spot)


# la-cama-de-verdad: whether `help`, a friend to raise, comes before what the hurricane asks: any friend while it is
# only announced; while it blows, one who lies under cover, with the drink already in the bag. Nobody is sent
# out for water then, nor to a friend who lies in the open; from one shelter to another they may have to cross the wind.
static func _help_first(session: CoopSession, help: Goal, hurricane: HurricaneKeeper) -> bool:
	if help == null or hurricane.is_warned():
		return help != null
	return help.has_cup and session.terrain != null and session.terrain.is_sheltered(help.friend.cell())


## The goal of `peer`'s player in `session`, on the island `layout` (null: no launch line), in `locale`.
## Without `other_ways` only the raft counts (the libreta's raft line).
static func from(session: CoopSession, peer: int, layout: IslandLayoutData, text: HudText, locale: String, other_ways: bool = true) -> Goal:
	if session == null or not is_instance_valid(session):
		return Goal.new()
	var down: Goal = fallen(session, peer, text, locale)
	if down != null:
		return down
	var held: Goal = caught(session, peer, text, locale)
	if held != null:
		return held
	# desde-la-otra-orilla: across already, or rowed away, nothing of the island or of the sea is theirs to do.
	var own := session.body(peer)
	if own != null and own.left_island and not own.meters.dead:
		var ahead: String = RouteStay.waiting_line(session, peer)
		return Goal.new() if ahead.is_empty() else Goal.new(Step.AHEAD, ahead)
	# al-caido-lo-suyo: whoever died has no errand of their own, and wherever they fell, the row is about the friend they
	# watch: nothing with nobody to watch, across already or gone.
	var looks_on: bool = own != null and own.meters.dead
	if looks_on:
		text = text.for_watcher()
		var seen: Goal = watching(session, text, locale) if is_instance_valid(session.watched) else Goal.new()
		if seen != null:
			return seen
	elif session.has_left(peer):
		var thirsty: Goal = raise_on_landing(session, peer, text, locale)
		return thirsty if thirsty != null else Goal.new(Step.AT_SEA, text.objective_line(&"at_sea", locale))
	var site := session.get_node_or_null(RAFT_SITE_NAME) as BuildSite
	var raft := session.get_node_or_null(RAFT_NAME) as Raft
	var hurricane: HurricaneKeeper = HurricaneKeeper.of(session)
	var help: Goal = raise(session, peer, text, locale) if other_ways else null
	if hurricane != null and hurricane.sea_closed() and not _help_first(session, help, hurricane):
		var storm: Goal = _in_storm(session, peer, hurricane, raft, text, locale)
		if storm != null:
			return storm
	if help != null:
		return help
	var rescue: Goal = free_friend(session, peer, text, locale) if other_ways else null
	if rescue != null:
		return rescue
	var closed: bool = hurricane != null and hurricane.sea_closed()
	var way: RouteSighting = other_way(session, site) if other_ways else null
	# A raft too worn to be let go is no way off yet; a boat that is ready is.
	if raft != null and way != null and way.ready_to_ride() and raft.max_integrity > 0.0 and IslandRoutes.too_loose(raft.integrity):
		return _by_way(way, session, peer, closed, text, locale)
	if raft != null and mend_first(session, peer, raft, layout):
		return Goal.new(Step.MEND, text.objective_line(&"mend", locale) % [ceili(raft.integrity), roundi(raft.max_integrity)])
	if raft != null or (site != null and site.built):
		if closed:
			return Goal.new(Step.STORM_WAIT, text.objective_line(&"storm_wait", locale))
		return launch(session, layout if not looks_on else null, text, locale)
	if way != null:
		return _by_way(way, session, peer, closed, text, locale)
	if site == null or site.recipe == null:
		return Goal.new()
	var goal: Goal = for_site(site, own.inventory if own != null and not looks_on else null, text, locale, mates_bags(session, peer), LOOKS_ON if looks_on else seat_of(session, peer))
	if goal.step == Step.AWAITED:
		goal.line = _awaited(session, peer, text, locale)
	return goal


# The others have the rest; de-a-dos: with one friend it is that friend, by name. Whoever looks on is no hand
# themself.
static func _awaited(session: CoopSession, peer: int, text: HudText, locale: String) -> String:
	var others: Array[int] = hands(session)
	others.erase(peer)
	if others.size() == 1:
		return text.objective_line(&"awaited_one", locale) % session.player_name(others[0])
	return text.objective_line(&"awaited", locale)


## sin-soga-pero-zarpa: whether mending `raft` comes before anything else for `peer`'s player. One too worn to
## be let go: always. One that may leave with a warning: also, except on an island that keeps a rope only for
## the first (`ChainData.loose_raft_kit`, the last bar) while nobody there has what a mend takes. "Mend the
## raft" stood there until the tide took the sand, over a raft that could leave.
## a-su-hora: the rope of a mend may be in it already: until that one is done the goal stays, for a launch would undo it.
static func mend_first(session: CoopSession, peer: int, raft: Raft, layout: IslandLayoutData) -> bool:
	if raft.max_integrity <= 0.0 or not IslandRoutes.loose(raft.integrity):
		return false
	if IslandRoutes.too_loose(raft.integrity) or not _bare_of_rope(layout) or _mend_in_hand(raft):
		return true
	var body := session.body(peer)
	if body != null and not body.meters.dead and (_holds_a_mend(body.inventory) or (body.crafter != null and body.crafter.recipe_for(CAULK) != null and _covers(body.inventory, CAULK))):
		return true
	return mates_bags(session, peer).any(_holds_a_mend)


# Whether a mend of `raft` is under way that has all it takes but, perhaps, the driftwood of the beach.
static func _mend_in_hand(raft: Raft) -> bool:
	var job: RaftJob = raft.job
	if job == null or job.recipe == null or job.recipe.output_kind != RecipeData.OutputKind.VESSEL_REPAIR or not job.missing_tags().is_empty():
		return false
	return job.missing_items().keys().all(func(id: StringName) -> bool: return id == DRIFTWOOD)


# Whether the island `layout` lays a rope only beside a raft too worn to leave.
static func _bare_of_rope(layout: IslandLayoutData) -> bool:
	var id: StringName = layout.get_meta(IslandLayoutWriter.CHAIN_META, &"") if layout != null else &""
	if id.is_empty() or not GameState.content.has_entry(&"chains", id):
		return false
	return not (GameState.content.get_entry(&"chains", id) as ChainData).loose_raft_kit.is_empty()


# Whether `bag` holds the rope of a mend, or the cloth that braids one. The driftwood lies on every beach.
static func _holds_a_mend(bag: Inventory) -> bool:
	return bag.count_id(ROPE) > 0 or _covers(bag, BRAID)


# Whether `bag` holds everything the recipe `id` takes.
static func _covers(bag: Inventory, id: StringName) -> bool:
	var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
	return recipe != null and recipe.inputs.keys().all(func(item: StringName) -> bool: return bag.count_id(item) >= recipe.inputs[item])


## la-otra-salida: the way off that takes the raft's place in the goal while the raft is not built, or null: a
## carrier someone has begun to free, feed or mend and that takes everybody alive on the island. One ready to
## leave comes before one half done, and one half done counts only while nothing is laid on `site` and the party
## does not carry its whole first stage.
static func other_way(session: CoopSession, site: BuildSite) -> RouteSighting:
	var routes := session.get_node_or_null(ROUTES_NAME) as IslandRoutes
	if routes == null:
		return null
	var half: RouteSighting = null
	for way: RouteSighting in routes.sightings.values():
		if not is_instance_valid(way) or way.route == null or not way.route.needs_care() or way.spurned or way.gone or not (way.freed or way.fed > 0):
			continue
		if way.route.capacity_mode == RouteData.CapacityMode.FIXED and _ashore(session) > way.route.capacity:
			continue
		if way.ready_to_ride():
			return way
		if half == null:
			half = way
	return null if half != null and _raft_begun(session, site) else half


# Whether the party is on the raft already: something laid on `site`, or its stage whole in the bags ashore.
static func _raft_begun(session: CoopSession, site: BuildSite) -> bool:
	return site != null and (site.progress() > 0.0 or not site.deposited.is_empty() or not site.tags_deposited.is_empty() or _stage_in_hand(session, site))


# Whether the bags ashore hold together all that the stage under way of `site` still takes.
static func _stage_in_hand(session: CoopSession, site: BuildSite) -> bool:
	if site.recipe == null:
		return false
	var bags: Array[Inventory] = mates_bags(session, 0)
	var missing: Dictionary[StringName, int] = site.stage_missing_items()
	return not missing.is_empty() and missing.keys().all(func(id: StringName) -> bool: return _in_bags(bags, id) >= missing[id])


# How many are alive on the island, whoever is on the ground or held by the guard included: each needs a seat.
static func _ashore(session: CoopSession) -> int:
	return session.peer_ids().filter(func(peer: int) -> bool: return CoopSession.is_alive(session.body(peer)) and not session.is_dropped(peer) and not session.off_island(peer)).size()


# The goal at `way`: leave in it (once the hurricane has passed, once the patrol cannot see it), go back to
# it with what it takes next, or find that. Its cell leads the arrow.
static func _by_way(way: RouteSighting, session: CoopSession, peer: int, sea_closed: bool, text: HudText, locale: String) -> Goal:
	var name: String = text.prompt_label(StringName("route_%s" % way.route.id), locale)
	var goal := Goal.new(Step.WAY_LEAVE, text.objective_line(&"way_leave", locale) % name)
	if way.ready_to_ride():
		if sea_closed:
			goal = Goal.new(Step.STORM_WAIT, text.objective_line(&"storm_wait", locale))
		elif way.route.seen_at_launch and LaunchSight.waits_for_dark(session, way.global_position):
			goal = Goal.new(Step.WAIT_DARK, text.objective_line(&"wait_dark", locale))
	else:
		var takes: Array[StringName] = way.route.care_items_at(way.fed)
		var step: Vector2i = way.route.care_step_progress(way.fed)
		var body := session.body(peer)
		var mine: int = 0
		var have: int = step.x
		for id: StringName in takes:
			mine += _own(body.inventory if body != null and not body.meters.dead else null, id)
			have += _in_bags(mates_bags(session, peer), id)
		have += mine
		if have >= step.y and mine == 0 and have > step.x:
			goal = Goal.new(Step.AWAITED, _awaited(session, peer, text, locale))
		elif have >= step.y or takes.is_empty():
			goal = Goal.new(Step.WAY_FIX, (text.objective_line(&"way_back", locale) % name).replace("pa' el ", "pa'l "))
		else:
			var things := PackedStringArray()
			for id: StringName in takes:
				things.append(_noun(id, locale).to_lower())
			goal = Goal.new(Step.WAY_FIX, text.objective_line(&"way_fix", locale) % [name.left(1).to_upper() + name.substr(1), have, step.y, (" or " if locale.begins_with("en") else " o ").join(things)])
	goal.cell = CreatureNav.cell_of(session.to_local(way.global_position))
	return goal


# What the hurricane asks of `peer`'s player now, or null while there is still time for the usual goals
# (or no player of theirs stands on the island).
static func _in_storm(session: CoopSession, peer: int, hurricane: HurricaneKeeper, raft: Raft, text: HudText, locale: String) -> Goal:
	var body := session.body(peer)
	if body == null or body.meters.dead or body.captive or session.off_island(peer):
		return null
	var left_s: float = hurricane.warned_left_s() if hurricane.is_warned() else 0.0
	if raft != null and not raft.tied and hurricane.ties_open() and left_s > hurricane.tuning.goal_tie_until_s:
		return Goal.new(Step.STORM_TIE, text.objective_line(&"storm_tie", locale))
	if left_s > hurricane.tuning.goal_roof_from_s or session.terrain == null:
		return null
	var here: Vector2i = body.cell()
	var roof: Vector2i = _roof_that_holds(session, hurricane, here)
	if roof == here:
		return Goal.new(Step.STORM_HOLD, text.objective_line(&"storm_hold", locale))
	if roof == TerrainQuery.NO_CELL:
		return Goal.new(Step.STORM_ROOF, text.objective_line(&"storm_pit", locale))
	var run := Goal.new(Step.STORM_ROOF, text.objective_line(&"storm_roof", locale) % text.line(VariantWatch.heading_key(roof - here), locale))
	run.cell = roof
	return run


# techo-que-tape, aunque-entre-el-mar: the nearest cover from `here` that lasts, or the nearest there is when none
# does. While there is time, a cover the surge will take is passed by. Once the storm blows any roof will do, since
# one with the sea on its floor still shelters; a pit or a house's back room under water shelters nobody.
static func _roof_that_holds(session: CoopSession, hurricane: HurricaneKeeper, here: Vector2i) -> Vector2i:
	var tide := TideKeeper.of(session)
	if tide == null:
		return session.terrain.nearest_shelter(here)
	var ground: TerrainQuery = session.terrain
	var blows: bool = hurricane.is_blowing()
	var lost := func(cell: Vector2i) -> bool: return _sea_spoils(tide, ground, blows, cell)
	var lasts: Vector2i = ground.nearest_shelter(here, lost)
	return lasts if lasts != TerrainQuery.NO_CELL else ground.nearest_shelter(here)


## aunque-entre-el-mar: whether the hurricane's surge will take the cover off `cell`, which the goal then leaves. The
## rest there is not refused while it is dry, but nothing offers it.
static func cover_goes(session: CoopSession, cell: Vector2i) -> bool:
	var tide := TideKeeper.of(session)
	var hurricane := HurricaneKeeper.of(session)
	return tide != null and session.terrain != null and _sea_spoils(tide, session.terrain, hurricane != null and hurricane.is_blowing(), cell)


static func _sea_spoils(tide: TideKeeper, ground: TerrainQuery, blows: bool, cell: Vector2i) -> bool:
	return tide.surge_takes(cell) and not (blows and ground.is_roofed(cell))


## entre-todos: what the teammates of `peer`'s player who could bring it carry: standing, connected and
## on this island. None for one player.
static func mates_bags(session: CoopSession, peer: int) -> Array[Inventory]:
	var bags: Array[Inventory] = []
	for other: int in hands(session):
		if other != peer:
			bags.append(session.body(other).inventory)
	return bags


## The players of `session` who can fetch and carry on this island, by peer id: standing, free and connected.
static func hands(session: CoopSession) -> Array[int]:
	var able: Array[int] = []
	for peer: int in session.peer_ids():
		var body := session.body(peer)
		if body != null and not body.meters.dead and not body.meters.downed and not body.captive \
				and not session.is_dropped(peer) and not session.off_island(peer):
			able.append(peer)
	return able


## cada-cual-lo-suyo: `peer`'s place among those hands, 0 for the first and for anybody alone. Every peer
## counts the same. de-a-dos: in the order the raft site was told as they landed (ErrandDeal),
## and by peer id for whoever is not in it.
static func seat_of(session: CoopSession, peer: int) -> int:
	var able: Array[int] = hands(session)
	var site := session.get_node_or_null(RAFT_SITE_NAME) as BuildSite
	if site == null or site.turns.is_empty():
		return maxi(able.find(peer), 0)
	var order: Array[int] = site.turns.filter(able.has)
	order.append_array(able.filter(func(other: int) -> bool: return not site.turns.has(other)))
	return maxi(order.find(peer), 0)


## The goal while the raft is built: wait for the dark while a patrol boat would see the launch,
## else the island's launch line or the default one.
static func launch(session: CoopSession, layout: IslandLayoutData, text: HudText, locale: String) -> Goal:
	if launch_waits(session):
		return Goal.new(Step.WAIT_DARK, text.objective_line(&"wait_dark", locale))
	var line: String = layout.launch_line(locale) if layout != null else ""
	if line.is_empty():
		line = text.objective_line(&"launch_default", locale)
	return Goal.new(Step.LAUNCH, line)


## The goal while `site` is not built, counting what it holds, what `inventory` carries and what the
## teammates' bags in `mates` do. cada-cual-lo-suyo: `seat` is the player's place in the party, so on a
## staged site each one is sent for something else.
static func for_site(site: BuildSite, inventory: Inventory, text: HudText, locale: String, mates: Array[Inventory] = [], seat: int = 0) -> Goal:
	var recipe: RecipeData = site.recipe
	if site.stage_count() > 0:
		return _for_stage(site, inventory, text, locale, mates, seat)
	for id: StringName in recipe.inputs:
		var need: int = recipe.inputs[id]
		var carried: int = _own(inventory, id) + _in_bags(mates, id)
		var have: int = mini(site.deposited.get(id, 0) + carried, need)
		if have < need:
			return Goal.new(Step.GATHER, text.objective_line(&"gather", locale) % [have, need, _noun(id, locale)])
	for tag: DataEnums.ItemTag in recipe.input_tags:
		var need: int = recipe.input_tags[tag]
		var carried: int = inventory.count_tag(tag) if inventory != null else 0
		for bag: Inventory in mates:
			carried += bag.count_tag(tag)
		var have: int = mini(site.tags_deposited.get(tag, 0) + carried, need)
		if have < need:
			return Goal.new(Step.GATHER, text.objective_line(&"gather", locale) % [have, need, text.tag_name(tag, locale).to_lower()])
	if not site.inputs_complete():
		return Goal.new(Step.DELIVER, text.objective_line(&"deliver", locale))
	return Goal.new(Step.WORK, text.objective_line(&"work", locale) % floori(site.progress() * 100.0 + 0.000001))


# primera-hora: a staged site's goal follows the stage being worked, as its prompt does: the first
# input in recipe order that stage (with the ones before it) still lacks, counted up to what it needs;
# all of it in hand, take it to the site; all of it in, work it (the whole build's percent).
# cada-cual-lo-suyo: only the first of the party follows it to the letter. The others look for what the
# rest of the build lacks, a different thing each, and so does the first with nothing to bring.
static func _for_stage(site: BuildSite, inventory: Inventory, text: HudText, locale: String, mates: Array[Inventory], seat: int) -> Goal:
	var missing: Dictionary[StringName, int] = site.stage_missing_items()
	var stage_short: StringName = &""
	for id: StringName in missing:
		if _own(inventory, id) + _in_bags(mates, id) < missing[id]:
			stage_short = id
			break
	if seat <= 0 and not stage_short.is_empty():
		var need: int = site.deposited.get(stage_short, 0) + missing[stage_short]
		return _gather(site, stage_short, need, inventory, mates, text, locale)
	var brings: bool = missing.keys().any(func(id: StringName) -> bool: return _own(inventory, id) > 0)
	if stage_short.is_empty() and not missing.is_empty() and (brings or mates.is_empty()):
		return Goal.new(Step.DELIVER, text.objective_line(&"deliver", locale))
	if seat != LOOKS_ON and not mates.is_empty() and (seat > 0 or not missing.is_empty()):
		var share: StringName = share_of(site, inventory, mates, seat)
		if not share.is_empty():
			return _gather(site, share, site.recipe.inputs[share], inventory, mates, text, locale)
	if not missing.is_empty():
		return Goal.new(Step.DELIVER if brings else Step.AWAITED, text.objective_line(&"deliver" if brings else &"awaited", locale))
	return Goal.new(Step.WORK, text.objective_line(&"work", locale) % floori(site.progress() * 100.0 + 0.000001))


static func _gather(site: BuildSite, id: StringName, need: int, inventory: Inventory, mates: Array[Inventory], text: HudText, locale: String) -> Goal:
	var have: int = mini(site.deposited.get(id, 0) + _own(inventory, id) + _in_bags(mates, id), need)
	var goal := Goal.new(Step.GATHER, text.objective_line(&"gather", locale) % [have, need, _noun(id, locale)])
	goal.thing = _noun(id, locale)
	return goal


## cada-cual-lo-suyo: what the player in place `seat` of the party looks for: of the inputs the whole build
## of `site` still lacks, counting every bag, their own place's in the order the stages ask for them, or the
## next one still short. Their place never changes as things are found, so nobody is sent back and forth.
## "" once nothing is short.
static func share_of(site: BuildSite, inventory: Inventory, mates: Array[Inventory], seat: int) -> StringName:
	var order: Array[StringName] = shares(site.recipe, seat + 1)
	for i: int in order.size():
		var id: StringName = order[(seat + i) % order.size()]
		if site.deposited.get(id, 0) + _own(inventory, id) + _in_bags(mates, id) < int(site.recipe.inputs[id]):
			return id
	return &""


## The inputs of `recipe`, one for each place in the party, `places` at least: each input once, in the
## order its stages ask for them, then again whichever has the most units for each player on it.
static func shares(recipe: RecipeData, places: int) -> Array[StringName]:
	var order: Array[StringName] = []
	for stage: BuildStageData in recipe.stages:
		for id: StringName in stage.inputs:
			if recipe.inputs.has(id) and not order.has(id):
				order.append(id)
	for id: StringName in recipe.inputs:
		if not order.has(id):
			order.append(id)
	while not order.is_empty() and order.size() < places:
		var most: StringName = order[0]
		for id: StringName in recipe.inputs:
			if float(recipe.inputs[id]) / order.count(id) > float(recipe.inputs[most]) / order.count(most):
				most = id
		order.append(most)
	return order


static func _own(inventory: Inventory, id: StringName) -> int:
	return inventory.count_id(id) if inventory != null else 0


static func _in_bags(bags: Array[Inventory], id: StringName) -> int:
	var total: int = 0
	for bag: Inventory in bags:
		total += bag.count_id(id)
	return total


## Whether the launch must wait for the dark: island-pressure's LaunchSight sees a launch from the
## raft now, and the boat that sees it has its searchlight off in this phase (by day the guard watches
## the whole sea). The objective and the launch prompt's warning read the same rule, so they never
## disagree; a searchlight on the raft at night is the prompt's warning alone, never "wait for the dark".
static func launch_waits(session: CoopSession) -> bool:
	return LaunchSight.waits_for_dark(session, launch_point(session))


## la-espera: whether the raft of `session`'s island is built and its launch must wait for the dark:
## the row reads WAIT_DARK then, and the RestKeeper lets the party wait lying down.
static func raft_waits(session: CoopSession) -> bool:
	return raft_built(session) and launch_waits(session)


## la-otra-salida: whether what the party would leave on now must wait for the dark: the raft, or another way off
## that is ready with no raft that can leave. The row reads WAIT_DARK then, and the RestKeeper lets the party wait.
static func leaving_waits(session: CoopSession) -> bool:
	var way: RouteSighting = ready_way(session)
	if way != null:
		return way.route.seen_at_launch and LaunchSight.waits_for_dark(session, way.global_position)
	return raft_waits(session)


## Whether there is something to leave on: the raft, or another way off that is ready.
static func can_leave(session: CoopSession) -> bool:
	return raft_built(session) or ready_way(session) != null


## Where the party leaves from: the way off that is ready, else the raft (`launch_point`).
static func leave_point(session: CoopSession) -> Vector2:
	var way: RouteSighting = ready_way(session)
	return way.global_position if way != null else launch_point(session)


## The way off that is ready to leave on while no raft can, or null.
static func ready_way(session: CoopSession) -> RouteSighting:
	if session == null or not is_instance_valid(session):
		return null
	var raft := session.get_node_or_null(RAFT_NAME) as Raft
	if raft_built(session) and (raft == null or raft.max_integrity <= 0.0 or not IslandRoutes.too_loose(raft.integrity)):
		return null
	var way: RouteSighting = other_way(session, session.get_node_or_null(RAFT_SITE_NAME) as BuildSite)
	return way if way != null and way.ready_to_ride() else null


## Whether the raft of `session`'s island is built.
static func raft_built(session: CoopSession) -> bool:
	if session == null or not is_instance_valid(session):
		return false
	var site := session.get_node_or_null(RAFT_SITE_NAME) as BuildSite
	return session.get_node_or_null(RAFT_NAME) is Raft or (site != null and site.built)


## Where the raft launches from: the built raft, else the level's site.
static func launch_point(session: CoopSession) -> Vector2:
	var raft := session.get_node_or_null(RAFT_NAME) as Node2D
	if raft != null:
		return raft.global_position
	var site := session.get_node_or_null(RAFT_SITE_NAME) as Node2D
	return site.global_position if site != null else Vector2.ZERO


## cada-cual-lo-suyo: what each teammate of `peer`'s player is sent for, by peer id, for the crew list: only
## those who can walk and have a thing to find.
static func errands(session: CoopSession, peer: int, text: HudText, locale: String) -> Dictionary[int, String]:
	var found: Dictionary[int, String] = {}
	for other: int in hands(session):
		var thing: String = from(session, other, null, text, locale).thing if other != peer else ""
		if not thing.is_empty():
			found[other] = thing
	return found


static func _noun(id: StringName, locale: String) -> String:
	var item := GameState.content.get_entry(&"items", id) as ItemData
	return item.count_name(locale) if item != null else ""
