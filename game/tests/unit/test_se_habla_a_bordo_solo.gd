extends GutTest
## se-habla-a-bordo (npcs-dialogue "The companions talk at sea") with exactly 1 player, offline (no hosting, no
## port, no second peer), through the real shell: Papo rides the raft with the lone player and says something
## as they set off, once a shark went by, in a calm stretch and with land ahead, each line once a run, never
## while a danger lands; in the water once the raft broke; and nothing after somebody died.

const PAPO: StringName = &"papo"
const CHINO: StringName = &"el_chino"
const RAFT: StringName = &"raft"
const LENGTH_S: float = 80.0

var rig: PeopleRig
var shell: GameShell
# What was called out over somebody's head, and over whose.
var said: Array[String] = []
var speakers: Array[Node2D] = []


func before_each() -> void:
	said.clear()
	speakers.clear()
	rig = PeopleRig.new(self, "test_se_habla_a_bordo_solo")
	rig.before()


func after_each() -> void:
	rig.after()


# The lone player at sea on a raft with `mates`, on a crossing of LENGTH_S with `beats`.
func _sail(beats: Array[RefCounted] = [], mates: Array[StringName] = [PAPO], riders: int = 1) -> Crossing:
	shell = rig.shell()
	var session := shell.session
	var companions := _people().companions
	var ids: Array[int] = []
	for peer: int in range(1, riders + 1):
		ids.append(peer)
	for id: StringName in mates:
		_people().talk_of(id)
		companions._join(id, session.body(1).global_position)
		var member: CompanionKeeper.Member = companions.members[id]
		member.where = CompanionKeeper.Where.ABOARD
		member.route_id = RAFT
		member.riders = ids
		member.body.queue_free()
	session.body(1).left_island = true
	session.call_shown.connect(func(speaker: Node2D, words: String) -> void:
		speakers.append(speaker)
		said.append(words))
	var crossing := CrossingRig.launch_on(session, RAFT, ids, 100.0, LENGTH_S, beats)
	crossing.name = Crossing.node_name_for(crossing.serial)
	crossing.set_physics_process(false)
	(crossing.get_node(^"Companions") as CrossingCompanionsLook).step()
	return crossing


func _people() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


# The crossing goes on for `seconds`, the keeper looking on; the ids of the lines said, with when.
func _go(crossing: Crossing, seconds: float) -> Array[String]:
	var told: Array[String] = []
	for i: int in roundi(seconds / CrossingRig.STEP_S):
		CrossingRig.run(crossing, CrossingRig.STEP_S)
		if crossing.finished:
			break
		var id: StringName = _people().sea_talk.look(crossing)
		if not id.is_empty():
			told.append("%s at %d" % [id, floori(crossing.elapsed_s)])
	return told


func _moments(told: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for each: String in told:
		out.append(each.get_slice("_mar_", 1).get_slice("_", 0))
	return out


func test_a_companion_speaks_as_the_crossing_goes() -> void:
	var crossing := _sail()
	var told := _go(crossing, LENGTH_S)
	assert_eq(_moments(told), ["salida", "calma", "tierra"] as Array[String], "%s: small talk once, and a word kept for land" % [told])
	assert_eq(told[0], "papo_mar_salida_1 at 3")
	assert_eq(said.size(), 3)
	assert_eq(said[0], "Primera, segunda... y sin freno de mano, mijo.")
	assert_true(speakers[0] is Sprite2D, "over the companion drawn on the deck")
	assert_true(RecuerdosKeeper.of(shell.session)._heard.has("papo_mar_salida_1"), "and the profile keeps it")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_two_companions_take_turns_and_somebody_calls_land() -> void:
	var crossing := _sail([], [PAPO, CHINO])
	var told := _go(crossing, LENGTH_S)
	assert_eq(_moments(told), ["salida", "calma", "calma", "tierra"] as Array[String], str(told))
	assert_eq([told[0].begins_with("papo"), told[1].begins_with("el_chino"), told[2].begins_with("papo"), told[3].begins_with("el_chino")], [true, true, true, true], str(told))


func test_what_just_happened_is_said_once_it_is_over() -> void:
	var beats: Array[RefCounted] = [CrossingRig.beat(18.0, CrossingBeat.Kind.SHARK_PASS), CrossingRig.beat(40.0, CrossingBeat.Kind.SQUALL)]
	var crossing := _sail(beats)
	shell.session.body(1).meters.health = 100.0
	var told := _go(crossing, 17.9)
	assert_eq(_moments(told), ["salida"] as Array[String])
	_people().sea_talk._trips[crossing.serial].next_s = 0.0
	assert_eq(_people().sea_talk.look(crossing), &"", "nobody talks with the shark on them")
	told = _go(crossing, 6.0)
	assert_eq(_moments(told), ["tiburon"] as Array[String], str(told))
	assert_gte(crossing.elapsed_s, 18.0 + SeaTalkKeeper.AFTER_S)


func test_no_line_comes_twice_in_a_run() -> void:
	var crossing := _sail()
	var talk := _people().sea_talk
	var told: Array[String] = []
	for trip: int in 5:
		talk._trips.clear()
		crossing.elapsed_s = 0.0
		told.append_array(_go(crossing, 5.0))
	assert_eq(told.size(), 4, "four ways to set off, and then none: %s" % [told])
	assert_eq(talk.said.size(), 4)
	var once: Dictionary = {}
	for id: StringName in talk.said:
		once[id] = true
	assert_eq(once.size(), 4)


func test_a_line_from_an_earlier_run_waits_for_the_others() -> void:
	var crossing := _sail()
	shell.session.body(1).heard_before = YaDicho.places(PackedInt32Array([YaDicho.key_of(&"papo_mar_salida_1")]))
	assert_eq(_go(crossing, 5.0), ["papo_mar_salida_2 at 3"] as Array[String])


func test_in_the_water_once_the_raft_broke() -> void:
	var crossing := _sail()
	_go(crossing, 5.0)
	crossing.hit_vessel(1000.0)
	assert_true(crossing.integrity.broken)
	var told := _go(crossing, 3.0)
	assert_eq(_moments(told), ["agua"] as Array[String], str(told))
	assert_eq(_go(crossing, 20.0), [] as Array[String], "once, and then they swim")


func test_a_call_to_the_one_who_fell_in() -> void:
	var crossing := _sail()
	_go(crossing, 4.0)
	crossing.throw_in(1)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER)
	var told := _go(crossing, 2.0)
	assert_eq(_moments(told), ["borda"] as Array[String], "it waits for no quiet moment: %s" % [told])
	assert_true(said[-1].contains("¡"), "a shout")
	assert_eq(_go(crossing, 20.0), [] as Array[String], "once, while they swim back")


func test_quiet_after_a_loss() -> void:
	var crossing := _sail()
	_people().news.mourning = true
	assert_eq(_go(crossing, 20.0), [] as Array[String], "somebody was left on the island they come from")
	_people().news.mourning = false
	shell.session.body(1).meters.dead = true
	assert_eq(_go(crossing, 5.0), [] as Array[String], "and nobody jokes over the one who just died")


func test_swimmers_save_their_breath() -> void:
	var crossing := _sail()
	crossing.route.riders_swim = true
	crossing.integrity.maximum = 0.0
	assert_eq(_go(crossing, 30.0), [] as Array[String])


func test_the_window_shows_under_the_raft_to_its_riders() -> void:
	var crossing := _sail()
	var windows: CallWindows = shell.hud.call_windows
	_go(crossing, 5.0)
	assert_eq(windows.count(), 1, "the rider reads it at sea")
	if windows.count() == 0:
		return
	var sprite := windows.speaker_of(0) as Sprite2D
	assert_eq(CallWindows.sea_look_of(sprite), crossing.get_node(^"Companions"))
	var deck_bottom: float = shell.hud.world_to_hud(sprite.get_global_transform_with_canvas() * Vector2(0.0, crossing.deck_rect().end.y - sprite.global_position.y)).y
	assert_gte(windows.rect_of(0).position.y, floorf(deck_bottom), "under the deck, where nothing comes from")
	assert_eq(windows.side_of(0), CallWindows.Side.TOP)
	windows.local_peer = 2
	assert_false(windows.hears(sprite), "somebody who stayed ashore hears nothing")
	shell.session.body(1).left_island = false
	windows.local_peer = 1
	assert_true(windows.hears(sprite))


func test_a_saved_run_remembers_what_was_said() -> void:
	assert_true(RunSnapshot.KEPT[&"Npcs/CharlaDeMar"].has(&"said"))
