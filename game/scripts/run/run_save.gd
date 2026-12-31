class_name RunSave
extends RefCounted
## la-pausa-larga: the one solo run kept beside the profile, so it can stop and go on another day.
## The file holds the run as it reached the island it is on (`arrival`) and what the stay has cost since
## (`now`). Going on begins that island again with what was lost still lost and what was gained not kept
## (`worst`), so stopping never undoes anything. la-obra-perdida: the work done there is lost too, so most of what
## it cost the body comes back with it. A run that ends takes its file with it.

const FILE_NAME: String = "viaje.cfg"
const SECTION: String = "viaje"
const FORMAT: int = 1
## que-viaje-es: of a run that is not normal. A copy from before kinds does not read it, and so never pays for a
## clave as if it were a normal run.
const KIND_FORMAT: int = 2
## What is good to have much of: the least of the two is kept. Energy has its own rule (`_own_worst`).
const GOOD_METERS: Array[StringName] = [&"thirst", &"hunger", &"morale", &"health", &"health_max", &"morale_ceiling", &"free_revives"]
## la-obra-perdida: what the work of a stay is paid with, of a player's and of a companion's.
const WORK_METERS: Array[StringName] = [&"thirst", &"hunger", &"energy"]
const COMPANION_WORK: Array[String] = ["thirst", "hunger"]
## el-cuerpo-no-se-repite: the part of the state that holds the lines read (RecuerdosKeeper.NODE_NAME).
const HEARD_PART: StringName = &"Recuerdos"
const COMPANION_GOOD: Array[String] = ["health", "thirst", "hunger", "flask", "doses"]

## Off in a game shell that a test, a bot or a recording runs: only the game itself keeps runs.
static var enabled: bool = false
## This launch of the game, in the file it writes.
static var _writer: String = ""
## guardar-sin-tirones: the saves on their way to the disk: path -> WorkerThreadPool task (main thread only).
static var _on_the_way: Dictionary[String, int] = {}

var path: String = ""
var tuning: RunSaveTuning = RunSaveTuning.standard()
## que-viaje-es: what is said of the run beside it, written with every save: its kind, date and name (RunKind).
## Empty reads as a normal run.
var about: Dictionary = {}


func _init(profile_path: String) -> void:
	# Two installs of settings (the tests', two people's) each have their own.
	var stem: String = profile_path.get_file().trim_suffix(Perfil.FILE_NAME)
	path = profile_path.get_base_dir().path_join(stem + _file_name())


func _file_name() -> String:
	return FILE_NAME


static func writer() -> String:
	if _writer.is_empty():
		_writer = "%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	return _writer


## The run kept, or empty: {format, arrival, now, writer, open, at, version}. la-bitacora-larga: `version` is the
## game's that wrote it last (missing in a file from before), so an update can tell that another build drew the
## island; nothing reads it yet.
func read() -> Dictionary:
	settle(path)
	SafeConfig.hold(path)
	var config := SafeConfig.open(path, _reads)
	SafeConfig.let_go(path)
	return config.get_value(SECTION, "run") if config != null else {}


## Whether another copy of the game is playing the run kept here.
func in_use(kept: Dictionary) -> bool:
	return not kept.is_empty() and kept["open"] and kept["writer"] != writer() \
			and absf(Time.get_unix_time_from_system() - float(kept["at"])) < tuning.silent_after_s


## aunque-se-vaya-la-luz: whether `log` (Perfil.run_log) already has the end of the run kept: the game died
## at the summary, before this file was deleted. Seeds can come up again, so an end counts from the file's
## last save on (the log keeps whole seconds). One marked `cut` is a guest's who lost the host: that run may
## go on.
func has_ended(kept: Dictionary, log: Array[Dictionary]) -> bool:
	if kept.is_empty():
		return false
	var key: int = kept.get("about", {}).get(RunKind.ID_KEY, 0)
	if key == 0:
		key = kept["arrival"]["seed"]
	return log.any(func(entry: Dictionary) -> bool:
		return entry.get("run", 0) == key and entry.get("at", -1) >= int(kept["at"]) and not entry.get("cut", false))


## Keeps the run. `open`: it goes on being played. False when the disk refuses.
func write(arrival: Dictionary, now: Dictionary, open: bool) -> bool:
	settle(path)
	return _put(_text(arrival, now, open), path, writer())


## guardar-sin-tirones: keeps the run while it goes on being played, the disk's part (fourteen milliseconds on
## Windows) on a thread. Whatever else is asked of the file waits for it. Nobody is told when the disk
## refuses: the next save tries again.
func write_behind(arrival: Dictionary, now: Dictionary) -> void:
	settle(path)
	# Text before it leaves: the thread shares nothing with the run.
	_on_the_way[path] = WorkerThreadPool.add_task(_put.bind(_text(arrival, now, true), path, writer()), true, "run save")


## Whether a save of this file is still on its way.
func is_busy() -> bool:
	return _on_the_way.has(path) and not WorkerThreadPool.is_task_completed(_on_the_way[path])


## Waits for the save of the file at `of_path` still on its way, if any.
static func settle(of_path: String) -> void:
	if _on_the_way.has(of_path):
		WorkerThreadPool.wait_for_task_completion(_on_the_way[of_path])
		_on_the_way.erase(of_path)


func _text(arrival: Dictionary, now: Dictionary, open: bool) -> String:
	var config := ConfigFile.new()
	var format: int = FORMAT if about.get(RunKind.KIND_KEY, RunKind.Kind.NORMAL) == RunKind.Kind.NORMAL else KIND_FORMAT
	config.set_value(SECTION, "run", {"format": format, "arrival": arrival, "now": now, "about": about, "writer": writer(),
			"open": open, "at": Time.get_unix_time_from_system(), "version": NetVersion.version()})
	return config.encode_to_text()


static func _put(text: String, to: String, by: String) -> bool:
	SafeConfig.hold(to)
	var done: Error = SafeConfig.save_text(text, to, _reads, by)
	SafeConfig.let_go(to)
	return done == OK


## The run is over: nothing of it can be gone on with.
func forget() -> void:
	settle(path)
	SafeConfig.hold(path)
	for end: String in SafeConfig.ALL_ENDS:
		if FileAccess.file_exists(path + end):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))
	SafeConfig.let_go(path)


## que-viaje-es: deletes the copies beside the file that a copy of the game from before kinds could read
## (FORMAT), and so fall back on.
func forget_older() -> void:
	settle(path)
	SafeConfig.hold(path)
	for end: String in [SafeConfig.BACKUP, SafeConfig.SESSION, SafeConfig.TMP]:
		var config := ConfigFile.new()
		if not FileAccess.file_exists(path + end) or config.load(path + end) != OK:
			continue
		var kept: Variant = config.get_value(SECTION, "run", null)
		if kept is Dictionary and kept.get("format") == FORMAT:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path + end))
	SafeConfig.let_go(path)


## The run to go on with: `kept["arrival"]` with everything the stay on the island cost.
func worst(kept: Dictionary) -> Dictionary:
	var run: Dictionary = (kept["arrival"] as Dictionary).duplicate(true)
	var now: Dictionary = kept["now"]
	run["about"] = (kept.get("about", {}) as Dictionary).duplicate()
	_own_worst(run["state"], now)
	var left: Dictionary = (now["items"] as Dictionary).duplicate(true)
	run["bag"] = _still_there(run["bag"], left, left)
	_shared_worst(run, now, left)
	run["captive"] = now["captive"]
	return run


# One player's part of the state: what ails them is what ails them now; what keeps them alive is the
# least of the two.
static func _own_worst(state: Dictionary, now: Dictionary) -> void:
	var before: Dictionary = state[RunSnapshot.METERS]
	var after: Dictionary = (now["meters"] as Dictionary).duplicate(true)
	for meter: StringName in GOOD_METERS:
		after[meter] = minf(before[meter], after[meter]) if before[meter] is float else mini(before[meter], after[meter])
	# el-sueno-cunde: what lying down gave since the landing is kept: its hours stay spent, and
	# its thirst and hunger but for what _work_back gives below. What a meal gave is not, for the meal is there again.
	var slept_back: float = maxf(after.get(&"rested", 0.0) - before.get(&"rested", 0.0), 0.0)
	after[&"energy"] = minf(before[&"energy"] + slept_back, after[&"energy"])
	# la-obra-perdida: not to whoever lies dying, for closing the game saves nobody.
	if not after.get(&"downed", false) and not after.get(&"last_stand", false):
		for meter: StringName in WORK_METERS:
			after[meter] = _work_back(before[meter], after[meter])
	# lo-que-dice-la-tarjeta: the run's claims are the arrival's, and so is what the player's line reads of them.
	after[&"gains_taken"] = before.get(&"gains_taken", PackedInt32Array())
	state[RunSnapshot.METERS] = after
	state[&"timed"] = now["timed"]
	state[RunSnapshot.PLAYER][&"falls"] = now["falls"]
	# los-recuerdos-hablan: what has spoken on this island too (a file from before has no such list).
	if now.get("keepsakes_heard") is Array:
		state[RunSnapshot.PLAYER][&"keepsakes_heard"] = now["keepsakes_heard"]
	var lent: Dictionary = state.get(RunSnapshot.OFICIO, {}).get(&"_lent", {})
	for id: StringName in lent:
		lent[id] = mini(lent[id], now["lent"].get(id, 0))


# la-obra-perdida: `now`, or the share of the landing's that whoever goes on has at the least.
static func _work_back(landed: float, now: float) -> float:
	return maxf(now, landed * RunSaveTuning.standard().work_back_share)


# Everything else, `left` being what is still about of what was brought.
func _shared_worst(run: Dictionary, now: Dictionary, left: Dictionary) -> void:
	var landing: Dictionary = run["landing"]
	if not landing.is_empty():
		landing["cargo"] = _still_there(landing["cargo"], left, left)
		landing["raft"] = minf(landing["raft"], now["raft"])
		landing["heavy"] = _heavy_still_there(landing.get("heavy", []), left)
		# el-almendron-flotante: a carrier that brought the party and has left the shore since stays gone.
		var gone: Array = now.get("carriers_gone", [])
		landing["results"] = landing["results"].filter(func(result: Dictionary) -> bool: return not gone.has(result[&"route_id"]))
		# fogon-a-bordo: and of the stew that crossed, what is still about.
		if now.get("pots_counted", false):
			for result: Dictionary in landing["results"]:
				_stove_still_there(result.get(&"stove", {}), left)
	_companions(run["state"][&"members"], now["members"], run["state"][RunSnapshot.RECORD][&"flags"])
	for id: StringName in tuning.kept_flags:
		if now["flags"].has(id):
			run["state"][RunSnapshot.RECORD][&"flags"][id] = true
	# el-cuerpo-no-se-repite: nobody reads again what was said on the island (a run kept before does not say).
	if now.has("heard") and run["state"].has(HEARD_PART):
		run["state"][HEARD_PART][&"_heard"] = now["heard"]
	if now.has("signs_read") and run["state"].has(HEARD_PART):
		run["state"][HEARD_PART][&"signs_read"] = now["signs_read"]
	run["sky"] = now["sky"]
	run["squall"] = now.get("squall", {})
	run["storm_passed"] = now.get("storm_passed", false)
	run["raft_tied"] = now.get("raft_tied", false)
	run["leftovers"] = now.get("leftovers", {})
	run["storm_carriers"] = now.get("storm_carriers", {})
	run["mile"] = clampi(now.get("mile", 0), 0, Journey.total_miles() - 1)
	run["played_s"] = now["played_s"]
	run["stay_s"] = now["stay_s"]


# Of `stacks`, what `left` still holds ({id: {count, uses, spoil}}), taking it out of `left`.
# lo-que-iba-en-la-balsa, la-tela-de-la-jaba: a bundle opened since, in a cajón or a bag, also gives
# back what opening it left (the cloth, the empty cooler), which no list of what was brought names: out
# of `spare`, the party's count when `left` is one player's share.
static func _still_there(stacks: Array, left: Dictionary, spare: Dictionary = {}) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for stack: Dictionary in stacks:
		var kept: Dictionary = stack.duplicate(true)
		var rest: Dictionary = left.get(stack[&"item_id"], {"count": 0, "uses": 0, "spoil": 0.0})
		kept[&"count"] = mini(stack[&"count"], rest["count"])
		if kept[&"count"] <= 0:
			# A bundle that was opened gives back what of it is still about.
			out.append(_empty())
			out.append_array(_still_there(stack[&"bundle"], left).filter(func(each: Dictionary) -> bool: return each[&"count"] > 0))
			if not stack[&"bundle"].is_empty():
				var leaves: StringName = Jaba.kind_for(stack[&"item_id"]).leaves_item_id
				if _take(spare, leaves):
					var rag: Dictionary = _empty()
					rag[&"item_id"] = leaves
					rag[&"count"] = 1
					out.append(rag)
			continue
		rest["count"] -= kept[&"count"]
		kept[&"uses_left"] = int(minf(stack[&"uses_left"], rest["uses"]))
		kept[&"spoil_left_s"] = minf(stack[&"spoil_left_s"], rest["spoil"])
		kept[&"bundle"] = _still_there(stack[&"bundle"], left)
		out.append(kept)
	return out


# Of the heavy finds `ids` that came beside the raft, those `left` still holds.
static func _heavy_still_there(ids: Array, left: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in ids:
		var rest: Dictionary = left.get(id, {"count": 0})
		if rest["count"] > 0:
			rest["count"] -= 1
			out.append(id)
	return out


# Of a stove's pot and stew as they crossed (RaftStove.to_sea), what `left` still holds, taking it out.
static func _stove_still_there(stove: Dictionary, left: Dictionary) -> void:
	if stove.is_empty():
		return
	stove["mounted"] = stove.get("mounted", false) and _take(left, CalderoTable.standard().pot_item_id)
	var ids: Array[StringName] = []
	var fresh: Array[float] = []
	var was: Array = stove.get("ids", [])
	for i: int in was.size():
		if stove["mounted"] and _take(left, was[i]):
			ids.append(was[i])
			fresh.append(stove["fresh"][i] if i < stove.get("fresh", []).size() else -1.0)
	stove["ids"] = ids
	stove["fresh"] = fresh
	var portions: int = 0
	while portions < stove.get("portions", 0) and _take(left, stove.get("dish", &"")):
		portions += 1
	stove["portions"] = portions


# One `id` out of `left`; false when there is none.
static func _take(left: Dictionary, id: StringName) -> bool:
	if not left.has(id) or left[id]["count"] <= 0:
		return false
	left[id]["count"] -= 1
	return true


static func _empty() -> Dictionary:
	return RunSnapshot.stacks_out([InventorySlot.new()] as Array[InventorySlot])[0]


# Whoever came to the island with the party and has died, or been left, since then stays so.
static func _companions(members: Dictionary, now: Dictionary, flags: Dictionary) -> void:
	for id: StringName in members:
		if not now.has(id):
			continue
		var member: Dictionary = members[id]
		var later: Dictionary = now[id]
		if member[&"fate"] != EndingRoleData.NpcEndState.ANY:
			continue
		if later[&"fate"] == EndingRoleData.NpcEndState.DIED:
			member[&"fate"] = later[&"fate"]
			member[&"where"] = later[&"where"]
			member[&"state"] = later[&"state"]
			flags.erase(StringName(CompanionKeeper.ALIVE_FLAG % id))
			continue
		for key: String in COMPANION_GOOD:
			if member[&"state"].has(key) and later[&"state"].has(key):
				var landed: float = member[&"state"][key]
				member[&"state"][key] = minf(landed, later[&"state"][key])
				if key in COMPANION_WORK:
					member[&"state"][key] = _work_back(landed, member[&"state"][key])
		member[&"state"]["statuses"] = later[&"state"].get("statuses", member[&"state"].get("statuses", []))
		# un-si-es-un-si: whoever asked to stay asks once a run. The morale that a "yes" cost stays spent, so the
		# "yes" stays given.
		member[&"stay_asked"] = later.get(&"stay_asked", member.get(&"stay_asked", false))


static func _reads(config: ConfigFile) -> bool:
	var kept: Variant = config.get_value(SECTION, "run", null)
	return kept is Dictionary and kept.get("format") in [FORMAT, KIND_FORMAT] and kept.get("about", {}) is Dictionary and kept.get("arrival") is Dictionary and kept.get("now") is Dictionary
