extends GutTest
## noisy-nests "Que no se alboroten" over the wire (tasks.md 4.3): the host's stir meter runs on the
## host's creature, and the step it stands at (`Creature.stir_level`, on the same synchronizer as
## `windup`) reaches a client's copy as it rises and as it settles, and the client's Mood draws it.
## A client's copy runs no meter of its own, and a late joiner's copy spawns at the host's step.

const TIMEOUT_S: float = 5.0
## Far from where the players stand, so only the test's noises and meter stir it.
const AWAY: Vector2 = Vector2(2000.0, 2000.0)

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# The host's fisherman's dog, with a world that hears the host session's noise bus, and its copy on
# `client` once it has spawned there (null on timeout).
func _dog(host: CoopSession, client: CoopSession) -> Array[Creature]:
	var dog := host.spawn_creature(_data(&"fisherman_dog"), AWAY)
	var world := CreatureWorld.new()
	world.events = host.events
	dog.world = world
	var arrived: bool = await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S)
	var theirs: Creature = client.entities.get_child(0) as Creature if arrived else null
	# Its meter is made on its first host tick, which also starts it listening to the bus.
	await wait_until(func() -> bool: return dog.stir != null, TIMEOUT_S)
	return [dog, theirs] as Array[Creature]


func test_a_noise_on_the_host_swarms_the_dog_on_the_clients_screen_and_it_settles() -> void:
	var host := net.add_host()
	var client := await net.join()
	var pair: Array[Creature] = await _dog(host, client)
	var dog: Creature = pair[0]
	var theirs: Creature = pair[1]
	assert_not_null(theirs, "the dog reaches the client")
	assert_not_null(dog.stir, "the host runs its meter")
	if theirs == null or dog.stir == null:
		return
	var mood := theirs.get_node(^"Mood") as CreatureMood
	assert_eq(theirs.stir_level, Stir.Level.CALM)
	host.events.make_noise(AWAY, 3.0, &"horn")
	assert_true(await wait_until(func() -> bool: return dog.stir_level == Stir.Level.SWARM, TIMEOUT_S), "the host's dog swarms at the horn on its next tick")
	assert_true(await wait_until(func() -> bool: return theirs.stir_level == Stir.Level.SWARM, TIMEOUT_S), "the swarm is synced")
	assert_true(await wait_until(func() -> bool: return mood.level == Stir.Level.SWARM, TIMEOUT_S), "and drawn by the client's Mood")
	assert_null(theirs.stir, "the client's copy runs no meter")
	var settle_s: float = dog.data.stir.swarm_s + TIMEOUT_S
	assert_true(await wait_until(func() -> bool: return theirs.stir_level == Stir.Level.CALM, settle_s), "the client sees it settle when the host's swarm ends")
	assert_eq(dog.stir_level, Stir.Level.CALM)
	assert_eq(dog.stir.swarms, 1)


func test_the_client_follows_the_hosts_meter_down_through_each_step() -> void:
	var host := net.add_host()
	var client := await net.join()
	var pair: Array[Creature] = await _dog(host, client)
	var dog: Creature = pair[0]
	var theirs: Creature = pair[1]
	assert_not_null(theirs, "the dog reaches the client")
	if theirs == null or dog.stir == null:
		return
	var seen: Array[int] = [theirs.stir_level]
	var watch := func(want: int) -> bool:
		if theirs.stir_level != seen[-1]:
			seen.append(theirs.stir_level)
		return theirs.stir_level == want
	# Just over the alert step: the host's meter drains from there by itself.
	dog.stir.meter = dog.data.stir.alert_at + 0.1
	assert_true(await wait_until(watch.bind(Stir.Level.ALERT), TIMEOUT_S), "the client sees it alert")
	assert_true(await wait_until(watch.bind(Stir.Level.RUSTLE), TIMEOUT_S), "then rustling as the meter drains")
	assert_true(await wait_until(watch.bind(Stir.Level.CALM), TIMEOUT_S), "then calm")
	assert_eq(seen, [Stir.Level.CALM, Stir.Level.ALERT, Stir.Level.RUSTLE, Stir.Level.CALM] as Array[int], "each step, in order")
	assert_lt(dog.stir.meter, dog.data.stir.rustle_at, "the host's meter is under the rustle step")


func test_a_clients_copy_stirs_by_nothing_of_its_own() -> void:
	var host := net.add_host()
	var client := await net.join()
	var pair: Array[Creature] = await _dog(host, client)
	var dog: Creature = pair[0]
	var theirs: Creature = pair[1]
	assert_not_null(theirs, "the dog reaches the client")
	if theirs == null:
		return
	# Even handed a world on the client's own bus, its copy neither ticks a meter nor hears a noise.
	var world := CreatureWorld.new()
	world.events = client.events
	theirs.world = world
	theirs.advance(1.0)
	client.events.make_noise(AWAY, 3.0, &"horn")
	assert_null(theirs.stir, "no meter on the client")
	assert_eq(client.events.noise_count, 0, "a client's bus raises no noise")
	theirs.stir_level = Stir.Level.SWARM
	assert_true(await wait_until(func() -> bool: return theirs.stir_level == Stir.Level.CALM, TIMEOUT_S), "the next sync puts the copy right")
	assert_eq(dog.stir_level, Stir.Level.CALM, "the host's dog never stirred")
	assert_eq(dog.stir.meter, 0.0)


func test_a_late_joiner_sees_the_step_the_creature_stands_at() -> void:
	var host := net.add_host()
	# No world: the host's dog runs no meter, so the step set here holds.
	var dog := host.spawn_creature(_data(&"fisherman_dog"), AWAY)
	dog.stir_level = Stir.Level.ALERT
	var client := await net.join()
	assert_not_null(client, "the client joins")
	if client == null:
		return
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S), "the dog reaches the joiner")
	var theirs := client.entities.get_child(0) as Creature
	assert_eq(theirs.stir_level, Stir.Level.ALERT, "it spawns at the host's step")
	var mood := theirs.get_node(^"Mood") as CreatureMood
	assert_true(await wait_until(func() -> bool: return mood.level == Stir.Level.ALERT, TIMEOUT_S), "and is drawn alert")
