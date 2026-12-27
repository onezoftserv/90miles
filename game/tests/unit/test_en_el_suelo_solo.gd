extends GutTest
## en-el-suelo (ui-shell "A player on the ground is told what gets them up", inventory-hud "Which use the
## button picks", survival-meters "Nobody left standing"): the goal row of a player on the ground says so,
## what gets them up and the seconds left, in both languages; the hand goes once to the cup that would
## stand them up; and with every player of the party on the ground each may drink their own. With exactly
## 1 player, offline, and with two in one session.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const HERE: Vector2 = Vector2(100.0, 100.0)
const ME: int = CoopSession.HOST_ID
const PAPO: int = 7
const ROW_PX: float = 216.0

var text: HudText = HudText.load_default()


# Stands in for the island keeper, which answers by name: the journey's last island.
class LastIsland:
	extends Node

	func journey_index() -> int:
		return Journey.island_count()


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _session(extra: Array[int] = []) -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer_id: int in extra:
		session._add_player(peer_id)
		session.roster[peer_id] = "Papo"
	for peer_id: int in session.peer_ids():
		session.body(peer_id).player_input.enabled = false
	session.body(ME).global_position = HERE
	return session


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, ME, session.peer_ids().size() == 1)
	return hud


func _goal(session: CoopSession, locale: String = "es") -> Objective.Goal:
	return Objective.from(session, ME, null, text, locale)


# Health to 0 as a hit takes it: a last stand alone, on the ground with somebody else alive.
func _fall(session: CoopSession, peer: int) -> void:
	var meters := session.body(peer).meters
	meters.solo = session.peer_ids().size() == 1
	meters.add(DataEnums.Meter.HEALTH, -meters.health)


func test_alone_with_a_cup_the_row_says_to_drink() -> void:
	var session := _session()
	var me := session.body(ME)
	me.inventory.add(&"driftwood", 1)
	me.inventory.add(&"rain_cup", 1)
	_fall(session, ME)
	assert_true(me.meters.last_stand)
	assert_eq(_goal(session).step, Objective.Step.FALLEN)
	assert_eq(_goal(session).line, "En el suelo: tómate algo · 12 s")
	assert_eq(_goal(session, "en").line, "You're down: drink something · 12 s")
	me.meters.downed_time_left_s = 3.2
	assert_eq(_goal(session).line, "En el suelo: tómate algo · 4 s", "a second begun is a second left")


func test_alone_with_nothing_to_drink_the_row_says_that() -> void:
	var session := _session()
	session.body(ME).inventory.add(&"driftwood", 1)
	_fall(session, ME)
	assert_eq(_goal(session).line, "En el suelo y sin na' que tomar · 12 s")
	assert_eq(_goal(session, "en").line, "Down, with nothing to drink · 12 s")


func test_a_coconut_counts_only_with_something_to_open_it() -> void:
	var session := _session()
	var me := session.body(ME)
	me.inventory.add(&"coco", 1)
	_fall(session, ME)
	assert_eq(UsePlan.cup_slot(me), -1, "no blade, no drink")
	me.inventory.add(&"knife", 1)
	assert_eq(UsePlan.cup_slot(me), 0)
	assert_eq(_goal(session).line, "En el suelo: tómate algo · 12 s")


func test_back_on_their_feet_the_row_is_the_usual_one() -> void:
	var session := _session()
	var me := session.body(ME)
	me.inventory.add(&"rain_cup", 1)
	_fall(session, ME)
	assert_true(session.use_for(ME, 0, UsePlan.first_reviving_use(ItemUser.item_at(me, 0), false), 0))
	assert_false(me.meters.last_stand)
	assert_eq(me.meters.health, 30.0)
	assert_ne(_goal(session).step, Objective.Step.FALLEN)


func test_the_hand_goes_to_the_cup_once_and_the_row_turns_yellow() -> void:
	var session := _session()
	var me := session.body(ME)
	me.inventory.add(&"driftwood", 1)
	me.inventory.add(&"fishing_line", 1)
	me.inventory.add(&"rain_cup", 1)
	var hud := _hud(session)
	hud.strip._process(0.01)
	assert_eq(hud.strip.selected, 0)
	_fall(session, ME)
	hud.strip._process(0.01)
	assert_eq(hud.strip.selected, 2, "the cup is in hand: one press drinks it")
	assert_eq(me.held_slot, 2)
	hud.refresh_objective("es")
	assert_true(hud.objective_row.visible)
	assert_eq(hud.objective_row.label.text, "En el suelo: tómate algo · 12 s")
	assert_eq(hud.objective_row.label.get_theme_color(&"font_color"), HudStyle.SUN)
	hud.strip.select(0)
	hud.strip._process(0.01)
	assert_eq(hud.strip.selected, 0, "they may still pick another slot")
	me.meters.last_stand = false
	me.meters.health = 30.0
	hud.refresh_objective("es")
	assert_ne(hud.objective_row.label.get_theme_color(&"font_color"), HudStyle.SUN, "and the row is itself again")


func test_with_a_friend_standing_the_row_says_to_ask_for_water() -> void:
	var session := _session([PAPO] as Array[int])
	var me := session.body(ME)
	me.inventory.add(&"driftwood", 1)
	me.inventory.add(&"rain_cup", 1)
	_fall(session, ME)
	assert_true(me.meters.downed)
	assert_eq(_goal(session).line, "En el suelo: pide agua · 90 s")
	assert_eq(_goal(session, "en").line, "You're down: ask for water · 90 s")
	assert_false(UsePlan.may_stand_self(me, session), "a friend stands: they are the one to come")
	assert_false(session.use_for(ME, 1, 1, 0), "their own cup waits, as ever")
	var hud := _hud(session)
	hud.strip._process(0.01)
	assert_eq(hud.strip.selected, 0, "and the hand stays where it was")


func test_with_everybody_on_the_ground_each_may_drink_their_own() -> void:
	var session := _session([PAPO] as Array[int])
	var me := session.body(ME)
	var papo := session.body(PAPO)
	me.inventory.add(&"rain_cup", 1)
	_fall(session, ME)
	_fall(session, PAPO)
	assert_true(me.meters.downed and papo.meters.downed)
	assert_eq(_goal(session).line, "En el suelo: tómate algo · 90 s")
	assert_eq(Objective.from(session, PAPO, null, text, "es").line, "En el suelo y sin na' que tomar · 90 s")
	assert_false(session.use_for(ME, 0, 0, 0), "only the use that stands them up")
	assert_true(session.use_for(ME, 0, 1, 0))
	assert_false(me.meters.downed)
	assert_eq(me.meters.health, 30.0)
	assert_eq(Objective.from(session, PAPO, null, text, "es").line, "En el suelo: pide agua · 90 s", "and now there is somebody to ask")


func test_the_friend_standing_reads_that_a_drink_stands_them_up() -> void:
	var session := _session([PAPO] as Array[int])
	var me := session.body(ME)
	_fall(session, PAPO)
	assert_eq(_goal(session).step, Objective.Step.RAISE)
	assert_eq(_goal(session).line, "Búscale agua a Papo · 90 s")
	me.inventory.add(&"rain_cup", 1)
	assert_eq(_goal(session).line, "Dale agua a Papo · 90 s")
	assert_eq(_goal(session, "en").line, "Give Papo water · 90 s")
	var hud := _hud(session)
	hud.refresh_objective("es")
	assert_eq(hud.objective_row.label.get_theme_color(&"font_color"), HudStyle.SUN)
	session.body(PAPO).global_position = me.global_position + Vector2(8.0, 0.0)
	assert_true(session.use_for(ME, 0, 1, PAPO))
	assert_ne(_goal(session).step, Objective.Step.RAISE, "Papo is up")


# lo-que-se-dice-y-lo-que-hay: the last sandbar has no water of its own.
func test_where_there_is_no_water_nobody_is_sent_for_it() -> void:
	var session := _session([PAPO] as Array[int])
	var travel := LastIsland.new()
	session.add_child(travel)
	_fall(session, PAPO)
	assert_true(Journey.is_last(ConditionCheck.journey_index_of(session.body(ME))))
	assert_eq(_goal(session).line, "Aquí no hay agua pa' Papo · 90 s")
	assert_eq(_goal(session, "en").line, "No water here for Papo · 90 s")
	session.body(ME).inventory.add(&"rain_cup", 1)
	assert_eq(_goal(session).line, "Dale agua a Papo · 90 s", "but what they brought")


func test_one_friend_goes_and_the_others_go_on() -> void:
	const ANA: int = 9
	var session := _session([PAPO, ANA] as Array[int])
	session.body(ME).global_position = HERE
	session.body(PAPO).global_position = HERE + Vector2(16.0, 0.0)
	session.body(ANA).global_position = HERE + Vector2(160.0, 0.0)
	_fall(session, PAPO)
	assert_eq(_goal(session).step, Objective.Step.RAISE, "I am beside him")
	assert_ne(Objective.from(session, ANA, null, text, "es").step, Objective.Step.RAISE)
	session.body(ANA).inventory.add(&"rain_cup", 1)
	assert_ne(_goal(session).step, Objective.Step.RAISE)
	assert_eq(Objective.from(session, ANA, null, text, "es").step, Objective.Step.RAISE, "Ana has the water")


func test_a_captive_or_a_dead_friend_is_nobody_to_ask() -> void:
	var session := _session([PAPO] as Array[int])
	var me := session.body(ME)
	_fall(session, ME)
	session.body(PAPO).captive = true
	assert_true(UsePlan.may_stand_self(me, session))
	session.body(PAPO).captive = false
	session.body(PAPO).meters.dead = true
	assert_true(UsePlan.may_stand_self(me, session))


func test_every_line_fits_the_row() -> void:
	for key: StringName in [&"fallen_wait", &"fallen_drink", &"fallen_dry", &"fallen_sea"]:
		for locale: String in ["es", "en"]:
			var line: String = text.objective_line(key, locale) % 140
			assert_lt(Letra.width_px(line), ROW_PX, line)
	for locale: String in ["es", "en"]:
		assert_lt(Letra.width_px(text.objective_line(&"down_across", locale)), ROW_PX)
		for key: StringName in [&"raise_sea", &"watched_down"]:
			var named: String = text.objective_line(key, locale) % ["Lázaro Pérez", 90]
			assert_lt(Letra.width_px(named), ROW_PX, named)
