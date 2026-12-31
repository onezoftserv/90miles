class_name RunSaveKeeper
extends Node
## la-pausa-larga: keeps the solo run being played in its file (RunSave), every few seconds and whenever
## something happens that nobody may take back by closing the game. A child of the run's IslandTravel; it
## goes on while the game is paused, so the other window knows this one is here.

const NODE_NAME: StringName = &"Guardado"
const AT_SEA: String = "En alta mar no hay dónde parar. En tierra sí."
const CAUGHT: String = "Con la patrulla encima no se puede."
const FALLEN: String = "Así no: primero levántate."
const REFUSED: String = "El viaje no se pudo guardar. ¿Queda espacio en el disco?"
## Health lost since the last save that makes it time for another.
const HURT: float = 5.0

var travel: IslandTravel = null
var file: RunSave = null
## Seconds played in this run, the launches before this one included.
var played: Callable = Callable()
## aunque-se-vaya-la-luz: the furthest mile from Cuba this run has got to.
var mile: Callable = Callable()
## aunque-se-vaya-la-luz: whether the file may be written over: the run kept there may be one the player never
## said may go. Asked before every save until it says yes once; unset, it may.
var is_free: Callable = Callable()

var _arrival: Dictionary = {}
# The arrival was just taken: the island's line in the libreta is written after it (cada-cayo-su-linea).
var _line_due: bool = false
# el-que-se-va-primero: `played` as this island was reached, or gone back to.
var _here_since_s: float = 0.0
var _wait_s: float = 0.0
# As the file has them.
var _was_caught: bool = false
# Each player's health, by their body's key.
var _health: Dictionary[int, float] = {}
## The run is over, or left for later, or another copy of the game has the file: nothing more is written.
var _done: bool = false
# que-viaje-es: the file has been looked at for a run of another format.
var _cleared: bool = false
# The run ended, and its file goes with this keeper once this profile, which has its end, is saved.
var _ended_in: Perfil = null
# The things lying about when the island was reached are the island's: only what was put down since counts.
var _lying: Dictionary[int, bool] = {}


## Keeps `to`'s run in `file`, from `begin` or `go_on` on.
static func attach(to: IslandTravel, save: RunSave, played_s: Callable, furthest: Callable) -> RunSaveKeeper:
	var keeper := RunSaveKeeper.new()
	keeper._keep(to, save, played_s, furthest)
	return keeper


func _keep(to: IslandTravel, save_file: RunSave, played_s: Callable, furthest: Callable) -> void:
	name = NODE_NAME
	process_mode = Node.PROCESS_MODE_ALWAYS
	travel = to
	file = save_file
	played = played_s
	mile = furthest
	to.add_child(self)
	to.landing_due.connect(_on_landing_due)
	to.island_loaded.connect(_on_island_loaded)
	to.session.capture_state_changed.connect(_now)
	for body: PlayerBody in _bodies():
		_watch(body)


func _watch(body: PlayerBody) -> void:
	body.meters.last_stand_changed.connect(_now.unbind(1))


static func of(session: CoopSession) -> RunSaveKeeper:
	var with := IslandTravel.of(session) if session != null else null
	return with.get_node_or_null(NodePath(NODE_NAME)) as RunSaveKeeper if with != null else null


## The run stands where it begins: the first island, new or gone back to.
func begin() -> void:
	_arrival = _reached({})
	_here_since_s = _played_s()
	_note_lying()
	save()


## Puts `run` (RunSave.worst) on the run that has just begun, and lands it on its island again.
func go_on(run: Dictionary) -> void:
	var session: CoopSession = travel.session
	RunSnapshot.put(travel, run["state"])
	var over: Array[InventorySlot] = _fill_bag(run["bag"], _body())
	_sky_in(run)
	if run["landing"].is_empty():
		begin()
	else:
		travel.land_again(run["landing"])
	_storm_care_back(run)
	if not over.is_empty():
		# Still brought: they stay in the arrival's bag, for the next time the run is gone on with.
		_arrival["bag"].append_array(RunSnapshot.stacks_out(over))
		_lay_at_feet(over, _body())
	if run["captive"]:
		_body().set_captive(true)
		CaptureScene.of(session).queue_check()
	_go_on_with_stay(run["stay_s"])
	# The clock of the run is not going yet.
	_here_since_s = run["played_s"]


# The sky as the run left it, and what goes with it (seguir-sin-perder).
func _sky_in(run: Dictionary) -> void:
	travel.session.sky.apply_state(run["sky"])
	# The squall builds from where it was; a run kept before has no record of it.
	var pressure: SquallPressure = travel.session.sky.weather.pressure
	var squall: Dictionary = run.get("squall", {})
	if pressure != null and not squall.is_empty():
		pressure.value = squall["value"]
		pressure.broken = squall["broken"]
		pressure.dry_left_s = squall["dry_left_s"]
		pressure.goal = SquallPressure.goal_for(pressure.tuning, pressure.run_seed, pressure.broken)
	# For the keeper of the island about to be built again.
	if not run["landing"].is_empty() and run.get("storm_passed", false):
		travel.session.set_meta(HurricaneKeeper.PASSED_META, true)


# What was done against the hurricane, on the island as it has just been built again
# (seguir-sin-perder). A run kept before has no record of it.
func _storm_care_back(run: Dictionary) -> void:
	var raft := travel.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) as Raft
	if raft != null and run.get("raft_tied", false):
		raft.tie_again()
	# lo-que-iba-en-la-balsa: and what the smash left, still nobody's.
	var leftovers: Dictionary = run.get("leftovers", {})
	if not leftovers.is_empty() and travel.island != null:
		travel.island.lay_leftovers(leftovers)
	var routes := travel.session.get_node_or_null(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	var carriers: Dictionary = run.get("storm_carriers", {})
	for id: StringName in carriers:
		var boat := routes.sightings.get(id) as RouteSighting if routes != null else null
		if boat != null:
			var lost: bool = carriers[id]
			routes.share_care(id, not lost, boat.fed, lost)
			travel.session.run_record.set_flag(boat.route.storm_lost_flag() if lost else boat.route.storm_tied_flag())


# The island counts its stay from its own first frame.
func _go_on_with_stay(stay_s: float) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var spawner := _spawner()
	if spawner != null:
		spawner.world.stay_s = maxf(spawner.world.stay_s, stay_s)


## el-que-se-va-primero: whole minutes played on this island since it was reached or gone back to: what
## leaving the run now takes back.
func here_min() -> int:
	return int(maxf(_played_s() - _here_since_s, 0.0) / 60.0)


func _played_s() -> float:
	return maxf(played.call(), 0.0) if played.is_valid() else 0.0


## Why the player can't leave the run for later now; "" when they can.
func why_not() -> String:
	var body := _body()
	# Whoever is taken away has left the island too.
	if _caught():
		return CAUGHT
	if body.meters.at_sea_source.is_valid() and body.meters.at_sea_source.call() or body.left_island:
		return AT_SEA
	return FALLEN if body.meters.last_stand or body.meters.downed else ""


## aunque-se-vaya-la-luz: whether another run is still in this one's file, so nothing of this one is kept.
func waits() -> bool:
	if is_free.is_valid() and is_free.call():
		is_free = Callable()
	return is_free.is_valid()


## Leaves the run for later. False when it could not be written: the run goes on.
func leave() -> bool:
	if _done or not save(false):
		return false
	_done = true
	# el-cuerpo-no-se-repite: whatever run is played next, this one's words were read.
	var libreta := LibretaKeeper.of(travel.session)
	if libreta != null:
		libreta.give_up()
	return true


## The run is given up, maybe just after it was left for later (se-acabo-pa-todos): its file goes, unless it is another
## window's.
func over() -> void:
	if not is_free.is_valid() and _ended_in == null and (not _done or file.read().get("writer") == RunSave.writer()):
		file.forget()
	_done = true


## aunque-se-vaya-la-luz: the run ended, and `profile` has just been given its end. The file goes when the
## summary is left, not now: the system puts both on the disk some seconds later, and a power cut before
## that must not take the run and its end together. RunSave.has_ended knows it for over meanwhile.
func ended(profile: Perfil) -> void:
	if not _done and not is_free.is_valid():
		_ended_in = profile
	_done = true


## irse-tambien-cuenta: the run was given up, and counted. Its end is in the profile and there will be no run behind the
## summary, so the file stays until that is left: the title lets go of it then (RunSave.has_ended), or a new run takes it.
func stop() -> void:
	_done = true


func _exit_tree() -> void:
	# guardar-sin-tirones: nothing of this run is written once it has gone.
	if file != null:
		RunSave.settle(file.path)
	# Another window may have begun a run of its own there. The profile is saved once more: on a disk that was
	# full it is not there yet, and one that still refuses it leaves the run to be gone on with.
	if _ended_in != null and file.read().get("writer") == RunSave.writer() and _ended_in.save():
		file.forget()


## `behind`: the game goes on while the disk works (RunSave.write_behind).
func save(open: bool = true, behind: bool = false) -> bool:
	_wait_s = file.tuning.every_s
	if _done or _arrival.is_empty() or not _bodies().any(func(body: PlayerBody) -> bool: return not body.meters.dead):
		return false
	_was_caught = _caught()
	for body: PlayerBody in _bodies():
		_health[body.get_instance_id()] = body.meters.health
	if waits():
		return false
	file.about = RunKind.facts_of(travel.session)
	# que-viaje-es: saving moves the file before to the backup, and a copy from before kinds, unable to read this
	# run's, would fall back on that one and offer a trip that was given up. So the first save of a run that is not
	# normal is waited for, and the older ones go only once it is on the disk: with a disk that refuses, the run
	# kept before stays.
	if not _cleared and RunKind.of(travel.session) != RunKind.Kind.NORMAL:
		if not file.write(_arrival, _cost(), open):
			return false
		file.forget_older()
		_cleared = true
		return true
	if behind:
		file.write_behind(_arrival, _cost())
		return true
	return file.write(_arrival, _cost(), open)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		travel.land_now()
		leave()


# A fall in health or a capture is written at once: closing the game never takes them back.
func _process(delta: float) -> void:
	# el-sueno-cunde: a night that flies by is not twenty times as many saves.
	_wait_s -= EarClock.s(delta)
	if _body() != null and (_caught() != _was_caught or _bodies().any(_is_hurt)):
		_now()
	if _wait_s <= 0.0 and not file.is_busy():
		save(true, true)


func _is_hurt(body: PlayerBody) -> bool:
	return body.meters.health < _health.get(body.get_instance_id(), 0.0) - HURT


func _now() -> void:
	_wait_s = 0.0


func _on_landing_due(landing: Dictionary) -> void:
	if not _done:
		_arrival = _reached(landing)
		_line_due = true
		_here_since_s = _played_s()


func _on_island_loaded(_loaded: SandbarIsland) -> void:
	# The line written on arriving is kept with the arrival: gone back to at another hour, or with a worse raft,
	# the island would write another.
	if _line_due and _arrival.has("state"):
		_arrival["state"][RunSnapshot.LIBRETA] = RunSnapshot.fields_out(LibretaKeeper.of(travel.session).book(), RunSnapshot.KEPT[RunSnapshot.LIBRETA])
	_line_due = false
	_note_lying()
	_now()


# The run as it reaches an island, `landing` being how (empty: it begins there).
func _reached(landing: Dictionary) -> Dictionary:
	var session: CoopSession = travel.session
	return {
		"state": RunSnapshot.take(travel), "bag": RunSnapshot.stacks_out(_body().inventory.slots), "landing": landing,
		"seed": travel.run_seed(), "experiencia": GameState.experiencia_level, "pinta": _body().pinta,
		"island": landing.get("index", 1), "day": session.sky.clock.day,
	}


# What the stay has cost by now.
func _cost() -> Dictionary:
	var out: Dictionary = _shared_cost()
	out.merge(_own_cost(_body()))
	out["captive"] = _caught()
	return out


# What it has cost one player.
func _own_cost(body: PlayerBody) -> Dictionary:
	var oficio := Oficio.of(body)
	return {
		"meters": RunSnapshot.fields_out(body.meters, RunSnapshot.KEPT[RunSnapshot.METERS]),
		"timed": RunSnapshot.list_out(body.meters._timed, RunSnapshot.TIMED), "falls": body.falls,
		"lent": oficio._lent.duplicate() if oficio != null else {},
		"keepsakes_heard": body.keepsakes_heard.duplicate(),
	}


# What it has cost the run.
func _shared_cost() -> Dictionary:
	var spawner := _spawner()
	var raft := travel.session.get_node_or_null(NodePath(IslandTravel.RAFT_NAME)) as Raft
	var kept_flags: Dictionary = {}
	for id: StringName in file.tuning.kept_flags:
		if travel.session.run_record.has_flag(id):
			kept_flags[id] = true
	# cada-tabla-su-aleta: a car that broke is at the bottom, also while its riders still swim.
	for crossing: Crossing in Crossing.under_way(travel.session):
		if crossing.integrity.broken and crossing.route != null and not crossing.route.sunk_flag.is_empty():
			kept_flags[crossing.route.sunk_flag] = true
	var pressure: SquallPressure = travel.session.sky.weather.pressure
	var storm := HurricaneKeeper.of(travel.session)
	var recuerdos := RecuerdosKeeper.of(travel.session)
	return {
		# el-cuerpo-no-se-repite: what this peer's player has read is read, also what the island takes back.
		"heard": recuerdos.heard() if recuerdos != null else PackedStringArray(),
		# letra-fresca: and a sign that told them something tells them the same.
		"signs_read": recuerdos.signs_read.duplicate() if recuerdos != null else {},
		# en-la-cosa: and whom they met, should a new run take this one's place (a run kept before does not say).
		"people": recuerdos.people() if recuerdos != null else PackedStringArray(),
		"storm_passed": storm != null and storm.gone,
		"squall": {"value": pressure.value, "broken": pressure.broken, "dry_left_s": pressure.dry_left_s} if pressure != null else {},
		"items": _items(),
		"raft_tied": raft != null and raft.tied,
		"leftovers": _leftovers(),
		"storm_carriers": _storm_carriers(),
		# seguir-sin-perder: `items` has the pots and the racks in it (a run kept before does not say).
		"pots_counted": true,
		"carriers_gone": _carriers_gone(), "raft": raft.integrity if raft != null else 0.0,
		"members": RunSnapshot._members_out(NpcKeeper.of(travel.session).companions), "flags": kept_flags,
		"sky": travel.session.sky.to_state(), "mile": mile.call(), "played_s": played.call(),
		"stay_s": spawner.world.stay_s if spawner != null else 0.0,
	}


# seguir-sin-perder: the routes whose carrier no longer floats off this island: it left.
func _carriers_gone() -> Array[StringName]:
	var gone: Array[StringName] = []
	var routes := travel.session.get_node_or_null(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	if routes != null:
		for id: StringName in routes.sightings:
			if is_instance_valid(routes.sightings[id]) and routes.sightings[id].gone:
				gone.append(id)
	return gone


# lo-que-iba-en-la-balsa: what a smashed raft left that nobody has picked up, by item.
func _leftovers() -> Dictionary:
	var out: Dictionary = {}
	for node: Node in travel.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and not item.is_queued_for_deletion() and item.has_meta(SandbarIsland.LEFTOVER_META):
			out[item.item_id] = out.get(item.item_id, 0) + item.count
	return out


# seguir-sin-perder: the island's own boats the hurricane decides: {route id: whether the storm took it}
# (false: tied down). One that only left with its riders, who have not arrived, is in neither.
func _storm_carriers() -> Dictionary:
	var out: Dictionary = {}
	var routes := travel.session.get_node_or_null(NodePath(SandbarIsland.ROUTES_NAME)) as IslandRoutes
	if routes != null:
		for route: RouteData in routes.offered:
			if route.storm_tie and travel.session.run_record.has_flag(route.storm_lost_flag()):
				out[route.id] = true
			elif route.storm_tie and travel.session.run_record.has_flag(route.storm_tied_flag()):
				out[route.id] = false
	return out


# Everything of the players' by item: what they carry, what they put away or gave to something being
# built, and what they put down.
func _items() -> Dictionary:
	var found: Dictionary = {}
	for body: PlayerBody in _bodies():
		_count(body.inventory.slots, found)
	for node: Node in travel.session.find_children("*", "Node", true, false):
		if node is RaftLocker or node is Hueco:
			_count((node.get(&"contents") as Inventory).slots, found)
		elif node is JabaAbierta:
			_count((node as JabaAbierta).contents, found)
		elif node is BuildSite:
			for id: StringName in (node as BuildSite).deposited:
				_add(found, id, (node as BuildSite).deposited[id], INF, INF)
		# seguir-sin-perder: raw food one press takes back, and a set pot with what is raw in it.
		elif node is Tendedero and not (node as Tendedero).dried and (node as Tendedero).count > 0:
			var rack := node as Tendedero
			_add(found, rack.item_id, rack.count, INF, rack.spoil_left_s)
		elif node is Asador and not (node as Asador).cooked and (node as Asador).count > 0:
			var sticks := node as Asador
			_add(found, sticks.item_id, sticks.count, INF, sticks.spoil_left_s if sticks.spoil_left_s >= 0.0 else INF)
		elif node is Caldero and (node as Caldero).mounted:
			_count_pot(node as Caldero, found)
	# el-rumbo-puesto: and the heavy finds they brought, wherever they lie now.
	var heavy := HeavyLoads.of(travel.session)
	if heavy != null:
		for find: HeavyLoad in heavy.loads:
			if find.brought and not find.consumed:
				_add(found, find.item_id, 1, INF, INF)
	for node: Node in travel.session.pickups.get_children():
		var item := node as WorldItem
		# lo-que-iba-en-la-balsa: a smashed raft's leftovers are not theirs until picked up.
		if item != null and not _lying.has(item.get_instance_id()) and not item.has_meta(SandbarIsland.LEFTOVER_META):
			_add(found, item.item_id, item.count, item.uses_left if item.uses_left >= 0 else INF, item.spoil_left_s if item.spoil_left_s >= 0.0 else INF)
			# suelta-algo: and what is tied up in a bundle set down.
			_count(item.bundle, found)
	return found


# The pot and each unit in it; a swig of something with uses counts as one use of it.
func _count_pot(pot: Caldero, into: Dictionary) -> void:
	_add(into, pot.table.pot_item_id, 1, INF, INF)
	var ids: Array[StringName] = pot.ids()
	var fresh: Array[float] = pot.fresh_list()
	for i: int in ids.size():
		var item := GameState.content.get_entry(&"items", ids[i]) as ItemData
		_add(into, ids[i], 1, 1.0 if item != null and item.durability > 1 else INF, fresh[i] if i < fresh.size() and fresh[i] >= 0.0 else INF)


func _count(slots: Array[InventorySlot], into: Dictionary) -> void:
	for slot: InventorySlot in slots:
		if not slot.is_empty():
			_add(into, slot.item_id, slot.count, slot.uses_left, slot.spoil_left_s)
			_count(slot.bundle, into)


func _add(into: Dictionary, id: StringName, count: int, uses: float, spoil: float) -> void:
	var row: Dictionary = into.get_or_add(id, {"count": 0, "uses": 0.0, "spoil": 0.0})
	row["count"] += count
	row["uses"] = maxf(row["uses"], uses)
	row["spoil"] = maxf(row["spoil"], spoil)


# What is worn goes in first: a belt makes room for the rest. Returns the stacks that found no slot.
func _fill_bag(stacks: Array, body: PlayerBody) -> Array[InventorySlot]:
	var bag: Inventory = body.inventory
	for slot: InventorySlot in bag.slots:
		slot.clear()
	bag.changed.emit()
	var rest: Array[InventorySlot] = RunSnapshot.stacks_in(stacks)
	for i: int in rest.size():
		if rest[i].worn and i < bag.slots.size():
			bag.slots[i] = rest[i]
			rest[i] = InventorySlot.new()
	bag.changed.emit()
	var over: Array[InventorySlot] = []
	for i: int in rest.size():
		if rest[i].is_empty():
			continue
		var at: int = i if i < bag.slots.size() and bag.slots[i].is_empty() else bag._first_empty()
		if at >= 0:
			bag.slots[at] = rest[i]
		else:
			over.append(rest[i])
	bag.changed.emit()
	return over


# seguir-sin-perder: what the bag cannot take lies where the player stands, as it was. Call it once
# they have landed, after the island's own things were noted: these are the player's.
func _lay_at_feet(stacks: Array[InventorySlot], body: PlayerBody) -> void:
	for stack: InventorySlot in stacks:
		var item := travel.session.spawn_pickup(stack.item_id, stack.count, travel.session.to_local(body.global_position))
		if item != null:
			item.hold_stack(stack, body.inventory)


func _note_lying() -> void:
	_lying.clear()
	for node: Node in travel.session.pickups.get_children():
		if not node.is_queued_for_deletion() and not travel.brought_pickups.has(node.get_instance_id()):
			_lying[node.get_instance_id()] = true


# con-la-patrulla-encima: nobody holds the dead, though who died in the patrol's hands is marked till the next landing.
func _caught() -> bool:
	var scene := CaptureScene.of(travel.session)
	return _bodies().any(func(body: PlayerBody) -> bool: return not body.meters.dead and (body.captive or body.taken)) or (scene != null and scene.playing)


func _spawner() -> CreatureSpawner:
	return travel.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


func _body() -> PlayerBody:
	return RunSnapshot._body(travel)


# Every player whose part is kept here.
func _bodies() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	if _body() != null:
		found.append(_body())
	return found
