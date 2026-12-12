class_name CompanionKeeper
extends NpcRole
## papo (npcs-dialogue "Companions"): the rescued balseros who join the party. A role of the run's
## NpcKeeper (`Npcs/Companions` on every peer), so its RPCs reach the same node. Host-authoritative:
## - Joining: the first talk with a standing NPC that has a companion block plays its `greet` and
##   `join` lines, and it joins the party: its standing figure goes on every peer and the host
##   spawns its CompanionBody beside the spot (the session's entity spawner).
## - On the island: each frame the host steps its meters (CompanionVitals: thirst, the flask,
##   health) and walks it after the nearest living player on the dry grid (CompanionFollow). A talk
##   with its body plays a line; a player holding something its flask takes pours one in instead.
##   Dead, it lies where it fell.
## - Statuses (dayana): an active status slows its walk and rules out the run, keeps it off a
##   swimmers' route while it must be carried, and a player holding one of its cure items cures it
##   through the talk point (one of each cure item taken, or nothing and a line about what is missing).
## - Fear (el-chino): a companion that fears fire is frightened while a lit fire burns within its fear
##   range at night; the host sets it each step, its body carries its fear aura and its badge says so.
## - The arm (yusnavy): a companion with a stone range throws a stone at the nearest creature on to
##   someone within it, and one with ROPE_THROW hauls a winded or chased swimmer ashore beside it
##   (CompanionThrow). A crossing it swims longer than its line hurts it (a status that turns its
##   skills off), and a status cured by a night's rest goes at the first dawn after a whole night
##   it spent ashore with the party.
## - The squad (tania): a companion that flees squads runs into the nearest water when a patrol's
##   squad rows in or stands ashore on its island, and stays there, losing health to the sharks,
##   until a player talks it back (it then stays out for the rest of that landing). It does not
##   board while it is in the water. A companion who reads the patrol's log answers a talk with
##   when the boat comes round (PatrolForecast), and one that finds texts lays the run's found pages
##   on more islands (`party_factor`).
## - Crossing: when a route starts, it boards if it stands within the route's boarding radius and
##   the vessel has room after the players (its seats count); otherwise it stays. Aboard, it has no
##   body and its meters wait (a-bordo: the crossing's CrossingCompanionsLook draws it seated on the
##   deck, or swimming beside the riders, on every peer from `aboard_with`); it lands with the next
##   island beside the first living rider of its route. If no rider of its route is alive by then,
##   it was lost at sea. Before a launch, `staying_names` tells the launch prompt who would stay.
## - Left behind: a route that takes the last living players off its island without it leaves it
##   behind (`companion_<id>_left_behind`); so does an island change or the landing.
## - The ending: `fates()` says, on every peer, what became of each one met (EndingRoleData's end
##   states), from the records the host sends (where it is, its riders, its fate).
## Works the same with exactly one player offline.

enum Where {
	## On the island the party is on, with a body (alive or dead).
	ISLAND,
	## On a crossing with the riders of `route_id`.
	ABOARD,
	## Gone from the party for good (left behind, lost at sea).
	GONE,
}

## The run flags (npcs-dialogue "Ending flags"): set when it joins, and when it is lost.
const ALIVE_FLAG: String = "companion_%s_alive"
const LEFT_FLAG: String = "companion_%s_left_behind"
## Dialogue states of the companion's own talk file.
const JOIN: StringName = &"join"
const PROMPT_FLASK: StringName = &"prompt_flask"
const FLASK_FILLED: StringName = &"flask_filled"
const FLASK_ITEM: String = "flask_%s"
const FLASK_FULL: StringName = &"flask_full"
const FLASK_EMPTY: StringName = &"flask_empty"
const CHAT: StringName = &"chat"
## dayana: the cure of a status (her ankle): the prompt while a player holds one of its items, the
## lines once it is cured, and the lines when the rest of the cure is missing.
const PROMPT_CURE: StringName = &"prompt_cure"
const CURED: StringName = &"cured"
const CURE_MISSING: StringName = &"cure_missing"
## el-chino: what a companion frightened by a fire at night says when talked to.
const FIRE_AFRAID: StringName = &"fire_afraid"
## yusnavy: what a companion says while a status waits for a night's rest (his arm), and the lines
## it calls out over its head when it throws a stone or its rope.
const REST_NEEDED: StringName = &"rest_needed"
const STONE_CALL: StringName = &"stone"
const ROPE_CALL: StringName = &"rope"
## tania: her talk while a boat patrols (soon: within FORECAST_SOON_S, or here; later), what she says
## when talked back out of the water, and what she calls out as she runs into it.
const FORECAST_SOON: StringName = &"forecast_soon"
const FORECAST_LATER: StringName = &"forecast_later"
const FORECAST_SOON_S: float = 45.0
const TALKED_BACK: StringName = &"talked_back"
const FLEE_CALL: StringName = &"flee"
## tania: how far (cells) she looks for water to run into.
const FLEE_SEARCH_CELLS: int = 24
## A sanity bound on a host message.
const MAX_RIDERS: int = 8
## Every keeper joins it, so a companion body finds its own (CompanionBody.keeper).
const GROUP: StringName = &"companion_keepers"


## One companion's record. The host holds all of it; a client holds `where`, `fate` and `riders`
## as the host sent them, and reads the meters from the body.
class Member extends RefCounted:
	var npc: NpcData
	var state: CompanionState
	## Flask units (0 to the block's flask_max).
	var flask: float = 0.0
	var where: Where = Where.ISLAND
	## EndingRoleData.NpcEndState once settled: DIED or LEFT_BEHIND; ANY while it travels.
	var fate: int = EndingRoleData.NpcEndState.ANY
	## The route it boarded and the peers that rode it.
	var route_id: StringName = &""
	var riders: Array[int] = []
	## Host: the body on this island, the walk, and the island load it stands on.
	var body: CompanionBody = null
	var follow: CompanionFollow = null
	var load_serial: int = -1
	## yusnavy, host: seconds before its next stone and its next rope; whether it has been ashore
	## with the party since the night began (a status cured by a night's rest goes at dawn); how
	## many calls it has made (they take turns).
	var stone_wait_s: float = 0.0
	var rope_wait_s: float = 0.0
	var night_ashore: bool = false
	var calls: int = 0
	## tania, host: talked back out of the water during this landing (cleared once no squad is
	## ashore), and where in the water it runs to.
	var calmed: bool = false
	var flee_to: Vector2 = Vector2.ZERO


## Every peer: NPC id -> record, for every companion that has joined this run.
var members: Dictionary[StringName, Member] = {}
## yusnavy, every peer: the id of the line a companion last called out over its head.
var last_call: StringName = &""
## Counts island loads on this peer (a body stands on the load it was spawned on).
var _loads: int = 0
## yusnavy, host: whether it was night at the last step (a night's rest is counted dawn to dawn).
var _was_night: bool = false


## The companion keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> CompanionKeeper:
	var keeper := NpcKeeper.of(of_session)
	return keeper.companions if keeper != null else null


func node_name() -> StringName:
	return &"Companions"


func _enter_tree() -> void:
	add_to_group(GROUP)


## Whether NPC `id` has joined the party this run.
func has_joined(id: StringName) -> bool:
	return members.has(id)


## What became of each companion met this run, on this peer: NPC id -> EndingRoleData.NpcEndState.
## DIED and LEFT_BEHIND as they happened; after the landing, ARRIVED for one aboard the last
## crossing with a living rider (DIED if none lives) and LEFT_BEHIND for one still on the island;
## ANY for one still with a party that has not landed.
func fates() -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	var landed: bool = keeper != null and keeper.travel != null and keeper.travel.landed
	for id: StringName in members:
		var member: Member = members[id]
		var fate: int = member.fate
		if fate == EndingRoleData.NpcEndState.ANY and not _alive(member):
			fate = EndingRoleData.NpcEndState.DIED
		elif fate == EndingRoleData.NpcEndState.ANY and landed:
			if member.where == Where.ABOARD:
				fate = EndingRoleData.NpcEndState.ARRIVED if _a_rider_lives(member) else EndingRoleData.NpcEndState.DIED
			else:
				fate = EndingRoleData.NpcEndState.LEFT_BEHIND
		found[id] = fate
	return found


## The body of companion `id` on this island on this peer, or null.
func body_of(id: StringName) -> CompanionBody:
	var run_session := session() if keeper != null else null
	if run_session == null:
		return null
	for node: Node in run_session.get_tree().get_nodes_in_group(CompanionState.GROUP):
		var body := node as CompanionBody
		if body != null and body.npc_id == id and not body.is_queued_for_deletion() and CoopSession.of(body) == run_session:
			return body
	return null


## a-bordo, every peer: the companions aboard a crossing whose riders include any of `peers`, in the
## order they joined (ABOARD and still travelling, as the host sent it).
func aboard_with(peers: Array[int]) -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ABOARD or member.fate != EndingRoleData.NpcEndState.ANY:
			continue
		for peer: int in member.riders:
			if peers.has(peer):
				found.append(id)
				break
	return found


## a-bordo, every peer: the companions a launch of `route` from `anchor` with `rider_count` players
## would leave on the island, in the order they joined, by the boarding rule of `board`: each living
## one with a body on this island that stands beyond the boarding radius, or that the vessel will not
## take after the players and the companions before it.
func staying(route: RouteData, anchor: Vector2, rider_count: int) -> Array[StringName]:
	var found: Array[StringName] = []
	if route == null:
		return found
	var taken: int = rider_count
	var radius_px: float = route.board_radius_tiles * PlayerBody.TILE_SIZE
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ISLAND or member.fate != EndingRoleData.NpcEndState.ANY or member.npc == null:
			continue
		var body := body_of(id)
		if body == null or not body.alive:
			continue
		var block: CompanionData = member.npc.companion
		if body.global_position.distance_to(anchor) > radius_px or not may_ride(block, route, taken, CompanionState.of_node(body)):
			found.append(id)
			continue
		taken += block.seats
	return found


## a-bordo: the names of `staying`'s companions in `locale` (the launch prompt's line; the prompt
## finds this keeper by its group, so the HUD loads nothing of the run's keepers).
func staying_names(route: RouteData, anchor: Vector2, rider_count: int, locale: String) -> PackedStringArray:
	var names := PackedStringArray()
	for id: StringName in staying(route, anchor, rider_count):
		names.append(members[id].npc.get_display_name(locale))
	return names


# --- the role --------------------------------------------------------------------------------------

## Host: a talk with a standing NPC that can join: its greeting and its joining lines, and it joins.
func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	if npc_talk == null or npc_talk.npc.companion == null or has_joined(id):
		return {}
	var key: int = player.get_instance_id()
	var first: bool = npc_talk.mark_met(key)
	var lines: Array[StringName] = []
	if first:
		lines.append_array(npc_talk.state_lines(NpcTalk.GREET, key))
	lines.append_array(npc_talk.state_lines(JOIN, key))
	var standing := keeper.body_of(id)
	var at: Vector2 = standing.position if standing != null else player.global_position
	# After the talk is answered: the standing figure is freed, and it is the one being talked to.
	_join.call_deferred(id, at)
	return {"lines": lines, "first": first, "paid": false}


## Host: a joined companion never stands again as a figure to talk to.
func is_gone(id: StringName, _index: int) -> bool:
	return has_joined(id)


## Every peer: the island is loaded. The host lands the companions that crossed and leaves behind
## the ones whose island is gone.
func island_ready() -> void:
	_loads += 1
	if not is_host():
		return
	for id: StringName in members:
		var member: Member = members[id]
		if member.fate != EndingRoleData.NpcEndState.ANY:
			continue
		if member.where == Where.ABOARD:
			_land(member)
		elif member.where == Where.ISLAND and member.load_serial != _loads and _alive(member):
			_leave_behind(member)


## Host: a joiner hears every companion's record.
func tell_joiner(peer_id: int) -> void:
	for id: StringName in members:
		var member: Member = members[id]
		receive_member.rpc_id(peer_id, String(id), member.where, member.fate, PackedInt32Array(member.riders))


## The prompt over `body` for `by`: pour into the flask while `by` holds something it takes and it
## is not full; otherwise talk.
func prompt_for(body: CompanionBody, by: PlayerBody, locale: String) -> String:
	var npc_talk := keeper.talk_of(body.npc_id)
	if npc_talk == null:
		return body.data.get_display_name(locale)
	if _cure_in_hand(body, by) != null:
		var cure: String = npc_talk.form_text(PROMPT_CURE, locale)
		if not cure.is_empty():
			return cure
	if _fill_in_hand(body, by) > 0.0:
		var form: String = npc_talk.form_text(PROMPT_FLASK, locale)
		if not form.is_empty():
			return form
	return npc_talk.prompt_text(locale)


## Host: `by` completed the hold on `body`'s talk point.
func used(body: CompanionBody, by: PlayerBody) -> void:
	if not is_host() or not can_act(by) or not body.alive:
		return
	var member: Member = members.get(body.npc_id)
	var npc_talk := keeper.talk_of(body.npc_id)
	if member == null or npc_talk == null:
		return
	var key: int = by.get_instance_id()
	var block: CompanionData = member.npc.companion
	var item := held_item(by)
	var fill: float = CompanionVitals.fill_of(block, item.id) if item != null else 0.0
	var lines: Array[StringName] = []
	var status: CompanionStatusData = CompanionVitals.status_cured_by(member.state, block, item.id) if item != null else null
	if member.state.fled:
		# tania: talked back out of the water; she stays out for the rest of this landing.
		member.state.fled = false
		member.calmed = true
		body.show_state(member.state)
		lines = npc_talk.state_lines(TALKED_BACK, key)
	elif status != null:
		lines = npc_talk.state_lines(CURED if _cure(member, status, by) else CURE_MISSING, key)
	elif fill > 0.0 and member.flask < block.flask_max and by.inventory.remove_id(item.id, 1):
		member.flask = minf(member.flask + fill, block.flask_max)
		member.state.flask = member.flask / block.flask_max
		body.show_state(member.state)
		lines = npc_talk.state_lines(StringName(FLASK_ITEM % item.id), key)
		if lines.is_empty():
			lines = npc_talk.state_lines(FLASK_FILLED, key)
	elif fill > 0.0:
		lines = npc_talk.state_lines(FLASK_FULL, key)
	elif CompanionVitals.resting(member.state, block):
		lines = npc_talk.state_lines(REST_NEEDED, key)
	elif member.state.afraid:
		lines = npc_talk.state_lines(FIRE_AFRAID, key)
	elif member.state.flask_empty():
		lines = npc_talk.state_lines(FLASK_EMPTY, key)
	if lines.is_empty() and block.abilities.has(CompanionData.Ability.PREDICT_PATROL_LOOP):
		# tania: she reads the patrol's log: when the boat comes round.
		var seconds: float = PatrolForecast.next_pass_s(PatrolForecast.boats_of(body))
		if seconds >= 0.0:
			lines = npc_talk.state_lines(FORECAST_SOON if seconds <= FORECAST_SOON_S else FORECAST_LATER, key)
	if lines.is_empty():
		lines = npc_talk.state_lines(CHAT, key)
	keeper.say_to(by, body.npc_id, lines, npc_talk.mark_met(key))


## Host, as `route` starts from `anchor` with `riders` (IslandRoutes.start_for): every companion
## standing within the boarding radius boards if it may ride that vessel and the vessel has room
## after the players; one left on an island the riders were the last to leave is left behind.
func board(route: RouteData, anchor: Vector2, riders: Array[PlayerBody]) -> void:
	if route == null or not is_host():
		return
	var peers: Array[int] = []
	for rider: PlayerBody in riders:
		peers.append(session().peer_of(rider))
	var taken: int = riders.size()
	var radius_px: float = route.board_radius_tiles * PlayerBody.TILE_SIZE
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ISLAND or not _alive(member) or not is_instance_valid(member.body):
			continue
		var block: CompanionData = member.npc.companion
		if member.body.global_position.distance_to(anchor) > radius_px or not may_ride(block, route, taken, member.state):
			continue
		taken += block.seats
		member.where = Where.ABOARD
		member.night_ashore = false
		member.route_id = route.id
		member.riders = peers.duplicate()
		_free_body(member)
		_tell(member)
	if _nobody_stays(riders):
		for id: StringName in members:
			var member: Member = members[id]
			if member.where == Where.ISLAND and member.fate == EndingRoleData.NpcEndState.ANY and _alive(member):
				_leave_behind(member)


## Whether a companion of `block` may ride `route` with `taken` seats already taken: a vessel it is
## allowed on (any, when its list is empty), room for its seats on a FIXED route, and a swimmers'
## route only if it can swim and, in `state`, no status has it carried (dayana's broken ankle: she
## needs a seat, and nobody carries her through the water).
static func may_ride(block: CompanionData, route: RouteData, taken: int, state: CompanionState = null) -> bool:
	if block == null or route == null:
		return false
	# tania: in the water, hiding from a squad, it boards nothing.
	if state != null and state.fled:
		return false
	if not block.allowed_vessels.is_empty() and not block.allowed_vessels.has(route.vessel):
		return false
	match route.capacity_mode:
		RouteData.CapacityMode.FIXED:
			return taken + block.seats <= route.capacity
		RouteData.CapacityMode.PER_SWIMMER:
			return block.can_swim and not CompanionVitals.carried(state, block)
	return true


# --- the host's step -------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not is_host():
		return
	var night: bool = _is_night()
	if night != _was_night:
		_night_turned(night)
	_was_night = night
	if members.is_empty():
		return
	var squad: bool = _squad_landed()
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ISLAND or not is_instance_valid(member.body) or member.body.is_queued_for_deletion():
			continue
		if not member.state.alive:
			continue
		var block: CompanionData = member.npc.companion
		member.flask = CompanionVitals.step(member.state, member.flask, block, delta)
		# el-chino: a lit fire near him at night frightens him (his aura sinks the party's Ánimo).
		if block.fire_fear_tiles > 0.0:
			member.state.afraid = member.state.alive and CompanionVitals.frightened(block, member.body.global_position, _is_night(), _fires(member.body))
		var fleeing: bool = block.flees_squads and _flee_step(member, squad, delta)
		member.body.show_state(member.state)
		if not member.state.alive:
			_died(member)
			continue
		if fleeing:
			continue
		_walk(member, delta)
		_use_arm(member, delta)


# tania: a companion that flees squads runs for the water while a squad lands (unless talked back
# this landing) and waits there, losing health each second it is in the water. True while it is
# fled (the walk after the party waits).
func _flee_step(member: Member, squad: bool, delta: float) -> bool:
	if not squad:
		member.calmed = false
	var state: CompanionState = member.state
	var body: CompanionBody = member.body
	if not state.fled:
		if not squad or member.calmed:
			return false
		var cell: Vector2i = _water_near(body.global_position)
		if cell == NpcPlacement.NO_CELL:
			return false
		state.fled = true
		member.flee_to = IslandLayout.cell_center(cell)
		_call(member, FLEE_CALL)
	var from: Vector2 = body.global_position
	body.global_position = from.move_toward(member.flee_to, MovementModel.RUN_SPEED * PlayerBody.TILE_SIZE * delta)
	if absf(body.global_position.x - from.x) > 0.01:
		body.facing_left = body.global_position.x < from.x
	var built: IslandLayout = keeper.travel.island.built if keeper.travel.island != null else null
	if built != null and TerrainQuery.is_water(built.terrain.terrain_at(CreatureNav.cell_of(body.global_position))):
		state.health = maxf(state.health - member.npc.companion.water_health_per_s * delta, 0.0)
		if state.health <= 0.0:
			state.alive = false
	return true


# tania: the water cell nearest `at` (shallows first, where a player can wade to her and she can
# walk back), within FLEE_SEARCH_CELLS; NO_CELL with none.
func _water_near(at: Vector2) -> Vector2i:
	var built: IslandLayout = keeper.travel.island.built if keeper.travel.island != null else null
	if built == null:
		return NpcPlacement.NO_CELL
	var from: Vector2i = CreatureNav.cell_of(at)
	var best: Vector2i = NpcPlacement.NO_CELL
	var best_score: int = -1
	for dy: int in range(-FLEE_SEARCH_CELLS, FLEE_SEARCH_CELLS + 1):
		for dx: int in range(-FLEE_SEARCH_CELLS, FLEE_SEARCH_CELLS + 1):
			var cell := from + Vector2i(dx, dy)
			var ground: DataEnums.Terrain = built.terrain.terrain_at(cell)
			if not TerrainQuery.is_water(ground):
				continue
			# Deep water only when no shallows are near: the distance counts double.
			var score: int = (dx * dx + dy * dy) * (1 if ground == DataEnums.Terrain.SHALLOWS else 4)
			if best_score < 0 or score < best_score:
				best = cell
				best_score = score
	return best


# tania: whether a patrol's squad is rowing in or ashore on this peer's island.
func _squad_landed() -> bool:
	for node: Node in _creatures():
		var creature := node as Creature
		if creature == null or creature.data == null or creature.data.patrol == null:
			continue
		if creature.squad_state == PatrolRoute.Squad.ROWING_IN or creature.squad_state == PatrolRoute.Squad.ASHORE:
			return true
	return false


## tania, host: the best `stat` factor (MULTIPLY) of the living companions still with the party
## whose skills work (1 with none): her TEXT_FIND_RATE for the run's found pages.
func party_factor(stat: int) -> float:
	var best: float = 1.0
	for id: StringName in members:
		var member: Member = members[id]
		if member.npc == null or member.where == Where.GONE or member.fate != EndingRoleData.NpcEndState.ANY or not _alive(member):
			continue
		if not CompanionVitals.skills_on(member.state, member.npc.companion):
			continue
		best = maxf(best, CompanionVitals.stat_factor(member.npc.companion, stat))
	return best


# yusnavy: a stone at the nearest creature on to someone, and the rope to a swimmer in trouble,
# each on its own wait, while its skills work.
func _use_arm(member: Member, delta: float) -> void:
	var block: CompanionData = member.npc.companion
	member.stone_wait_s = maxf(member.stone_wait_s - delta, 0.0)
	member.rope_wait_s = maxf(member.rope_wait_s - delta, 0.0)
	if not CompanionVitals.skills_on(member.state, block):
		return
	var at: Vector2 = member.body.global_position
	if block.stone_range_tiles > 0.0 and member.stone_wait_s <= 0.0:
		var target: Creature = CompanionThrow.stone_target(block, at, _creatures())
		if target != null:
			member.stone_wait_s = maxf(block.stone_period_s, 0.1)
			member.body.facing_left = target.global_position.x < at.x
			target.struck(CompanionThrow.stone_damage(block), member.body)
			_call(member, STONE_CALL)
	if member.rope_wait_s <= 0.0 and block.abilities.has(CompanionData.Ability.ROPE_THROW):
		var swimmer: PlayerBody = CompanionThrow.rope_target(block, at, _players(), _chased())
		if swimmer != null and _haul(member, swimmer):
			member.rope_wait_s = maxf(block.rope_cooldown_s, 0.1)
			_call(member, ROPE_CALL)


# yusnavy: `swimmer` is hauled ashore on the free dry cell nearest the companion (false when the
# island has none), out of breath no more.
func _haul(member: Member, swimmer: PlayerBody) -> bool:
	if keeper.travel.island == null:
		return false
	var cell: Vector2i = NpcPlacement.cell_for(keeper.travel.island.built, CreatureNav.cell_of(member.body.global_position))
	if cell == NpcPlacement.NO_CELL:
		return false
	swimmer.global_position = IslandLayout.cell_center(cell)
	swimmer.velocity = Vector2.ZERO
	swimmer.model.reset()
	swimmer.winded = false
	return true


# yusnavy, host: the night began (every companion ashore now starts its night's rest) or ended (one
# that spent the whole night ashore is rested: its statuses cured by a night's rest go).
func _night_turned(night: bool) -> void:
	for id: StringName in members:
		var member: Member = members[id]
		var ashore: bool = member.where == Where.ISLAND and is_instance_valid(member.body) and member.state != null and member.state.alive
		if night:
			member.night_ashore = ashore
			continue
		if member.night_ashore and ashore and CompanionVitals.rest_cures(member.state, member.npc.companion):
			member.body.show_state(member.state)
		member.night_ashore = false


# The creatures of this peer's world (the session's creature group), for a companion's stones.
func _creatures() -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		if node.multiplayer == multiplayer and not node.is_queued_for_deletion():
			found.append(node)
	return found


# The players a creature of this peer's world chases now.
func _chased() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for node: Node in _creatures():
		var creature := node as Creature
		if creature != null and creature.brain != null and is_instance_valid(creature.brain.chase_target) and not found.has(creature.brain.chase_target):
			found.append(creature.brain.chase_target)
	return found


# Every peer sees companion `member` call out the next line of its dialogue state `state`.
func _call(member: Member, state: StringName) -> void:
	member.calls += 1
	call_out.rpc(String(member.npc.id), String(state), member.calls - 1)


func _walk(member: Member, delta: float) -> void:
	var body: CompanionBody = member.body
	var leader: PlayerBody = CompanionFollow.leader(body.global_position, _players())
	if leader == null:
		return
	if member.follow == null:
		member.follow = CompanionFollow.for_island(keeper.travel.island.built if keeper.travel.island != null else null)
	var block: CompanionData = member.npc.companion
	# dayana: an active status (her ankle) slows the walk and rules out the run.
	var factor: float = CompanionVitals.walk_factor(member.state, block)
	var walk: float = MovementModel.WALK_SPEED * factor
	var run: float = MovementModel.RUN_SPEED * factor if CompanionVitals.can_run(member.state, block) else walk
	var from: Vector2 = body.global_position
	var to: Vector2 = member.follow.step(from, leader.global_position, walk, run, delta)
	if to != from:
		body.global_position = to
		if absf(to.x - from.x) > 0.01:
			body.facing_left = to.x < from.x


func _is_night() -> bool:
	var run_session := session()
	return run_session.climate != null and run_session.climate.phase == DataEnums.DayPhase.NIGHT


# The lit fires of `body`'s peer (the lit fires group), by position.
func _fires(body: CompanionBody) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and fire.multiplayer == body.multiplayer and not fire.is_queued_for_deletion():
			found.append(fire.global_position)
	return found


func _players() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if player != null:
			found.append(player)
	return found


# --- joining, landing, losing (host) ---------------------------------------------------------------

func _join(id: StringName, at: Vector2) -> void:
	if has_joined(id) or not is_host():
		return
	var npc_talk := keeper.talk_of(id)
	if npc_talk == null or npc_talk.npc.companion == null:
		return
	var member := Member.new()
	member.npc = npc_talk.npc
	member.state = CompanionState.starting(member.npc)
	member.flask = member.npc.companion.flask_max
	members[id] = member
	session().run_record.set_flag(StringName(ALIVE_FLAG % id))
	if not session().multiplayer.get_peers().is_empty():
		joined_party.rpc(String(id))
	keeper.withdraw(id)
	_spawn(member, at)


func _spawn(member: Member, at: Vector2) -> void:
	member.where = Where.ISLAND
	member.load_serial = _loads
	member.follow = null
	member.night_ashore = false
	member.body = session().spawn_companion(member.npc.id, at)
	if member.body != null:
		member.body.show_state(member.state)
	_tell(member)


# Lands an aboard companion beside the first living rider of its route, or loses it at sea.
func _land(member: Member) -> void:
	var rider: PlayerBody = null
	for peer_id: int in member.riders:
		var player := session().body(peer_id)
		if player != null and not player.meters.dead:
			rider = player
			break
	if rider == null:
		member.state.alive = false
		member.where = Where.GONE
		member.fate = EndingRoleData.NpcEndState.DIED
		session().run_record.clear_flag(StringName(ALIVE_FLAG % member.npc.id))
		_tell(member)
		return
	# yusnavy: a long swim hurts its arm.
	var block: CompanionData = member.npc.companion
	var route := GameState.content.get_entry(&"routes", member.route_id) as RouteData
	if CompanionThrow.hurts(block, route, CrossingTuning.standard().scroll_tiles_per_s) and not member.state.statuses.has(block.swim_injury_status_id):
		member.state.statuses.append(block.swim_injury_status_id)
	var at: Vector2 = rider.global_position
	if keeper.travel.island != null:
		var cell: Vector2i = NpcPlacement.cell_for(keeper.travel.island.built, CreatureNav.cell_of(rider.global_position))
		if cell != NpcPlacement.NO_CELL:
			at = IslandLayout.cell_center(cell)
	_spawn(member, at)


func _leave_behind(member: Member) -> void:
	member.where = Where.GONE
	member.fate = EndingRoleData.NpcEndState.LEFT_BEHIND
	session().run_record.set_flag(StringName(LEFT_FLAG % member.npc.id))
	session().run_record.clear_flag(StringName(ALIVE_FLAG % member.npc.id))
	_tell(member)


func _died(member: Member) -> void:
	member.fate = EndingRoleData.NpcEndState.DIED
	session().run_record.clear_flag(StringName(ALIVE_FLAG % member.npc.id))
	_tell(member)


func _free_body(member: Member) -> void:
	if is_instance_valid(member.body):
		member.body.queue_free()
	member.body = null
	member.follow = null


# True when no living player stays on the island once `riders` leave it.
func _nobody_stays(riders: Array[PlayerBody]) -> bool:
	for player: PlayerBody in _players():
		if riders.has(player) or player.meters.dead or player.left_island:
			continue
		return false
	return true


func _alive(member: Member) -> bool:
	if member.state != null and is_host():
		return member.state.alive
	if member.fate == EndingRoleData.NpcEndState.DIED:
		return false
	var body := body_of(member.npc.id) if member.where == Where.ISLAND else null
	return body == null or body.alive


func _a_rider_lives(member: Member) -> bool:
	for peer_id: int in member.riders:
		var player := session().body(peer_id)
		if player != null and not player.meters.dead:
			return true
	return false


# dayana: the active status of `body` that `by`'s held item helps cure, or null.
func _cure_in_hand(body: CompanionBody, by: PlayerBody) -> CompanionStatusData:
	var item := held_item(by)
	if item == null or body.data == null or not body.alive:
		return null
	return CompanionVitals.status_cured_by(CompanionState.of_node(body), body.data.companion, item.id)


# Host, dayana: `by` cures `status` of `member` if they carry one of each of its items, all taken.
# False (nothing taken) when one is missing.
func _cure(member: Member, status: CompanionStatusData, by: PlayerBody) -> bool:
	for id: StringName in status.cure_item_ids:
		if by.inventory.count_id(id) < 1:
			return false
	for id: StringName in status.cure_item_ids:
		by.inventory.remove_id(id, 1)
	member.state.statuses.erase(status.id)
	if is_instance_valid(member.body):
		member.body.show_state(member.state)
	return true


# How much flask `by`'s held item would pour into `body`'s, 0 for none or a full flask.
func _fill_in_hand(body: CompanionBody, by: PlayerBody) -> float:
	var item := held_item(by)
	if item == null or body.data == null:
		return 0.0
	var block: CompanionData = body.data.companion
	if body.flask >= 1.0:
		return 0.0
	return CompanionVitals.fill_of(block, item.id)


# --- every peer ------------------------------------------------------------------------------------

func _tell(member: Member) -> void:
	if is_host() and not session().multiplayer.get_peers().is_empty():
		receive_member.rpc(String(member.npc.id), member.where, member.fate, PackedInt32Array(member.riders))


## Every client, from the host: companion `npc_id` joined the party; its standing figure goes.
@rpc("authority", "call_remote", "reliable")
func joined_party(npc_id: String) -> void:
	if not _is_from_host():
		return
	var id := StringName(npc_id)
	_member_of(id)
	keeper.withdraw(id)


## Every peer, from the host (yusnavy): companion `npc_id` calls out line `index` (wrapping) of its
## dialogue state `state_name` over its body, as the standing NPCs' calls are shown.
@rpc("authority", "call_local", "reliable")
func call_out(npc_id: String, state_name: String, index: int) -> void:
	if not _is_from_host() or index < 0:
		return
	var id := StringName(npc_id)
	var npc_talk := keeper.talk_of(id)
	var body := body_of(id)
	if npc_talk == null or npc_talk.dialogue == null or body == null:
		return
	for state: DialogueStateData in npc_talk.dialogue.states:
		if state != null and state.state == StringName(state_name) and not state.lines.is_empty():
			var line: DialogueLineData = state.lines[index % state.lines.size()]
			last_call = line.id
			session().call_shown.emit(body, DeathLines.text(line, CoopSession.locale_of(session())))
			return


## Every client, from the host: where companion `npc_id` is, its fate and its route's riders.
@rpc("authority", "call_remote", "reliable")
func receive_member(npc_id: String, where: int, fate: int, riders: PackedInt32Array) -> void:
	if not _is_from_host() or where < 0 or where >= Where.size() or fate < 0 or fate >= EndingRoleData.NpcEndState.size() or riders.size() > MAX_RIDERS:
		return
	var member := _member_of(StringName(npc_id))
	if member == null:
		return
	member.where = where as Where
	member.fate = fate
	member.riders.assign(Array(riders))


# A client's record of `id` (made on first word of it), or null for an id that is no companion.
func _member_of(id: StringName) -> Member:
	if members.has(id):
		return members[id]
	var npc := GameState.content.get_entry(NpcKeeper.CONTENT_TYPE, id) as NpcData
	if npc == null or npc.companion == null:
		return null
	var member := Member.new()
	member.npc = npc
	members[id] = member
	return member
