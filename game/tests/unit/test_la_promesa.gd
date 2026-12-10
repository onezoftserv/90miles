extends GutTest
## la-promesa (survival-meters "Maximum Salud", "La promesa"; ui-shell "Promise mark"): a player
## has a maximum Salud; at the little shrine they may give up part of it for one time of getting
## up alone later in the run. Solo that is the revive co-op gets from a teammate: it is kept the
## moment Salud empties. In co-op the player goes down as always and it is kept only when the
## timer ends with nobody having helped. One promise a run. The host's side with no network; the
## two-peer case is in test_la_promesa_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const M := DataEnums.Meter
const P := SurvivalMeters.Promise
const FRAME_S: float = 1.0 / 60.0
const TITA: int = 9

var tuning: PromesaTuning
var session: CoopSession


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = PromesaTuning.standard()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _meters() -> SurvivalMeters:
	var meters := SurvivalMeters.new()
	add_child_autofree(meters)
	return meters


func _promised(solo: bool) -> SurvivalMeters:
	var meters := _meters()
	meters.solo = solo
	assert_true(meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max))
	return meters


# A session with `others` more players, every body still.
func _party(others: Array[int]) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer_id: int in others:
		session._add_player(peer_id)
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		body.player_input.enabled = false
		body.auto_advance = false


func _piece(id: StringName) -> SetPieceData:
	return GameState.content.get_entry(&"set_pieces", id) as SetPieceData


func _hold(body: PlayerBody, seconds: float) -> void:
	for i: int in roundi(seconds / FRAME_S):
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		body.advance(FRAME_S)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(FRAME_S)


# --- the data -------------------------------------------------------------------------------------

func test_the_numbers_are_data() -> void:
	var survival := load("res://resources/survival_tuning.tres") as SurvivalTuning
	assert_eq(survival.max_health, 100.0, "the maximum Salud a run starts with")
	assert_eq(tuning.piece_id, &"virgen_del_cayo")
	assert_not_null(_piece(tuning.piece_id), "the piece it names exists")
	assert_gt(tuning.health_cost, 0.0)
	assert_gt(tuning.rise_health, 0.0)
	assert_lt(tuning.rise_health, survival.revive_health, "getting up alone leaves less than a teammate's help")
	assert_gt(survival.max_health - tuning.health_cost, tuning.floor_max, "a fresh player can afford it")
	assert_gt(tuning.hold_s, 0.0)
	for line: String in [tuning.made_es, tuning.made_en, tuning.kept_es, tuning.kept_en]:
		assert_false(line.is_empty())
	var text := HudText.load_default()
	assert_eq(text.prompt_verb(PromisePoint.PROMPT, "es"), "Hacer una promesa")
	assert_false(text.prompt_verb(PromisePoint.PROMPT, "en").is_empty())
	assert_false(text.prompt_label(PromisePoint.PROMPT, "es").is_empty())
	assert_false(text.prompt_label(PromisePoint.PROMPT, "en").is_empty())


# --- maximum Salud --------------------------------------------------------------------------------

func test_salud_starts_at_its_maximum_and_never_passes_it() -> void:
	var meters := _meters()
	assert_eq(meters.health_max, 100.0)
	assert_eq(meters.health, 100.0)
	meters.health_max = 70.0
	assert_eq(meters.health, 70.0, "lowering the maximum takes Salud down to it")
	meters.add(M.HEALTH, 50.0)
	assert_eq(meters.health, 70.0)
	meters.harm(30.0, DeathCause.OTHER)
	meters.add(M.HEALTH, 10.0)
	assert_eq(meters.health, 50.0, "under the maximum Salud moves as before")


func test_a_tuning_built_by_hand_keeps_the_full_bar() -> void:
	assert_eq(SurvivalTuning.new().max_health, 0.0)
	var meters := _meters()
	meters.tuning = SurvivalTuning.new()
	assert_eq(meters.health_max, SurvivalMeters.MAX_VALUE)


# --- the promise ----------------------------------------------------------------------------------

func test_a_promise_costs_maximum_salud_once_a_run() -> void:
	var meters := _meters()
	watch_signals(meters)
	assert_true(meters.can_promise(tuning.health_cost, tuning.floor_max))
	assert_true(meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max))
	assert_eq(meters.health_max, 100.0 - tuning.health_cost)
	assert_eq(meters.health, 100.0 - tuning.health_cost)
	assert_eq(meters.promise, P.OWED)
	assert_signal_emitted(meters, "promise_made")
	assert_false(meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max), "one promise a run")
	assert_eq(meters.health_max, 100.0 - tuning.health_cost)


func test_a_promise_is_refused_to_the_fallen_and_under_the_floor() -> void:
	var down := _meters()
	down.solo = false
	down.harm(200.0, DeathCause.OTHER)
	assert_true(down.downed)
	assert_false(down.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max), "not while down")
	var dead := _meters()
	dead._die(DeathCause.OTHER)
	assert_false(dead.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max))
	var poor := _meters()
	poor.health_max = tuning.floor_max + tuning.health_cost - 1.0
	assert_false(poor.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max), "the maximum would fall under the floor")
	assert_eq(poor.promise, P.NONE)


func test_solo_the_promise_is_kept_the_moment_salud_empties() -> void:
	# Exactly 1 player, offline: nobody can revive them, so the promise is their one revive.
	var meters := _promised(true)
	watch_signals(meters)
	meters.harm(500.0, DeathCause.THIRST)
	assert_false(meters.dead)
	assert_false(meters.last_stand, "no last stand: they are already up")
	assert_false(meters.downed)
	assert_eq(meters.health, tuning.rise_health)
	assert_eq(meters.promise, P.KEPT)
	assert_signal_emit_count(meters, "promise_kept", 1)
	assert_eq(meters.health_max, 100.0 - tuning.health_cost, "the maximum stays paid")
	# The run has no other: the next time is the last stand every solo player gets.
	meters.harm(500.0, DeathCause.THIRST)
	assert_true(meters.last_stand)
	assert_eq(meters.promise, P.KEPT)
	assert_false(meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max))


func test_solo_at_sea_the_promise_stands_in_for_the_death_at_once() -> void:
	var meters := _promised(true)
	meters.at_sea = true
	meters.harm(500.0, DeathCause.DROWNING)
	assert_false(meters.dead)
	assert_eq(meters.health, tuning.rise_health)


func test_in_coop_the_player_goes_down_and_the_promise_waits_for_the_timer() -> void:
	var meters := _promised(false)
	meters.harm(500.0, DeathCause.OTHER)
	assert_true(meters.downed, "with a teammate alive they go down as always")
	assert_eq(meters.promise, P.OWED)
	var context := MeterContext.new()
	meters.tick(meters.downed_time_left_s - 1.0, context)
	assert_true(meters.downed)
	meters.tick(2.0, context)
	assert_false(meters.dead, "nobody came: the promise stands them up")
	assert_false(meters.downed)
	assert_eq(meters.promise, P.KEPT)
	assert_almost_eq(meters.health, tuning.rise_health, 1.0)
	# And only once.
	meters.harm(500.0, DeathCause.OTHER)
	assert_true(meters.downed)
	meters.tick(meters.downed_time_left_s + 1.0, context)
	assert_true(meters.dead)


func test_a_teammates_revive_leaves_the_promise_owed() -> void:
	var meters := _promised(false)
	meters.harm(500.0, DeathCause.OTHER)
	assert_true(meters.revive())
	assert_eq(meters.promise, P.OWED, "help came, so the promise was not needed")
	assert_eq(meters.health, minf(meters.tuning.revive_health, meters.health_max))


func test_a_keepsakes_free_revive_goes_first() -> void:
	var meters := _promised(true)
	meters.free_revives = 1
	meters.harm(500.0, DeathCause.OTHER)
	assert_eq(meters.free_revives, 0)
	assert_eq(meters.promise, P.OWED)
	assert_false(meters.dead)


# --- the shrine -----------------------------------------------------------------------------------

func test_one_player_makes_the_promise_at_the_shrine() -> void:
	# Exactly 1 player, offline.
	_party([])
	var places := AnimoPlaces.new()
	places.name = &"Hand"
	session.add_child(places)
	var at := Vector2(200.0, 200.0)
	places.stand(_piece(tuning.piece_id), at)
	var point: PromisePoint = places.promise_point
	assert_not_null(point, "the shrine has a promise point")
	if point == null:
		return
	assert_eq(point.position, at + tuning.point_offset)
	assert_eq(point.hold_time_s, tuning.hold_s)
	assert_true(point.hides_contents)
	var body := session.body(CoopSession.HOST_ID)
	assert_true(point.usable_by(body))
	body.global_position = point.global_position
	_hold(body, tuning.hold_s + 0.2)
	assert_eq(body.meters.promise, P.OWED)
	assert_eq(body.meters.health_max, 100.0 - tuning.health_cost)
	assert_true(point.lit, "the candle burns")
	assert_false(point.usable_by(body), "one promise a run: the prompt is gone")
	assert_eq(places.sent_count, 0, "nothing is sent for it")
	# Later in the run, alone: it stands them up.
	body.meters.solo = true
	body.meters.harm(500.0, DeathCause.OTHER)
	assert_false(body.meters.dead)
	assert_eq(body.meters.health, tuning.rise_health)


func test_a_place_that_is_not_the_shrine_offers_no_promise() -> void:
	_party([])
	var places := AnimoPlaces.new()
	places.name = &"Hand"
	session.add_child(places)
	places.stand(_piece(&"balsa_rota"), Vector2(200.0, 200.0))
	assert_null(places.promise_point)
	assert_false(places.can_promise(session.body(CoopSession.HOST_ID)))


func test_each_player_promises_for_themself() -> void:
	_party([TITA])
	var places := AnimoPlaces.new()
	places.name = &"Hand"
	session.add_child(places)
	places.stand(_piece(tuning.piece_id), Vector2(200.0, 200.0))
	var tita := session.body(TITA)
	places.promise_point.interacted.emit(tita)
	assert_eq(tita.meters.promise, P.OWED)
	assert_eq(session.body(CoopSession.HOST_ID).meters.promise, P.NONE)
	assert_true(places.promise_point.usable_by(session.body(CoopSession.HOST_ID)), "the other may still make theirs")
	tita.meters._die(DeathCause.OTHER)
	assert_false(places.promise_point.usable_by(tita))


# --- the HUD --------------------------------------------------------------------------------------

func test_the_salud_row_shows_the_part_given_up_and_the_candle() -> void:
	var hud := HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	var meters := _meters()
	hud.bind(meters)
	var mark: PromiseMark = hud.promise_mark()
	assert_not_null(mark)
	assert_eq(mark.get_parent(), hud.bar_for(M.HEALTH).box, "inside the Salud bar's box: no new row")
	assert_false(mark.shows_candle())
	assert_eq(mark.cut_range().x, mark.cut_range().y, "a full maximum cuts nothing")
	meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max)
	hud.step(FRAME_S)
	assert_true(mark.shows_candle())
	assert_true(mark.burning(), "owed: the candle burns")
	var cut: Vector2 = mark.cut_range()
	assert_almost_eq(cut.y - cut.x, MeterBar.FILL_SIZE.x * tuning.health_cost / 100.0, 1.0)
	meters.solo = true
	meters.harm(500.0, DeathCause.OTHER)
	hud.step(FRAME_S)
	assert_true(mark.shows_candle())
	assert_false(mark.burning(), "kept: the candle is out")
	hud.bind(null)
	assert_false(mark.shows_candle())


func test_the_promise_and_the_maximum_are_synced_with_the_player() -> void:
	var body := (load("res://scenes/player/player.tscn") as PackedScene).instantiate() as PlayerBody
	add_child_autofree(body)
	var config := (body.get_node(^"StateSync") as MultiplayerSynchronizer).replication_config
	assert_true(config.has_property(NodePath("SurvivalMeters:health_max")))
	assert_true(config.has_property(NodePath("SurvivalMeters:promise")))


func test_the_player_who_promised_reads_a_line_when_it_is_made_and_when_it_is_kept() -> void:
	# Exactly 1 player, offline, with the whole run HUD.
	_party([])
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	hud.refresh()
	var meters: SurvivalMeters = session.body(CoopSession.HOST_ID).meters
	assert_true(meters.make_promise(tuning.health_cost, tuning.rise_health, tuning.floor_max))
	assert_eq(hud.notice.shown_text(), tuning.made_line("es"))
	meters.solo = true
	meters.harm(500.0, DeathCause.OTHER)
	assert_eq(hud.notice.shown_text(), tuning.kept_line("es"))
	# Bound again (a rejoin): one line, not two listeners.
	PromiseMark.announce(meters, hud.notice, session)
	assert_eq(meters.promise_made.get_connections().size(), 1)
