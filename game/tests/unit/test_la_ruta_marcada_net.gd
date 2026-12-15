extends GutTest
## la-ruta-marcada over the network (ui-shell "The route's forks"): real shells for a host and a client
## over ENet on localhost (ShellHarness), on test_la_ruta_marcada_solo.gd's journey (the lighthouse key
## at island 2, forks at islands 3 and 4). The host's player climbs the tower while the client's player
## is away from the island: the host's libreta keeps every stop left and the client's keeps nothing;
## the host climbs again with the client's player back: the client's libreta keeps it too and its page
## lists island 4's fork. Nothing new is sent: the climb's own message carries it. The 1-player case is
## in test_la_ruta_marcada_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 3
const CHAIN: StringName = &"lighthouse_caridad"
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const SOLO: GDScript = preload("res://tests/unit/test_la_ruta_marcada_solo.gd")

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.fork_journey())
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_lighthouse(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) \
		and shell.session.get_node_or_null("Lookout_lighthouse_tower") != null


# Yuni hosting and Papo, both on the lighthouse key. [] on a timeout.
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


static func _seen(shell: GameShell) -> int:
	return LibretaKeeper.of(shell.session).book().seen_to


func test_a_climb_marks_the_libretas_of_the_players_on_the_island_only() -> void:
	var pair := await _pair_on_the_lighthouse()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var heard: Array[int] = []
	var papo_lookout := papo.session.get_node("Lookout_lighthouse_tower") as Lookout
	papo_lookout.looked_out.connect(func(peer: int, _found: PackedStringArray) -> void: heard.append(peer))
	var count: int = Journey.island_count()
	# Papo's player is away (off the island on his own peer) when Yuni climbs.
	var papo_own := papo.session.body(shells.peer_id(papo))
	papo_own.left_island = true
	(host.session.get_node("Lookout_lighthouse_tower") as Lookout).use(host.session.body(CoopSession.HOST_ID))
	assert_eq(_seen(host), count, "Yuni saw every stop left")
	assert_true(await shells.wait(func() -> bool: return heard.size() == 1, SYNC_S), "Papo's peer hears the climb")
	assert_eq(_seen(papo), 0, "but Papo was not there")
	# Back on the island, Papo hears the next climb and keeps it.
	papo_own.left_island = false
	(host.session.get_node("Lookout_lighthouse_tower") as Lookout).use(host.session.body(CoopSession.HOST_ID))
	assert_true(await shells.wait(func() -> bool: return heard.size() == 2, SYNC_S), "Papo's peer hears the second climb")
	assert_eq(_seen(papo), count, "Papo's libreta keeps it")
	var page := PAGE_SCENE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.bind(papo.session, papo.hud)
	var four: Array[StringName] = Journey.offers(4, RUN_SEED)
	assert_eq(page.fork_names(4).size(), four.size(), "Papo's page lists island 4's fork")
	for entry: Dictionary in page.fork_names(4):
		assert_false(entry["inked"], "faded: no heading that far")
