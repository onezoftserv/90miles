class_name BoatmanKeeper
extends NpcRole
## el-lanchero (npcs-dialogue "The boatman's dead motor", "He leaves at dusk"; crossing "The tow"):
## a standing NPC with a BoatmanData file waits on his island with a dead outboard.
## - Host, when he is stood: his parts are scattered over the island as pick-ups, each at least a
##   few tiles from him, on cells picked from the run seed, so one player can always find enough.
## - Host, a talk: the first is his ask. A player who has met him and carries accepted parts
##   hands them over with the hold; he takes no more than the motor needs. Enough parts fix it:
##   the run's tow flag is set, and LancheroTow cuts the plan of the next crossing.
## - Host, each physics tick: his time runs (BoatmanJob). He calls once to hurry, and when dusk
##   starts (never sooner than his minimum stay) he leaves: every peer loses his body, and if he
##   got some parts but not enough, he leaves something at his feet for the trouble.
## - Every peer: his state (`set_job`) words the prompt; his leaving shows as a notice.
## The favour is the party's, done once. Solo is the same: one player carries every part.
## Nothing is kept between runs.

## Every peer: boatman `npc_id`'s parts or motor changed.
signal job_changed(npc_id: StringName)
## Every peer: boatman `npc_id` left the island.
signal left(npc_id: StringName, fixed: bool)

const NODE_NAME: StringName = &"Lanchero"
const GREET: StringName = &"greet"
const WAITING: StringName = &"waiting"
const PART: StringName = &"part"
const FIXED: StringName = &"fixed"
const AFTER: StringName = &"after"
## la-gente-distingue: his motor runs, and the tow has gone with whoever left before.
const TOW_GONE: StringName = &"sin_remolque"
const CALL_HURRY: StringName = &"call_hurry"
const LEFT_NOTICE: StringName = &"left_notice"
const LEFT_FIXED_NOTICE: StringName = &"left_fixed_notice"
const LEFT_SPENT_NOTICE: StringName = &"left_spent_notice"
## segunda-lectura: what each of them ends in for a player who has not talked to him since they joined, whom his
## name tells nothing.
const TO_A_STRANGER: String = "_stranger"
const PARTS_PROMPT: StringName = &"parts_prompt"
## A sanity bound on a host message.
const MAX_PARTS: int = 64

## Host: each boatman's favour, by NPC id.
var jobs: Dictionary[StringName, BoatmanJob] = {}
## This peer: the last leaving notice shown ("" for none).
var last_notice: String = ""
# Every peer: boatman id -> [given, fixed], as the host said.
var _states: Dictionary[StringName, Array] = {}
# Host: boatman id -> the island index he left.
var _gone: Dictionary[StringName, int] = {}
var _hud: RunHud = null


func node_name() -> StringName:
	return NODE_NAME


func boatman_of(id: StringName) -> BoatmanData:
	return BoatmanData.of(id)


## Host: the favour of boatman `id` (made on first use).
func job_of(id: StringName) -> BoatmanJob:
	if not jobs.has(id):
		jobs[id] = BoatmanJob.new()
	return jobs[id]


## Parts boatman `id` has, as this peer knows.
func given_of(id: StringName) -> int:
	return _states[id][0] if _states.has(id) else 0


## Whether boatman `id`'s motor runs, as this peer knows.
func fixed_of(id: StringName) -> bool:
	return _states[id][1] if _states.has(id) else false


## How many accepted parts `player` carries for boatman `id`.
func parts_carried(id: StringName, player: PlayerBody) -> int:
	var data := boatman_of(id)
	if data == null or not is_instance_valid(player) or player.inventory == null:
		return 0
	var total: int = 0
	for part: StringName in data.accepted_parts:
		total += player.inventory.count_id(part)
	return total


## The heavy finds of an accepted kind lying beside boatman `id` (lo-pesao's keeper, when the
## island has one), nearest first. Found by name and asked by method, so this change does not
## depend on that one's classes.
func heavy_near(id: StringName) -> Array[Node2D]:
	var found: Array[Node2D] = []
	var data := boatman_of(id)
	var body := keeper.body_of(id)
	var heavy := _heavy_keeper()
	if data == null or body == null or heavy == null:
		return found
	for part: StringName in data.accepted_parts:
		var near: Variant = heavy.call(&"loads_near", body.global_position, part, data.heavy_reach_tiles * IslandLayout.TILE)
		if near is Array:
			for find: Variant in near:
				if is_instance_valid(find) and find is Node2D:
					found.append(find)
	return found


func _heavy_keeper() -> Node:
	var heavy: Node = session().get_node_or_null(^"HeavyLoads")
	return heavy if heavy != null and heavy.has_method(&"loads_near") and heavy.has_method(&"consume") else null


func open(hud: RunHud) -> void:
	_hud = hud


func _physics_process(delta: float) -> void:
	if is_host():
		step(delta)


## Host: one step of every boatman standing on the island the party is on.
func step(delta: float) -> void:
	var time_of_day_s: float = sky().clock.time_of_day_s
	for id: StringName in keeper.cells_placed():
		var data := boatman_of(id)
		var body := keeper.body_of(id)
		if data == null or body == null:
			continue
		var job := job_of(id)
		for event: StringName in job.step(delta, time_of_day_s, data):
			if event == BoatmanJob.EVENT_HURRY and not job.fixed:
				keeper.call_out.rpc(String(id), String(CALL_HURRY), 0)
			elif event == BoatmanJob.EVENT_LEFT:
				_leave(id, data, job, body.position)


func is_gone(id: StringName, index: int) -> bool:
	return _gone.get(id, -1) == index


func npc_placed(id: StringName, index: int, cell: Vector2i) -> void:
	var data := boatman_of(id)
	if data == null:
		return
	var job := job_of(id)
	set_job.rpc(String(id), job.given, job.fixed)
	if job.fixed:
		return
	# con-quien-hablas: scattered round his place, wherever he stepped to be seen.
	var from: Vector2i = keeper.cell_drawn(id) if keeper.cell_drawn(id) != NpcPlacement.NO_CELL else cell
	var cells: Array[Vector2i] = scatter_cells(keeper.travel.island.built, from, data, keeper.travel.run_seed() + index)
	var at: int = 0
	for part: StringName in data.scatter_parts:
		if at >= cells.size():
			break
		if GameState.content.get_entry(&"items", part) == null:
			continue
		session().spawn_pickup(part, 1, IslandLayout.cell_center(cells[at]))
		at += 1


## The cells his parts lie on: free dry cells a player can walk to, at least his scatter distance
## from `from`, shuffled by `seed_value`. One per scattered part, fewer on an island too small.
static func scatter_cells(built: IslandLayout, from: Vector2i, data: BoatmanData, seed_value: int) -> Array[Vector2i]:
	var far: Array[Vector2i] = []
	var gap: float = data.scatter_min_tiles
	for cell: Vector2i in NpcPlacement.free_cells(built, [from]):
		if Vector2(cell - from).length() >= gap:
			far.append(cell)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(Vector2i(seed_value, 4177))
	var picked: Array[Vector2i] = []
	while picked.size() < data.scatter_parts.size() and not far.is_empty():
		var at: int = dice.randi_range(0, far.size() - 1)
		picked.append(far[at])
		far.remove_at(at)
	return picked


func tell_joiner(peer_id: int) -> void:
	for id: StringName in jobs:
		set_job.rpc_id(peer_id, String(id), jobs[id].given, jobs[id].fixed)


func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	var data := boatman_of(id)
	if data == null:
		return {}
	var key: int = player.get_instance_id()
	var job := job_of(id)
	var first: bool = npc_talk.mark_met(key)
	var state: StringName = WAITING
	# la-gente-distingue: the tow goes with the first raft that leaves (LancheroTow). Whoever stayed is asked for no
	# parts, and is not told of a rope that is no longer there.
	var spent: bool = job.fixed and not session().run_record.has_flag(data.tow_flag)
	if first:
		state = GREET if not spent else TOW_GONE
		job.meet(data)
	elif job.fixed:
		state = AFTER if not spent else TOW_GONE
	elif parts_carried(id, player) > 0 or not heavy_near(id).is_empty():
		# The heavy finds dragged beside him first (each worth several parts), then what is carried.
		for find: Node2D in heavy_near(id):
			if job.fixed:
				break
			if _heavy_keeper().call(&"consume", find):
				job.take(data.heavy_part_worth, data)
		var left_to_take: int = job.take(parts_carried(id, player), data)
		for part: StringName in data.accepted_parts:
			var units: int = mini(player.inventory.count_id(part), left_to_take)
			if units > 0 and player.inventory.remove_id(part, units):
				left_to_take -= units
		state = FIXED if job.fixed else PART
		if job.fixed:
			session().run_record.set_flag(data.tow_flag)
		set_job.rpc(String(id), job.given, job.fixed)
	return {"lines": npc_talk.state_lines(state, key, player), "first": first, "paid": false}


func prompt(id: StringName, by: PlayerBody, npc_talk: NpcTalk, locale: String, met: bool) -> String:
	if boatman_of(id) == null or not met or fixed_of(id) or (parts_carried(id, by) <= 0 and heavy_near(id).is_empty()):
		return ""
	return npc_talk.form_text(PARTS_PROMPT, locale)


## Every peer, from the host: boatman `npc_id` has `given` parts and his motor runs or not.
@rpc("authority", "call_local", "reliable")
func set_job(npc_id: String, given: int, fixed: bool) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or boatman_of(id) == null or given < 0 or given > MAX_PARTS:
		return
	_states[id] = [given, fixed]
	job_changed.emit(id)


## Every peer, from the host: boatman `npc_id` left the island, his motor fixed or not.
@rpc("authority", "call_local", "reliable")
func leave(npc_id: String, fixed: bool) -> void:
	var id := StringName(npc_id)
	if not _is_from_host() or boatman_of(id) == null:
		return
	var npc_talk := keeper.talk_of(id)
	keeper.withdraw(id)
	var said: StringName = LEFT_FIXED_NOTICE if fixed else LEFT_NOTICE
	# segunda-lectura: his tow went with the first who left, so he waits for nobody. The flag is the run's, on every peer.
	if fixed and not session().run_record.has_flag(boatman_of(id).tow_flag):
		said = LEFT_SPENT_NOTICE
	if not keeper.met(id):
		said = StringName(said + TO_A_STRANGER)
	last_notice = npc_talk.form_text(said, CoopSession.locale_of(session())) if npc_talk != null else ""
	# lo-que-acaba-de-pasar: whoever is at sea by now cannot do anything about it.
	if session().off_island(multiplayer.get_unique_id()):
		last_notice = ""
	if not last_notice.is_empty() and _hud != null and is_instance_valid(_hud) and _hud.notice != null:
		_hud.notice.show_line(last_notice, HudNotice.AUTO_S, HudNotice.Priority.ALERT)
	left.emit(id, fixed)


# Host: he goes. Some parts but not enough: something is left at his feet.
func _leave(id: StringName, data: BoatmanData, job: BoatmanJob, at: Vector2) -> void:
	_gone[id] = keeper.travel.history.current_index()
	if job.given > 0 and not job.fixed and not data.consolation_item.is_empty() and GameState.content.get_entry(&"items", data.consolation_item) != null:
		session().spawn_pickup(data.consolation_item, maxi(data.consolation_count, 1), at)
	leave.rpc(String(id), job.fixed)
