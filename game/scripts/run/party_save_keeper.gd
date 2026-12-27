class_name PartySaveKeeper
extends RunSaveKeeper
## seguir-juntos: the host keeps the co-op run (PartySave) as a solo run is kept, with every player's part.
## A run gone on with begins with the host alone on the island; each of the others comes in as somebody
## joining a run does, at the start or later, and is given their part here.

const SOMEONE_CAUGHT: String = "Con la patrulla encima de alguien no se puede."
const SOMEONE_FALLEN: String = "Así no: hay alguien en el suelo."
const COMING_MS: int = 1000

## Player ids whose part waits in the file for them to come back.
var _away: Dictionary[String, bool] = {}
## el-que-se-va-primero: of those, who left on this island: {row, cost}, what they went with and what the
## island had cost them by then. On the next one what they went with is their part.
var _left_here: Dictionary[String, Dictionary] = {}
# When each player was first seen with their oficio.
var _since: Dictionary[String, int] = {}
# The host's own row, while the others have not come in yet.
var _mine: Dictionary = {}


## Keeps the party's run in `save`, from `begin` or `go_on` on.
static func attach_party(to: IslandTravel, save: PartySave, played_s: Callable, furthest: Callable) -> PartySaveKeeper:
	var keeper := PartySaveKeeper.new()
	keeper._keep(to, save, played_s, furthest)
	to.session.player_spawned.connect(keeper._on_player_spawned)
	to.session.player_leaving.connect(keeper._on_player_leaving)
	return keeper


## Puts `run` (PartySave.worst) on the run that has just begun, before anybody but the host is in it.
func go_on(run: Dictionary) -> void:
	var session: CoopSession = travel.session
	var id: String = _id(_body())
	_mine = run["players"][run["host"]]
	run["players"].erase(run["host"])
	run["players"][id] = _mine
	for other: String in run["players"]:
		if other != id:
			_away[other] = true
	# el-que-quedo: from the first second, and not from when the first of them comes in.
	session.had_company = session.had_company or run.get("company", false) or not _away.is_empty()
	_arrival = {"players": run["players"]}
	session.restore_removed(run["removed"], run["causes"])
	for other: String in _away:
		if run["players"][other]["dead"]:
			session.restore_removed([run["players"][other]["name"]], [run["players"][other]["cause"]])
	RunSnapshot.put(travel, run["state"])
	Fechorias.of(_body()).tell()
	# Who a companion crossed with are peer ids of connections long gone: they land beside the host.
	for member: CompanionKeeper.Member in NpcKeeper.of(session).companions.members.values():
		if member.where == CompanionKeeper.Where.ABOARD:
			member.riders = [CoopSession.HOST_ID] as Array[int]
	_meet_book(_mine["key"], CoopSession.HOST_ID)
	var over: Array[InventorySlot] = _fill_bag(_mine["bag"], _body())
	_sky_in(run)
	if run["landing"].is_empty():
		begin()
	else:
		# The others' ids are of connections long gone: each lands as they come in.
		run["landing"]["arrivals"] = {CoopSession.HOST_ID: run["landing"]["arrivals"].get(CoopSession.HOST_ID, {})}
		travel.land_again(run["landing"])
	_storm_care_back(run)
	if not over.is_empty():
		if _arrival["players"].has(id):
			_arrival["players"][id]["bag"].append_array(RunSnapshot.stacks_out(over))
		_lay_at_feet(over, _body())
	_go_on_with_stay(run["stay_s"])
	# The clock of the run is not going yet.
	_here_since_s = run["played_s"]


## Those who were in the lobby are in the run: the host may lie dead or caught in it now.
func settle() -> void:
	if not _mine.is_empty():
		_suffer(_mine, _body())
		_mine = {}


func why_not() -> String:
	var own := _body()
	if _caught():
		return CAUGHT if own.captive or own.taken else SOMEONE_CAUGHT
	for body: PlayerBody in _bodies():
		if not body.meters.dead and (body.left_island or body.meters.at_sea_source.is_valid() and body.meters.at_sea_source.call()):
			return AT_SEA
	for body: PlayerBody in _bodies():
		if not body.meters.dead and (body.meters.last_stand or body.meters.downed):
			return FALLEN if body == own else SOMEONE_FALLEN
	return ""


## As alone, and the others are told that the run waits for them.
func leave() -> bool:
	if not super():
		return false
	travel.session.tell_put_away()
	return true


func save(open: bool = true, behind: bool = false) -> bool:
	if not _done and not _arrival.is_empty():
		# Whoever joined a run already going brought what they had as they came in.
		for body: PlayerBody in _bodies():
			var id: String = _id(body)
			if not id.is_empty() and not _arrival["players"].has(id) and (_has_come(id, body) or not open):
				_arrival["players"][id] = _row(body)
	return super(open, behind)


# Whether everything the player starts with is theirs: their own game brings it a moment after they appear.
func _has_come(id: String, body: PlayerBody) -> bool:
	return body == _body() or (_since.has(id) and Time.get_ticks_msec() - _since[id] >= COMING_MS)


func _process(delta: float) -> void:
	for body: PlayerBody in _bodies():
		if not body.background_id.is_empty() and not _since.has(_id(body)):
			_since[_id(body)] = Time.get_ticks_msec()
	super(delta)


func _watch(body: PlayerBody) -> void:
	super(body)
	body.meters.died.connect(_now)


func _bodies() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer_id: int in travel.session.peer_ids():
		found.append(travel.session.body(peer_id))
	return found


func _id(body: PlayerBody) -> String:
	return travel.session.player_id_of(travel.session.peer_of(body))


func _reached(landing: Dictionary) -> Dictionary:
	var rows: Dictionary = {}
	var before: Dictionary = _arrival.get("players", {})
	for id: String in _away:
		rows[id] = _left_here[id]["row"] if _left_here.has(id) else before[id]
	_left_here.clear()
	var state: Dictionary = RunSnapshot.take(travel)
	for part: StringName in RunSnapshot.OWN + [&"timed"]:
		state.erase(part)
	for body: PlayerBody in _bodies():
		var id: String = _id(body)
		# Somebody with no player id can't be known again; nor may another body be taken for theirs.
		var key: int = PartySave.key_of(id if not id.is_empty() else str(travel.session.peer_of(body)).sha256_text())
		state = RunSnapshot._under_new_key(state, body.get_instance_id(), key)
		for book: StringName in [&"read_by", &"_reads"]:
			PeerBook.move(state[&"Lectura"][book], travel.session.peer_of(body), key)
		if not id.is_empty() and _has_come(id, body):
			rows[id] = _row(body)
	var host: String = _id(_body())
	state[&"key"] = PartySave.key_of(host)
	return {
		"state": state, "landing": landing, "seed": travel.run_seed(), "experiencia": GameState.experiencia_level,
		"island": landing.get("index", 1), "day": travel.session.sky.clock.day, "players": rows, "host": host,
		"group": travel.session.group,
	}


# What `body`'s player has now. cual-es-cual: the look they picked and not the one the host dealt, which another
# evening may deal another way.
func _row(body: PlayerBody) -> Dictionary:
	var id: String = _id(body)
	return {
		"name": travel.session.player_name(travel.session.peer_of(body)), "proof": travel.session.player_proof_of(id),
		"key": PartySave.key_of(id), "pinta": travel.session.pinta_of(travel.session.peer_of(body)), "look": body.look_slot, "dead": body.meters.dead, "cause": body.meters.death_cause,
		"captive": false, "state": RunSnapshot.take_own(travel, body), "bag": RunSnapshot.stacks_out(body.inventory.slots),
	}


func _cost() -> Dictionary:
	var out: Dictionary = _shared_cost()
	var players: Dictionary = {}
	for body: PlayerBody in _bodies():
		var id: String = _id(body)
		if id.is_empty():
			continue
		players[id] = _player_cost(body)
	for id: String in _left_here:
		var gone: Dictionary = _left_here[id]["cost"]
		players[id] = gone
		for item: StringName in gone["own"]:
			_add(out["items"], item, gone["own"][item]["count"], gone["own"][item]["uses"], gone["own"][item]["spoil"])
	out["players"] = players
	var names: Array[String] = travel.session.removed_names()
	var causes: Array[StringName] = travel.session.removed_causes()
	# The dead who are away are named by their part (`go_on`). Whoever left alive goes on missing by name.
	for id: String in _away:
		if not _arrival["players"][id]["dead"]:
			continue
		var at: int = names.find(_arrival["players"][id]["name"])
		if at >= 0:
			names.remove_at(at)
			causes.remove_at(at)
	out["company"] = travel.session.had_company
	out["removed"] = names
	out["causes"] = causes
	return out


func _player_cost(body: PlayerBody) -> Dictionary:
	var cost: Dictionary = _own_cost(body)
	cost["own"] = {}
	_count(body.inventory.slots, cost["own"])
	cost["captive"] = body.captive or body.taken
	cost["dead"] = body.meters.dead
	cost["cause"] = body.meters.death_cause
	return cost


func _on_player_spawned(peer_id: int, body: PlayerBody) -> void:
	_watch(body)
	var id: String = travel.session.player_id_of(peer_id)
	if not _away.erase(id):
		return
	var row: Dictionary = _left_here[id]["row"] if _left_here.has(id) else _arrival["players"][id]
	_left_here.erase(id)
	# la-firma: whose part it is, from now on, in a run kept before anybody could prove it.
	_arrival["players"][id]["proof"] = travel.session.player_proof_of(id)
	travel.session.note_returned(peer_id)
	RunSnapshot.put_own(travel, row["state"], body)
	# otro-nombrete: and what they had been up to, which every summary reads.
	Fechorias.of(body).tell()
	# seguir-sin-perder: the downed seconds they bought are back: the meters' bonus is worked out again.
	Experiencia.apply_to(body)
	RunSnapshot.meet_again(travel, row["key"], body.get_instance_id())
	_meet_book(row["key"], peer_id)
	_lay_at_feet(_fill_bag(row["bag"], body), body)
	var oficio := Oficio.of(body)
	if oficio != null:
		oficio._changed()
		oficio._tell_voice()
		if oficio.practica != null:
			oficio.practica._tell(true)
	# Dead or gone, they were counted out; they are among the players again.
	if travel.session.removed_names().has(row["name"]):
		travel.session.forget_removed(row["name"])
	_suffer(row, body)
	_now()


# Dead or caught, as they were.
func _suffer(row: Dictionary, body: PlayerBody) -> void:
	if row["dead"]:
		# Nobody mourns the same death twice.
		body.meters.death_cause = row["cause"]
		body.meters.set_block_signals(true)
		body.meters.dead = true
		body.meters.set_block_signals(false)
		body._on_died()
	elif row["captive"]:
		body.set_captive(true)
		CaptureScene.of(travel.session).queue_check()


# What the player has read this run is kept under their connection.
func _meet_book(key: int, peer_id: int) -> void:
	var lectura := travel.get_node_or_null(^"Lectura") as Lectura
	if lectura != null:
		PeerBook.move(lectura.read_by, key, peer_id)
		PeerBook.move(lectura._reads, key, peer_id)


# Somebody who dropped and did not come back is taken out of the run. The dead stay dead in the file. Whoever
# is still on their feet after lying there all that while, and free, goes with what they carry, and it waits for
# them (el-que-se-va-primero). Anybody else is gone: leaving is no way out of trouble.
func _on_player_leaving(peer_id: int, body: PlayerBody) -> void:
	var id: String = travel.session.player_id_of(peer_id)
	if id.is_empty() or _done or _arrival.is_empty():
		return
	_since.erase(id)
	travel.session.looks_away[id] = body.look_slot
	if body.meters.dead:
		_arrival["players"][id] = _row(body)
		# What they carried is laid down where they lay.
		_arrival["players"][id]["bag"] = []
		_away[id] = true
		travel.session.remember_player(id, _arrival["players"][id]["proof"])
	elif body.captive or body.taken or body.meters.downed or body.meters.last_stand:
		_arrival["players"].erase(id)
	else:
		var row: Dictionary = _row(body)
		if not _arrival["players"].has(id):
			_arrival["players"][id] = row.duplicate(true)
		_left_here[id] = {"row": row, "cost": _player_cost(body)}
		_away[id] = true
		# Their id is theirs while they are away.
		travel.session.remember_player(id, row["proof"])
	_now()
