extends GutTest
## lo-visto over the network: a client builds an island before the host has said which one the run is on, and
## only the host's counts as seen. Real shells for a host and a client over ENet on localhost
## (ShellHarness). The 1-player cases are in test_lo_visto.gd.

const TWINS: StringName = &"gemelos"
const WAIT_S: float = 10.0

var shells: ShellHarness


func before_each() -> void:
	ChainVariants.pin(&"sandbar", TWINS)
	NetManager.start_solo()
	WeatherManager.stop()
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _seen_by(shell: GameShell) -> Dictionary[String, int]:
	return RecuerdosKeeper.of(shell.session).run_counts


func test_the_guest_has_seen_the_hosts_island_and_no_other() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "both in the run")
	var there := func() -> bool: return ChainVariants.variant_id(papo.island.layout) == TWINS
	assert_true(await shells.wait(there, WAIT_S), "Papo stands on the twin bars")
	for shell: GameShell in [host, papo]:
		var seen: Dictionary[String, int] = _seen_by(shell)
		assert_eq(seen.get(Perfil.ISLE_COUNT % "sandbar.gemelos", 0), 1)
		assert_false(seen.has(Perfil.ISLE_COUNT % "sandbar"), "the one built while waiting was never seen")
		assert_eq(seen.get(Perfil.FAMILY_COUNT % DataEnums.ChainFamily.SANDBAR, 0), 1, "one island, once")
