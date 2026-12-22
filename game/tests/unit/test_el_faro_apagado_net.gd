extends GutTest
## el-faro-apagado over the network (island-generation "Every peer reads the same variant", "Fixing the
## broken well"; npcs-dialogue "An NPC a chain variant leaves out"): real shells for a host and clients
## over ENet on localhost (ShellHarness), on a journey whose second stop is the lighthouse key, pinned
## to its dark variant. Both peers land on the same dark lighthouse (the same variant and island hash)
## with nobody in the house and the well broken, and each peer's own player says the dark house's
## line once (ui-shell "Telling a chain variant"); the client's player fixes it with a rope through
## the host, who spends the rope, and both see it whole with its bucket up; a player who joins after
## the fix finds it whole and hears the line on joining. The 1-player cases are in
## test_el_faro_apagado_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"lighthouse_caridad"
const DARK: StringName = &"apagado"
const ROPE: StringName = &"rope"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(preload("res://tests/unit/test_el_faro_solo.gd")._faro_journey())
	ChainVariants.pin(CHAIN, DARK)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_lighthouse(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) \
		and shell.session.get_node_or_null("Well_lighthouse_well") != null


# Yuni hosting and Papo, both on the dark lighthouse. [] on a timeout.
func _pair_on_the_lighthouse() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_lighthouse(host) and _on_lighthouse(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the lighthouse key")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func _well(shell: GameShell) -> Well:
	return shell.session.get_node_or_null("Well_lighthouse_well") as Well


func test_both_peers_land_on_the_same_dark_lighthouse() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	for shell: GameShell in pair:
		var layout: IslandLayoutData = shell.island.layout
		assert_eq(ChainVariants.variant_id(layout), DARK, "the dark lighthouse")
		assert_eq(layout.get_display_name("es"), "El faro a oscuras")
		assert_true(_well(shell).broken, "the well is broken")
		assert_eq(_well(shell).look(), Well.LOOK_BROKEN)
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	await wait_physics_frames(10)
	assert_null(NpcKeeper.of(host.session).body_of(&"caridad"), "the host stands nobody in the house")
	assert_null(NpcKeeper.of(papo.session).body_of(&"caridad"), "nor does the client show her")
	# Each peer's own player says the dark house's line, once, on its own screen.
	for shell: GameShell in pair:
		var watch: VariantWatch = shell.hud.variant_watch
		assert_true(await shells.wait(func() -> bool: return not watch.told.is_empty(), SYNC_S), "the line is told")
		assert_eq(watch.told.size(), 1, "once")
		assert_eq(watch.last_line, "La casa del farero, allá pa'l este, 'tá a oscuras... Ahí no queda nadie.")
		var own := shell.session.body(shells.peer_id(shell))
		var bubble := own.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
		assert_true(bubble != null and bubble.text == watch.last_line, "over this peer's own player")


func test_a_client_fixes_the_well_and_both_see_it() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	papo_body.inventory.add(ROPE, 1)
	var mine := papo.session.body(papo_peer)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(ROPE) == 1, SYNC_S), "the rope in Papo's own inventory")
	assert_eq(InteractPrompt.head_text(_well(papo), mine, "E", HudText.load_default(), "es"), "[E] Amarrar soga nueva al cubo", "his prompt offers the fix")
	assert_almost_eq(_well(papo).hold_time_for(mine), 6.0, 0.0001, "his ring is the fix's hold")
	# Papo holds interact at the well: the host's well is used by Papo's body there.
	_well(host).use(papo_body)
	assert_false(_well(host).broken, "the host fixes it")
	assert_eq(papo_body.inventory.count_id(ROPE), 0, "and spends Papo's rope")
	assert_true(_well(host).bucket_up)
	var whole := func() -> bool: return not _well(papo).broken and _well(papo).bucket_up
	assert_true(await shells.wait(whole, SYNC_S), "Papo sees it whole with its bucket up")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(ROPE) == 0, SYNC_S), "and his rope gone")
	# It draws for him now.
	_well(host).use(papo_body)
	assert_eq(papo_body.inventory.count_id(&"well_cup"), 1, "a cup through the host")


func test_a_joiner_finds_the_well_fixed() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var yuni := host.session.body(1)
	yuni.inventory.add(ROPE, 1)
	_well(host).use(yuni)
	assert_false(_well(host).broken, "the host fixed it")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return _on_lighthouse(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the lighthouse key")
	assert_eq(ChainVariants.variant_id(tito.island.layout), DARK, "on the dark lighthouse")
	assert_true(await shells.wait(func() -> bool: return not _well(tito).broken and _well(tito).bucket_up, SYNC_S), "Tito finds the well whole")
	var watch: VariantWatch = tito.hud.variant_watch
	assert_true(await shells.wait(func() -> bool: return not watch.told.is_empty(), SYNC_S), "Tito hears the line on joining")
	assert_eq(watch.told.size(), 1, "once")
