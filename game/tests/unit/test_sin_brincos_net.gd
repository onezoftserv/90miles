extends GutTest
## sin-brincos over a real connection (coop-networking "What the host moves is drawn by the host's clock"
## and "What stands still costs little"): a client's animals and companions move every frame, along the
## places the host had them, and rest at the same spot.

const TIMEOUT_S: float = 5.0
const TILE: float = 16.0
## A dog at 5 tiles a second, a frame.
const STEP_PX: float = 5.0 * TILE / 60.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	net.teardown()


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# A crab on the host that nothing but the test moves, and the client's drawing of it.
func _still_crab(host: CoopSession, client: CoopSession) -> Array[Creature]:
	var crab := host.spawn_creature(_data(&"land_crab"), Vector2(40.0, 40.0))
	crab.brain = null
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S))
	return [crab, client.entities.get_child(0) as Creature]


func test_a_clients_animal_moves_every_frame_and_rests_where_the_host_has_it() -> void:
	var host := net.add_host()
	var client := await net.join()
	var pair := await _still_crab(host, client)
	await wait_seconds(0.5)
	var stops: int = 0
	var most: float = 0.0
	for frame: int in 90:
		pair[0].position.x += STEP_PX
		var before: float = pair[1].position.x
		await get_tree().physics_frame
		await get_tree().process_frame
		if frame > 30:
			stops += int(pair[1].position.x - before < 0.01)
			most = maxf(most, pair[1].position.x - before)
	assert_lt(stops, 12, "it used to stand still for five frames in every six")
	assert_lt(most, 5.0 * STEP_PX, "and to jump the six at once")
	assert_true(await wait_until(func() -> bool: return pair[1].position.distance_to(pair[0].position) < 0.1, TIMEOUT_S), "at rest it is where the host has it")


func test_a_clients_animal_that_is_put_elsewhere_is_there_at_once() -> void:
	var host := net.add_host()
	var client := await net.join()
	var pair := await _still_crab(host, client)
	await wait_seconds(0.3)
	pair[0].position = Vector2(700.0, 300.0)
	var between: int = 0
	for frame: int in 60:
		await get_tree().process_frame
		var at: Vector2 = pair[1].position
		between += int(at.distance_to(Vector2(40.0, 40.0)) > 1.0 and at.distance_to(Vector2(700.0, 300.0)) > 1.0)
	assert_eq(between, 0, "never on the way")
	assert_almost_eq(pair[1].position.x, 700.0, 0.1)


func test_a_companion_walks_on_a_client_as_on_the_host() -> void:
	var host := net.add_host()
	var client := await net.join()
	var mine := CompanionBody.make(&"papo", "Papo1", Vector2(60.0, 60.0), GameState.content)
	var shown := CompanionBody.make(&"papo", "Papo1", Vector2(60.0, 60.0), GameState.content)
	host.add_child(mine)
	client.add_child(shown)
	await wait_seconds(0.5)
	var stops: int = 0
	for frame: int in 90:
		mine.position.x += STEP_PX
		var before: float = shown.position.x
		await get_tree().physics_frame
		await get_tree().process_frame
		stops += int(frame > 30 and shown.position.x - before < 0.01)
	assert_lt(stops, 12)
	assert_true(await wait_until(func() -> bool: return shown.position.distance_to(mine.position) < 0.1, TIMEOUT_S))


func test_an_animal_at_rest_is_sent_twice_a_second_and_a_change_at_once() -> void:
	var host := net.add_host()
	var client := await net.join()
	var pair := await _still_crab(host, client)
	var sync := pair[0].get_node(NodePath(String(Creature.SYNC_NAME))) as MultiplayerSynchronizer
	assert_true(await wait_until(func() -> bool: return is_equal_approx(sync.replication_interval, SyncPace.SLOW_S), TIMEOUT_S))
	pair[0].hit_serial += 1
	var frames: int = 0
	while pair[1].hit_serial != pair[0].hit_serial and frames < 60:
		await get_tree().process_frame
		frames += 1
	assert_lt(frames, 10, "a blow does not wait for the next half second")


func test_a_late_joiner_finds_an_animal_at_rest_where_it_is() -> void:
	var host := net.add_host()
	var crab := host.spawn_creature(_data(&"land_crab"), Vector2(40.0, 40.0))
	crab.brain = null
	crab.position = Vector2(180.0, 90.0)
	await wait_seconds(0.6)
	var client := await net.join()
	assert_true(await wait_until(func() -> bool: return client.entities.get_child_count() == 1, TIMEOUT_S))
	assert_eq((client.entities.get_child(0) as Creature).position, Vector2(180.0, 90.0), "from its first frame")


func test_alone_nothing_is_sent_nor_drawn_late() -> void:
	var host := net.add_host()
	var crab := host.spawn_creature(_data(&"land_crab"), Vector2(40.0, 40.0))
	crab.brain = null
	await wait_physics_frames(3)
	crab.position = Vector2(180.0, 90.0)
	await wait_physics_frames(30)
	assert_eq(crab.position, Vector2(180.0, 90.0), "one player: the animal is where it is")
	assert_false(crab.is_processing(), "and nothing is worked out for a friend who is not there")
