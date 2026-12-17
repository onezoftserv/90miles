extends GutTest
## first-voices with a host and a client over ENet on localhost. Real shells (ShellHarness): the
## host places Ramón and the client sees him on the same spot; only the player who talked is shown
## the lines; the favour is checked and paid on the host, done once for the party, and both peers
## know. And a session pair (NetHarness): a player who joins while the party is on his reef is told
## where he stands and whether the favour is done. The 1-player cases are in
## test_first_voices_solo.gd.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const RAMON: StringName = &"ramon"
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"

var shells: ShellHarness
var net: NetHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)
	net = null


func after_each() -> void:
	shells.teardown()
	if net != null:
		net.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_island(shell: GameShell, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == index


func _ramon(session: CoopSession) -> NpcBody:
	var keeper := NpcKeeper.of(session)
	return keeper.body_of(RAMON) if keeper != null else null


func test_the_client_sees_him_and_the_favour_is_shared() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(COAST)
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 2)), "both on the coast cay")
	# las-botellas, 2026-12-16: the coast cay's new wall slogan changed its island hash, so seed 7
	# now rolls his cove (la-caleta, 40%): there he stands by La Esperanza II, nowhere else on it.
	if IslandRoutes.offered_ids(ChainVariants.layout_on(papo.session)).has(&"esperanza_ii"):
		assert_not_null(_ramon(papo.session), "on the coast cay only by his rolled cove")
	else:
		assert_null(_ramon(papo.session), "nobody on the coast cay")
	host.travel.travel(REEF)
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 3) and _ramon(papo.session) != null), "the client sees him on the first reef")
	var on_host := _ramon(host.session)
	var on_client := _ramon(papo.session)
	assert_not_null(on_host)
	assert_eq(on_client.position, on_host.position, "on the same spot on both peers")
	assert_eq(on_client.name, on_host.name, "at the same path")
	var host_keeper := NpcKeeper.of(host.session)
	var papo_keeper := NpcKeeper.of(papo.session)
	var papo_id: int = shells.peer_id(papo)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var yuni: PlayerBody = host.session.body(1)
	# Papo talks: the host's hold ends on Papo's body, and only Papo is shown the lines.
	papo_on_host.global_position = on_host.global_position + Vector2(8.0, 0.0)
	on_host.interactable.use(papo_on_host)
	assert_true(await shells.wait(func() -> bool: return not papo_keeper.last_heard.is_empty()), "Papo hears him")
	assert_eq(papo_keeper.last_heard[0], &"ramon_greet_1")
	assert_true(papo_keeper.panel.is_open(), "on Papo's HUD")
	assert_false(host_keeper.panel.is_open(), "not on the host's")
	assert_true(host_keeper.last_heard.is_empty(), "the host's player heard nothing")
	assert_true(papo_keeper.met(RAMON))
	assert_false(host_keeper.met(RAMON))
	papo_keeper.panel.close()
	assert_true(LibretaKeeper.of(papo.session).book().has_note(&"npc_ramon"), "Papo's libreta has his line")
	assert_false(LibretaKeeper.of(host.session).book().has_note(&"npc_ramon"), "the host's does not")
	# Papo brings the wood: the host takes it from Papo's inventory and pays Papo.
	papo_on_host.inventory.add(&"driftwood", 2)
	on_host.interactable.use(papo_on_host)
	assert_true(host_keeper.talk_of(RAMON).quest_done, "done on the host")
	assert_eq(papo_on_host.inventory.count_id(&"driftwood"), 0)
	assert_eq(papo_on_host.inventory.count_id(&"lobster"), 1)
	assert_true(await shells.wait(func() -> bool: return papo_keeper.talk_of(RAMON).quest_done), "the client knows the favour is done")
	assert_true(await shells.wait(func() -> bool: return papo_keeper.last_heard.has(&"ramon_la_nasa_done_1")), "and hears his thanks")
	papo_keeper.panel.close()
	var papo_own: PlayerBody = papo.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_own.inventory.count_id(&"lobster") == 1), "the lobster reaches Papo's own inventory")
	# The favour is the party's: the host's player is not asked for it, and pays nothing.
	yuni.inventory.add(&"driftwood", 2)
	yuni.global_position = on_host.global_position + Vector2(8.0, 0.0)
	on_host.interactable.use(yuni)
	assert_eq(host_keeper.last_heard[0], &"ramon_greet_1", "he introduces himself to her too")
	assert_eq(host_keeper.last_heard[-1], &"ramon_la_nasa_met_after_1", "and thanks her people")
	host_keeper.panel.close()
	on_host.interactable.use(yuni)
	# Re-pinned 2026-12-13 (las-nasas): her next talk is his ask for the traps, once to each player.
	assert_eq(host_keeper.last_heard[-1], &"ramon_las_nasas_offer_2")
	assert_eq(yuni.inventory.count_id(&"driftwood"), 2, "nothing is taken twice")
	assert_eq(yuni.inventory.count_id(&"lobster"), 0)
	host_keeper.panel.close()


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


func test_a_joiner_is_told_where_he_stands_and_that_the_favour_is_done() -> void:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var travel := host.get_node("Travel") as IslandTravel
	travel.travel(COAST)
	travel.travel(REEF)
	await wait_process_frames(2)
	var host_keeper := NpcKeeper.of(host)
	var on_host := host_keeper.body_of(RAMON)
	assert_not_null(on_host, "the host is on his reef")
	var yuni := host.body(1)
	yuni.global_position = on_host.global_position
	on_host.interactable.use(yuni)
	assert_eq(host_keeper.last_heard[0], &"ramon_greet_1", "with no HUD the lines are still heard")
	yuni.inventory.add(&"driftwood", 2)
	on_host.interactable.use(yuni)
	assert_true(host_keeper.talk_of(RAMON).quest_done)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	var client_keeper := NpcKeeper.of(client)
	assert_true(await wait_until(func() -> bool: return client_keeper.body_of(RAMON) != null, 6.0), "the joiner sees him")
	assert_eq(client_keeper.body_of(RAMON).position, on_host.position)
	assert_true(client_keeper.talk_of(RAMON).quest_done, "and knows the favour is done")
	assert_false(client_keeper.met(RAMON), "though its own player has not met him")
