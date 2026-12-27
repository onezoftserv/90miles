extends GutTest
## crossing-encounters (la-balsa-en-apuros, la-tortuga-enredada) through the shell with exactly 1
## player, offline (no hosting, no port, no second peer), plus the pure rules: each encounter is a
## flotsam piece that is no item and that only its own chance puts in a plan (never from the
## sandbar); taken, the rider's Ánimo rises and they get its gift; left behind, the Ánimo falls; and
## the state mirrors to a client.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const K := CrossingBeat.Kind
const CASTAWAY: StringName = &"naufrago"
const TURTLE: StringName = &"tortuga_enredada"
const POD: StringName = &"cardumen"

var settings_path: String = UserTmp.path("test_crossing_encounters_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell


func _tuning(id: StringName) -> EncounterTuning:
	return EncounterTuning.of(CrossingTuning.standard(), id)


func _piece(id: StringName) -> int:
	return CrossingTuning.standard().flotsam_items.find(id)


# A crossing in the shell's session whose plan holds encounter `id` at 40 s in lane 3.
func _crossing_with(shell: GameShell, id: StringName) -> Crossing:
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, K.FLOTSAM, 3, _piece(id))]
	return CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 60.0, beats)


func _count(body: PlayerBody, id: StringName = &"") -> int:
	var count: int = 0
	for slot: InventorySlot in body.inventory.slots:
		if not slot.is_empty() and (id == &"" or slot.item_id == id):
			count += slot.count
	return count


func test_the_numbers_and_words_live_in_data() -> void:
	var crossing_tuning := CrossingTuning.standard()
	assert_eq(crossing_tuning.encounters.size(), 4, "a castaway, a turtle, a pod and another raft (test_la_balsa_de_al_lao.gd)")
	for encounter: EncounterTuning in crossing_tuning.encounters:
		if encounter.hailed:
			continue
		var id: StringName = encounter.piece_id
		assert_gte(_piece(id), 0, "%s is a piece of the flotsam table" % id)
		assert_eq(crossing_tuning.flotsam_weights[_piece(id)], 0.0, "the paced roll never draws it")
		assert_null(GameState.content.get_entry(&"items", id), "and no item")
		assert_not_null(encounter.float_sprite, "it floats with a sprite of its own")
		assert_gt(encounter.cheer, 0.0)
		assert_gte(encounter.sorrow, 0.0)
		if encounter.piece_id != POD:
			assert_gt(encounter.sorrow, 0.0, "leaving someone in trouble weighs")
			assert_false(encounter.gifts.is_empty())
		for gift: StringName in encounter.gifts:
			assert_not_null(GameState.content.get_entry(&"items", gift), String(gift))
		for pair: PackedStringArray in [encounter.piece_name, encounter.taken_line, encounter.lost_line]:
			assert_eq(pair.size() % 2, 0, "Spanish then English, in each of its ways")
			for line: String in pair:
				assert_lte(HudStyle.wrap(line, CrossingHud.line_width()).size(), CrossingHud.LINE_ROWS, "the crossing's line fits: %s" % line)
		assert_eq(encounter.chance_at(0, 1), 0.0, "never leaving the sandbar")
		assert_almost_eq(encounter.chance_at(0, 2), encounter.chance, 0.0001, "from the coast cay on")
		assert_almost_eq(encounter.chance_at(2, 4), encounter.chance + encounter.stage_chance * 2, 0.0001)
	assert_eq(_tuning(TURTLE).gifts, [&"net_tangled"] as Array[StringName], "the turtle leaves the net she was caught in")
	assert_eq(_tuning(POD).sorrow, 0.0, "a pod that swims on costs nothing")
	assert_true(_tuning(POD).gifts.is_empty(), "and gives nothing but luck")


func test_only_their_own_chance_puts_them_in_a_plan_and_never_from_the_sandbar() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var crossing_tuning := CrossingTuning.standard()
	var met: Dictionary[StringName, int] = {CASTAWAY: 0, TURTLE: 0, POD: 0}
	var plans: int = 200
	for seed_value: int in plans:
		for left: int in [1, 4]:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed_value
			var plan := CrossingPlan.roll(route, DataEnums.DistanceBand.COAST, WeatherManager.sky, rng, crossing_tuning, 1, Journey.stage(left), false, left)
			for id: StringName in met:
				var here: int = 0
				for item: RefCounted in plan.events:
					var beat := item as CrossingBeat
					if beat.kind == K.FLOTSAM and beat.extra == _piece(id):
						here += 1
						assert_between(absi(beat.lane), crossing_tuning.flotsam_lanes.x, crossing_tuning.flotsam_lanes.y, "in a lane a rider can reach")
				assert_lte(here, 1)
				if left == 1:
					assert_eq(here, 0, "no %s off the sandbar (seed %d)" % [id, seed_value])
				else:
					met[id] += here
	for id: StringName in met:
		assert_between(met[id], 5, int(plans * 0.35), "%s: rare, but it happens: %d of %d" % [id, met[id], plans])


func test_solo_the_castaway_is_pulled_aboard_cheers_the_rider_and_hands_a_gift() -> void:
	var tuning := _tuning(CASTAWAY)
	var shell := _shell()
	var crossing := _crossing_with(shell, CASTAWAY)
	var body := shell.session.body(1)
	body.meters.morale = 50.0
	var carried: int = _count(body)
	assert_eq(crossing.flotsam_name(0, "es"), tuning.piece_name[0], "the prompt names the castaway")
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	CrossingRig.run(crossing, 39.0)
	var look: Dictionary = hazards.piece_look(crossing.plan.beat_at(0))
	assert_false(look.is_empty(), "drawn on the sea")
	assert_eq((look["texture"] as Texture2D).resource_path, tuning.float_sprite.resource_path, "with the castaway's sprite")
	var morale: float = body.meters.morale
	assert_true(crossing.take_flotsam(0, 1))
	assert_eq(crossing.encounter_of(CASTAWAY).state, 1)
	assert_almost_eq(body.meters.morale, morale + tuning.cheer, 0.01, "Ánimo for the rider")
	assert_eq(_count(body), carried + 1, "a thing from the wreck")
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.taken_line[0])
	CrossingRig.run(crossing, 20.0)
	assert_eq(crossing.encounter_of(CASTAWAY).state, 1, "aboard stays aboard")
	assert_almost_eq(body.meters.morale, morale + tuning.cheer, 0.5, "and no sorrow after")
	crossing.queue_free()


func test_solo_a_castaway_left_behind_saddens_the_rider() -> void:
	var tuning := _tuning(CASTAWAY)
	var shell := _shell()
	var crossing := _crossing_with(shell, CASTAWAY)
	var body := shell.session.body(1)
	body.meters.morale = 80.0
	CrossingRig.run(crossing, 39.0)
	var morale: float = body.meters.morale
	assert_eq(crossing.encounter_of(CASTAWAY).state, 0, "still adrift")
	for second: int in 15:
		if crossing.encounter_of(CASTAWAY).state == CrossingEncounter.LOST:
			break
		CrossingRig.run(crossing, 1.0)
	assert_eq(crossing.encounter_of(CASTAWAY).state, CrossingEncounter.LOST, "drifted past")
	assert_lt(body.meters.morale, morale - tuning.sorrow + 1.0, "the Ánimo falls")
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.lost_line[0])
	crossing.queue_free()


# por-que-se-puso-triste: a rock called at the same moment used to take the castaway's words for good.
func test_solo_what_became_of_the_castaway_is_said_once_the_danger_has_passed() -> void:
	var shell := _shell()
	var crossing := _crossing_with(shell, CASTAWAY)
	var hud := crossing.get_node(^"Hud") as CrossingHud
	var lost: String = _tuning(CASTAWAY).lost_line[0]
	CrossingRig.run(crossing, 39.0)
	for second: int in 15:
		if crossing.encounter_of(CASTAWAY).state == CrossingEncounter.LOST:
			break
		CrossingRig.run(crossing, 1.0)
	assert_eq(crossing.encounter_of(CASTAWAY).state, CrossingEncounter.LOST)
	hud._refresh()
	hud._struck_line_until_s = crossing.elapsed_s + 6.0
	for step: int in 11:
		CrossingRig.run(crossing, 0.5)
		hud._refresh()
		assert_ne(hud.current_line("es"), lost, "the danger first")
	var read_s: float = 0.0
	for step: int in 40:
		CrossingRig.run(crossing, 0.5)
		hud._refresh()
		if hud.current_line("es") == lost:
			read_s += 0.5
	assert_between(read_s, 2.5, 4.5, "then his line, for as long as it takes to read it")
	assert_ne(hud.current_line("es"), lost, "and once only")
	crossing.queue_free()


# al-pasar-la-ola: dangers kept the row while the dolphins went by, so nobody is told that they left.
func test_solo_dolphins_nobody_read_of_are_not_said_goodbye_to() -> void:
	for seen: bool in [false, true]:
		var shell := _shell()
		var crossing := _crossing_with(shell, POD)
		var hud := crossing.get_node(^"Hud") as CrossingHud
		var met: CrossingEncounter = crossing.encounter_of(POD)
		var said: Array[String] = []
		while crossing.elapsed_s < 58.0:
			if not seen and met.state == 0:
				hud._struck_line_until_s = crossing.elapsed_s + 1.0
			CrossingRig.run(crossing, 0.2)
			hud._process(0.2)
			if not said.has(hud.shown_line):
				said.append(hud.shown_line)
		assert_eq(met.state, CrossingEncounter.LOST)
		assert_eq(said.has(_tuning(POD).sight_line[0]), seen, "%s" % [said])
		assert_eq(said.has(_tuning(POD).lost_line[0]), seen, "%s" % [said])
		assert_false(met.is_met_now(crossing) and not seen)
		crossing.free()
		shell.free()


# la-tropa-entera (crossing "Whoever is down"): nobody who cannot get up is asked to come closer.
func test_whoever_is_down_reads_how_it_ended_and_no_more() -> void:
	var shell := _shell()
	var crossing := _crossing_with(shell, TURTLE)
	var met: CrossingEncounter = null
	for encounter: CrossingEncounter in crossing.encounters:
		if encounter.tuning.piece_id == TURTLE:
			met = encounter
	CrossingRig.run(crossing, 40.0 - crossing.tuning.hazard_lead_s + 0.5)
	assert_ne(crossing.encounter_line("es"), "", "on their feet they read of her")
	assert_eq(crossing.encounter_line("es", true), "", "down, not to come and let her go")
	met.state = CrossingEncounter.LOST
	met.since_s = crossing.elapsed_s
	assert_ne(crossing.encounter_line("es", true), "", "how it ended is for everybody")


func test_solo_the_turtle_is_freed_and_leaves_her_net() -> void:
	var tuning := _tuning(TURTLE)
	var shell := _shell()
	var crossing := _crossing_with(shell, TURTLE)
	var body := shell.session.body(1)
	body.meters.morale = 50.0
	var nets: int = _count(body, &"net_tangled")
	assert_eq(crossing.flotsam_name(0, "es"), tuning.piece_name[0], "the prompt names the turtle")
	CrossingRig.run(crossing, 39.0)
	var look: Dictionary = (crossing.get_node(^"Hazards") as CrossingHazards).piece_look(crossing.plan.beat_at(0))
	assert_eq((look["texture"] as Texture2D).resource_path, tuning.float_sprite.resource_path, "with the turtle's sprite")
	var morale: float = body.meters.morale
	assert_true(crossing.take_flotsam(0, 1))
	assert_almost_eq(body.meters.morale, morale + tuning.cheer, 0.01, "Ánimo for the rider")
	assert_eq(_count(body, &"net_tangled"), nets + 1, "the tangled net to undo")
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.taken_line[0])
	crossing.queue_free()


func test_solo_the_pod_cheers_the_rider_and_swims_on() -> void:
	var tuning := _tuning(POD)
	var shell := _shell()
	var crossing := _crossing_with(shell, POD)
	var body := shell.session.body(1)
	body.meters.morale = 50.0
	var carried: int = _count(body)
	CrossingRig.run(crossing, 39.0)
	var morale: float = body.meters.morale
	assert_true(crossing.take_flotsam(0, 1), "a hand out to the dolphins")
	assert_almost_eq(body.meters.morale, morale + tuning.cheer, 0.01, "Ánimo for the rider")
	assert_eq(_count(body), carried, "nothing to carry")
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).current_line("es"), tuning.taken_line[0])
	crossing.queue_free()


func test_a_client_mirrors_the_hosts_state_only_when_it_is_shaped_like_one() -> void:
	NetManager.leave()
	var beats: Array[RefCounted] = [CrossingBeat.create(40.0, K.FLOTSAM, 3, _piece(CASTAWAY))]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	CrossingRig.run(crossing, 39.0)
	assert_true(crossing.take_flotsam(0, 1))
	var states: Array = crossing.play_state()["encounters"]
	assert_eq(states.map(func(row: Array) -> int: return row[0]), [1, 0, 0, 0], "the castaway taken by rider 1, the turtle, the pod and the other raft never met")
	var mirror := CrossingEncounter.new(_tuning(CASTAWAY))
	mirror.read(states[0], crossing)
	assert_eq(mirror.state, 1)
	assert_eq(mirror.since_s, crossing.encounter_of(CASTAWAY).since_s, "settled when the host settled it, not when it was heard")
	var other := CrossingEncounter.new(_tuning(CASTAWAY))
	other.read([77, 39.0], crossing)
	assert_eq(other.state, 0, "a rider who is not aboard is refused")
	for bad: Variant in ["x", 1, [1], [1, "x"], [1, INF], ["x", 39.0]]:
		other.read(bad, crossing)
		assert_eq(other.state, 0, "%s is refused" % [bad])
	other.read([CrossingEncounter.LOST, 39.0], crossing)
	assert_eq(other.state, CrossingEncounter.LOST)
	other.rebind(CrossingEncounter.LOST, 5)
	assert_eq(other.state, CrossingEncounter.LOST, "a lost one is no rider")
	var client := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	client.apply_play({"encounters": [[CrossingEncounter.LOST, 39.0], "bad"]})
	assert_eq(client.encounter_of(CASTAWAY).state, CrossingEncounter.LOST, "apply_play reads the list")
	assert_eq(client.encounter_of(TURTLE).state, 0, "a malformed entry is ignored")
