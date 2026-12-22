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
## `MOMENT=` one of `moments()` drops the client at that awkward moment instead, for `AWAY_S` seconds
## (2), with somebody joining while they are away, and prints what their body has on the host before,
## while away and after ("MOMENT" lines), then the same comparisons.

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
	var all: Array = [["sandbar", ""], ["sandbar", "gemelos"], ["coast_cay", ""], ["coast_cay", "caserio"], ["lighthouse_caridad", ""], ["lighthouse_caridad", "apagado"], ["mangrove_maze", ""], ["mangrove_maze", "rio"], ["reef_traps", ""], ["reef_traps", "hoyo"], ["rock_colony", ""], ["rock_colony", "cantera"], ["storm_family", ""], ["storm_family", "hotel"], ["final_sandbar", ""], ["final_sandbar", "boya"], ["wreck_freighter", ""]]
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
	if OS.get_environment("MOMENT") in ["landing", "touchdown", "ashore"]:
		await _over_the_landing(OS.get_environment("MOMENT"), w, host, papo)
		return
	if OS.has_environment("MOMENT"):
		await _at_a_moment(OS.get_environment("MOMENT"), w, host, papo, here)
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
	var left_as: int = shells.peer_id(papo)
	shells.go_home(papo)
	await _run(host, 2.0)
	shells.rejoin(papo)
	papo.session.sky = null
	assert_true(await shells.wait(func() -> bool: return here.call(papo), LAND_S), "Papo is back")
	shells.silence_input()
	await _run(host, 4.0)
	_mirror("%s:%s H-BACK" % w, host, papo)
	_stale("%s:%s" % w, left_as, [host, papo, tito])
	_mirror("%s:%s LATE-BACK" % w, tito, papo)

static func moments() -> Array[String]:
	return ["swim", "asleep", "downed", "revived", "carrying", "captive", "reading", "hold"]

# Papo's connection goes in the middle of `moment` and he comes back; Tito joins while he is away.
func _at_a_moment(moment: String, w: Array, host: GameShell, papo: GameShell, here: Callable) -> void:
	assert_has(moments(), moment)
	var away_s: float = float(OS.get_environment("AWAY_S")) if OS.has_environment("AWAY_S") else 2.0
	var session := host.session
	var peer: int = shells.peer_id(papo)
	var body := session.body(peer)
	var mine := papo.session.body(peer)
	var loads := session.find_children("*", "HeavyLoads", true, false)
	match moment:
		"swim":
			body.global_position = _deep_water(host)
			mine.global_position = body.global_position
		"asleep":
			WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 5.0)
			await _run(host, 1.0)
			var fire := Node2D.new()
			add_child_autofree(fire)
			fire.global_position = body.global_position
			fire.add_to_group(PlayerBody.FIRE_GROUP)
			(papo.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper).ask_rest()
		"downed", "revived":
			body.meters.harm(500.0, &"crab")
		"carrying":
			var keeper := loads[0] as HeavyLoads
			var thing: HeavyLoad = keeper.lay(&"wreck_battery", body.global_position + Vector2(8.0, 0.0))
			mine.intent.interact_held = true
			mine.player_input.enabled = false
			await _run(host, 0.5)
			print("MOMENT took ", keeper.take(thing, body), " carriers ", thing.carriers)
		"captive":
			body.set_captive(true, session.body(1))
		"reading":
			var text := GameState.content.get_entry(&"items", &"diario_periodo_especial") as TextData
			body.meters.morale = 40.0
			print("MOMENT read ", Lectura.of(session).read(body, text).size(), " pages, morale ", body.meters.morale)
	await _run_raw(1.5)
	_body_line("before", session, peer)
	shells.go_home(papo)
	await _run_raw(0.5)
	_body_line("dropped", session, peer)
	if moment == "revived":
		body.meters.revive()
	var tito := shells.add_client("Tito")
	tito.session.sky = null
	assert_true(await shells.wait(func() -> bool: return here.call(tito), LAND_S), "Tito lands")
	await _run_raw(away_s)
	_body_line("away", session, peer)
	shells.rejoin(papo)
	papo.session.sky = null
	# How long the body stands on the host before its player's own screen moves it.
	var stands: Array[int] = [0, 0]
	var watch := func() -> bool:
		var theirs := session.body(shells.peer_id(papo))
		if theirs != null and not session.is_dropped(shells.peer_id(papo)):
			if stands[0] == 0:
				stands[0] = Time.get_ticks_msec()
			if stands[1] == 0 and theirs.net.last_queued_seq() > 0:
				stands[1] = Time.get_ticks_msec()
		return here.call(papo) and stands[1] > 0
	var back: bool = await shells.wait(watch, LAND_S)
	print("MOMENT back ", back, ", stood unplayed for ", stands[1] - stands[0], " ms")
	if moment == "reading" and back:
		var again := session.body(shells.peer_id(papo))
		var before: float = again.meters.morale
		var pages := Lectura.of(session).read(again, GameState.content.get_entry(&"items", &"diario_periodo_especial") as TextData)
		print("MOMENT read again: ", pages.map(func(e: TextEntryData) -> StringName: return e.id), " morale %.0f to %.0f" % [before, again.meters.morale])
	if not back:
		return
	shells.silence_input()
	_body_line("back", session, shells.peer_id(papo))
	await _run_raw(3.0)
	_body_line("later", session, shells.peer_id(papo))
	_body_line("later, his own", papo.session, shells.peer_id(papo))
	_body_line("later, Tito's", tito.session, shells.peer_id(papo))
	_mirror("%s:%s MOMENT-H-BACK" % w, host, papo)
	_mirror("%s:%s MOMENT-LATE-BACK" % w, tito, papo)
	_stale("%s:%s MOMENT" % w, peer, [host, papo, tito])

# A 14 s crossing out of the island: Papo's connection goes at sea and he asks to come back after the
# party has landed ("landing"), just before it does ("touchdown"), or it goes as the party lands
# ("ashore"); Tito joins with him.
func _over_the_landing(moment: String, w: Array, host: GameShell, papo: GameShell) -> void:
	var session := host.session
	var peer: int = shells.peer_id(papo)
	var riders: Array[int] = session.peer_ids()
	var routes := session.get_node(^"Routes") as IslandRoutes
	for shell: GameShell in [host, papo]:
		shell.island.beach_raft(100.0)
	routes.receive_departure.rpc(&"raft", riders)
	routes._depart(&"raft", riders)
	var path := NodePath(Crossing.node_name_for(0))
	var sailing := func() -> bool:
		var theirs := papo.session.get_node_or_null(path) as Crossing
		return theirs != null and theirs.plan != null
	assert_true(await shells.wait(sailing, LAND_S), "both sail")
	var crossing := session.get_node(path) as Crossing
	for shell: GameShell in [host, papo]:
		(shell.session.get_node(path) as Crossing).plan = CrossingPlan.from_array(CrossingPlan.create(14.0, []).to_array())
	var from: int = host.travel.history.current_index()
	await _run(host, 3.0)
	if moment != "ashore":
		_body_line("before", session, peer)
		shells.go_home(papo)
		if moment == "touchdown":
			assert_true(await shells.wait(func() -> bool: return not is_instance_valid(crossing) or crossing.elapsed_s > 13.7, LAND_S))
	if moment != "touchdown":
		assert_true(await shells.wait(func() -> bool: return host.travel.history.current_index() > from, LAND_S), "the party lands")
		print("MOMENT landed on ", host.travel.history.current_id())
	if moment == "ashore":
		shells.go_home(papo)
		await _run_raw(0.3)
	_body_line("away", session, peer)
	var tito := shells.add_client("Tito")
	tito.session.sky = null
	shells.rejoin(papo)
	papo.session.sky = null
	var here := func(s: GameShell) -> bool:
		return s.flow == GameShell.Flow.RUN and s.travel != null and is_instance_valid(s.island) and s.travel.history.current_index() > from and s.session.body(shells.peer_id(s)) != null
	var all_here := func() -> bool: return here.call(host) and here.call(papo) and here.call(tito)
	print("MOMENT all there ", await shells.wait(all_here, LAND_S))
	shells.silence_input()
	await _run_raw(3.0)
	var now: int = shells.peer_id(papo)
	_body_line("later", session, now)
	_body_line("later, his own", papo.session, now)
	_body_line("later, Tito's", tito.session, now)
	_body_line("Tito", session, shells.peer_id(tito))
	for shell: GameShell in [host, papo, tito]:
		print("MOMENT %s flow %d on %s left %s waiting %s crossings %s peers %s" % [shell.session.local_name, shell.flow, shell.travel.history.current_id(), shell.session.peer_ids().map(func(id: int) -> bool: return shell.session.body(id).left_island), shell.travel._waiting_peers, shell.session.find_children("Crossing*", "Crossing", false, false).size(), shell.session.peer_ids()])
	if papo.flow == GameShell.Flow.RUN:
		_mirror("%s:%s MOMENT-H-BACK" % w, host, papo)
	_stale("%s:%s MOMENT" % w, peer, [host, papo, tito])

func _deep_water(host: GameShell) -> Vector2:
	var far: Vector2 = host.session.body(1).global_position
	for step: int in range(1, 60):
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var at: Vector2 = far + way * 16.0 * float(step)
			if host.session.terrain.terrain_at(Vector2i((at / 16.0).floor())) == DataEnums.Terrain.DEEP:
				return at + way * 16.0
	return far

func _body_line(when: String, session: CoopSession, peer: int) -> void:
	var b := session.body(peer)
	if b == null:
		print("MOMENT %s: no body; peers %s" % [when, session.peer_ids()])
		return
	var m := b.meters
	print("MOMENT %s: at %s downed %s m.downed %s last %s dead %s cause %s hp %.0f thirst %.0f hunger %.0f energy %.0f morale %.0f captive %s rest %s hands %s items %s left %.0f" % [when, b.global_position.round(), b.downed, m.downed, m.last_stand, m.dead, m.death_cause, m.health, m.thirst, m.hunger, m.energy, m.morale, b.captive, b.rest_state, b.heavy_hands, b.inventory.to_net().size(), session.disconnect_time_left(peer)])

func _run_raw(seconds: float) -> void:
	var until: int = Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().physics_frame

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
	var left_as: int = shells.peer_id(papo)
	shells.go_home(papo)
	await _run(host, 2.0)
	shells.rejoin(papo)
	papo.session.sky = null
	assert_true(await shells.wait(func() -> bool: return sailing.call(papo), LAND_S), "Papo is back aboard")
	shells.silence_input()
	await _run(host, 4.0)
	_mirror("%s:%s SEA-H-BACK" % w, host, papo)
	_stale("%s:%s SEA" % w, left_as, [host, papo, tito])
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

# Whatever still names the peer id a returned player had before (their body keeps it as its node name):
# what they did or were owed under it is lost to them, or done twice.
func _stale(label: String, old_peer: int, all: Array[GameShell]) -> void:
	for shell: GameShell in all:
		for part: String in ["session", "island"]:
			var props: Dictionary = {}
			var root: Node = shell.get(part)
			_snap(root, root, shell, props)
			for path: String in props:
				for prop: String in props[path]:
					var where: String = _names(props[path][prop], old_peer)
					if not where.is_empty():
						print("STALE %s [%s %s] %s.%s %s" % [label, shell.get_parent().name, path, props[path]["__script"], prop, where])

func _names(v: Variant, peer: int) -> String:
	if v is int and v == peer:
		return "= it"
	if v is Dictionary:
		for k: Variant in v:
			if str(k) == str(peer):
				return "[it] = %s" % str(v[k]).left(100)
			var inner: String = _names(v[k], peer)
			if not inner.is_empty():
				return ".%s%s" % [k, inner]
	if v is Array:
		for i: int in v.size():
			var inner: String = _names(v[i], peer)
			if not inner.is_empty():
				return "[%d]%s" % [i, inner]
	return ""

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
