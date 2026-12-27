extends GutTest
## uno-se-apura (ui-shell "Objective row"): with the guard holding a friend ashore, everybody free reads who to
## set free, and the captive reads who can do it. Alone there is no friend and no such row.

const ME: int = 1
const PAPO: int = 2
const CHELA: int = 3

var text: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()


func _session(others: Array[int] = []) -> CoopSession:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	for peer: int in others:
		session._add_player(peer)
		session.roster[peer] = "Papo" if peer == PAPO else "chela"
	for peer: int in session.peer_ids():
		session.body(peer).player_input.enabled = false
	return session


func _goal(session: CoopSession, peer: int) -> Objective.Goal:
	return Objective.from(session, peer, null, text, "es")


func test_the_free_go_for_the_captive_and_the_captive_knows() -> void:
	var session := _session([PAPO, CHELA])
	session.body(PAPO).set_captive(true)
	for peer: int in [ME, CHELA]:
		assert_eq(_goal(session, peer).step, Objective.Step.FREE)
		assert_eq(_goal(session, peer).line, "Suelta a %s sin guardia al lao" % session.player_name(PAPO))
	assert_eq(_goal(session, PAPO).step, Objective.Step.CAPTIVE)
	assert_eq(_goal(session, PAPO).line, "¡Que te venga a soltar %s!" % session.player_name(ME))
	CaptureRules.release(session.body(PAPO))
	assert_ne(_goal(session, ME).step, Objective.Step.FREE, "free again")
	assert_ne(_goal(session, PAPO).step, Objective.Step.CAPTIVE)


func test_nobody_is_sent_for_one_aboard_the_boat() -> void:
	var session := _session([PAPO])
	session.body(PAPO).set_captive(true, null, true)
	assert_ne(_goal(session, ME).step, Objective.Step.FREE)
	assert_eq(_goal(session, PAPO).line, "Te agarró la guardia: aguanta")


func test_a_friend_on_the_ground_comes_first() -> void:
	var session := _session([PAPO, CHELA])
	session.body(PAPO).set_captive(true)
	session.body(CHELA).meters.solo = false
	session.body(CHELA).meters.add(DataEnums.Meter.HEALTH, -session.body(CHELA).meters.health)
	assert_eq(_goal(session, ME).step, Objective.Step.RAISE)


func test_alone_there_is_nobody_to_set_free() -> void:
	var session := _session()
	assert_ne(_goal(session, ME).step, Objective.Step.FREE)
