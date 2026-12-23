extends GutTest
## lo-que-ya-llevaba (coop-networking "What a player did before a drop is still theirs") in the shell,
## offline, with exactly 1 player: the lone player's stretches of sleep add up and a found text pays
## once; and each book the host keeps by peer id follows a player who comes back under a new one (here
## the lone player, as if they had been OLD_PEER).

const DIARY: StringName = &"diario_periodo_especial"
const GARRIDO: StringName = &"garrido"
const OLD_PEER: int = 7
const MORALE: DataEnums.Meter = DataEnums.Meter.MORALE

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_lo_que_ya_llevaba")
	rig.before()


func after_each() -> void:
	rig.after()


func _back(shell: GameShell) -> void:
	shell.session.player_rebound.emit(OLD_PEER, 1, shell.session.body(1))


static func _rest(shell: GameShell) -> RestKeeper:
	return shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


func test_a_book_moves_and_a_list_is_renamed() -> void:
	var book: Dictionary[int, float] = {OLD_PEER: 4.0, 9: 1.0}
	PeerBook.move(book, OLD_PEER, 1)
	assert_eq(book, {9: 1.0, 1: 4.0} as Dictionary[int, float])
	PeerBook.move(book, OLD_PEER, 9)
	PeerBook.move(book, 1, 1)
	assert_eq(book, {9: 1.0, 1: 4.0} as Dictionary[int, float], "nobody by that id, and the same id: nothing")
	var list: Array[int] = [3, OLD_PEER]
	PeerBook.rename(list, OLD_PEER, 1)
	PeerBook.rename(list, 12, 5)
	assert_eq(list, [3, 1] as Array[int])


func test_solo_two_stretches_of_sleep_make_a_night_and_a_text_pays_once() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var rest := _rest(shell)
	rest.set_physics_process(false)
	shell.session.climate.phase = DataEnums.DayPhase.NIGHT
	var fire := Node2D.new()
	add_child_autofree(fire)
	fire.global_position = body.global_position
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	for stretch: int in 2:
		assert_eq(rest.rest_for(1), RestKeeper.Note.NONE, "lies down")
		rest._step_peer(1, rest.tuning.full_night_s * 0.5)
		rest.wake_for(1, RestKeeper.Note.NONE)
	assert_almost_eq(rest.slept_s(1), rest.tuning.full_night_s, 0.01, "both stretches count")
	assert_eq(rest.rest_for(1), RestKeeper.Note.NONE)
	rest._dawn()
	assert_eq(rest.last_note, RestKeeper.Note.WOKE_RESTED, "as the night they are")
	var lectura := Lectura.of(shell.session)
	var diary := GameState.content.get_entry(&"items", DIARY) as TextData
	body.meters.set_value(MORALE, 40.0)
	lectura.read(body, diary)
	var after: float = body.meters.value(MORALE)
	assert_gt(after, 40.0, "the first read's Ánimo")
	lectura.read(body, diary)
	assert_eq(body.meters.value(MORALE), after, "and once")


func test_what_was_slept_and_read_follows_whoever_comes_back() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var rest := _rest(shell)
	rest._slept_s[OLD_PEER] = rest.tuning.full_night_s
	rest._bed_s[OLD_PEER] = 30.0
	var lectura := Lectura.of(shell.session)
	lectura.read_by[OLD_PEER] = {DIARY: []}
	_back(shell)
	assert_eq(rest.slept_s(1), rest.tuning.full_night_s)
	assert_eq(rest.slept_s(OLD_PEER), 0.0)
	assert_eq(rest.slept_in_bed_s(1), 30.0)
	assert_true(lectura.has_read(1, DIARY))
	body.meters.set_value(MORALE, 40.0)
	assert_false(lectura.read(body, GameState.content.get_entry(&"items", DIARY) as TextData).is_empty(), "its page opens")
	assert_eq(body.meters.value(MORALE), 40.0, "and pays nothing again")


func test_the_inspector_and_the_radio_know_them() -> void:
	var shell := rig.shell()
	var inspector := shell.session.find_children("*", "InspectorKeeper", true, false)[0] as InspectorKeeper
	inspector.book_of(GARRIDO).calm[OLD_PEER] = 12.0
	var radio := RadioSet.new()
	add_child_autofree(radio)
	radio.setup(shell.session, null)
	radio.heard_by.append(OLD_PEER)
	_back(shell)
	assert_eq(inspector.book_of(GARRIDO).calm, {1: 12.0} as Dictionary[int, float])
	assert_eq(radio.heard_by, [1] as Array[int])


func test_their_ended_crossing_is_still_theirs() -> void:
	var shell := rig.shell()
	var ended := CrossingResult.new()
	ended.route_id = &"raft"
	ended.riders[OLD_PEER] = {"health": 60.0, "energy": 50.0, "aboard": true, "dead": false}
	var before := CrossingResult.new()
	before.riders[OLD_PEER] = {"health": 90.0, "energy": 90.0, "aboard": true, "dead": false}
	shell.travel._results.append(ended)
	shell.travel.landed_results.append(before)
	_back(shell)
	assert_eq(ended.riders.keys(), [1])
	assert_eq(ended.riders[1]["health"], 60.0)
	assert_eq(before.riders.keys(), [1])
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	assert_eq(shell.travel._scatter_by_peer()[1], raft.arrival_scatter_tiles, "washed up as by raft")


func test_a_rock_cuts_a_swimmer_once_whoever_they_are() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 60.0, 90.0)
	var first: int = crossing.peers()[1]
	crossing._cut[3] = [1, first]
	(crossing.get_parent() as CoopSession)._rebind_body(first, 42)
	assert_eq(crossing._cut[3], [1, 42])
