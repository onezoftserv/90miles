extends GutTest
## lo-mismo-pa-todos, by hand: the same island on every peer, compared property by property. For each
## island look (`worlds`) a host and a client land on it in real shells (ShellHarness) with every set
## piece that fits, the host's players use whatever can be used, somebody joins late and the first client
## leaves and comes back. Every script variable, place and visibility under the session and the island is
## then compared between two peers, and each kind of difference is one "MIRROR" line. It asserts only that
## everyone lands: much differs by design (host-only rules, clocks, each player's own things), so read
## the lines, "C-LATE" (client against late joiner) first. About a minute an island:
##   MIRROR=mangrove_maze: godot --headless --path game -s res://addons/gut/gut_cmdln.gd -gconfig= \
##     -gtest=res://tests/manual/coop_mirror_probe.gd -gexit | grep MIRROR
## `MIRROR` is one "island:variant" (all of them when unset); `CHOICE=n` picks other set-piece choices.
## `SEA=1` compares the crossing out of that island instead (a fitted raft that meets every encounter,
## the bale and the bottle): fresh, with everything taken, with a joiner and a rejoined rider.

const LAND_S: float = 40.0
var shells: ShellHarness

func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)

func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	SetPieceSites.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()

static func worlds() -> Array:
	var only: String = OS.get_environment("MIRROR")
	var all: Array = [["sandbar", ""], ["sandbar", "gemelos"], ["coast_cay", ""], ["coast_cay", "caserio"], ["lighthouse_caridad", ""], ["lighthouse_caridad", "apagado"], ["mangrove_maze", ""], ["mangrove_maze", "rio"], ["reef_traps", ""], ["reef_traps", "hoyo"], ["rock_colony", ""], ["rock_colony", "cantera"], ["storm_family", ""], ["storm_family", "hotel"], ["final_sandbar", ""], ["final_sandbar", "boya"]]
	return all if only.is_empty() else all.filter(func(w: Array) -> bool: return ("%s:%s" % w) == only)

func test_mirror(w: Variant = use_parameters(worlds())) -> void:
	var chain := StringName(w[0])
	var variant := StringName(w[1])
	ChainVariants.pin(chain, variant)
	for path: String in DirAccess.get_files_at("res://resources/set_pieces"):
		if path.ends_with(".tres"):
			SetPieceSites.pin(StringName(path.get_basename()), true)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo)
	papo.session.sky = null
	assert_true(await shells.begin_run(), "in the run")
	if host.travel.history.current_id() != chain:
		host.travel.travel(chain)
	var here := func(s: GameShell) -> bool:
		return s.flow == GameShell.Flow.RUN and s.travel != null and s.travel.history.current_id() == chain and is_instance_valid(s.island) and s.session.body(shells.peer_id(s)) != null
	assert_true(await shells.wait(func() -> bool: return here.call(host) and here.call(papo), LAND_S), "both there")
	shells.silence_input()
	if OS.get_environment("SEA") == "1":
		await _at_sea(w, host, papo)
		return
	print("MIRROR world %s:%s variant %s hash" % [chain, variant, ChainVariants.variant_id(host.island.layout)])
	await _run(host, 3.0)
	_mirror("%s:%s H-C fresh" % w, host, papo)
	var used: Array[String] = await _use_everything(host)
	print("MIRROR used ", used)
	await _run(host, 6.0)
	_mirror("%s:%s H-C used" % w, host, papo)
	var tito := shells.add_client("Tito")
	tito.session.sky = null
	assert_true(await shells.wait(func() -> bool: return here.call(tito), LAND_S), "Tito lands")
	shells.silence_input()
	await _run(host, 4.0)
	_mirror("%s:%s C-LATE" % w, papo, tito)
	shells.go_home(papo)
	await _run(host, 2.0)
	shells.rejoin(papo)
	papo.session.sky = null
	assert_true(await shells.wait(func() -> bool: return here.call(papo), LAND_S), "Papo is back")
	shells.silence_input()
	await _run(host, 4.0)
	_mirror("%s:%s H-BACK" % w, host, papo)
	_mirror("%s:%s LATE-BACK" % w, tito, papo)

# The crossing out of the island, with a plan that holds one of everything (SEA=1).
func _at_sea(w: Array, host: GameShell, papo: GameShell) -> void:
	var riders: Array[int] = host.session.peer_ids()
	var routes := host.session.get_node(^"Routes") as IslandRoutes
	var fitted: Array[StringName] = [&"raft_fogon", &"raft_vela", &"raft_toldo", &"raft_farol"]
	for shell: GameShell in [host, papo]:
		shell.island.beach_raft(100.0)
	routes.departure_fittings[&"raft"] = fitted
	routes.receive_departure.rpc(&"raft", riders)
	routes._depart(&"raft", riders)
	var path := NodePath(Crossing.node_name_for(0))
	var crossing := host.session.get_node_or_null(path) as Crossing
	var sailing := func(s: GameShell) -> bool:
		var theirs := s.session.get_node_or_null(path) as Crossing if s.session != null else null
		return theirs != null and theirs.plan != null
	assert_true(await shells.wait(func() -> bool: return sailing.call(papo), LAND_S), "both sail")
	var beats: Array[RefCounted] = []
	var at_s: float = 9.0
	var pieces: Array[StringName] = crossing.tuning.flotsam_items
	for id: StringName in [&"botella", &"fardo", &"naufrago", &"tortuga_enredada", &"otra_balsa", &"rope", &"cardumen"]:
		beats.append(CrossingBeat.create(at_s, CrossingBeat.Kind.FLOTSAM, 1, pieces.find(id)))
		at_s += 1.0
	for kind: CrossingBeat.Kind in [CrossingBeat.Kind.DEBRIS, CrossingBeat.Kind.SWELL, CrossingBeat.Kind.SHARK_PASS, CrossingBeat.Kind.ROCK, CrossingBeat.Kind.CUTTER]:
		beats.append(CrossingBeat.create(at_s, kind, 0, 1))
		at_s += 4.0
	var data: Array = CrossingPlan.create(float(OS.get_environment("SEA_S")) if OS.has_environment("SEA_S") else 400.0, beats).to_array()
	for shell: GameShell in [host, papo]:
		(shell.session.get_node(path) as Crossing).plan = CrossingPlan.from_array(data)
	await _run(host, 2.0)
	_mirror("%s:%s SEA-H-C fresh" % w, host, papo)
	var used: Array[String] = []
	for index: int in crossing.plan.events.size():
		var beat := crossing.plan.beat_at(index)
		if beat.kind == CrossingBeat.Kind.FLOTSAM and crossing.tuning.flotsam_piece(beat.extra) != &"cardumen":
			if crossing.take_flotsam(index, riders[index % 2]):
				used.append(String(crossing.tuning.flotsam_piece(beat.extra)))
	for node: Node in crossing.find_children("*", "", true, false):
		if node is Interactable and (node as Interactable).usable_by(host.session.body(1)):
			(node as Interactable).use(host.session.body(1))
			used.append(String(node.name))
			await get_tree().physics_frame
	print("MIRROR used ", used)
	await _run(host, 24.0)
	_mirror("%s:%s SEA-H-C used" % w, host, papo)
	var tito := shells.add_client("Tito")
	tito.session.sky = null
	assert_true(await shells.wait(func() -> bool: return sailing.call(tito), LAND_S), "Tito sees the crossing")
	shells.silence_input()
	await _run(host, 4.0)
	_mirror("%s:%s SEA-C-LATE" % w, papo, tito)
	_mirror("%s:%s SEA-H-LATE" % w, host, tito)
	shells.go_home(papo)
	await _run(host, 2.0)
	shells.rejoin(papo)
	papo.session.sky = null
	assert_true(await shells.wait(func() -> bool: return sailing.call(papo), LAND_S), "Papo is back aboard")
	shells.silence_input()
	await _run(host, 4.0)
	_mirror("%s:%s SEA-H-BACK" % w, host, papo)
	_mirror("%s:%s SEA-LATE-BACK" % w, tito, papo)

func _run(host: GameShell, seconds: float) -> void:
	var until: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().physics_frame
		for id: int in host.session.peer_ids():
			var m := host.session.body(id).meters
			m.health = 100.0

const KITS: Array = [[&"machete", &"shovel_oar", &"flint_steel", &"driftwood"], [&"plastic_jug", &"bidon", &"pliers", &"chismosa"], [&"cuc_coin", &"rope", &"wreck_battery", &"torch"], [&"fish_raw", &"nailon", &"cloth", &"nails"]]

func _use_everything(host: GameShell) -> Array[String]:
	var used: Array[String] = []
	var seen: Dictionary[String, bool] = {}
	var ids: Array[int] = host.session.peer_ids()
	for pass_n: int in KITS.size():
		var body: PlayerBody = host.session.body(ids[pass_n % ids.size()])
		for i: int in body.inventory.slots.size():
			body.inventory.take_stack(i)
		for id: StringName in KITS[pass_n]:
			body.inventory.add(id, 3)
		if pass_n == 2:
			WeatherManager.sky.advance(DayClock.NIGHT_START_S - 20.0)
		for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
			if not is_instance_valid(node) or not (node is Interactable) or not (host.is_ancestor_of(node)):
				continue
			var it := node as Interactable
			var owner_script: Script = it.get_parent().get_script()
			var kind: String = (owner_script.resource_path.get_file() if owner_script != null else String(it.get_parent().name)) + "/" + String(it.name)
			if kind.begins_with("raft.gd") or kind.begins_with("player") or kind.contains("Sighting"):
				continue
			body.global_position = it.global_position
			body.held_slot = pass_n
			await get_tree().physics_frame
			if not is_instance_valid(it) or not it.is_inside_tree() or not it.usable_by(body):
				continue
			it.use(body)
			if not seen.has(kind):
				seen[kind] = true
				used.append(kind)
			await get_tree().physics_frame
		for node: Node in host.session.get_children():
			if node is SetPieceSite and (node as SetPieceSite).is_open():
				var site := node as SetPieceSite
				body.global_position = site.global_position
				var shown := site.shown_choices(body)
				if not shown.is_empty():
					var c: ChoiceData = shown[(int(OS.get_environment("CHOICE")) + pass_n) % shown.size()]
					if site.decide(ids[pass_n % ids.size()], c.id):
						used.append("%s=%s" % [site.name, c.id])
	return used

func _mirror(label: String, a: GameShell, b: GameShell) -> void:
	for part: String in ["session", "island"]:
		var na: Node = a.get(part)
		var nb: Node = b.get(part)
		var da: Dictionary = {}
		var db: Dictionary = {}
		_snap(na, na, a, da)
		_snap(nb, nb, b, db)
		var lines: Dictionary[String, Array] = {}
		for path: String in da:
			if not db.has(path) and path.contains("/") and not db.has(path.get_base_dir()):
				continue
			if not db.has(path):
				_add(lines, "MISSING in second: " + path.rstrip("0123456789"), path + " " + str((da if da.has(path) else db)[path].get("item_id", "")) + str((da if da.has(path) else db)[path].get("~pos", "")))
				continue
			for prop: String in da[path]:
				if not db[path].has(prop):
					continue
				var va: Variant = da[path][prop]
				var vb: Variant = db[path][prop]
				if not _same(va, vb):
					_add(lines, String(da[path]["__script"]) + "." + prop, "%s%s" % [path, _leaf(va, vb)])
		for path: String in db:
			if not da.has(path) and (not path.contains("/") or da.has(path.get_base_dir())):
				_add(lines, "EXTRA in second: " + path.rstrip("0123456789"), path + " " + str((da if da.has(path) else db)[path].get("item_id", "")) + str((da if da.has(path) else db)[path].get("~pos", "")))
		for key: String in lines:
			print("MIRROR %s [%s] %s x%d  e.g. %s" % [label, part, key, lines[key].size(), lines[key][0]])

func _add(lines: Dictionary[String, Array], key: String, text: String) -> void:
	if not lines.has(key):
		lines[key] = []
	lines[key].append(text)

func _snap(root: Node, node: Node, shell: GameShell, into: Dictionary) -> void:
	if node is CanvasLayer or node is Camera2D or node.is_queued_for_deletion():
		return
	var props: Dictionary = {"__script": node.get_class()}
	var script: Script = node.get_script()
	if script != null:
		props["__script"] = script.resource_path.get_file()
		for info: Dictionary in node.get_property_list():
			if info["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
				var v: Variant = _plain(node.get(info["name"]), root, 0)
				if v != null:
					props[info["name"]] = v
	if node is CanvasItem:
		props["~visible"] = (node as CanvasItem).visible
	if node is Node2D:
		props["~pos"] = (node as Node2D).position
	into[String(root.get_path_to(node))] = props
	if String(node.name) in ["NameTag", "NoiseRing", "SpeechBubble", "PlayerNet"]:
		into.erase(String(root.get_path_to(node)))
		return
	for child: Node in node.get_children():
		if not String(child.name).begins_with("@"):
			_snap(root, child, shell, into)

func _plain(v: Variant, root: Node, depth: int) -> Variant:
	if depth > 4:
		return "..."
	match typeof(v):
		TYPE_NIL: return "null"
		TYPE_CALLABLE, TYPE_SIGNAL, TYPE_RID: return null
		TYPE_OBJECT:
			if not is_instance_valid(v):
				return "null"
			if v is Node:
				return "node:" + (String(root.get_path_to(v)) if root.is_ancestor_of(v) else String((v as Node).name))
			if v is Resource and not (v as Resource).resource_path.is_empty():
				return "res:" + (v as Resource).resource_path
			var script: Script = (v as Object).get_script()
			if script == null:
				return (v as Object).get_class()
			var out: Dictionary = {"#": script.resource_path.get_file()}
			for info: Dictionary in (v as Object).get_property_list():
				if info["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
					var p: Variant = _plain(v.get(info["name"]), root, depth + 1)
					if p != null:
						out[info["name"]] = p
			return out
		TYPE_ARRAY:
			var list: Array = []
			for e: Variant in v:
				list.append(_plain(e, root, depth + 1))
			return list
		TYPE_DICTIONARY:
			var d: Dictionary = {}
			for k: Variant in v:
				d[str(_plain(k, root, depth + 1))] = _plain(v[k], root, depth + 1)
			return d
	return v

func _leaf(a: Variant, b: Variant) -> String:
	if a is Dictionary and b is Dictionary:
		var parts: Array[String] = []
		for k: Variant in a:
			if String(k).begins_with("_seen") or k in ["_last_position", "_time", "_speed"]:
				continue
			if not b.has(k):
				parts.append("{-%s=%s}" % [k, str(a[k]).left(60)])
			elif not _same(a[k], b[k]):
				parts.append("{%s%s}" % [k, _leaf(a[k], b[k])])
		for k: Variant in b:
			if not a.has(k):
				parts.append("{+%s=%s}" % [k, str(b[k]).left(60)])
		return " ".join(parts.slice(0, 6))
	if a is Array and b is Array and a.size() == b.size():
		for i: int in a.size():
			if not _same(a[i], b[i]):
				return "[%d]%s" % [i, _leaf(a[i], b[i])]
	return ": %s | %s" % [str(a).left(90), str(b).left(90)]

func _same(a: Variant, b: Variant) -> bool:
	if typeof(a) != typeof(b):
		return str(a) == str(b)
	match typeof(a):
		TYPE_FLOAT: return absf(a - b) < 2.0
		TYPE_VECTOR2: return (a as Vector2).distance_to(b) < 12.0
		TYPE_ARRAY:
			if a.size() != b.size(): return false
			for i: int in a.size():
				if not _same(a[i], b[i]): return false
			return true
		TYPE_DICTIONARY:
			if a.size() != b.size(): return false
			for k: Variant in a:
				if not b.has(k) or not _same(a[k], b[k]): return false
			return true
	return a == b
