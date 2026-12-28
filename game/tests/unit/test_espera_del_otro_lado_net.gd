extends GutTest
## coop-reconnect with real shells over ENet (ShellHarness): whoever has already crossed and waits for the others on the
## far shore, and loses the line there, is still waiting there when they come back: on their own screen too their body
## stands on no beach, until everybody lands. (Solo nobody waits for anybody: a crossing alone lands at once.)

const SYNC_S: float = 10.0

var shells: ShellHarness
var host: GameShell
var papo: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_host() -> PlayerBody:
	return host.session.body(shells.peer_id(papo))


func _own() -> PlayerBody:
	return papo.session.body(shells.peer_id(papo))


func test_back_on_the_line_they_still_wait_across() -> void:
	papo = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	var peer: int = shells.peer_id(papo)
	IslandArrival.hold(_on_host())
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S))
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return _on_host() != null and _own() != null and not host.session.is_dropped(shells.peer_id(papo)), SYNC_S))
	await wait_seconds(0.5)
	assert_true(_on_host().left_island, "the host has them across")
	assert_true(_own().left_island, "and so do they")
	assert_false(_own().visible, "nobody stands on the beach they left")
	assert_eq(_own().collision_layer, 0)
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return not _own().left_island and _own().visible, SYNC_S), "and they land with everybody")
	assert_ne(_own().collision_layer, 0)
