extends Node
## coop-full-run: a whole co-op run in two Godot processes, host and client, over UDP on localhost.
## Both play the real game shell: the lobby, every island of the journey, every crossing, and the
## summary. On each island the client's player does through its own messages what a player does
## (swings at a crab, a moray and the tiger boss, picks something up, eats, builds the raft and
## launches it), and at each stop both peers write what they see to a shared folder so the host can
## compare the two: players, meters, inventories, skills, creatures, pick-ups, the build, the raft and
## the crossing. A difference is a desync.
##
## Headless, host first (another session may share the machine, so pick a free port):
##   godot --headless --path game res://tests/manual/coop_full_run.tscn -- --mode=host --port=7811 --dir=/tmp/cfr
##   godot --headless --path game res://tests/manual/coop_full_run.tscn -- --mode=client --port=7811 --dir=/tmp/cfr
## `--islands=N` stops after N islands; `--seed=N` fixes the run seed; `--deadline=S` is the real time
## allowed (1500 s); `--speed=X` runs both
## processes' game time X times as fast (Engine.time_scale; the network keeps real time).
## `--sea=quiet` keeps every crossing a short quiet one; by default the first two crossings are quiet
## and the rest are the rolled ones, with the riders' meters and the raft kept up by hooks.
##
## Each check prints "COOPRUN PASS|FAIL <mode>: <what> | <detail>". The run quits non-zero on a fail
## or on any engine or script error logged. What a player cannot reach quickly by playing (items in
## hand, standing somewhere, the patrol gone, a quiet sea) is set through hooks on the host and
## printed as "COOPRUN set <what>".

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
## Tolerances for comparing the two peers' views.
const PLAYER_PX: float = 12.0
const CREATURE_PX: float = 40.0
const METER_TOLERANCE: float = 3.0
const PROGRESS_TOLERANCE: float = 0.03
const QUIET_CROSSING_S: float = 20.0
const QUIET_CROSSINGS: int = 2
const STALL_MS: int = 400


class Collector extends Logger:
	var errors: PackedStringArray = []
	var _lock: Mutex = Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtrace: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_lock.lock()
		errors.append("%s:%d (%s) %s %s" % [file, line, function, code, rationale])
		_lock.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func error_list() -> PackedStringArray:
		_lock.lock()
		var copy: PackedStringArray = errors.duplicate()
		_lock.unlock()
		return copy


var collector: Collector = Collector.new()
var mode: String = "host"
var port: int = 7811
var dir: String = "/tmp/coop_full_run"
var max_islands: int = 99
var speed: float = 1.0
var quiet_sea: bool = false
## `--seed=N`: the run's seed (0: a random one, printed).
var run_seed: int = 0
## `--deadline=S`: real seconds before the run is called stalled.
var deadline_s: float = 1500.0
var shell: GameShell = null
var session: CoopSession = null
var passes: int = 0
var fails: int = 0
var done: bool = false
var _keep_up: bool = false
var _hooks_held: bool = false
var _last_frame_ms: int = 0


func _init() -> void:
	OS.add_logger(collector)


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--mode="):
			mode = arg.trim_prefix("--mode=")
		elif arg.begins_with("--port="):
			port = int(arg.trim_prefix("--port="))
		elif arg.begins_with("--dir="):
			dir = arg.trim_prefix("--dir=")
		elif arg.begins_with("--islands="):
			max_islands = int(arg.trim_prefix("--islands="))
		elif arg.begins_with("--speed="):
			speed = float(arg.trim_prefix("--speed="))
		elif arg.begins_with("--deadline="):
			deadline_s = float(arg.trim_prefix("--deadline="))
		elif arg.begins_with("--seed="):
			run_seed = int(arg.trim_prefix("--seed="))
		elif arg == "--sea=quiet":
			quiet_sea = true
	DirAccess.make_dir_recursive_absolute(dir)
	if mode == "host":
		_clear_dir()
	Engine.time_scale = speed
	var settings_path: String = "user://coop_full_run_%s.cfg" % mode
	var config := ConfigFile.new()
	config.set_value("player", "name", "Papo" if mode == "client" else "Yuni")
	config.set_value("display", "fullscreen", false)
	config.save(settings_path)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child(shell)
	if run_seed != 0:
		var fixed: int = run_seed
		shell.seed_source = func() -> int: return fixed
	get_tree().create_timer(deadline_s, true, false, true).timeout.connect(_on_deadline)
	_main()


func _main() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	print("COOPRUN coop_full_run mode %s, pid %d, port %d, dir %s, speed %.1f" % [mode, OS.get_process_id(), port, dir, speed])
	if mode == "host":
		await _host()
	elif mode == "client":
		await _client()
	else:
		_check("a known mode", false, mode)
	_report_and_quit()


## Notes every frame that took over STALL_MS: a long stall on either side can time the link out.
func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_msec()
	if _last_frame_ms > 0 and now - _last_frame_ms > STALL_MS:
		_note("a %d ms frame (island %d, flow %d)" % [now - _last_frame_ms, _island_index() if session != null and is_instance_valid(session) else -1, shell.flow if shell != null else -1])
	_last_frame_ms = now


func _on_deadline() -> void:
	if done:
		return
	_check("finished before the %d s deadline" % int(deadline_s), false)
	_report_and_quit()


# --- small helpers ------------------------------------------------------------------------------

func _check(label: String, ok: bool, detail: String = "") -> bool:
	if ok:
		passes += 1
	else:
		fails += 1
	print("COOPRUN %s %s: %s%s" % ["PASS" if ok else "FAIL", mode, label, (" | " + detail) if not detail.is_empty() else ""])
	return ok


func _hooked(text: String) -> void:
	print("COOPRUN set %s" % text)


func _note(text: String) -> void:
	print("COOPRUN note %s: %s" % [mode, text])


func _seconds(seconds: float) -> void:
	var until: int = Time.get_ticks_msec() + int(seconds * 1000.0 / speed)
	while Time.get_ticks_msec() < until:
		await get_tree().physics_frame


## Waits until `ready` holds, `timeout_s` game seconds at most; a timeout is a fail unless `quiet`.
func _wait_for(what: String, ready: Callable, timeout_s: float, quiet: bool = false) -> bool:
	var until: int = Time.get_ticks_msec() + int(timeout_s * 1000.0 / speed)
	while Time.get_ticks_msec() < until:
		if ready.call():
			return true
		await get_tree().physics_frame
	if ready.call():
		return true
	if not quiet:
		_check("in time: %s" % what, false, "%.0f s" % timeout_s)
	return false


func _me() -> int:
	return session.multiplayer.get_unique_id()


func _body(peer: int) -> PlayerBody:
	return session.body(peer) if session != null and is_instance_valid(session) else null


func _other() -> int:
	for peer: int in session.peer_ids():
		if peer != _me():
			return peer
	return 0


func _travel() -> IslandTravel:
	return IslandTravel.of(session) if session != null and is_instance_valid(session) else null


func _island_index() -> int:
	var travel := _travel()
	return travel.history.current_index() if travel != null else -1


func _island_id() -> StringName:
	var island: SandbarIsland = shell.island
	return island.layout.id if island != null and is_instance_valid(island) and island.layout != null else &""


func _site() -> BuildSite:
	for node: Node in session.get_children():
		if node is BuildSite and not node.is_queued_for_deletion() and not (node as BuildSite).built and (node as BuildSite).recipe != null and (node as BuildSite).recipe.id == &"raft":
			return node as BuildSite
	return null


func _raft() -> Raft:
	var raft := session.get_node_or_null(^"Raft") as Raft
	return raft if raft != null and not raft.is_queued_for_deletion() else null


func _creatures() -> Array[Creature]:
	var found: Array[Creature] = []
	if session == null or not is_instance_valid(session):
		return found
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		if node is Creature and not node.is_queued_for_deletion() and session.is_ancestor_of(node):
			found.append(node as Creature)
	return found


func _creature(creature_name: String) -> Creature:
	for creature: Creature in _creatures():
		if creature.name == creature_name:
			return creature
	return null


func _creature_of(id: StringName) -> Creature:
	for creature: Creature in _creatures():
		if creature.data != null and creature.data.id == id and not creature.slain:
			return creature
	return null


func _ashore(peer: int) -> bool:
	var player := _body(peer)
	return player != null and not player.left_island and not player.meters.dead


func _quiet_input() -> void:
	var player := _body(_me())
	if player != null:
		player.player_input.enabled = false


func _intent(direction: Vector2 = Vector2.ZERO, interact: bool = false) -> void:
	var player := _body(_me())
	if player != null:
		player.intent = MoveIntent.create(direction, false, false, interact)


# --- the shared folder: flags and snapshots -----------------------------------------------------

func _clear_dir() -> void:
	var listing := DirAccess.open(dir)
	if listing == null:
		return
	for file: String in listing.get_files():
		listing.remove(file)


func _flag(flag_name: String, data: Dictionary = {}) -> void:
	var path: String = dir.path_join(flag_name + ".json")
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	DirAccess.rename_absolute(path + ".tmp", path)


func _read_flag(flag_name: String) -> Variant:
	var path: String = dir.path_join(flag_name + ".json")
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _wait_flag(flag_name: String, timeout_s: float) -> Variant:
	var got: Array = [null]
	var ready := func() -> bool:
		got[0] = _read_flag(flag_name)
		return got[0] != null
	if not await _wait_for("the other peer's '%s'" % flag_name, ready, timeout_s):
		return null
	return got[0]


## What this peer sees now, in plain JSON terms.
func _snapshot() -> Dictionary:
	var shot: Dictionary = {}
	shot["island"] = String(_island_id())
	shot["index"] = _island_index()
	shot["flow"] = shell.flow
	shot["day"] = WeatherManager.sky.clock.day if WeatherManager.sky != null else -1
	shot["time_s"] = WeatherManager.sky.clock.time_of_day_s if WeatherManager.sky != null else -1.0
	shot["weather"] = String(WeatherManager.sky.weather.current.id) if WeatherManager.sky != null and WeatherManager.sky.weather.current != null else ""
	var players: Dictionary = {}
	for peer: int in session.peer_ids():
		var player := _body(peer)
		if player == null:
			continue
		var practica := Practica.of(player)
		players[str(peer)] = {
			"x": player.global_position.x, "y": player.global_position.y,
			"thirst": player.meters.thirst, "hunger": player.meters.hunger, "heat": player.meters.heat,
			"morale": player.meters.morale, "health": player.meters.health, "energy": player.meters.energy,
			"health_max": player.meters.health_max, "status": player.meters.status_flags,
			"bleeding": player.meters.bleeding_left_s > 0.0, "dead": player.meters.dead,
			"downed": player.meters.downed, "left": player.left_island,
			"inventory": JSON.stringify(player.inventory.to_net()),
			"practica": Array(practica.to_net()) if practica != null else [],
			"background": String(player.background_id),
		}
	shot["players"] = players
	var creatures: Dictionary = {}
	for creature: Creature in _creatures():
		if creature.slain:
			continue
		var entry: Dictionary = {
			"id": String(creature.data.id) if creature.data != null else "",
			"x": creature.global_position.x, "y": creature.global_position.y,
			"hits": creature.hit_serial, "asleep": creature.asleep, "tangled": creature.tangled,
		}
		if creature.data != null and creature.data.boss_kind == CreatureData.BossKind.CREATURE:
			entry["health"] = creature.health_left
		creatures[String(session.get_path_to(creature))] = entry
	shot["creatures"] = creatures
	var items: Dictionary = {}
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion():
			continue
		items[String(item.name)] = {"id": String(item.item_id), "count": item.count, "x": item.global_position.x, "y": item.global_position.y}
	shot["pickups"] = items
	var site := _site()
	var deposited: Dictionary = {}
	if site != null:
		for id: StringName in site.deposited:
			if site.deposited[id] > 0:
				deposited[String(id)] = site.deposited[id]
	shot["site"] = {"progress": site.progress(), "deposited": JSON.stringify(deposited), "party": site.party} if site != null else {}
	var raft := _raft()
	shot["raft"] = {"integrity": raft.integrity, "x": raft.global_position.x, "y": raft.global_position.y} if raft != null else {}
	var seas: Dictionary = {}
	for node: Node in shell.crossings:
		var crossing := node as Crossing
		if crossing == null or not is_instance_valid(crossing):
			continue
		seas[String(crossing.name)] = {"elapsed": crossing.elapsed_s, "integrity": crossing.integrity.value, "peers": crossing.peers(), "finished": crossing.finished}
	shot["crossings"] = seas
	var travel := _travel()
	shot["pending"] = str(travel._pending) if travel != null else ""
	shot["entities"] = session.entities.get_child_count()
	shot["pickup_count"] = session.pickups.get_child_count()
	shot["kills"] = JSON.stringify(session.run_record.kills)
	return shot


## Host: both peers write what they see; the host compares. The client answers each request.
func _compare(label: String) -> void:
	# No hook writes while the two views are taken, and the last hook's effect has had a resync
	# (the crossing's is every second) to reach the client.
	_hooks_held = true
	await _seconds(1.2)
	var mine: Dictionary = _snapshot()
	_flag("snap_req_" + label, {"label": label})
	mine = JSON.parse_string(JSON.stringify(mine))
	var theirs: Variant = await _wait_flag("snap_client_" + label, 20.0)
	_hooks_held = false
	if theirs == null:
		return
	_flag("snap_host_" + label, mine)
	var diffs: PackedStringArray = _diff(mine, theirs as Dictionary)
	_check("host and client agree at %s" % label, diffs.is_empty(), "; ".join(diffs.slice(0, 12)) + (" (+%d more)" % (diffs.size() - 12) if diffs.size() > 12 else ""))


func _answer_snapshots() -> void:
	# The client: answers every snapshot request it has not answered yet, at once.
	var listing := DirAccess.open(dir)
	if listing == null or session == null or not is_instance_valid(session):
		return
	for file: String in listing.get_files():
		if not file.begins_with("snap_req_") or not file.ends_with(".json"):
			continue
		var label: String = file.trim_prefix("snap_req_").trim_suffix(".json")
		if FileAccess.file_exists(dir.path_join("snap_client_" + label + ".json")):
			continue
		_flag("snap_client_" + label, _snapshot())


func _diff(host: Dictionary, client: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	for key: String in ["island", "index", "flow", "day", "weather", "pending", "entities", "pickup_count", "kills"]:
		if str(host.get(key)) != str(client.get(key)):
			out.append("%s host %s client %s" % [key, host.get(key), client.get(key)])
	if absf(float(host.get("time_s", 0.0)) - float(client.get("time_s", 0.0))) > 5.0:
		out.append("clock host %.1f client %.1f" % [host.get("time_s"), client.get("time_s")])
	var hp: Dictionary = host.get("players", {})
	var cp: Dictionary = client.get("players", {})
	_diff_keys("players", hp, cp, out)
	for peer: String in hp:
		if not cp.has(peer):
			continue
		var h: Dictionary = hp[peer]
		var c: Dictionary = cp[peer]
		var gap: float = Vector2(h.x, h.y).distance_to(Vector2(c.x, c.y))
		if gap > PLAYER_PX:
			out.append("player %s position off by %.0f px" % [peer, gap])
		for meter: String in ["thirst", "hunger", "heat", "morale", "health", "energy", "health_max"]:
			if absf(float(h[meter]) - float(c[meter])) > METER_TOLERANCE:
				out.append("player %s %s host %.1f client %.1f" % [peer, meter, h[meter], c[meter]])
		for exact: String in ["status", "bleeding", "dead", "downed", "left", "inventory", "practica", "background"]:
			# A background is known to the host and its owner only (Oficio.voice_id).
			if exact == "background" and peer == "1":
				continue
			if str(h[exact]) != str(c[exact]):
				out.append("player %s %s host %s client %s" % [peer, exact, h[exact], c[exact]])
	var hc: Dictionary = host.get("creatures", {})
	var cc: Dictionary = client.get("creatures", {})
	_diff_keys("creatures", hc, cc, out)
	for path: String in hc:
		if not cc.has(path):
			continue
		var h: Dictionary = hc[path]
		var c: Dictionary = cc[path]
		if str(h.id) != str(c.id):
			out.append("creature %s id host %s client %s" % [path, h.id, c.id])
		var gap: float = Vector2(h.x, h.y).distance_to(Vector2(c.x, c.y))
		if gap > CREATURE_PX:
			out.append("creature %s (%s) off by %.0f px" % [path, h.id, gap])
		for exact: String in ["hits", "asleep", "tangled"]:
			if str(h[exact]) != str(c[exact]):
				out.append("creature %s (%s) %s host %s client %s" % [path, h.id, exact, h[exact], c[exact]])
		if h.has("health") and (not c.has("health") or absf(float(h.health) - float(c.health)) > 0.01):
			out.append("creature %s (%s) health host %s client %s" % [path, h.id, h.get("health"), c.get("health")])
	var hi: Dictionary = host.get("pickups", {})
	var ci: Dictionary = client.get("pickups", {})
	_diff_keys("pickups", hi, ci, out)
	for item: String in hi:
		if ci.has(item) and (str(hi[item].id) != str(ci[item].id) or int(hi[item].count) != int(ci[item].count) or Vector2(hi[item].x, hi[item].y).distance_to(Vector2(ci[item].x, ci[item].y)) > 1.0):
			out.append("pickup %s host %s client %s" % [item, hi[item], ci[item]])
	var hs: Dictionary = host.get("site", {})
	var cs: Dictionary = client.get("site", {})
	if hs.is_empty() != cs.is_empty():
		out.append("site host %s client %s" % [hs, cs])
	elif not hs.is_empty():
		if absf(float(hs.progress) - float(cs.progress)) > PROGRESS_TOLERANCE:
			out.append("site progress host %.3f client %.3f" % [hs.progress, cs.progress])
		for exact: String in ["deposited", "party"]:
			if str(hs[exact]) != str(cs[exact]):
				out.append("site %s host %s client %s" % [exact, hs[exact], cs[exact]])
	var hr: Dictionary = host.get("raft", {})
	var cr: Dictionary = client.get("raft", {})
	if hr.is_empty() != cr.is_empty():
		out.append("raft host %s client %s" % [hr, cr])
	elif not hr.is_empty():
		if absf(float(hr.integrity) - float(cr.integrity)) > 0.5:
			out.append("raft integrity host %.1f client %.1f" % [hr.integrity, cr.integrity])
		if Vector2(hr.x, hr.y).distance_to(Vector2(cr.x, cr.y)) > 1.0:
			out.append("raft position host %s client %s" % [Vector2(hr.x, hr.y), Vector2(cr.x, cr.y)])
	var hx: Dictionary = host.get("crossings", {})
	var cx: Dictionary = client.get("crossings", {})
	_diff_keys("crossings", hx, cx, out)
	for crossing: String in hx:
		if not cx.has(crossing):
			continue
		if absf(float(hx[crossing].elapsed) - float(cx[crossing].elapsed)) > 1.5:
			out.append("crossing %s elapsed host %.1f client %.1f" % [crossing, hx[crossing].elapsed, cx[crossing].elapsed])
		if absf(float(hx[crossing].integrity) - float(cx[crossing].integrity)) > 0.5:
			out.append("crossing %s integrity host %.1f client %.1f" % [crossing, hx[crossing].integrity, cx[crossing].integrity])
		if str(hx[crossing].peers) != str(cx[crossing].peers):
			out.append("crossing %s riders host %s client %s" % [crossing, hx[crossing].peers, cx[crossing].peers])
	return out


func _diff_keys(what: String, host: Dictionary, client: Dictionary, out: PackedStringArray) -> void:
	var only_host: PackedStringArray = []
	var only_client: PackedStringArray = []
	for key: String in host:
		if not client.has(key):
			only_host.append("%s(%s)" % [key, host[key].get("id", "") if host[key] is Dictionary else ""])
	for key: String in client:
		if not host.has(key):
			only_client.append("%s(%s)" % [key, client[key].get("id", "") if client[key] is Dictionary else ""])
	if not only_host.is_empty():
		out.append("%s only on the host: %s" % [what, ", ".join(only_host.slice(0, 6))])
	if not only_client.is_empty():
		out.append("%s only on the client: %s" % [what, ", ".join(only_client.slice(0, 6))])


# --- the host -----------------------------------------------------------------------------------

func _host() -> void:
	shell.port = port
	shell.start_host()
	session = shell.session
	if not _check("start_host opened port %d" % port, session != null and not (session.multiplayer.multiplayer_peer is OfflineMultiplayerPeer)):
		return
	if not await _wait_for("a client in the lobby", func() -> bool: return session.roster.size() > 1, 120.0):
		return
	await _seconds(1.0)
	_check("begin_run started the run", session.begin_run())
	if not await _wait_run(20.0):
		return
	if not await _wait_for("the client's body here", func() -> bool: return _other() != 0 and _body(_other()) != null, 20.0):
		return
	_quiet_input()
	_note("run seed %s" % session.world_state.get("run_seed"))
	WeatherManager.sky.weather.rolls_enabled = false
	_hooked("calm weather pinned (no rolls)")
	_keep_up = true
	_keep_meters_up()
	var island_number: int = 0
	while island_number < max_islands:
		island_number += 1
		if not await _host_island(island_number):
			return
		var over := func() -> bool: return shell.flow == GameShell.Flow.SUMMARY
		var next := func() -> bool: return over.call() or (_island_index() > island_number and _ashore(_me()) and _ashore(_other()))
		if not await _host_crossing(island_number):
			return
		if not await _wait_for("the next island or the summary", next, 240.0):
			return
		if over.call():
			await _host_summary()
			return
	_note("stopped after %d islands" % max_islands)
	_flag("finished")


## Host: one island, from arrival to launch. False stops the run.
func _host_island(island_number: int) -> bool:
	var other: int = _other()
	var here := func() -> bool: return _ashore(_me()) and _ashore(other) and _island_index() == island_number
	if not await _wait_for("both ashore on island %d" % island_number, here, 120.0):
		_note("index %d, host ashore %s, client ashore %s" % [_island_index(), _ashore(_me()), _ashore(other)])
		return false
	_note("island %d: %s (index %d)" % [island_number, _island_id(), _island_index()])
	await _seconds(2.0)
	_flag("island_%d" % island_number, {"id": String(_island_id())})
	await _compare("island%d_arrival" % island_number)
	await _host_fight(island_number, &"land_crab", "crab")
	if island_number >= 3:
		await _host_fight(island_number, &"morena", "moray")
	var tiger := _creature_of(&"el_tigre")
	if tiger != null:
		await _host_tiger(island_number, tiger)
	await _host_pickup_and_eat(island_number)
	if island_number == 2:
		await _host_revive_and_give(island_number)
	if island_number == 3:
		if not await _host_rejoin(island_number):
			return false
	await _compare("island%d_after_play" % island_number)
	return await _host_build_and_launch(island_number)


## Host: a creature of `id` lands beside the client's player, who swings until it dies.
func _host_fight(island_number: int, id: StringName, tag: String) -> void:
	var other: int = _other()
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	if not _check("island %d: %s data loads" % [island_number, id], data != null):
		return
	var where: Vector2 = _body(other).global_position + Vector2(TILE * 0.8, 0.0)
	var creature := session.spawn_creature(data, where)
	var spawner := session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	if creature != null and spawner != null:
		creature.world = spawner.world
	if not _check("island %d: a %s spawned beside the client's player" % [island_number, id], creature != null):
		return
	_hooked("island %d: a %s at %s, beside the client's player" % [island_number, id, where])
	var kills_before: int = session.run_record.kills.get(id, 0)
	var pickups_before: int = session.pickups.get_child_count()
	var label: String = "%s%d" % [tag, island_number]
	_flag("fight_" + label, {"name": String(creature.name), "id": String(id)})
	var creature_id: int = creature.get_instance_id()
	var gone := func() -> bool:
		var still := instance_from_id(creature_id) as Creature
		return still == null or still.is_queued_for_deletion() or still.slain
	var killed: bool = await _wait_for("the client's player kills the %s" % id, gone, 60.0)
	if not killed and is_instance_valid(creature):
		_note("the %s at %s (state %d, %.0f health), the client's player at %s (%s, move %d)" % [id, creature.global_position, creature.state_id, creature.health_left, _body(other).global_position, "down" if _body(other).meters.downed else "up", _body(other).movement_state])
	_check("island %d: the client's swings killed the %s" % [island_number, id], killed)
	if killed:
		await _seconds(0.5)
		var loot: int = session.pickups.get_child_count() - pickups_before
		_note("island %d: %s loot pick-ups %d, kills %d -> %s" % [island_number, id, loot, kills_before, session.run_record.kills.get(id, 0)])
	var answered: Variant = await _wait_flag("fought_" + label, 30.0)
	if answered != null:
		_check("island %d: the client saw its %s die" % [island_number, id], bool((answered as Dictionary).get("saw_gone", false)), str(answered))
	await _compare("island%d_%s" % [island_number, tag])


## Host: the tiger is brought beside the client's player, who lands three blows; both sides must
## show the same health on its bar.
func _host_tiger(island_number: int, tiger: Creature) -> void:
	var other: int = _other()
	var before: float = tiger.health_left
	tiger.global_position = _body(other).global_position + Vector2(TILE * 0.8, 0.0)
	_hooked("island %d: el tigre (%.0f health) moved beside the client's player" % [island_number, before])
	_flag("tiger_%d" % island_number, {"name": String(session.get_path_to(tiger)), "health": before})
	var answered: Variant = await _wait_flag("tigered_%d" % island_number, 40.0)
	if answered == null:
		return
	if not is_instance_valid(tiger):
		_check("island %d: el tigre still here after three blows" % island_number, false)
		return
	_check("island %d: the client's blows hurt el tigre" % island_number, tiger.health_left < before, "%.0f -> %.0f" % [before, tiger.health_left])
	await _seconds(1.0)
	await _compare("island%d_tiger" % island_number)
	# Out of the way again, so it does not chew on the party while they build.
	tiger.global_position = _body(other).global_position + Vector2(TILE * 40.0, TILE * 40.0)


## Host: a pick-up lands at the client's player's feet and they take it; then a mango in their
## hands, which they eat.
func _host_pickup_and_eat(island_number: int) -> void:
	var other: int = _other()
	var player := _body(other)
	var ropes_before: int = player.inventory.count_id(&"rope")
	var item := session.spawn_pickup(&"rope", 1, player.global_position)
	_hooked("island %d: a rope at the client's player's feet" % island_number)
	_flag("pickup_%d" % island_number, {"name": String(item.name)})
	var took := func() -> bool: return player.inventory.count_id(&"rope") > ropes_before
	_check("island %d: the client's player picked up the rope" % island_number, await _wait_for("the rope taken", took, 20.0))
	player.meters.hunger = 40.0
	var mangos_before: int = player.inventory.count_id(&"mango")
	player.inventory.add(&"mango", 1)
	_hooked("island %d: the client's player at 40 hunger with a mango" % island_number)
	_flag("eat_%d" % island_number)
	var ate := func() -> bool: return player.inventory.count_id(&"mango") == mangos_before and player.meters.hunger > 41.0
	_check("island %d: the client's player ate the mango" % island_number, await _wait_for("the mango eaten", ate, 20.0), "hunger %.1f" % player.meters.hunger)
	await _wait_flag("ate_%d" % island_number, 20.0)


## Host: the host's player goes down; the client's player stands them up with a suero, then hands
## them a rope.
func _host_revive_and_give(island_number: int) -> void:
	var other: int = _other()
	var mine := _body(_me())
	mine.global_position = _body(other).global_position + Vector2(TILE * 0.5, 0.0)
	_body(other).inventory.add(&"suero_casero", 1)
	mine.meters.add(DataEnums.Meter.HEALTH, -1000.0)
	_hooked("island %d: the host's player down beside the client's player, who holds a suero" % island_number)
	if not _check("island %d: the host's player is down" % island_number, mine.meters.downed, "health %.1f, last stand %s" % [mine.meters.health, mine.meters.last_stand]):
		return
	await _seconds(0.5)
	await _compare("island%d_downed" % island_number)
	_flag("revive_%d" % island_number)
	var up := func() -> bool: return not mine.meters.downed and not mine.meters.dead
	_check("island %d: the client's suero stood the host's player up" % island_number, await _wait_for("the revive", up, 20.0), "health %.1f" % mine.meters.health)
	var ropes_before: int = mine.inventory.count_id(&"rope")
	_flag("give_%d" % island_number)
	var given := func() -> bool: return mine.inventory.count_id(&"rope") > ropes_before
	_check("island %d: the client's player handed the host's a rope" % island_number, await _wait_for("the rope handed", given, 20.0))
	await _wait_flag("gave_%d" % island_number, 20.0)


## Host: the client's program leaves the run for the title and joins again; its player, with what
## it carried and learned, is its own again under its new peer id.
func _host_rejoin(island_number: int) -> bool:
	var old: int = _other()
	var carried: String = JSON.stringify(_body(old).inventory.to_net())
	var learned: PackedInt32Array = Practica.of(_body(old)).to_net()
	_flag("rejoin_%d" % island_number)
	var dropped := func() -> bool: return session.is_dropped(old) or _other() != old
	_check("island %d: the host sees the client drop" % island_number, await _wait_for("the drop", dropped, 30.0))
	var back := func() -> bool: return _other() != 0 and _other() != old and _body(_other()) != null and not session.is_dropped(_other())
	if not _check("island %d: the client's player is back under a new peer" % island_number, await _wait_for("the rejoin", back, 60.0), "old %d, now %s" % [old, session.peer_ids()]):
		return false
	var other: int = _other()
	_check("island %d: it kept what it carried" % island_number, JSON.stringify(_body(other).inventory.to_net()) == carried, "%s -> %s" % [carried, JSON.stringify(_body(other).inventory.to_net())])
	_check("island %d: and what it learned" % island_number, Practica.of(_body(other)).to_net() == learned, "%s -> %s" % [learned, Practica.of(_body(other)).to_net()])
	_check("island %d: two players in the run" % island_number, session.peer_ids().size() == 2, str(session.peer_ids()))
	await _wait_flag("rejoined_%d" % island_number, 60.0)
	return true


## Host: no patrol, the raft built by both (the inputs handed out), and the client's launch.
func _host_build_and_launch(island_number: int) -> bool:
	var other: int = _other()
	for creature: Creature in _creatures():
		if creature.is_patrol() or (creature.data != null and creature.data.id == &"shore_soldier"):
			creature.queue_free()
	_hooked("island %d: the patrol and its squad taken away" % island_number)
	if _raft() == null:
		var site := _site()
		if not _check("island %d: a raft site or a raft is here" % island_number, site != null):
			return false
		var missing: Dictionary[StringName, int] = site.missing_items()
		for id: StringName in missing:
			_body(_me()).inventory.add(id, missing[id])
		for tag: int in site.missing_tags():
			var stand_in: StringName = _item_with_tag(tag)
			if not stand_in.is_empty():
				_body(other).inventory.add(stand_in, site.missing_tags()[tag])
		_hooked("island %d: the host's player holds %s, the client's player the tagged inputs %s" % [island_number, missing, site.missing_tags()])
		_body(_me()).global_position = site.global_position + Vector2(-TILE * 0.5, 0.0)
		_body(other).global_position = site.global_position + Vector2(TILE * 0.5, 0.0)
		_hooked("island %d: both players at the raft site" % island_number)
		_flag("build_%d" % island_number, {"site": String(session.get_path_to(site))})
		await _seconds(0.5)
		_intent(Vector2.ZERO, true)
		var built := func() -> bool: return _raft() != null
		var ok: bool = await _wait_for("the raft built on island %d" % island_number, built, 200.0)
		_intent()
		if not _check("island %d: both built the raft" % island_number, ok, "site progress %.2f, missing %s" % [site.progress() if is_instance_valid(site) else 1.0, site.missing_items() if is_instance_valid(site) else {}]):
			return false
		await _seconds(1.0)
		await _compare("island%d_raft" % island_number)
	var raft := _raft()
	raft.integrity = 100.0
	_body(_me()).global_position = raft.global_position + Vector2(-TILE * 0.5, 0.0)
	_body(other).global_position = raft.global_position + Vector2(TILE * 0.5, 0.0)
	_hooked("island %d: both beside the raft at 100" % island_number)
	_flag("launch_%d" % island_number)
	var routes := session.get_node(^"Routes") as IslandRoutes
	var heard: Array[String] = []
	routes.launch_seen.connect(func(_id: StringName, peer: int) -> void: heard.append("seen %d" % peer))
	routes.launch_refused.connect(func(_id: StringName, peer: int) -> void: heard.append("refused %d" % peer))
	routes.route_started.connect(func(_id: StringName, peers: Array[int]) -> void: _note("route started with %s; host at %s, client at %s, raft at %s" % [peers, _body(_me()).global_position, _body(other).global_position, raft.global_position if is_instance_valid(raft) else Vector2.INF]))
	var gone := func() -> bool: return session.has_left(_me()) and session.has_left(other)
	var ok: bool = await _wait_for("the launch", gone, 40.0)
	if not ok:
		_note("launch report: %s; heard %s" % [_launch_report(other), heard])
	return _check("island %d: the client's launch carried both" % island_number, ok)


func _launch_report(peer: int) -> String:
	var routes := session.get_node(^"Routes") as IslandRoutes
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var sender := _body(peer)
	var parts: PackedStringArray = []
	parts.append("discovered %s" % routes.is_discovered(&"raft"))
	parts.append("left %s" % routes.has_left(peer))
	parts.append("anchor %s" % routes._anchor(route, sender))
	parts.append("can_start %s" % RouteLauncher.can_start(route, sender))
	parts.append("refused %s" % routes.raft_refused(route))
	var seer: Creature = LaunchSight.seen_in(session, sender.global_position)
	parts.append("seen by %s" % (seer.data.id if seer != null else &"nobody"))
	parts.append("sender at %s, raft at %s" % [sender.global_position, _raft().global_position if _raft() != null else Vector2.INF])
	return ", ".join(parts)


func _item_with_tag(tag: int) -> StringName:
	for id: StringName in [&"driftwood", &"rope", &"inner_tube", &"tire", &"plastic_jug", &"cloth", &"tarp", &"hardwood", &"nails", &"resin"]:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item != null and item.tags.has(tag):
			return id
	return &""


## Host: the crossing after island `island_number`.
func _host_crossing(island_number: int) -> bool:
	var launched := func() -> bool: return not shell.crossings.is_empty() or shell.flow == GameShell.Flow.SUMMARY
	if not await _wait_for("the crossing", launched, 20.0):
		return false
	if shell.flow == GameShell.Flow.SUMMARY:
		return true
	var crossing := shell.crossings[0] as Crossing
	if quiet_sea or island_number <= QUIET_CROSSINGS:
		crossing.plan = CrossingPlan.create(QUIET_CROSSING_S)
		_hooked("crossing %d: a quiet %d s sea" % [island_number, int(QUIET_CROSSING_S)])
	else:
		_note("crossing %d: the rolled sea, %.0f s, %d beats" % [island_number, crossing.plan.length_s, crossing.plan.events.size()])
	await _seconds(8.0)
	if is_instance_valid(crossing) and not crossing.finished:
		await _compare("crossing%d_mid" % island_number)
	return true


## Host: on the riders' meters and the raft, every second, while the run lasts: the run checks
## replication, not survival.
func _keep_meters_up() -> void:
	while _keep_up and not done:
		await _seconds(1.0)
		if _hooks_held or session == null or not is_instance_valid(session):
			continue
		for peer: int in session.peer_ids():
			var player := _body(peer)
			if player == null or player.meters.dead or player.meters.downed or player.meters.last_stand:
				continue
			for meter: String in ["thirst", "hunger"]:
				if float(player.meters.get(meter)) < 30.0:
					player.meters.set(meter, 80.0)
			if player.meters.health < 50.0:
				player.meters.health = minf(player.meters.health_max, 80.0)
			if player.meters.energy < 30.0:
				player.meters.energy = 80.0
		for node: Node in shell.crossings:
			var crossing := node as Crossing
			if crossing != null and is_instance_valid(crossing) and not crossing.finished and crossing.integrity.value < 60.0:
				crossing.integrity.repair(40.0)
				crossing.touch()


func _host_summary() -> void:
	_keep_up = false
	var shown := func() -> bool: return shell.flow == GameShell.Flow.SUMMARY
	_check("the host shows the summary", await _wait_for("the summary", shown, 30.0))
	var answered: Variant = await _wait_flag("summary_client", 60.0)
	if answered != null:
		_check("the client shows the summary too", int((answered as Dictionary).get("flow", -1)) == GameShell.Flow.SUMMARY, str(answered))
	_flag("finished")


func _wait_run(timeout_s: float) -> bool:
	var ready := func() -> bool:
		if shell.flow != GameShell.Flow.RUN or shell.session == null:
			return false
		session = shell.session
		return session.body(session.multiplayer.get_unique_id()) != null
	return await _wait_for("the run", ready, timeout_s)


# --- the client ---------------------------------------------------------------------------------

func _client() -> void:
	shell._join("127.0.0.1", port)
	NetManager.host_lost.connect(func() -> void: _note("the host was lost (flow %d)" % shell.flow))
	if not await _wait_run(120.0):
		return
	_check("joined 127.0.0.1:%d and in the run" % port, not session.multiplayer.is_server())
	_quiet_input()
	var island_number: int = 0
	while island_number < max_islands:
		island_number += 1
		var flagged: Variant = await _wait_flag_or_finish("island_%d" % island_number, 400.0)
		if flagged == null:
			break
		_quiet_input()
		_check("island %d: the client is on %s too" % [island_number, flagged.id], String(_island_id()) == str(flagged.id), String(_island_id()))
		await _client_fight("crab%d" % island_number)
		if island_number >= 3:
			await _client_fight("moray%d" % island_number)
		await _client_tiger(island_number)
		await _client_pickup_and_eat(island_number)
		if island_number == 2:
			await _client_revive_and_give(island_number)
		if island_number == 3:
			if not await _client_rejoin(island_number):
				return
		if not await _client_build_and_launch(island_number):
			return
	var finished: Variant = await _wait_flag_or_finish("finished", 300.0)
	_flag("summary_client", {"flow": shell.flow})
	if finished == null:
		await _wait_flag("finished", 60.0)


## Waits for the host's flag, answering snapshot requests meanwhile; null once the summary shows
## or the host says it is finished.
func _wait_flag_or_finish(flag_name: String, timeout_s: float) -> Variant:
	var until: int = Time.get_ticks_msec() + int(timeout_s * 1000.0 / speed)
	while Time.get_ticks_msec() < until:
		_answer_snapshots()
		var got: Variant = _read_flag(flag_name)
		if got != null:
			return got
		if _read_flag("finished") != null or shell.flow == GameShell.Flow.SUMMARY:
			if shell.flow == GameShell.Flow.SUMMARY:
				_flag("summary_client", {"flow": shell.flow})
			return null
		await get_tree().physics_frame
	_check("in time: the host's '%s'" % flag_name, false, "%.0f s" % timeout_s)
	return null


func _client_seconds(seconds: float) -> void:
	var until: int = Time.get_ticks_msec() + int(seconds * 1000.0 / speed)
	while Time.get_ticks_msec() < until:
		_answer_snapshots()
		await get_tree().physics_frame


func _client_wait(what: String, ready: Callable, timeout_s: float) -> bool:
	var until: int = Time.get_ticks_msec() + int(timeout_s * 1000.0 / speed)
	while Time.get_ticks_msec() < until:
		_answer_snapshots()
		if ready.call():
			return true
		await get_tree().physics_frame
	return _check("in time: %s" % what, false, "%.0f s" % timeout_s)


func _client_fight(label: String) -> void:
	var flagged: Variant = await _wait_flag_or_finish("fight_" + label, 60.0)
	if flagged == null:
		return
	var creature_name: String = str(flagged.name)
	var seen := func() -> bool: return _creature(creature_name) != null
	if not await _client_wait("the %s here" % flagged.id, seen, 10.0):
		_flag("fought_" + label, {"saw_gone": false, "why": "never saw it"})
		return
	var swings: int = 0
	var gone := func() -> bool:
		var creature := _creature(creature_name)
		return creature == null or creature.slain
	# The creature moves (its brain runs on the host): the player steps up to it before each swing.
	var reach_px: float = TILE * 0.9
	while not gone.call() and swings < 60:
		var creature := _creature(creature_name)
		var me := _body(_me())
		var gap: Vector2 = creature.global_position - me.global_position
		if gap.length() > reach_px:
			_intent(gap.normalized())
			await _client_seconds(0.1)
			continue
		_intent()
		session.attack()
		swings += 1
		await _client_seconds(0.9)
	_intent()
	await _client_seconds(0.5)
	_flag("fought_" + label, {"saw_gone": gone.call(), "swings": swings})


func _client_tiger(island_number: int) -> void:
	# The host only flags a tiger on an island that has one; never wait long for it.
	var flagged: Variant = null
	for i: int in 20:
		_answer_snapshots()
		flagged = _read_flag("tiger_%d" % island_number)
		if flagged != null or _read_flag("pickup_%d" % island_number) != null:
			break
		await _client_seconds(0.1)
	if flagged == null:
		return
	await _client_seconds(1.0)
	for i: int in 3:
		session.attack()
		await _client_seconds(1.0)
	_flag("tigered_%d" % island_number)


func _client_pickup_and_eat(island_number: int) -> void:
	var flagged: Variant = await _wait_flag_or_finish("pickup_%d" % island_number, 60.0)
	if flagged == null:
		return
	var item_name: String = str(flagged.name)
	var here := func() -> bool: return session.pickups.get_node_or_null(NodePath(item_name)) != null
	await _client_wait("the rope here", here, 10.0)
	var ropes_before: int = _body(_me()).inventory.count_id(&"rope")
	_intent(Vector2.ZERO, true)
	var took := func() -> bool: return _body(_me()).inventory.count_id(&"rope") > ropes_before
	_check("island %d: the client sees the rope in its hands" % island_number, await _client_wait("the rope in hand here", took, 20.0))
	_intent()
	if await _wait_flag_or_finish("eat_%d" % island_number, 30.0) == null:
		return
	var has_mango := func() -> bool: return _body(_me()).inventory.count_id(&"mango") > 0
	if await _client_wait("the mango in hand here", has_mango, 10.0):
		var slot: int = _slot_of(&"mango")
		var item := _body(_me()).inventory.item_for(&"mango")
		var use_index: int = 0
		if item != null:
			for i: int in item.uses.size():
				if item.uses[i] != null and item.uses[i].action == ItemUseData.UseAction.EAT:
					use_index = i
					break
		session.use_item(slot, use_index)
		var ate := func() -> bool: return _body(_me()).inventory.count_id(&"mango") == 0
		_check("island %d: the client sees the mango eaten" % island_number, await _client_wait("the mango gone here", ate, 10.0))
	_flag("ate_%d" % island_number)


func _client_rejoin(island_number: int) -> bool:
	if await _wait_flag_or_finish("rejoin_%d" % island_number, 60.0) == null:
		return false
	var old: int = _me()
	shell.back_to_title()
	session = null
	await get_tree().create_timer(2.0).timeout
	_check("island %d: the client left for the title" % island_number, shell.flow == GameShell.Flow.TITLE, str(shell.flow))
	shell._join("127.0.0.1", port)
	if not await _wait_run(60.0):
		return false
	_quiet_input()
	_check("island %d: the client is back in the run as a new peer on %s" % [island_number, _island_id()], _me() != old and String(_island_id()).begins_with("reef"), "%d -> %d" % [old, _me()])
	await _client_seconds(1.0)
	_flag("rejoined_%d" % island_number)
	return true


func _client_revive_and_give(island_number: int) -> void:
	if await _wait_flag_or_finish("revive_%d" % island_number, 60.0) == null:
		return
	var down := func() -> bool: return _body(1) != null and _body(1).meters.downed
	_check("island %d: the client sees the host's player down" % island_number, await _client_wait("the host down here", down, 10.0))
	var slot: int = _slot_of(&"suero_casero")
	var item := _body(_me()).inventory.item_for(&"suero_casero")
	var use_index: int = UsePlan.first_reviving_use(item, true) if item != null else -1
	if _check("island %d: the client holds a suero with a reviving use" % island_number, slot >= 0 and use_index >= 0, "slot %d, use %d" % [slot, use_index]):
		session.use_item(slot, use_index, 1)
		var up := func() -> bool: return _body(1) != null and not _body(1).meters.downed
		_check("island %d: the client sees the host's player up" % island_number, await _client_wait("the host up here", up, 20.0))
	if await _wait_flag_or_finish("give_%d" % island_number, 30.0) == null:
		return
	var rope_slot: int = _slot_of(&"rope")
	if _check("island %d: the client holds a rope to give" % island_number, rope_slot >= 0):
		session.give_item(rope_slot, 1)
	await _client_seconds(1.0)
	_flag("gave_%d" % island_number)


func _slot_of(id: StringName) -> int:
	var slots: Array = _body(_me()).inventory.slots
	for i: int in slots.size():
		if slots[i] != null and slots[i].item_id == id:
			return i
	return -1


func _client_build_and_launch(island_number: int) -> bool:
	var flagged: Variant = null
	var until: int = Time.get_ticks_msec() + int(120.0 * 1000.0 / speed)
	while Time.get_ticks_msec() < until:
		_answer_snapshots()
		flagged = _read_flag("build_%d" % island_number)
		if flagged != null or _read_flag("launch_%d" % island_number) != null:
			break
		await get_tree().physics_frame
	if flagged != null:
		await _client_seconds(0.5)
		_intent(Vector2.ZERO, true)
		var built := func() -> bool: return _raft() != null
		_check("island %d: the client sees the raft built" % island_number, await _client_wait("the raft here", built, 200.0))
		_intent()
	if await _wait_flag_or_finish("launch_%d" % island_number, 60.0) == null:
		return false
	var beside := func() -> bool: return _raft() != null and _body(_me()).global_position.distance_to(_raft().global_position) < TILE * 1.5
	if not await _client_wait("beside the raft here", beside, 20.0):
		return false
	await _client_seconds(0.5)
	session.start_route(&"raft")
	var gone := func() -> bool: return session.has_left(_me())
	return _check("island %d: the client's launch took it to sea" % island_number, await _client_wait("at sea here", gone, 30.0))


func _report_and_quit() -> void:
	if done:
		return
	done = true
	var errors: PackedStringArray = collector.error_list()
	for text: String in errors:
		print("COOPRUN engine error: ", text)
	_check("no engine or script errors logged", errors.is_empty(), "%d error(s)" % errors.size())
	print("COOPRUN summary %s: %d passed, %d failed" % [mode, passes, fails])
	get_tree().quit(0 if fails == 0 else 1)
