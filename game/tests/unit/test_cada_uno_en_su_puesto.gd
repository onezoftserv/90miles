extends GutTest
## cada-uno-en-su-puesto (ui-shell "Teammate state word"): whoever stands still because that is their job, or
## because the game itself told them to stay put, does not read "En la luna" on the others' screens: the
## lookout at the bow, whoever waits out the hurricane under a roof, whoever crouches out of sight. The one
## who just stands there still does. Alone there is no row to read, and nothing changes.

const CICLON: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"storm_family"
const ME: int = 1
const PAPO: int = 2
const LAND_S: float = 20.0
const LONG_S: float = IdleWatch.IDLE_S + 1.0
var settings_path: String = UserTmp.path("test_cada_uno_en_su_puesto_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _on_the_key() -> GameShell:
	Journey.use(CICLON.storm_journey())
	ChainVariants.pin(CHAIN, &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 1
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(ME).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
	if not CICLON.on_the_key(shell):
		return null
	WeatherManager.stop()
	shell.session.body(ME).player_input.enabled = false
	shell.session.body(ME).auto_advance = false
	return shell


# The host's count after `seconds` in which `body` does nothing.
func _after(session: CoopSession, peer: int, body: PlayerBody, seconds: float) -> bool:
	session.count_idle(peer, body, 0.1)
	session.count_idle(peer, body, seconds)
	return body.net.net_idle


func test_under_a_roof_in_the_hurricane_nobody_is_on_the_moon() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell)
	if shell == null:
		return
	var session := shell.session
	var body := session.body(ME)
	var roof: Vector2i = CICLON._roofed_cell(shell)
	var open: Vector2i = body.cell()
	assert_false(body.terrain.is_sheltered(open), "in the open")
	body.global_position = IslandLayout.cell_center(roof)
	assert_true(_after(session, ME, body, LONG_S), "with the storm still on its way there is a raft to tie")
	session._idle.forget(ME)
	CICLON._turn(shell, CICLON.WARNING_S + 1.0)
	assert_true(HurricaneKeeper.of(session).is_blowing())
	body.global_position = IslandLayout.cell_center(roof)
	assert_false(_after(session, ME, body, 200.0), "the goal itself says to stay there till it passes")
	body.global_position = IslandLayout.cell_center(open)
	assert_true(_after(session, ME, body, LONG_S), "out in it, somebody has let go of the keys")


func test_whoever_crouches_out_of_sight_is_at_it() -> void:
	var session := (load("res://scenes/net/coop_session.tscn") as PackedScene).instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session._add_player(PAPO)
	var papo := session.body(PAPO)
	papo.player_input.enabled = false
	papo.set_physics_process(false)
	papo.stealth_state = MovementStep.Stealth.HIDDEN
	papo.intent = MoveIntent.create(Vector2.ZERO, false, true, false)
	assert_false(_after(session, PAPO, papo, 200.0), "down in the green till the light goes by")
	papo.stealth_state = MovementStep.Stealth.VISIBLE
	assert_true(_after(session, PAPO, papo, LONG_S), "crouched on the bare sand hides nobody")


func test_the_lookout_stands_still_for_everybody() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(150.0, CrossingBeat.Kind.DEBRIS, 1)]
	var crossing := CrossingRig.make(self, &"raft", 2, 200.0, 190.0, beats)
	var session: CoopSession = crossing.session()
	var watch := crossing.body_of(1)
	watch.global_position = crossing.bow_spot(1)
	CrossingRig.run(crossing, 2.5)
	assert_eq(crossing.lookout, 1)
	session.count_idle(1, watch, 0.1)
	for _s: int in 100:
		CrossingRig.run(crossing, 1.0)
		session.count_idle(1, watch, 1.0)
	assert_eq(crossing.lookout, 1, "at the bow all along")
	assert_false(watch.net.net_idle, "that is what the watch is")
	var idler := crossing.body_of(2)
	assert_true(_after(session, 2, idler, LONG_S), "and whoever just rides along is not")


# The crossing calls everybody at a bow "on watch", and only the first of them the lookout.
func test_a_second_friend_at_the_bow_is_on_watch_too() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(150.0, CrossingBeat.Kind.DEBRIS, 1)]
	var crossing := CrossingRig.make(self, &"raft", 2, 200.0, 190.0, beats)
	var session: CoopSession = crossing.session()
	for peer: int in [1, 2] as Array[int]:
		crossing.body_of(peer).global_position = crossing.bow_spot(peer)
		session.count_idle(peer, crossing.body_of(peer), 0.1)
	for _s: int in 100:
		CrossingRig.run(crossing, 1.0)
		for peer: int in [1, 2] as Array[int]:
			session.count_idle(peer, crossing.body_of(peer), 1.0)
	assert_eq(crossing.lookout, 1, "one lookout")
	for peer: int in [1, 2] as Array[int]:
		assert_false(crossing.body_of(peer).net.net_idle, "peer %d keeps watch" % peer)
