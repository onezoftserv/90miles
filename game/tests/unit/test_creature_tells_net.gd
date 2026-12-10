extends GutTest
## creature-tells over the wire: the host's windup and give-up state reach a client's drawing, and a
## client cannot start a tell itself.

const TIMEOUT_S: float = 5.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func test_a_client_draws_the_hosts_windup_and_give_up_tell() -> void:
	var host := net.add_host()
	var client := await net.join()
	var crab := host.spawn_creature(_data(&"raid_crab"), Vector2(40.0, 40.0))
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S))
	var theirs := client.entities.get_child(0) as Creature
	var tell := theirs.get_node(^"Tell") as CreatureTell
	assert_eq(theirs.windup, 0.0)
	crab.windup = 0.6
	assert_true(await wait_until(func() -> bool: return is_equal_approx(theirs.windup, 0.6), TIMEOUT_S), "the windup is synced")
	assert_true(await wait_until(func() -> bool: return is_equal_approx(tell.windup_shown, 0.6), TIMEOUT_S), "and drawn")
	crab.windup = 0.0
	crab.state_id = crab.brain.names().find(&"GIVE_UP")
	assert_true(await wait_until(func() -> bool: return tell.giving_up, TIMEOUT_S), "the give-up tell follows the synced state")
	assert_eq(tell.give_ups, 1)


func test_a_clients_own_windup_reaches_nobody() -> void:
	var host := net.add_host()
	var client := await net.join()
	var crab := host.spawn_creature(_data(&"land_crab"), Vector2(40.0, 40.0))
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S))
	var theirs := client.entities.get_child(0) as Creature
	theirs.windup = 1.0
	await wait_seconds(0.5)
	assert_eq(crab.windup, 0.0, "the host's creature is the host's")
	assert_eq(theirs.windup, 0.0, "and the client's copy is put right by the next sync")
