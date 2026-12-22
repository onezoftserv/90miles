extends GutTest
## el-rumbo-puesto over the network: a player who joins after a crossing left for the cay hears that the
## needle's choice holds, though the party no longer carries the compass. The 1-player cases are in
## test_el_rumbo_puesto.gd.

const SYNC_S: float = 6.0

var shells: ShellHarness
var tuning: SecretTuning = SecretTuning.standard()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	FixtureIslands.put_in()
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Journey.use(null)
	FixtureIslands.take_out()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_a_joiner_hears_the_needle_holds() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var bag: Inventory = host.session.body(1).inventory
	bag.add(tuning.map_item_id, 1)
	bag.add(tuning.compass_item_id, 1)
	assert_true(host.travel.secret_detour())
	host.island._on_route_started(&"dolphins", [1] as Array[int])
	bag.remove_id(tuning.compass_item_id, 1)
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return tito.flow == GameShell.Flow.RUN and tito.travel != null and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, SYNC_S), "Tito is in the run")
	var heard := func() -> bool: return tito.travel.heading_locked() and tito.travel.secret_detour()
	assert_true(await shells.wait(heard, SYNC_S), "Tito hears the party is bound for the cay")
	assert_eq(tito.travel.next_id(), tuning.cay_layout_id)
