extends GutTest
## lo-que-dice-la-mar: what the crossing and the routes tell the player is what the code does. The
## numbers and the words, with no island: the tow and the motor on the crossings the game really
## rolls, the calls that fit each vessel, the hints of the routes, and the small rules of the sea
## that a line on the screen promises. The parts that need a run are in the _solo file, the ones
## that need a second player in the _net file.

const SEEDS: int = 25
## The floor of every tow and of the outboard.
const FLOOR_S: float = 20.0

var tuning: CrossingTuning = null


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	# The seas below roll from this sky: no weather of the script that ran before.
	WeatherManager.sky.start_at(0.0)
	tuning = CrossingTuning.standard()


func after_each() -> void:
	NetManager.leave()
	WeatherManager.stop()


# --- the tow and the motor -------------------------------------------------------------------------

## Every tow the game sells, as [its name, its share, its floor, the journey's islands it is sold on].
func _tows() -> Array[Array]:
	var yoyo := BoatmanData.of(&"yoyo")
	var smugglers := SmugglersData.of(&"lancheros")
	var owners := SmugglersData.of(&"lancheros_del_fardo")
	var last: int = Journey.island_count()
	return [
		["Yoyo", yoyo.tow_cut, yoyo.tow_min_left_s, 4, 4],
		["los lancheros", smugglers.tow_cut, smugglers.tow_min_left_s, 3, last],
		["los del fardo", owners.tow_cut, owners.tow_min_left_s, 2, last],
		["the motor", MotorPush.share([&"raft_fuera_borda"] as Array[StringName]), tuning.motor_min_left_s, 1, last],
	]


func _cut(plan: CrossingPlan, tow: Array) -> CrossingPlan:
	return LancheroTow.towed(plan, tow[1], tow[2], tuning.min_gap_s, tuning.squall_blow_s, tuning.hazard_lead_s)


func _beats(plan: CrossingPlan) -> Array[CrossingBeat]:
	var list: Array[CrossingBeat] = []
	for item: RefCounted in plan.events:
		list.append(item as CrossingBeat)
	return list


## What went wrong with a cut plan, or "": the rules a rolled plan keeps, and the squall's own time.
func _fault(before: CrossingPlan, after: CrossingPlan) -> String:
	if after.squall_hit_s() != before.squall_hit_s():
		return "the sky's squall was moved"
	var reef: int = 0
	var at: Array[float] = []
	for beat: CrossingBeat in _beats(after):
		if beat.kind == CrossingBeat.Kind.SQUALL_WARN or beat.kind == CrossingBeat.Kind.SQUALL:
			continue
		# Each danger's own warning: a swell is called sooner than a rock.
		var lead_s: float = SwellTuning.standard().lead_s if beat.kind == CrossingBeat.Kind.SWELL else tuning.hazard_lead_s
		if beat.time_s < lead_s - 0.001:
			return "a beat of kind %d at %.1f s, before a rider can be warned" % [beat.kind, beat.time_s]
		if beat.kind == CrossingBeat.Kind.ROCK and is_equal_approx(beat.time_s, after.length_s - tuning.reef_before_end_s):
			reef += 1
			continue
		if not at.has(beat.time_s):
			at.append(beat.time_s)
	if reef != 2:
		return "%d rocks in the reef line" % reef
	at.append(after.length_s - tuning.reef_before_end_s)
	at.sort()
	for index: int in range(1, at.size()):
		if at[index] - at[index - 1] < tuning.min_gap_s - 0.001:
			return "two beats %.1f s apart" % (at[index] - at[index - 1])
	return ""


func test_every_tow_really_shortens_every_crossing_it_is_sold_for() -> void:
	var routes: Array[StringName] = GameState.content.list_ids(&"routes")
	var whole: Array[String] = []
	var faults: Array[String] = []
	for tow: Array in _tows():
		for left: int in range(tow[3], int(tow[4]) + 1):
			for id: StringName in routes:
				for seed_value: int in range(1, SEEDS + 1):
					var plan := CrossingRig.rolled(id, left, seed_value)
					var cut := _cut(plan, tow)
					var share: float = plan.length_s * (1.0 - tow[1])
					var row: String = "%s, %s from island %d, seed %d: %.1f s to %.1f s" % [tow[0], id, left, seed_value, plan.length_s, cut.length_s]
					if not is_equal_approx(cut.length_s, maxf(share, FLOOR_S)):
						whole.append(row)
					var fault: String = _fault(plan, cut)
					if not fault.is_empty():
						faults.append("%s: %s" % [row, fault])
	assert_eq(whole.size(), 0, "crossings not cut to their share, or to the floor: %s" % [whole.slice(0, 5)])
	assert_eq(faults.size(), 0, "cut crossings that break a rule of the sea: %s" % [faults.slice(0, 5)])


## The same with a squall that was on its way when they left the shore, whenever it hits.
func test_a_tow_keeps_the_rules_under_a_squall_brought_from_the_island() -> void:
	var squall := GameState.content.get_entry(WorldSky.WEATHER_TYPE, &"squall") as WeatherData
	var faults: Array[String] = []
	for tow: Array in _tows():
		for hit_s: int in range(0, 96, 2):
			for seed_value: int in range(1, 9):
				WeatherManager.sky.weather.pending = squall
				WeatherManager.sky.weather.pending_in_s = float(hit_s)
				var plan := CrossingRig.rolled(&"raft", tow[3], seed_value)
				var fault: String = _fault(plan, _cut(plan, tow))
				if not fault.is_empty():
					faults.append("%s, a squall at %d s, seed %d: %s" % [tow[0], hit_s, seed_value, fault])
	assert_eq(faults.size(), 0, "cut crossings that break a rule of the sea: %s" % [faults.slice(0, 5)])


func test_a_towed_last_crossing_is_still_the_strait() -> void:
	var estrecho := EstrechoTuning.standard()
	var last: int = Journey.island_count()
	for tow: Array in _tows():
		if tow[4] < last:
			continue
		for seed_value: int in range(1, SEEDS + 1):
			var cut := _cut(CrossingRig.rolled(&"raft", last, seed_value), tow)
			var strait := EstrechoPass.applied(cut, true, tuning)
			var row: String = "%s, seed %d" % [tow[0], seed_value]
			assert_almost_eq(strait.length_s, cut.length_s + estrecho.extra_s, 0.001, "%s: the last stretch is on top of the tow" % row)
			assert_gte(EstrechoPass.count_of(strait, CrossingBeat.Kind.SHARK_PASS), estrecho.min_shark_passes, "%s: her sharks" % row)
			for beat: CrossingBeat in _beats(strait):
				assert_true(beat.kind == CrossingBeat.Kind.SQUALL_WARN or beat.time_s >= tuning.hazard_lead_s, "%s: every beat can be warned of (%.1f s)" % [row, beat.time_s])


func test_the_strait_leaves_a_squall_to_the_sky_after_a_tow() -> void:
	# The last stretch goes in before the reef line. A squall the crossing rolled keeps the second the sky
	# brings it, wherever the tow left the reef: a warning given for 70 s is not a hit at 100 s.
	var last: int = Journey.island_count()
	var squalls: int = 0
	for tow: Array in _tows():
		if tow[4] < last:
			continue
		for seed_value: int in range(1, SEEDS * 4 + 1):
			var cut := _cut(CrossingRig.rolled(&"raft", last, seed_value), tow)
			if cut.squall_hit_s() < 0.0:
				continue
			squalls += 1
			var strait := EstrechoPass.applied(cut, true, tuning)
			var row: String = "%s, seed %d" % [tow[0], seed_value]
			assert_almost_eq(strait.squall_hit_s(), cut.squall_hit_s(), 0.001, "%s: the squall hits when it was told" % row)
			for beat: CrossingBeat in _beats(strait):
				if beat.kind == CrossingBeat.Kind.SQUALL_WARN:
					assert_almost_eq(strait.squall_hit_s() - beat.time_s, 60.0, 0.001, "%s: 60 s after its warning" % row)
	assert_gt(squalls, 10, "the sea rolled squalls")


func test_a_tow_too_short_for_the_cutter_blames_no_squall() -> void:
	# The riders are told that the squall kept the cutter in port only where it did: not when the tow left
	# no room for the cutter and the squall would come after the land (nobody ever sees it).
	var cutter := CutterTuning.standard()
	var towed: int = 0
	for tow: Array in _tows():
		for left: int in range(tow[3], int(tow[4]) + 1):
			for seed_value: int in range(1, SEEDS * 4 + 1):
				var cut := _cut(CrossingRig.rolled(&"raft", left, seed_value), tow)
				var at := CutterPass.beat_of(CutterPass.placed(cut, tuning, cutter))
				if at == null:
					towed += 1
				elif at.cutter_side() == CrossingBeat.CUTTER_IN_PORT:
					assert_lt(cut.squall_hit_s(), cut.length_s, "%s from island %d, seed %d: the squall it blames comes" % [tow[0], left, seed_value])
	assert_gt(towed, 0, "some tows leave the cutter no room, and nothing is said")
	# A squall that is in the way is still the reason, on a crossing long enough for the cutter.
	var blown := CrossingPlan.create(60.0, [CrossingBeat.create(28.0, K.SQUALL)] as Array[RefCounted])
	assert_eq(CutterPass.beat_of(CutterPass.placed(blown, tuning, cutter)).cutter_side(), CrossingBeat.CUTTER_IN_PORT)


func test_a_towed_crossing_keeps_the_skys_squall_and_its_reef_line() -> void:
	# A squall called when the riders put to sea hits at its own time, tow or no tow: the crossing is
	# cut from 40 to 120 s and the squall lands anywhere in it.
	var faults: Array[String] = []
	for length: int in range(40, 121, 4):
		for hit: int in range(6, length, 5):
			var beats: Array[RefCounted] = [CrossingBeat.create(float(hit), CrossingBeat.Kind.SQUALL)]
			for at: int in range(7, length - 8, 4):
				beats.append(CrossingBeat.create(float(at), CrossingBeat.Kind.DEBRIS, 1))
			for lane: int in [-4, 6]:
				beats.append(CrossingBeat.create(length - tuning.reef_before_end_s, CrossingBeat.Kind.ROCK, lane))
			var plan := CrossingPlan.create(float(length), beats)
			for tow: Array in _tows():
				var cut := _cut(plan, tow)
				var fault: String = _fault(plan, cut)
				for beat: CrossingBeat in _beats(cut):
					if beat.kind == CrossingBeat.Kind.DEBRIS and beat.time_s > hit - tuning.min_gap_s and beat.time_s < hit + tuning.squall_blow_s:
						fault = "debris at %.1f s inside the blow" % beat.time_s
				if not fault.is_empty():
					faults.append("%s, %d s, squall at %d s: %s" % [tow[0], length, hit, fault])
	assert_eq(faults.size(), 0, "%s" % [faults.slice(0, 5)])


func test_a_crossing_already_at_the_floor_loses_its_worst_beat() -> void:
	var short := CrossingPlan.create(FLOOR_S, [
		CrossingBeat.create(8.0, CrossingBeat.Kind.SHARK_PASS, 0, 1),
		CrossingBeat.create(12.0, CrossingBeat.Kind.DEBRIS, 1),
		CrossingBeat.create(16.0, CrossingBeat.Kind.ROCK, 5),
	] as Array[RefCounted])
	for tow: Array in _tows():
		assert_eq(tow[2], FLOOR_S, "%s: the same floor everywhere" % tow[0])
		var cut := _cut(short, tow)
		assert_eq(cut.length_s, FLOOR_S, "%s: nothing left to cut" % tow[0])
		assert_eq(_beats(cut).map(func(beat: CrossingBeat) -> int: return beat.kind), [CrossingBeat.Kind.DEBRIS, CrossingBeat.Kind.ROCK], "%s: the shark goes" % tow[0])


# --- the calls that fit the vessel -----------------------------------------------------------------

const K := CrossingBeat.Kind
const TIE_WORDS: Array[String] = ["márrate", "Tie yourself down"]


## One rider on `id` as the game launches it, its HUD theirs, with their energy full.
func _aboard(id: StringName, length_s: float, beats: Array[RefCounted]) -> Crossing:
	var route := GameState.content.get_entry(&"routes", id) as RouteData
	var crossing := CrossingRig.make(self, id, 1, float(route.vessel_integrity), length_s, beats)
	(crossing.get_node(^"Hud") as CrossingHud).local_peer = 1
	crossing.body_of(1).meters.energy = 100.0
	return crossing


func _row(crossing: Crossing, locale: String = "es") -> String:
	return (crossing.get_node(^"Hud") as CrossingHud).current_line(locale)


## The rescue points of `kind` the lone rider could use from where the point is.
func _usable(crossing: Crossing, kind: RescuePoint.Kind) -> int:
	var found: int = 0
	for child: Node in crossing.get_children():
		var point := child as RescuePoint
		if point != null and point.kind == kind and point.enabled and point.usable_by(crossing.body_of(1)):
			found += 1
	return found


func _asks_to_tie(words: String) -> bool:
	return TIE_WORDS.any(func(word: String) -> bool: return words.contains(word))


## Every route whose riders sail something, by id.
func _vessels() -> Array[StringName]:
	var ids: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		if not route.riders_swim and route.vessel_integrity > 0:
			ids.append(id)
	return ids


func test_a_squalls_call_can_be_obeyed_on_every_vessel_and_helps() -> void:
	var said: Dictionary[String, bool] = {}
	for id: StringName in _vessels():
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		var loose := _aboard(id, 60.0, [CrossingBeat.create(20.0, K.SQUALL)])
		CrossingRig.run(loose, 10.5)
		var words: String = _row(loose)
		var english: String = _row(loose, "en")
		said[words] = true
		assert_false(words.is_empty(), "%s: the squall is called" % id)
		assert_eq(_asks_to_tie(words), _asks_to_tie(english), "%s: both languages ask the same" % id)
		var ropes: int = _usable(loose, RescuePoint.Kind.LASH)
		if _asks_to_tie(words):
			assert_gt(ropes, 0, "%s: \"%s\" and there is something to tie to" % [id, words])
		CrossingRig.run(loose, 10.0)
		var thrown: bool = loose.rider_state(1) == Crossing.Rider.IN_WATER
		assert_eq(_asks_to_tie(words), thrown and ropes > 0, "%s: tying is asked where it saves the rider: \"%s\"" % [id, words])
		if thrown and ropes == 0:
			assert_gt(_usable(loose, RescuePoint.Kind.CLIMB), 0, "%s: \"%s\" and there is a board to climb back on" % [id, words])
			assert_eq(route.vessel, DataEnums.Vessel.BOARD, "%s" % id)
		loose.queue_free()
		if ropes == 0 or not thrown:
			continue
		var tied := _aboard(id, 60.0, [CrossingBeat.create(20.0, K.SQUALL)])
		CrossingRig.run(tied, 5.0)
		tied.tie(1)
		CrossingRig.run(tied, 5.5)
		assert_eq(_row(tied), CrossingText.standard().squall_near_tied[0], "%s: tied already" % id)
		CrossingRig.run(tied, 10.0)
		assert_eq(tied.rider_state(1), Crossing.Rider.TIED, "%s: the rope held" % id)
		tied.queue_free()
	assert_eq(said.size(), 3, "a raft, a board and a boat are each called in their own words: %s" % [said.keys()])


func test_a_call_that_asks_nothing_is_said_once() -> void:
	var boat := _aboard(&"fishing_boat", 60.0, [CrossingBeat.create(20.0, K.SQUALL)])
	CrossingRig.run(boat, 10.5)
	assert_eq(_row(boat), CrossingText.standard().squall_boat[0])
	CrossingRig.run(boat, 4.0)
	assert_eq(_row(boat), "", "a boat's squall asks nothing: it leaves the row")
	var board := _aboard(&"tabla", 60.0, [CrossingBeat.create(20.0, K.SQUALL)])
	CrossingRig.run(board, 18.0)
	assert_eq(_row(board), CrossingText.standard().squall_board[0], "a board's stays until it knocks them off")


func test_the_cutters_calls_can_be_obeyed_on_every_vessel() -> void:
	for american: bool in [false, true]:
		var tuning_of := CutterTuning.of_americans() if american else CutterTuning.standard()
		for id: StringName in _vessels():
			for side: int in [CrossingBeat.Side.WEST, CrossingBeat.Side.EAST]:
				var beat := CrossingBeat.create(24.0, K.CUTTER, 0, side + (CrossingBeat.CUTTER_AMERICAN if american else 0))
				var crossing := _aboard(id, 90.0, [beat])
				crossing.in_stream = false
				var opening: String = _row(crossing)
				CrossingRig.run(crossing, 24.0 - tuning_of.lead_s + 0.3)
				var called: String = _row(crossing)
				var ropes: int = _usable(crossing, RescuePoint.Kind.LASH)
				for words: String in [opening, called]:
					assert_false(words.is_empty(), "%s" % id)
					if _asks_to_tie(words):
						assert_gt(ropes, 0, "%s: \"%s\" and there is something to tie to" % [id, words])
				assert_eq(_asks_to_tie(called), ropes > 0, "%s: the call names the rope where there is one: \"%s\"" % [id, called])
				assert_string_contains(called, "izquierda" if side == CrossingBeat.Side.WEST else "derecha")
				assert_string_contains(_row(crossing, "en"), "left" if side == CrossingBeat.Side.WEST else "right")
				if ropes > 0:
					crossing.tie(1)
				for step: int in 100:
					if ropes == 0:
						var lane: float = crossing.cutter.dark_lane(crossing) - crossing.cutter.side_sign(crossing) * 0.5
						crossing.steer.position = lane - crossing.vessel_span_tiles().y
					CrossingRig.run(crossing, 0.1)
				assert_lt(crossing.cutter.spotted_at_s, 0.0, "%s: whoever does as told is not seen" % id)
				crossing.queue_free()


func test_no_cutter_line_sends_anybody_to_the_floor() -> void:
	for tuning_of: CutterTuning in [CutterTuning.standard(), CutterTuning.of_americans()]:
		for property: Dictionary in tuning_of.get_property_list():
			if property.type != TYPE_PACKED_STRING_ARRAY or (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) == 0:
				continue
			for words: String in tuning_of.get(property.name) as PackedStringArray:
				for order: String in ["piso", "et down", "gáchate", "duck"]:
					assert_false(words.contains(order), "crouching hides nobody at sea: %s, \"%s\"" % [property.name, words])


func test_the_cutters_warning_to_a_swimmer_names_no_rope_and_no_paddle() -> void:
	var crossing := _aboard(&"binoculars_swim", 90.0, [CrossingBeat.create(24.0, K.CUTTER, 0, CrossingBeat.Side.EAST)])
	var opening: String = _row(crossing)
	assert_eq(opening, CutterTuning.standard().warn_start_swim[0])
	assert_false(_asks_to_tie(opening) or opening.contains("rema"), opening)


func test_the_cutters_sighting_asks_a_swimmer_with_no_board_to_paddle_nothing() -> void:
	# Two boards: one snapped under its rider and the light is on the other's.
	for american: bool in [false, true]:
		var tuning_of := CutterTuning.of_americans() if american else CutterTuning.standard()
		var beat := CrossingBeat.create(24.0, K.CUTTER, 0, CrossingBeat.Side.EAST + (CrossingBeat.CUTTER_AMERICAN if american else 0))
		var crossing := CrossingRig.make(self, &"tabla", 2, 60.0, 90.0, [beat])
		(crossing.boards[2] as VesselIntegrity).hit(999.0)
		CrossingRig.run(crossing, 0.2)
		for step: int in 400:
			if crossing.cutter.spotted_at_s >= 0.0:
				break
			CrossingRig.run(crossing, 0.1)
			crossing.body_of(2).meters.energy = 100.0
		assert_gt(crossing.cutter.spotted_at_s, 0.0, "the one on the board is seen")
		var hud := crossing.get_node(^"Hud") as CrossingHud
		hud.local_peer = 1
		assert_eq(_row(crossing), tuning_of.spotted[0], "the one on a board paddles")
		hud.local_peer = 2
		var words: String = _row(crossing)
		assert_eq(words, CrossingText.standard().cutter_adrift_spotted[0], "the one with none has nothing to paddle")
		assert_eq(_row(crossing, "en"), CrossingText.standard().cutter_adrift_spotted[1])
		crossing.queue_free()


func test_a_fin_is_called_to_a_swimmer_in_words_they_can_obey() -> void:
	var text := CrossingText.standard()
	for boss: bool in [false, true]:
		# Aboard: shoo it.
		var aboard := _finned(&"raft", boss)
		assert_string_contains(_row(aboard), "espantarla")
		assert_gt(_usable(aboard, RescuePoint.Kind.SHOO), 0, "a rider aboard can")
		# Overboard with the vessel beside them: climb.
		for id: StringName in _vessels():
			var crossing := _finned(id, boss)
			crossing.throw_in(1)
			CrossingRig.run(crossing, 0.1)
			var words: String = _row(crossing)
			assert_eq(words, (text.boss_swim_east if boss else text.fin_swim_east)[0], "%s" % id)
			assert_eq(_usable(crossing, RescuePoint.Kind.SHOO), 0, "%s: nobody shoos from the water" % id)
			assert_gt(_usable(crossing, RescuePoint.Kind.CLIMB), 0, "%s: \"%s\" and there is a way up" % [id, words])
			crossing.body_of(1).meters.set_status(DataEnums.Status.BLEEDING, true)
			crossing.bring_aboard(1)
			CrossingRig.run(crossing, 0.1)
			assert_string_contains(_row(crossing), "espantarla", "%s: aboard again, shoo it" % id)
			crossing.queue_free()
	# With nothing to climb on, the words are the shark's own rule: it takes a swimmer who bleeds or is spent.
	for id: StringName in [&"binoculars_swim", &"dolphins", &"turtle"] as Array[StringName]:
		for hurt: bool in [false, true]:
			var swum := _finned(id, false)
			if swum.integrity.intact():
				swum.hit_vessel(5000.0)
				CrossingRig.run(swum, 0.1)
			var body := swum.body_of(1)
			body.meters.health = 100.0
			body.meters.energy = 100.0
			assert_eq((swum.get_node(^"Hud") as CrossingHud).danger_line("es"), Habla.said(text.fin_adrift_east[0]), "%s" % id)
			if hurt:
				body.meters.set_status(DataEnums.Status.BLEEDING, true)
				assert_eq((swum.get_node(^"Hud") as CrossingHud).danger_line("es"), Habla.said(text.fin_wants_east[0]), "%s: who bleeds is told so" % id)
			var before: float = body.meters.health
			CrossingRig.run(swum, 6.0)
			assert_eq(body.meters.health < before - swum.tuning.shark_swimmer_damage * 0.8, hurt, "%s: it only takes who bleeds (hurt %s)" % [id, hurt])
			swum.queue_free()


## A crossing on `route_id` with a fin from the east called and not struck yet.
func _finned(route_id: StringName, boss: bool) -> Crossing:
	var beat := CrossingBeat.create(20.0, K.SHARK_PASS, 0, CrossingBeat.Side.EAST)
	var crossing := _aboard(route_id, 60.0, [beat])
	if boss:
		crossing.boss_pass = crossing.plan.index_of(beat)
	CrossingRig.run(crossing, 20.0 - crossing.tuning.shark_lead_s + 0.3)
	return crossing


func test_a_swell_is_not_called_to_somebody_in_the_water() -> void:
	var crossing := _aboard(&"raft", 60.0, [CrossingBeat.create(14.0, K.SWELL, 0, CrossingBeat.Side.EAST)])
	crossing.throw_in(1)
	CrossingRig.run(crossing, 13.0)
	crossing.body_of(1).meters.energy = 100.0
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).danger_line("es"), "", "it sweeps nobody who swims")
	crossing.bring_aboard(1)
	assert_eq((crossing.get_node(^"Hud") as CrossingHud).danger_line("es"), crossing.swell.tuning.from_east[0], "aboard again: hold on")


func test_who_goes_in_with_a_broken_vessel_is_not_told_to_climb() -> void:
	var overboard := OverboardTuning.standard()
	for id: StringName in _vessels():
		var crossing := _aboard(id, 60.0, [])
		var body := crossing.body_of(1)
		for slot: InventorySlot in body.inventory.slots:
			slot.clear()
		body.inventory.add(&"rope", 1)
		body.held_slot = 0
		CrossingRig.run(crossing, 5.0)
		crossing.throw_in(1)
		CrossingRig.run(crossing, 0.1)
		assert_eq(crossing.overboard.line_for(crossing, 1, "es"), "¡Al agua! Súbete. Lo tuyo flota (Soga).", "%s: the vessel is there to climb" % id)
		assert_gt(_usable(crossing, RescuePoint.Kind.CLIMB), 0, "%s" % id)
		crossing.bring_aboard(1)
		body.inventory.add(&"rope", 1)
		CrossingRig.run(crossing, 4.0)
		crossing.hit_vessel(5000.0)
		CrossingRig.run(crossing, 0.1)
		assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "%s broke" % id)
		assert_eq(_usable(crossing, RescuePoint.Kind.CLIMB), 0, "%s: nothing left to climb" % id)
		# La Vieja is alive: she dives, as her route says; everything else breaks up.
		var alive: bool = (GameState.content.get_entry(&"routes", id) as RouteData).vessel == DataEnums.Vessel.TURTLE
		var said: PackedStringArray = overboard.dropped_dived if alive else overboard.dropped_broken
		assert_eq(crossing.overboard.line_for(crossing, 1, "es"), said[0].trim_suffix(".") + " (Soga).", "%s" % id)
		assert_eq(crossing.overboard.line_for(crossing, 1, "en"), said[1].trim_suffix(".") + " (Rope).")
		assert_eq(said[0].contains("partió"), not alive, "%s: \"%s\"" % [id, said[0]])
		assert_false(crossing.overboard.adrift.is_empty(), "%s: and the item does float" % id)
		crossing.queue_free()


func test_a_vessel_that_breaks_under_empty_hands_says_so() -> void:
	for id: StringName in [&"fishing_boat", &"tabla", &"turtle"] as Array[StringName]:
		var crossing := _aboard(id, 60.0, [])
		for slot: InventorySlot in crossing.body_of(1).inventory.slots:
			slot.clear()
		await wait_process_frames(2)
		crossing.hit_vessel(5000.0)
		await wait_process_frames(2)
		var text := CrossingText.standard()
		assert_eq(_row(crossing), (text.dived_swim if id == &"turtle" else text.broke_swim)[0], "%s" % id)
		crossing.queue_free()


# --- the words of the routes -----------------------------------------------------------------------

## Every chain row that offers `route_id`, a variant's own rows too, with the chain it is on.
func _rows_of(route_id: StringName) -> Array[Array]:
	var found: Array[Array] = []
	for chain_id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", chain_id) as ChainData
		var rows: Array[ChainRouteEntryData] = []
		rows.append_array(chain.routes)
		for variant: ChainVariantData in chain.variants:
			rows.append_array(variant.routes)
		for row: ChainRouteEntryData in rows:
			if row.route_id == route_id:
				found.append([chain, row])
	return found


func test_a_sails_hint_promises_the_breeze_only_where_it_rises() -> void:
	var breeze := GameState.content.get_entry(&"weather", &"brisa") as WeatherData
	assert_eq(breeze.roll_weight, 0.0, "it rises only where its family weight says so")
	var rows: Array[Array] = _rows_of(&"tarp_sail")
	assert_gt(rows.size(), 3)
	var alone: int = 0
	for found: Array in rows + _rows_of(&"tabla"):
		var chain := found[0] as ChainData
		var row := found[1] as ChainRouteEntryData
		var rises: bool = breeze.family_weights.get(int(chain.family), 0.0) > 0.0
		var promised: bool = row.hint_es.contains("mañana")
		assert_eq(row.hint_en.contains("morning"), promised, "%s: both languages say the same" % chain.id)
		assert_true(rises or not promised, "%s: nobody waits for a morning breeze that never comes: \"%s\"" % [chain.id, row.hint_es])
		alone += 1 if promised else 0
	assert_eq(alone, 1, "the reef, where it does rise, still says so")


func test_a_boards_hint_promises_no_board_each() -> void:
	var most: int = 0
	for poi_id: StringName in [&"caseta_alquiler", &"caseta_club"] as Array[StringName]:
		var shack := GameState.content.get_entry(&"pois", poi_id) as PoiData
		for entry: SpawnEntryData in shack.loot:
			if entry.ref_id == &"tabla_surf":
				most = maxi(most, entry.count.y)
	assert_lt(most, NetPeers.MAX_PLAYERS, "a shack has fewer boards than a full crew")
	var rows: Array[Array] = _rows_of(&"tabla")
	assert_gt(rows.size(), 3)
	for found: Array in rows:
		var row := found[1] as ChainRouteEntryData
		var where: StringName = (found[0] as ChainData).id
		assert_false(row.hint_es.contains("cada uno") or row.hint_en.contains("each on"), "%s: \"%s\"" % [where, row.hint_es])
		assert_true(row.hint_es.contains("una") and row.hint_en.contains("one"), "%s: it says how many there are" % where)


func test_the_rowboats_hint_counts_its_oars() -> void:
	var boat := GameState.content.get_entry(&"routes", &"bote_remos") as RouteData
	var oars := boat.care_steps[0] as CareStepData
	assert_eq(oars.count, 2, "it takes two")
	assert_true(oars.item_ids.has(&"shovel_oar"), "a shovel oar is one of them")
	for found: Array in _rows_of(&"bote_remos"):
		var row := found[1] as ChainRouteEntryData
		assert_string_contains(row.hint_es, "los dos remos")
		assert_string_contains(row.hint_es, "vale por uno")
		assert_string_contains(row.hint_en, "both oars")
		assert_string_contains(row.hint_en, "counts as one")


func test_ramon_promises_no_course() -> void:
	# No companion holds the course (CrossingDrift reads the players aboard), so he does not say he will.
	var talk := load("res://resources/dialogue/ramon_talk.tres") as DialogueData
	var found: int = 0
	for state: DialogueStateData in talk.states:
		for line: DialogueLineData in state.lines:
			if line.text_es.contains("Este último tramo yo lo conozco"):
				found += 1
				assert_false(line.text_es.contains("te digo") or line.text_en.contains("tell you"), line.text_es)
				# Nor an order that does nothing: no paddle moves the drift, a rider aboard cuts it.
				assert_false(line.text_es.contains("rema") or line.text_en.contains("paddle"), line.text_es)
				assert_true(line.text_es.contains("contigo arriba") and line.text_en.contains("with you aboard"), line.text_es)
	assert_eq(found, 1)
	# What he does say is so: by the Strait's current, the push with the rider aboard, paddling or not,
	# and with nobody aboard.
	var crossing := _aboard(&"gulf_stream", 60.0, [])
	var aboard: float = crossing.drift.rate(crossing)
	crossing.steer.start(1, CrossingSteer.WEST)
	assert_eq(crossing.drift.rate(crossing), aboard, "paddling against it changes nothing")
	crossing.throw_in(1)
	assert_gt(crossing.drift.rate(crossing), aboard, "in the water it pulls more")


# --- Caridad's light on the last crossing ----------------------------------------------------------

func test_caridads_light_eases_the_current_of_every_route_it_is_said_on() -> void:
	var estrecho := EstrechoTuning.standard()
	for id: StringName in GameState.content.list_ids(&"routes"):
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		var own: float = route.current_tiles_per_s
		var dark: float = EstrechoPass.strait_route(route, estrecho, false).current_tiles_per_s
		var lit: float = EstrechoPass.strait_route(route, estrecho, true).current_tiles_per_s
		assert_eq(route.current_tiles_per_s, own, "%s: the game's own route is never written" % id)
		assert_almost_eq(lit, dark * estrecho.beam_current_factor, 0.0001, "%s: by her light the current pulls less" % id)
	# The page is said where there is a current to ease, and nowhere else.
	for id: StringName in [&"raft", &"tarp_sail", &"gulf_stream", &"binoculars_swim"] as Array[StringName]:
		var crossing := _aboard(id, 60.0, [])
		crossing.fe.set_final(true)
		crossing.session().run_record.set_flag(estrecho.beam_flag)
		crossing.enter_strait()
		var said: bool = false
		for step: int in 40:
			CrossingRig.run(crossing, 0.5)
			said = said or _row(crossing) == estrecho.beam_opening[0]
		assert_eq(said, crossing.route.current_tiles_per_s > 0.0, "%s" % id)
		crossing.queue_free()


# --- what does not fit in the bag at sea -----------------------------------------------------------

## A bag with every slot taken by something that stacks with nothing the sea gives.
func _fill(body: PlayerBody) -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	for index: int in body.inventory.slots.size():
		body.inventory.slots[index].item_id = &"machete"
		body.inventory.slots[index].count = 1
		body.inventory.slots[index].uses_left = 5
	body.held_slot = ToolVerbs.NO_SLOT


## What floats beside `crossing`'s deck now, item -> count.
func _afloat(crossing: Crossing) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for entry: Dictionary in crossing.overboard.adrift:
		found[entry["item"]] = int(found.get(entry["item"], 0)) + int(entry["count"])
	return found


func test_a_gift_that_does_not_fit_floats_beside_the_deck() -> void:
	for encounter: EncounterTuning in tuning.encounters:
		if encounter.gifts.is_empty():
			continue
		var crossing := _aboard(&"raft", 60.0, [])
		var body := crossing.body_of(1)
		_fill(body)
		var met := crossing.encounter_of(encounter.piece_id)
		assert_true(met.take(crossing, 1), "%s" % encounter.piece_id)
		var floats: Dictionary[StringName, int] = _afloat(crossing)
		assert_eq(floats.values(), [1], "%s: the gift floats" % encounter.piece_id)
		if floats.size() == 1:
			assert_true(encounter.gifts.has(floats.keys()[0]) or met.mood(crossing) != null, "%s" % [floats])
		# With a hand free it is fished out from the deck, as anything that fell in.
		body.inventory.slots[0].clear()
		assert_true(crossing.overboard.take(crossing, int(crossing.overboard.adrift[0]["id"]), 1))
		assert_eq(body.inventory.count_id(floats.keys()[0]), 1)
		assert_true(crossing.overboard.adrift.is_empty())
		crossing.queue_free()


func test_a_landed_fish_and_the_mats_float_when_the_bag_is_full() -> void:
	var troll := TrollTuning.standard()
	var crossing := _aboard(&"raft", 60.0, [])
	_fill(crossing.body_of(1))
	crossing.troll._land(crossing, 1)
	assert_eq(_afloat(crossing), {troll.landed_item: troll.landed_count} as Dictionary[StringName, int], "the stern line's catch")
	var mat := _aboard(&"raft", 60.0, [CrossingBeat.create(30.0, K.DEBRIS, 0, CrossingBeat.SARGASSUM)])
	_fill(mat.body_of(1))
	mat.tangle_in(mat.plan.beat_at(0))
	assert_eq(_afloat(mat), {Crossing.SARGASSUM_FISH: tuning.sargassum_fish} as Dictionary[StringName, int], "the mat's fish")
	# Room for one of the two: one in the bag, one afloat.
	var one := _aboard(&"raft", 60.0, [CrossingBeat.create(30.0, K.DEBRIS, 0, CrossingBeat.SARGASSUM)])
	var body := one.body_of(1)
	_fill(body)
	var fish := GameState.content.get_entry(&"items", Crossing.SARGASSUM_FISH) as ItemData
	body.inventory.slots[0].item_id = Crossing.SARGASSUM_FISH
	body.inventory.slots[0].count = fish.stack_size - 1
	body.inventory.slots[0].spoil_left_s = -1.0
	one.tangle_in(one.plan.beat_at(0))
	assert_eq(body.inventory.count_id(Crossing.SARGASSUM_FISH), fish.stack_size, "one went in")
	assert_eq(_afloat(one), {Crossing.SARGASSUM_FISH: tuning.sargassum_fish - 1} as Dictionary[StringName, int], "and the other floats")


func test_what_an_item_leaves_behind_at_sea_floats_too() -> void:
	# A can eaten with a full bag leaves its pot: ashore it lies at the feet, at sea it floats.
	var crossing := _aboard(&"raft", 60.0, [])
	var body := crossing.body_of(1)
	_fill(body)
	body.inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
	assert_eq(_afloat(crossing), {&"caldero": 1} as Dictionary[StringName, int])
	# Nothing of a rider who swims with no vessel is kept: there is no deck to float beside.
	var swum := _aboard(&"binoculars_swim", 60.0, [])
	swum.body_of(1).inventory.overflowed.emit(&"caldero", 1, -1, -1.0)
	assert_true(swum.overboard.adrift.is_empty())


# --- small rules of the sea ------------------------------------------------------------------------

func test_a_swell_takes_less_off_the_raft_at_a_higher_level_as_every_hit_does() -> void:
	var usual: int = GameState.experiencia_level
	var lost: Dictionary[int, float] = {}
	for level: int in [0, 8]:
		GameState.experiencia_level = level
		var beat := CrossingBeat.create(20.0, K.SWELL, 0, CrossingBeat.Side.WEST)
		var crossing := _aboard(&"raft", 60.0, [beat])
		var before: float = crossing.integrity.value
		crossing.swell.land(crossing, crossing.plan.beat_at(0))
		lost[level] = before - crossing.integrity.value
		assert_almost_eq(lost[level], crossing.swell.tuning.hit * Experiencia.raft_hit_factor(level), 0.001, "level %d" % level)
	GameState.experiencia_level = usual
	assert_lt(lost[8], lost[0])


func test_a_practised_fisher_casts_and_reels_the_stern_line_faster() -> void:
	var seconds: Dictionary[int, float] = {}
	var casts: Dictionary[int, float] = {}
	for level: int in [0, 3]:
		var crossing := _aboard(&"raft", 90.0, [])
		var body := crossing.body_of(1)
		body.inventory.add(&"fishing_line", 1)
		var practica := Practica.of(body)
		if level > 0:
			practica._xp[DataEnums.Skill.FISHING] = practica.tuning.xp_for(level)
		assert_eq(practica.level(DataEnums.Skill.FISHING), level)
		var point := crossing.troll.point
		body.global_position = point.global_position
		casts[level] = point.hold_time_for(body)
		assert_almost_eq(casts[level], crossing.troll.tuning.cast_hold_s / Practica.fishing_factor(body), 0.0001)
		# The press of the cast lasts as long as its own hold, not the beginner's.
		assert_true(point.lasts_while_held(body, casts[level]))
		crossing.troll.bites.assign([1.0])
		crossing.troll.state = CrossingTroll.State.OUT
		CrossingRig.run(crossing, 1.2)
		crossing.troll.take_line(crossing, 1)
		var spent: float = 0.0
		while crossing.troll.state == CrossingTroll.State.FIGHT and spent < 40.0:
			body.intent = MoveIntent.create(Vector2.ZERO, false, false, not crossing.troll.running)
			if not crossing.troll.running:
				crossing.troll.take_line(crossing, 1)
			body.meters.energy = 100.0
			crossing.advance(0.1)
			spent += 0.1
		assert_eq(crossing.troll.outcome, CrossingTroll.Outcome.LANDED, "level %d lands it" % level)
		seconds[level] = spent
	assert_lt(casts[3], casts[0], "he pays it out faster")
	assert_lt(seconds[3], seconds[0] - 0.5, "and reels it in faster: %s" % [seconds])


# --- the raft's lamp -------------------------------------------------------------------------------

const LAMP: Array[StringName] = [&"raft_farol"]


## A raft with `fitted` 30 s before a rock in its lane, at `clock_s` of the day; what the last test left
## of the sky is put back by before_each.
func _toward_a_rock(fitted: Array[StringName], clock_s: float, watched: bool = false) -> Crossing:
	WeatherManager.sky.start_at(clock_s)
	var beats: Array[RefCounted] = [CrossingBeat.create(30.0, K.ROCK, 0)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats, fitted)
	crossing.session().climate = WeatherManager.sky.climate
	if watched:
		crossing.body_of(1).global_position = crossing.bow_spot(1)
	return crossing


## How long before the rock lands the screen names it, to a tenth.
func _called_before(crossing: Crossing) -> float:
	var hud := crossing.get_node("Hud") as CrossingHud
	while crossing.elapsed_s < 29.9:
		CrossingRig.run(crossing, 0.1)
		if CrossingText.standard().rock_go_east[0] == hud.danger_line("es"):
			return snappedf(30.0 - crossing.elapsed_s, 0.1)
	return 0.0


func _lamps(crossing: Crossing) -> Array[LightSpot]:
	LightKeeper.of(crossing.session()).step(0.0)
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(crossing.session()):
		found.append(spot)
	return found


func test_by_night_the_lamp_shows_the_rock_sooner() -> void:
	var night: float = DayClock.NIGHT_START_S + 10.0
	var usual: float = tuning.hazard_lead_s
	assert_almost_eq(_called_before(_toward_a_rock([], night)), usual, 0.11, "with no lamp")
	assert_almost_eq(_called_before(_toward_a_rock(LAMP, night)), usual + tuning.lamp_lead_s, 0.11, "with the lamp")
	assert_almost_eq(_called_before(_toward_a_rock(LAMP, 0.0)), usual, 0.11, "by day it is a lamp put out")
	assert_almost_eq(_called_before(_toward_a_rock([], night, true)), usual + tuning.vigia_lead_s, 0.11, "a lookout")
	assert_almost_eq(_called_before(_toward_a_rock(LAMP, night, true)), usual + maxf(tuning.vigia_lead_s, tuning.lamp_lead_s), 0.11, "the two do not add up")


func test_a_lookout_who_leaves_the_bow_to_paddle_keeps_the_call_they_heard() -> void:
	# The lamp calls later than a lookout. Who hears the rock from the bow and goes to the paddle must not
	# see the call go out and come back.
	var crossing := _toward_a_rock(LAMP, DayClock.NIGHT_START_S + 10.0, true)
	assert_almost_eq(_called_before(crossing), tuning.hazard_lead_s + tuning.vigia_lead_s, 0.11, "called from the bow")
	crossing.body_of(1).global_position = crossing.deck_center()
	var hud := crossing.get_node("Hud") as CrossingHud
	var gone := PackedStringArray()
	for step: int in 12:
		CrossingRig.run(crossing, 0.1)
		if hud.danger_line("es") != CrossingText.standard().rock_go_east[0]:
			gone.append("%.1f s before" % (30.0 - crossing.elapsed_s))
	assert_eq(crossing.lookout, 0, "nobody watches now")
	assert_eq(gone, PackedStringArray(), "the call stays")


func test_by_night_the_lamp_lights_the_deck_at_sea() -> void:
	var night: float = DayClock.NIGHT_START_S + 10.0
	assert_eq(_lamps(_toward_a_rock([], night)).size(), 0, "no lamp, no light")
	assert_eq(_lamps(_toward_a_rock(LAMP, 0.0)).size(), 0, "nor by day")
	var crossing := _toward_a_rock(LAMP, night)
	var lamps := _lamps(crossing)
	assert_eq(lamps.size(), 1)
	assert_eq(lamps[0].global_position, crossing.deck_center())
	assert_eq(lamps[0].light_radius_tiles, LightTuning.standard().raft_kind.light_radius_tiles)
	var darkness := NightDarkness.make(crossing.session())
	add_child_autofree(darkness)
	var clear := Vector3(crossing.deck_center().x, crossing.deck_center().y, lamps[0].light_radius_tiles * Crossing.TILE_PX)
	assert_has(darkness.world_lights(crossing.body_of(1), crossing), clear, "the dark leaves it clear")
	# What broke up burns no lamp, and calls nothing.
	crossing.integrity.hit(999.0)
	await wait_physics_frames(1)
	assert_eq(_lamps(crossing).size(), 0, "a broken raft has no lamp")
	assert_false(crossing.farol_lit())
