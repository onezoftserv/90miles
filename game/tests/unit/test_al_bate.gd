extends GutTest
## al-bate (coop-networking "Batting"): a coconut thrown to a friend with a stick in hand can be batted.
## Yuni is the host's player, Papo and Lola others in the same session with no network; one case plays with
## exactly 1 player, offline.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HERE: Vector2 = Vector2(100.0, 100.0)
const YUNI: int = CoopSession.HOST_ID
const PAPO: int = 7
const LOLA: int = 8
const TILE: float = 16.0
const STEP_S: float = 0.01

var tuning: AlBateTuning = AlBateTuning.standard()
var results: Array[AlBate.Result] = []


func before_each() -> void:
	results = []
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


# Papo pitches from 5 tiles to the right of Yuni, who bats: so a clean hit flies to the right.
func _session(with_friends: bool = true) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	if with_friends:
		for peer_id: int in [PAPO, LOLA] as Array[int]:
			session._add_player(peer_id)
			session.roster[peer_id] = "Papo" if peer_id == PAPO else "Lola"
		session.body(PAPO).position = HERE + Vector2(5.0 * TILE, 0.0)
		session.body(LOLA).position = HERE + Vector2(0.0, 12.0 * TILE)
		session.body(PAPO).inventory.add(&"coco", 3)
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
	session.body(YUNI).position = HERE
	var bate := AlBate.of(session)
	bate.set_physics_process(false)
	bate.settled.connect(func(_batter: int, result: AlBate.Result) -> void: results.append(result))
	return session


func _arm(body: PlayerBody, item_id: StringName = &"driftwood") -> void:
	body.inventory.add(item_id, 1)
	body.held_slot = body.inventory.slots.size() - 1
	for slot: int in body.inventory.slots.size():
		if body.inventory.slots[slot].item_id == item_id:
			body.held_slot = slot


# Papo throws a coconut to Yuni, who swings `off_s` from its arrival (never with NOT_SWUNG).
func _pitch(session: CoopSession, off_s: float = AlBate.NOT_SWUNG) -> void:
	assert_eq(session.toss_for(PAPO, 0, YUNI), HandOver.Reason.OK)
	var bate := AlBate.of(session)
	var left: float = tuning.pitch_s + off_s
	if off_s != AlBate.NOT_SWUNG:
		while left > STEP_S * 0.5:
			bate.step(STEP_S)
			left -= STEP_S
		session.attack_for(YUNI)
	while results.is_empty():
		bate.step(STEP_S)


func _lying(session: CoopSession) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in session.pickups.get_children():
		if node is WorldItem and (node as WorldItem).item_id == &"coco":
			found.append(node as WorldItem)
	return found


func _come_down(session: CoopSession) -> void:
	for tick: int in 400:
		AlBate.of(session).step(STEP_S)


func test_what_is_a_pitch() -> void:
	var session := _session()
	var bate := AlBate.of(session)
	var yuni := session.body(YUNI)
	assert_false(bate.would_pitch(&"coco", yuni), "no stick in hand: a throw like any other")
	_arm(yuni)
	assert_true(bate.would_pitch(&"coco", yuni))
	assert_true(bate.would_pitch(&"pelota", yuni))
	assert_false(bate.would_pitch(&"knife", yuni), "nobody bats a knife")
	yuni.rest_state = 1
	assert_false(bate.would_pitch(&"coco", yuni), "asleep")
	for id: StringName in tuning.balls:
		assert_not_null(GameState.content.get_entry(&"items", id), String(id))
	for id: StringName in tuning.bats:
		assert_not_null(GameState.content.get_entry(&"items", id), String(id))


func test_who_does_not_swing_catches_it() -> void:
	var session := _session()
	_arm(session.body(YUNI))
	_pitch(session)
	assert_eq(results, [AlBate.Result.TAKEN] as Array[AlBate.Result])
	assert_eq(session.body(YUNI).inventory.count_id(&"coco"), 1, "a drink given is a drink given")
	assert_eq(session.body(PAPO).inventory.count_id(&"coco"), 2)
	assert_eq(_lying(session).size(), 0)


func test_a_swing_right_on_it_flies_far_and_cheers_both() -> void:
	var session := _session()
	var yuni := session.body(YUNI)
	_arm(yuni)
	yuni.meters.morale = 40.0
	session.body(PAPO).meters.morale = 40.0
	_pitch(session, 0.0)
	assert_eq(results, [AlBate.Result.HOMER] as Array[AlBate.Result])
	assert_almost_eq(yuni.meters.morale, 40.0 + tuning.animo, 0.5)
	assert_almost_eq(session.body(PAPO).meters.morale, 40.0 + tuning.animo, 0.5)
	assert_eq(Fechorias.of(yuni).count(Fechorias.Deed.BATTED), 1)
	_come_down(session)
	assert_eq(_lying(session).size(), 1, "nobody was under it")
	var flown: Vector2 = _lying(session)[0].position - HERE
	assert_almost_eq(flown.x / TILE, tuning.homer_tiles * tuning.balls[&"coco"], 0.6, "over the pitcher, as far as a coconut goes")
	assert_almost_eq(flown.y, 0.0, 6.0)
	# Again at once: it flies the same and cheers nobody twice.
	results.clear()
	_pitch(session, 0.0)
	assert_almost_eq(yuni.meters.morale, 40.0 + tuning.animo, 0.5)


func test_early_and_late_pull_it_to_the_sides() -> void:
	var sides: Array[float] = []
	for off_s: float in [-0.14, 0.14] as Array[float]:
		results.clear()
		var session := _session()
		_arm(session.body(YUNI))
		_pitch(session, off_s)
		assert_eq(results, [AlBate.Result.HIT] as Array[AlBate.Result])
		_come_down(session)
		sides.append(_lying(session)[0].position.y - HERE.y)
	assert_lt(sides[0], -8.0)
	assert_gt(sides[1], 8.0)


func test_whoever_stands_under_it_calls_the_out() -> void:
	var session := _session()
	_arm(session.body(YUNI))
	var lola := session.body(LOLA)
	lola.position = HERE + Vector2(tuning.homer_tiles * tuning.balls[&"coco"] * TILE, 6.0)
	_pitch(session, 0.0)
	_come_down(session)
	assert_eq(lola.inventory.count_id(&"coco"), 1)
	assert_eq(_lying(session).size(), 0)


func test_three_misses_and_it_lies_behind() -> void:
	var session := _session()
	_arm(session.body(YUNI))
	for nth: int in tuning.strikes_out:
		results.clear()
		_pitch(session, -0.6)
		assert_eq(results, [AlBate.Result.STRIKE] as Array[AlBate.Result])
	assert_eq(_lying(session).size(), 3, "none is lost")
	assert_lt(_lying(session)[0].position.x, HERE.x, "behind the batter")
	assert_eq(session.body(YUNI).inventory.count_id(&"coco"), 0)


func test_a_batter_who_goes_down_leaves_it_on_the_ground() -> void:
	var session := _session()
	var yuni := session.body(YUNI)
	_arm(yuni)
	assert_eq(session.toss_for(PAPO, 0, YUNI), HandOver.Reason.OK)
	yuni.meters.health = 0.0
	yuni.meters.downed = true
	while results.is_empty():
		AlBate.of(session).step(STEP_S)
	assert_eq(_lying(session).size(), 1)


func test_one_player_alone_only_swings_at_creatures() -> void:
	var session := _session(false)
	var yuni := session.body(YUNI)
	_arm(yuni)
	yuni.inventory.add(&"coco", 1)
	assert_ne(session.toss_for(YUNI, 0, YUNI), HandOver.Reason.OK, "nobody to pitch")
	assert_false(AlBate.of(session).swing(YUNI))
	assert_eq(session.attack_for(YUNI), Pelea.Outcome.MISSED, "the attack button does what it did")
	assert_eq(yuni.inventory.count_id(&"coco"), 1)


func test_the_lines_are_in_both_languages() -> void:
	for pair: Array in [[tuning.pitch_es, tuning.pitch_en], [tuning.strike_es, tuning.strike_en], [tuning.struck_out_es, tuning.struck_out_en],
			[tuning.foul_es, tuning.foul_en], [tuning.hit_es, tuning.hit_en], [tuning.homer_es, tuning.homer_en], [tuning.out_es, tuning.out_en]]:
		assert_gt((pair[0] as PackedStringArray).size(), 0)
		assert_eq((pair[0] as PackedStringArray).size(), (pair[1] as PackedStringArray).size())
	assert_eq(tuning.cue.size(), 2)


func test_the_key_is_named_in_the_players_language() -> void:
	var before: String = Habla.locale
	Habla.set_locale("es")
	assert_eq(InputLabels.label_for(PlayerInput.ATTACK_ACTION, InputLabels.Device.KEYBOARD), "Espacio")
	Habla.set_locale("en")
	assert_eq(InputLabels.label_for(PlayerInput.ATTACK_ACTION, InputLabels.Device.KEYBOARD), "Space")
	var bate := AlBate.of(_session(false))
	InputLabels.current = InputLabels.Device.KEYBOARD
	assert_eq(bate.cue_line("en"), "Swing! [Space]", "between brackets: drawn as a key")
	Habla.set_locale(before)
	assert_eq(bate.cue_line("es"), "¡Dale! [Espacio]")
	TouchNames.on = true
	assert_eq(bate.cue_line("es"), "¡Dale!", "no key under a finger")
	TouchNames.on = false
