class_name Objective
extends RefCounted
## hud-clarity, ui-shell "Objective row" and the requirements after it: the local player's current
## goal as one line. It reads only state every peer holds: the level's raft site or built raft by
## name (never another build site, nothing secret), the synced deposits and progress, the local
## body's synced inventory, whether the local player has left on a crossing, the climate and the
## patrol boats. Steps, in the order they are decided:
##   FALLEN     en-el-suelo: the local player lies on the ground: what gets them up, and the seconds left. With
##              a teammate standing "En el suelo: pide agua · 72 s"; with nobody to help and a cup of their
##              own "En el suelo: tómate algo · 9 s", without one "En el suelo y sin na' que tomar · 9 s"; at
##              sea, where nobody drinks, "Sin fuerzas: aguanta hasta tierra · 60 s".
##   AT_SEA     the local player left: "Aguanta hasta tierra".
##   STORM_*    lo-que-hace-el-jefe: the storm key's hurricane is warned or blowing. A built raft not tied:
##              "Amarra la balsa ya". Out in the open with the storm near or in: "Busca techo al norte".
##              Sheltered then: "Aguanta aquí a que pase". Before that the goals below go on, and a
##              raft ready to leave reads "Espera que pase el ciclón", for the sea is closed.
##   MEND       the raft is built and too worn to set out on (its launch is refused or warned):
##              "Remienda la balsa: 18/100" (primero-remienda).
##   WAIT_DARK  the raft is built and a patrol boat would see the launch: "Espera la noche pa' zarpar".
##   LAUNCH     the raft is built: the island's launch line, else "Zarpa pa'l norte".
##   GATHER     the first input, in recipe order, the site and the bag still lack: "Arma la balsa: 0/6 madera".
##              On a staged site, only what the stage being worked still needs (primera-hora), the
##              same items the site's prompt names: "Arma la balsa: 0/2 cámaras" before any wood.
##              entre-todos: what standing teammates on the island carry counts too, so two players
##              never fetch the same wood.
##              cada-cual-lo-suyo: on a staged site the first of the party reads what the stage lacks and
##              each of the others a different thing the rest of the build does.
##   DELIVER    everything is in hand: "Lleva to' pa' la balsa".
##   AWAITED    everything is in the teammates' hands, nothing in this player's: "Otros traen lo que falta".
##   WORK       everything is in: "Dale a la balsa: 40%".
##   WAY_FIX    la-otra-salida: no raft begun, and another way off already worked on (the stranded launch
##              bailed out, La Vieja cut loose): what it still takes, "La lancha: 1/4 clavos", or with that
##              in hand "Lleva to' pa' la lancha". Its cell leads the arrow.
##   WAY_LEAVE  no raft built, and such a way ready: "Vete en la lancha".
##   NONE       no raft site on this level: the row hides.

enum Step { NONE, AT_SEA, WAIT_DARK, LAUNCH, GATHER, DELIVER, WORK, AWAITED, MEND, STORM_TIE, STORM_ROOF, STORM_HOLD, STORM_WAIT, FALLEN, WAY_FIX, WAY_LEAVE }

const RAFT_SITE_NAME: NodePath = ^"RaftSite"
const RAFT_NAME: NodePath = ^"Raft"
const ROUTES_NAME: NodePath = ^"Routes"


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

	func _init(goal_step: Step = Step.NONE, goal_line: String = "") -> void:
		step = goal_step
		line = goal_line


## en-el-suelo: the goal of a player on the ground, or null for one on their feet, dead or a captive.
static func fallen(session: CoopSession, peer: int, text: HudText, locale: String) -> Goal:
	var body := session.body(peer)
	if body == null or body.captive or body.meters.dead or not (body.meters.downed or body.meters.last_stand):
		return null
	var key: StringName = &"fallen_wait"
	if session.has_left(peer):
		key = &"fallen_sea"
	elif UsePlan.may_stand_self(body, session):
		key = &"fallen_drink" if UsePlan.cup_slot(body) >= 0 else &"fallen_dry"
	return Goal.new(Step.FALLEN, text.objective_line(key, locale) % ceili(maxf(body.meters.downed_time_left_s, 0.0)))


## The goal of `peer`'s player in `session`, on the island `layout` (null: no launch line), in `locale`.
## Without `other_ways` only the raft counts (the libreta's raft line).
static func from(session: CoopSession, peer: int, layout: IslandLayoutData, text: HudText, locale: String, other_ways: bool = true) -> Goal:
	if session == null or not is_instance_valid(session):
		return Goal.new()
	var down: Goal = fallen(session, peer, text, locale)
	if down != null:
		return down
	if session.has_left(peer):
		return Goal.new(Step.AT_SEA, text.objective_line(&"at_sea", locale))
	var site := session.get_node_or_null(RAFT_SITE_NAME) as BuildSite
	var raft := session.get_node_or_null(RAFT_NAME) as Raft
	var hurricane: HurricaneKeeper = HurricaneKeeper.of(session)
	if hurricane != null and hurricane.sea_closed():
		var storm: Goal = _in_storm(session, peer, hurricane, raft, text, locale)
		if storm != null:
			return storm
	if raft != null and raft.max_integrity > 0.0 and IslandRoutes.loose(raft.integrity):
		return Goal.new(Step.MEND, text.objective_line(&"mend", locale) % [ceili(raft.integrity), roundi(raft.max_integrity)])
	if raft != null or (site != null and site.built):
		if hurricane != null and hurricane.sea_closed():
			return Goal.new(Step.STORM_WAIT, text.objective_line(&"storm_wait", locale))
		return launch(session, layout, text, locale)
	var way: RouteSighting = other_way(session, site) if other_ways else null
	if way != null:
		return _by_way(way, session, peer, hurricane != null and hurricane.sea_closed(), text, locale)
	if site == null or site.recipe == null:
		return Goal.new()
	var body := session.body(peer)
	return for_site(site, body.inventory if body != null else null, text, locale, mates_bags(session, peer), seat_of(session, peer))


## la-otra-salida: the way off that takes the raft's place in the goal while the raft is not built, or null: a
## carrier someone has begun to free, feed or mend and that takes every pair of hands on the island. One
## ready to leave comes before one half done, and one half done counts only while `site` holds nothing.
static func other_way(session: CoopSession, site: BuildSite) -> RouteSighting:
	var routes := session.get_node_or_null(ROUTES_NAME) as IslandRoutes
	if routes == null:
		return null
	var raft_begun: bool = site != null and (site.progress() > 0.0 or not site.deposited.is_empty() or not site.tags_deposited.is_empty())
	var half: RouteSighting = null
	for way: RouteSighting in routes.sightings.values():
		if not is_instance_valid(way) or way.route == null or not way.route.needs_care() or way.spurned or way.gone or not (way.freed or way.fed > 0):
			continue
		if way.route.capacity_mode == RouteData.CapacityMode.FIXED and hands(session).size() > way.route.capacity:
			continue
		if way.ready_to_ride():
			return way
		if half == null and not raft_begun:
			half = way
	return half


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
		var have: int = step.x
		for id: StringName in takes:
			have += _own(body.inventory if body != null else null, id) + _in_bags(mates_bags(session, peer), id)
		if have >= step.y or takes.is_empty():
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
	var roof: Vector2i = session.terrain.nearest_shelter(here)
	if roof == here:
		return Goal.new(Step.STORM_HOLD, text.objective_line(&"storm_hold", locale))
	if roof == TerrainQuery.NO_CELL:
		return Goal.new(Step.STORM_ROOF, text.objective_line(&"storm_pit", locale))
	var run := Goal.new(Step.STORM_ROOF, text.objective_line(&"storm_roof", locale) % text.line(VariantWatch.heading_key(roof - here), locale))
	run.cell = roof
	return run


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
## counts the same.
static func seat_of(session: CoopSession, peer: int) -> int:
	return maxi(hands(session).find(peer), 0)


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
	if seat == 0 and not stage_short.is_empty():
		var need: int = site.deposited.get(stage_short, 0) + missing[stage_short]
		return _gather(site, stage_short, need, inventory, mates, text, locale)
	var brings: bool = missing.keys().any(func(id: StringName) -> bool: return _own(inventory, id) > 0)
	if stage_short.is_empty() and not missing.is_empty() and (brings or mates.is_empty()):
		return Goal.new(Step.DELIVER, text.objective_line(&"deliver", locale))
	if not mates.is_empty() and (seat > 0 or not missing.is_empty()):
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
