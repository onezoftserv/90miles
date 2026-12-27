extends GutTest
## con-los-ojos-en-el-mar (npcs-dialogue "The companions talk at sea"; crossing "What lies on the course is
## called", "A danger's call comes first") with exactly 1 player, offline (no hosting, no port, no second peer):
## a companion keeps a word for the coast and for Florida, greets whoever climbs aboard, sees the cutter go, and
## calls the sea calm only when it is. The row is read before anybody jokes over it, what a danger cuts short
## comes back whole, and the way round a rock does not change its mind.

const CHINO: StringName = &"el_chino"
const PAPO: StringName = &"papo"
const RAFT: StringName = &"raft"
const LENGTH_S: float = 80.0
const K := CrossingBeat.Kind
const WEST: int = 0

var rig: PeopleRig
var shell: GameShell
var text: CrossingText = CrossingText.standard()


func before_each() -> void:
	rig = PeopleRig.new(self, "test_con_los_ojos_en_el_mar_solo")
	rig.before()


func after_each() -> void:
	rig.after()


# The lone player at sea on a raft with El Chino, on a crossing of LENGTH_S with `beats`.
func _sail(beats: Array[RefCounted] = [], mates: Array[StringName] = [CHINO]) -> Crossing:
	shell = rig.shell()
	var session := shell.session
	var companions := _people().companions
	for id: StringName in mates:
		_people().talk_of(id)
		companions._join(id, session.body(1).global_position)
		var member: CompanionKeeper.Member = companions.members[id]
		member.where = CompanionKeeper.Where.ABOARD
		member.route_id = RAFT
		member.riders = [1] as Array[int]
		member.body.queue_free()
	session.body(1).left_island = true
	var crossing := CrossingRig.launch_on(session, RAFT, [1] as Array[int], 100.0, LENGTH_S, beats)
	crossing.name = Crossing.node_name_for(crossing.serial)
	crossing.set_physics_process(false)
	(crossing.get_node(^"Companions") as CrossingCompanionsLook).step()
	return crossing


# The same in the Gulf Stream, whose line is on the row from the start.
func _stream() -> Crossing:
	var crossing := _sail()
	crossing.enter_strait()
	crossing.in_stream = true
	return crossing


func _people() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


func _hud(crossing: Crossing) -> CrossingHud:
	return crossing.get_node(^"Hud") as CrossingHud


# The crossing goes on for `seconds` with its HUD drawn, the keeper looking on: the moments of the lines said.
func _go(crossing: Crossing, seconds: float) -> Array[String]:
	var told: Array[String] = []
	for i: int in roundi(seconds / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		if crossing.finished:
			break
		_hud(crossing)._refresh()
		var id: StringName = _people().sea_talk.look(crossing)
		if not id.is_empty():
			told.append(String(id).get_slice("_mar_", 1).get_slice("_", 0))
	return told


func test_the_word_for_the_coast_is_never_spent() -> void:
	var crossing := _sail()
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")
	_go(crossing, 60.0)
	var trip: SeaTalkKeeper.Trip = _people().sea_talk._trips[crossing.serial]
	trip.lines = SeaTalkKeeper.PER_CROSSING
	trip.by_mate[CHINO] = SeaTalkKeeper.PER_MATE
	assert_eq(_go(crossing, 15.0), ["tierra"] as Array[String], "however much was said")


func test_a_moment_past_the_last_line_does_not_stand_before_the_coast() -> void:
	var crossing := _sail([], [CHINO, PAPO])
	_go(crossing, 66.0)
	var sea := _people().sea_talk
	var trip: SeaTalkKeeper.Trip = sea._trips[crossing.serial]
	trip.by_moment.erase(SeaTalkKeeper.LAND)
	trip.lines = SeaTalkKeeper.PER_CROSSING
	trip.next_s = 0.0
	SeaTalkKeeper.new()._happened(trip, SeaTalkKeeper.HIT, crossing.elapsed_s - SeaTalkKeeper.AFTER_S)
	assert_eq(_go(crossing, 1.5), ["tierra"] as Array[String], "the bump goes untold, and the coast does not")


func test_the_cutters_warning_is_the_huds_alone() -> void:
	var crossing := _sail([CrossingBeat.create(LENGTH_S * 0.6, K.CUTTER, 0, WEST)])
	_go(crossing, 1.0)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.AWAY)
	assert_ne(crossing.cutter.opening_line(crossing, 1.0, "es", 1), "", "there is one")
	assert_eq(crossing.cutter.line_for(crossing, "es", 1), "", "read once, it does not come back from here")


func test_somebody_sees_florida() -> void:
	var crossing := _sail()
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var told := _go(crossing, LENGTH_S)
	assert_eq(told.front(), "estrecho", "the last crossing has a setting off of its own: %s" % [told])
	assert_eq(told.back(), "yuma", str(told))
	assert_false(told.has("tierra"))


func test_the_opening_is_read_before_anybody_jokes_over_it() -> void:
	var crossing := _stream()
	assert_eq(_go(crossing, text.stream_line_s - 0.5), [] as Array[String])
	assert_true(_hud(crossing).telling())
	assert_eq(_go(crossing, 4.0), ["salida"] as Array[String], "and then they do")


func test_the_cutter_went_by_and_somebody_noticed() -> void:
	var crossing := _sail([CrossingBeat.create(30.0, K.CUTTER, 0, WEST)])
	crossing._states[1] = Crossing.Rider.TIED
	var told: Array[String] = _go(crossing, 30.0)
	assert_false(told.has("lancha"), "not while it is there: %s" % [told])
	told = _go(crossing, crossing.cutter.tuning.sweep_s + 12.0)
	assert_eq(crossing.cutter.phase(crossing), CrossingCutter.Phase.PASSED)
	assert_true(told.has("lancha"), str(told))
	assert_eq(told.count("lancha"), 1)


func test_whoever_climbs_aboard_is_greeted() -> void:
	var crossing := _sail()
	_go(crossing, 24.0)
	var castaway: CrossingEncounter = null
	for encounter: CrossingEncounter in crossing.encounters:
		if encounter.tuning.piece_id == SeaTalkKeeper.CASTAWAY:
			castaway = encounter
	assert_not_null(castaway)
	assert_true(castaway.take(crossing, 1))
	assert_eq(_go(crossing, castaway.tuning.line_s - 0.3), [] as Array[String], "after the row says who he is")
	assert_eq(_go(crossing, 8.0), ["naufrago"] as Array[String])


func test_nobody_jokes_over_one_left_behind() -> void:
	var crossing := _sail()
	_go(crossing, 24.0)
	for encounter: CrossingEncounter in crossing.encounters:
		if encounter.tuning.piece_id == SeaTalkKeeper.CASTAWAY:
			encounter._set_state(CrossingEncounter.LOST, crossing.elapsed_s)
	assert_eq(_go(crossing, SeaTalkKeeper.STIRRED_S - 0.5), [] as Array[String])


func test_the_sea_is_calm_only_when_it_is() -> void:
	# A rock well wide of the raft every six seconds.
	var beats: Array[RefCounted] = []
	for i: int in 9:
		beats.append(CrossingBeat.create(6.0 + i * 6.0, K.ROCK, 5))
	assert_false(_go(_sail(beats), 60.0).has("calma"), "dodged or not, they went by")


func test_no_small_talk_with_a_squall_in_sight() -> void:
	var crossing := _sail([CrossingRig.beat(20.0 + text.squall_far_s, K.SQUALL)])
	assert_false(_go(crossing, 19.0 + text.squall_far_s).has("calma"), "the row says it is coming")


func test_the_way_round_does_not_change_its_mind() -> void:
	var crossing := _sail([CrossingBeat.create(20.0, K.ROCK, 0)])
	CrossingRig.run(crossing, 16.0)
	crossing.steer.position = 0.2
	assert_eq(_hud(crossing).current_line("es"), text.rock_go_east[0])
	crossing.steer.position = -0.2
	assert_eq(CrossingCourse.way_round(crossing, crossing.plan.events[0] as CrossingBeat), CrossingSteer.WEST, "asked now, the other way is a hair shorter")
	assert_eq(_hud(crossing).current_line("es"), text.rock_go_east[0], "but they are on their way already")
	crossing.steer.position = -1.3
	if CrossingCourse.hits(crossing, crossing.plan.events[0] as CrossingBeat):
		assert_eq(_hud(crossing).current_line("es"), text.rock_go_west[0], "gone the other way for good: that one")


func test_only_the_first_rock_teaches() -> void:
	assert_string_contains(text.rock_struck[0], "se esquiva remando")
	assert_string_contains(text.rock_struck[1], "Paddle")
	for i: int in range(2, text.rock_struck.size()):
		assert_false(text.rock_struck[i].contains("esquiva") or text.rock_struck[i].contains("Paddle"), text.rock_struck[i])


func test_an_opening_cut_short_comes_back_whole_and_one_read_does_not() -> void:
	for read: bool in [false, true]:
		var crossing := _stream()
		var hud := _hud(crossing)
		_go(crossing, text.read_s + 0.4 if read else 1.0)
		var opening: String = hud.shown_line
		assert_true(text.stream_opening.has(opening), opening)
		hud._leak_line_until_s = crossing.elapsed_s + 1.0
		_go(crossing, 0.5)
		assert_eq(hud.shown_line, text.leak[0])
		_go(crossing, 0.8)
		assert_eq(hud.shown_line == opening, not read, "read already: %s" % read)
		if not read:
			_go(crossing, text.stream_line_s - 0.8)
			assert_eq(hud.shown_line, opening, "with its whole time")


func test_how_an_encounter_ended_comes_back_whole_or_not_at_all() -> void:
	for read: bool in [false, true]:
		var crossing := _sail()
		_go(crossing, 10.0)
		var encounter: CrossingEncounter = crossing.encounters[0]
		encounter.take(crossing, 1)
		_go(crossing, text.read_s + 0.3 if read else 0.6)
		var words: String = encounter.line_for(crossing, "es")
		assert_eq(_hud(crossing).shown_line, words)
		_hud(crossing)._leak_line_until_s = crossing.elapsed_s + 1.0
		_go(crossing, 1.3)
		assert_eq(_hud(crossing).shown_line == words, not read, "read already: %s" % read)
		if not read:
			_go(crossing, encounter.tuning.line_s - 0.6)
			assert_eq(_hud(crossing).shown_line, words, "with its whole time")
