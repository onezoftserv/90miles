extends GutTest
## a-quien-le-toca (coop-networking "Rock, paper, scissors", ui-shell "The hands on screen"): the host's
## rules in one session with no network; two peers are in test_a_quien_le_toca_net.gd. Solo: with exactly 1
## player there is nobody to dare and no line of it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const H := Suertes.Hand
const TITA: int = 9
const PEPE: int = 12
const HOST: int = CoopSession.HOST_ID
const HOME: Vector2 = Vector2(200.0, 200.0)

var tuning: SuertesTuning = SuertesTuning.standard()
var session: CoopSession
var hands: Suertes
var now_s: float = 100.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	now_s = 100.0


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _party(others: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.clock = func() -> float: return now_s
	session.start()
	var ground := GridTerrain.new()
	ground.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.BEACH)
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false
		body.terrain = ground
		body.position = HOME
		body.meters.morale = 50.0
	hands = Suertes.of(session)
	hands.set_physics_process(false)


func _said(peer_id: int) -> String:
	var bubble := session.body(peer_id).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.label.text.replace("\n", " ") if bubble != null else ""


func _play(one: int, other: int) -> void:
	hands.answer_hand(HOST, one)
	hands.answer_hand(TITA, other)
	hands.step(0.1)


func test_what_beats_what() -> void:
	for hand: int in H.values():
		assert_eq(Suertes.beats(hand, hand), 0)
	for pair: Array in [[H.PAPER, H.ROCK], [H.ROCK, H.SCISSORS], [H.SCISSORS, H.PAPER]]:
		assert_eq(Suertes.beats(pair[0], pair[1]), 1)
		assert_eq(Suertes.beats(pair[1], pair[0]), -1)


func test_a_dare_taken_begins_and_the_loser_says_so() -> void:
	_party([TITA])
	assert_true(hands.answer_dare(HOST, TITA))
	assert_null(hands.game_of(HOST), "it takes two")
	assert_true(hands.answer_dare(TITA, HOST))
	assert_eq(hands.against, TITA)
	assert_true(hands.answer_hand(HOST, H.PAPER))
	assert_false(hands.answer_hand(HOST, H.ROCK), "the first hand counts")
	hands.step(0.1)
	assert_false(hands.game_of(HOST).shown, "nothing is shown before the other has chosen")
	hands.answer_hand(TITA, H.ROCK)
	hands.step(0.1)
	assert_string_contains(_said(HOST), "Papel")
	assert_string_contains(_said(TITA), "Piedra")
	hands.step(tuning.show_s)
	assert_true(tuning.lost_es.has(_said(TITA)), _said(TITA))
	assert_eq(hands.against, 0)
	assert_eq(session.body(HOST).meters.morale, 50.0 + tuning.animo)
	assert_eq(session.body(TITA).meters.morale, 50.0 + tuning.animo)


func test_it_lifts_once_in_a_while() -> void:
	_party([TITA])
	for _game: int in 2:
		now_s += tuning.dare_every_s + 1.0
		hands.answer_dare(HOST, TITA)
		hands.answer_dare(TITA, HOST)
		_play(H.PAPER, H.ROCK)
		hands.step(tuning.show_s)
	assert_eq(session.body(HOST).meters.morale, 50.0 + tuning.animo)


func test_a_draw_goes_again_and_then_both_go() -> void:
	_party([TITA])
	hands.answer_dare(HOST, TITA)
	hands.answer_dare(TITA, HOST)
	for nth: int in tuning.rounds:
		assert_eq(hands.game_of(HOST).round_nth, nth + 1)
		_play(H.ROCK, H.ROCK)
		hands.step(tuning.show_s)
	assert_null(hands.game_of(HOST))
	assert_eq(_said(HOST), tuning.drawn[0])


func test_who_does_not_choose_leaves_it_to_chance() -> void:
	_party([TITA])
	hands.answer_dare(HOST, TITA)
	hands.answer_dare(TITA, HOST)
	hands.step(tuning.choose_s + 0.1)
	assert_true(hands.game_of(HOST).shown)


func test_walking_off_or_a_blow_ends_it() -> void:
	_party([TITA])
	hands.answer_dare(HOST, TITA)
	hands.answer_dare(TITA, HOST)
	session.body(TITA).position = HOME + Vector2(80.0, 0.0)
	hands.step(0.1)
	assert_null(hands.game_of(HOST))
	assert_eq(hands.against, 0)
	session.body(TITA).position = HOME
	now_s += 20.0
	hands.answer_dare(HOST, TITA)
	hands.answer_dare(TITA, HOST)
	session.body(HOST).meters.health -= 5.0
	hands.step(0.1)
	assert_null(hands.game_of(HOST))


func test_who_may_be_dared() -> void:
	_party([TITA, PEPE])
	assert_false(hands.answer_dare(HOST, HOST))
	assert_false(hands.answer_dare(HOST, 77))
	session.body(PEPE).position = HOME + Vector2(80.0, 0.0)
	assert_false(hands.answer_dare(HOST, PEPE), "too far")
	session.body(TITA).meters.dead = true
	assert_false(hands.answer_dare(HOST, TITA))
	session.body(TITA).meters.dead = false
	hands.answer_dare(HOST, TITA)
	now_s += tuning.dare_stands_s + 1.0
	hands.answer_dare(TITA, HOST)
	assert_null(hands.game_of(HOST), "an old dare no longer stands: this one is new")


func test_the_line_and_the_keys() -> void:
	_party([TITA])
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, false)
	hud.strip.body = session.body(HOST)
	var row := hud.get_node(NodePath(SuertesRow.NODE_NAME)) as SuertesRow
	var text := HudText.load_default()
	assert_eq(row.line(text, "es"), "")
	hands.answer_dare(TITA, HOST)
	assert_string_contains(row.line(text, "es"), "te reta")
	var tita: PlayerBody = session.body(TITA)
	var near: Vector2 = tita.position
	tita.position = near + Vector2(2.0 * CreatureNav.TILE, 0.0)
	assert_eq(row.line(text, "es"), "", "out of reach the same key throws, and only the item line speaks of it")
	tita.position = near
	assert_string_contains(row.line(text, "es"), "te reta", "and it comes back with her")
	hands.answer_dare(HOST, TITA)
	assert_string_contains(row.line(text, "es"), "Papel")
	row._process(0.0)
	assert_true(session.body(HOST).hud_holds_interact, "the interact key chooses")
	assert_false(hud.strip.accepts_use())
	hud.notice.show_line("Se acabó el agua.", 3.0)
	assert_lte(hud.notice.top_y() + Letra.row_px(), row.position.y, "a notice stands over it")
	hud.strip._show_line()
	assert_false(hud.strip.item_line_panel.visible, "the line under it says nothing of the same keys")
	# primero-lo-que-pasa: the press that gets a player up shows no hand.
	var press := InputEventAction.new()
	press.action = SuertesRow.ACTIONS[0]
	press.pressed = true
	session.body(HOST).rest_state = PlayerBody.REST_SIESTA
	row._input(press)
	assert_eq(hands.chosen, Suertes.NONE)
	session.body(HOST).rest_state = 0
	hands.choose(H.ROCK)
	assert_string_contains(row.line(text, "en"), "No peeking")
	row._process(0.0)
	assert_false(session.body(HOST).hud_holds_interact)
	assert_eq(hands.game_of(HOST).hands[HOST], H.ROCK)


func test_solo_has_none_of_it() -> void:
	_party([])
	assert_false(hands.answer_dare(HOST, HOST))
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, HOST, true)
	assert_null(hud.get_node_or_null(NodePath(SuertesRow.NODE_NAME)))


func test_every_line_in_both_languages() -> void:
	assert_eq(tuning.lost_es.size(), tuning.lost_en.size())
	assert_eq(tuning.hands_es.size(), 3)
	assert_eq(tuning.hands_en.size(), 3)
	for pair: PackedStringArray in [tuning.dare, tuning.drawn] as Array[PackedStringArray]:
		assert_eq(pair.size(), 2)
