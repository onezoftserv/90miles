extends GutTest
## uno-se-apura (ui-shell "Teammate state word"): a teammate who has done nothing at all for a good while reads
## "En la luna" on the others' screens, until they do anything. Alone there is no row to read.

const ME: int = 1
const PAPO: int = 2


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
	for peer: int in session.peer_ids():
		session.body(peer).player_input.enabled = false
	return session


func _wait(session: CoopSession, seconds: float) -> String:
	session._idle.step(PAPO, session.body(PAPO), seconds)
	session.body(PAPO).net.net_idle = session._idle.is_idle(PAPO)
	return RunHud.state_word(session.body(PAPO), false)


func test_whoever_leaves_the_keyboard_is_on_the_moon() -> void:
	var session := _session([PAPO])
	var papo := session.body(PAPO)
	assert_eq(_wait(session, 0.1), "", "the first look sees what they have in hand")
	assert_eq(_wait(session, IdleWatch.IDLE_S - 1.0), "", "standing still a while is no news")
	assert_eq(_wait(session, 2.0), TeammateBlock.IDLE_WORD)
	papo.intent = MoveIntent.create(Vector2.RIGHT, false, false, false)
	assert_eq(_wait(session, 0.1), "", "a step and they are back")
	papo.intent = MoveIntent.new()
	_wait(session, 0.1)
	assert_eq(_wait(session, IdleWatch.IDLE_S + 1.0), TeammateBlock.IDLE_WORD)
	papo.held_slot = 3
	assert_eq(_wait(session, 0.1), "", "so does taking something in hand")
	_wait(session, IdleWatch.IDLE_S + 1.0)
	session._idle.stir(PAPO)
	assert_eq(_wait(session, 0.1), "", "and a word")


func test_who_cannot_do_anything_is_not_on_the_moon() -> void:
	var session := _session([PAPO])
	_wait(session, 0.1)
	session.body(PAPO).captive = true
	_wait(session, 500.0)
	assert_false(session._idle.is_idle(PAPO), "the guard has them")
	session.body(PAPO).captive = false
	session.body(PAPO).rest_state = RestKeeper.State.SLEEP
	_wait(session, 500.0)
	assert_false(session._idle.is_idle(PAPO), "asleep")


func test_who_stands_still_on_purpose_is_not_on_the_moon() -> void:
	var session := _session([PAPO])
	session._idle.step(PAPO, session.body(PAPO), 0.1)
	session._idle.step(PAPO, session.body(PAPO), 500.0, true)
	assert_false(session._idle.is_idle(PAPO))
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	session.add_child(routes)
	routes.departed[PAPO] = &"raft"
	session._step_line(500.0)
	assert_false(session.body(PAPO).net.net_idle, "the lookout at sea")
	routes.departed.erase(PAPO)
	session._step_line(500.0)
	assert_true(session.body(PAPO).net.net_idle, "ashore it counts")


func test_alone_nobody_reads_it() -> void:
	var session := _session()
	session._idle.step(ME, session.body(ME), 0.1)
	session._idle.step(ME, session.body(ME), 500.0)
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, ME, true)
	hud.refresh()
	assert_false(hud.teammates_panel.visible)
