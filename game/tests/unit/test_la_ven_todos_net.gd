extends GutTest
## la-ven-todos (coop-networking "Everybody from the lobby hears what already stands"): host and client shells that
## begin a run from the lobby together, as friends do. The host builds the first island before anybody
## joins, so whoever stands there was placed with no friend to tell: the lady of the cayo and Marisol are on
## the friend's screen too, the friend may talk to them, and one more who joins later sees each once.

const LADY: StringName = &"senora_del_cayo"
const MARISOL: StringName = &"marisol"
const TIMEOUT_S: float = 8.0

var harness: ShellHarness = null


func before_each() -> void:
	WeatherManager.stop()
	ChainVariants.unpin_all()
	NpcPlacement.pin(LADY, true)
	for id: StringName in [LADY, MARISOL]:
		var npc := (GameState.content.get_entry(&"npcs", id) as NpcData).duplicate(true) as NpcData
		npc.spawn_rules[0].chance = 1.0
		GameState.content._cache["npcs/%s" % id] = npc


func after_each() -> void:
	if harness != null:
		harness.teardown()
	harness = null
	for id: StringName in [LADY, MARISOL]:
		GameState.content._cache.erase("npcs/%s" % id)
	ChainVariants.unpin_all()
	WeatherManager.stop()


func _standing(shell: GameShell) -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in [LADY, MARISOL]:
		if NpcKeeper.of(shell.session).body_of(id) != null:
			found.append(id)
	return found


func test_a_friend_from_the_lobby_sees_who_stands_on_the_first_island() -> void:
	harness = ShellHarness.new(self)
	var host := harness.add_host("Yuli", func() -> int: return 61)
	var papo: GameShell = await harness.join_lobby("Papo")
	if papo == null or not await harness.begin_run():
		assert_true(false, "the run did not begin")
		return
	assert_eq(_standing(host), [LADY, MARISOL] as Array[StringName], "the host sees them")
	assert_true(await wait_until(func() -> bool: return _standing(papo) == _standing(host), TIMEOUT_S), "and so does the friend: %s" % [_standing(papo)])
	for id: StringName in _standing(papo):
		var here: NpcBody = NpcKeeper.of(papo.session).body_of(id)
		assert_eq(here.position, NpcKeeper.of(host.session).body_of(id).position, "%s stands on the same spot" % id)
	# The friend walks up to the lady and talks to her: her words reach the friend's screen.
	var lady: NpcBody = NpcKeeper.of(host.session).body_of(LADY)
	if lady == null or _standing(papo).is_empty():
		return
	var friend: PlayerBody = host.session.body(papo.session.multiplayer.get_unique_id())
	friend.global_position = lady.global_position + Vector2(8.0, 0.0)
	lady.interactable.use(friend)
	assert_true(await wait_until(func() -> bool: return not NpcKeeper.of(papo.session).last_heard.is_empty(), TIMEOUT_S), "the friend hears her")
	# One more joins with the run going: each stands once.
	var nena: GameShell = harness.add_client("Nena")
	assert_true(await harness.wait(func() -> bool: return nena.flow == GameShell.Flow.RUN and _standing(nena).size() == 2, TIMEOUT_S), "a later one sees them")
	for shell: GameShell in [host, papo, nena]:
		assert_eq(shell.session.find_children("*", "NpcBody", false, false).size(), 2, "each stands once")


func test_solo_they_stand_there_as_always_and_nothing_is_sent() -> void:
	NetManager.start_solo()
	var path: String = UserTmp.path("test_la_ven_todos_settings.cfg")
	var shell := (load("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = path
	shell.seed_source = func() -> int: return 61
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	watch_signals(shell.session)
	await wait_process_frames(4)
	assert_eq(_standing(shell), [LADY, MARISOL] as Array[StringName], "a lone player finds them both")
	assert_eq(shell.session.find_children("*", "NpcBody", false, false).size(), 2, "once each")
	assert_signal_not_emitted(shell.session, "join_state_sent", "there is nobody to tell")
	NetManager.leave()
