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
##   DELIVER    everything is in hand: "Lleva to' pa' la balsa".
##   AWAITED    everything is in the teammates' hands, nothing in this player's: "Otros traen lo que falta".
##   WORK       everything is in: "Dale a la balsa: 40%".
##   NONE       no raft site on this level: the row hides.

enum Step { NONE, AT_SEA, WAIT_DARK, LAUNCH, GATHER, DELIVER, WORK, AWAITED, MEND, STORM_TIE, STORM_ROOF, STORM_HOLD, STORM_WAIT, FALLEN }

const RAFT_SITE_NAME: NodePath = ^"RaftSite"
const RAFT_NAME: NodePath = ^"Raft"


## A goal: its step and the line the row shows ("" for NONE).
class Goal:
	var step: Step = Step.NONE
	var line: String = ""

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
static func from(session: CoopSession, peer: int, layout: IslandLayoutData, text: HudText, locale: String) -> Goal:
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
	if site == null or site.recipe == null:
		return Goal.new()
	var body := session.body(peer)
	return for_site(site, body.inventory if body != null else null, text, locale, mates_bags(session, peer))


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
	return Goal.new(Step.STORM_ROOF, text.objective_line(&"storm_roof", locale) % text.line(VariantWatch.heading_key(roof - here), locale))


## entre-todos: what the teammates of `peer`'s player who could bring it carry: standing, connected and
## on this island. None for one player.
static func mates_bags(session: CoopSession, peer: int) -> Array[Inventory]:
	var bags: Array[Inventory] = []
	for other: int in session.peer_ids():
		var mate := session.body(other)
		if other == peer or mate == null or mate.meters.dead or mate.meters.downed or mate.captive \
				or session.is_dropped(other) or session.off_island(other):
			continue
		bags.append(mate.inventory)
	return bags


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
## teammates' bags in `mates` do.
static func for_site(site: BuildSite, inventory: Inventory, text: HudText, locale: String, mates: Array[Inventory] = []) -> Goal:
	var recipe: RecipeData = site.recipe
	if site.stage_count() > 0:
		return _for_stage(site, inventory, text, locale, mates)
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
static func _for_stage(site: BuildSite, inventory: Inventory, text: HudText, locale: String, mates: Array[Inventory]) -> Goal:
	var missing: Dictionary[StringName, int] = site.stage_missing_items()
	for id: StringName in missing:
		var need: int = site.deposited.get(id, 0) + missing[id]
		var carried: int = _own(inventory, id) + _in_bags(mates, id)
		var have: int = mini(site.deposited.get(id, 0) + carried, need)
		if have < need:
			return Goal.new(Step.GATHER, text.objective_line(&"gather", locale) % [have, need, _noun(id, locale)])
	if not missing.is_empty():
		var brings: bool = missing.keys().any(func(id: StringName) -> bool: return _own(inventory, id) > 0)
		if not brings and not mates.is_empty():
			return Goal.new(Step.AWAITED, text.objective_line(&"awaited", locale))
		return Goal.new(Step.DELIVER, text.objective_line(&"deliver", locale))
	return Goal.new(Step.WORK, text.objective_line(&"work", locale) % floori(site.progress() * 100.0 + 0.000001))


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


static func _noun(id: StringName, locale: String) -> String:
	var item := GameState.content.get_entry(&"items", id) as ItemData
	return item.count_name(locale) if item != null else ""
