extends GutTest
## la-jauria over the network (creatures-ai "The feral dog", "The den by day", "The night hunt",
## "Meat instead of a bite"; art-pass "The feral dog drawn side-on"): real shells for a host and a
## client over ENet on localhost (ShellHarness), on a line of the sandbar, the storm key and the final
## bar, pinned to the resort. The dogs stand on both peers' islands. The host steps its dogs by hand
## (their frames off), so each state holds while the client draws it: lying at its den the client
## draws `den`; growling at the client's player 4 tiles off, `growl`, facing him (mirrored when it
## faces left); by night, crouching to spring at him, `set` with the creature tell, then `move` as it
## darts. Its bite lands on the client's player on the host, 6 health from the feral dog, and the
## client sees his health go. A dart takes the fish in his hand instead, and the client draws the dog
## eating on its den frames. By day the client hands a fish over with his own press: the host takes it
## from his bag and the dog eats on both screens. The 1-player cases are in test_la_jauria_solo.gd.

const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const SOLO: GDScript = preload("res://tests/unit/test_la_jauria_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const PRESS_FRAMES: int = 6
const STEP_S: float = 0.1
const TILE: float = 16.0
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const DOG: StringName = &"perro_jibaro"
const FISH: StringName = &"fish_raw"
const PHASE := DataEnums.DayPhase

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, HOTEL)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _at_the_resort(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and CICLON_SOLO.on_the_key(shell)


# Yuni hosting and Papo, both on the resort with its creatures, the sky's clock stopped at dawn and
# the host's dogs' frames off, every dog drawn on Papo's screen; Yuni stands in the shallows, out of
# the dogs' reach. [] on a timeout.
func _pair_at_the_resort() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = true
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _at_the_resort(host) and _at_the_resort(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the resort")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	# One process holds both peers' sky: each clock the client applies tells the shared sky it changed,
	# and the host sends that clock back, so old clocks echo between them for good and turn the day
	# back and forth. The host's echo is cut, what is still on the wire lands, and the day starts.
	var sky: WorldSky = host.session.sky
	if sky.changed.is_connected(host.session.send_sky):
		sky.changed.disconnect(host.session.send_sky)
	await wait_seconds(0.5)
	_to_phase(host, DayClock.DAY_START_S)
	assert_eq(SOLO._world(host).phase, PHASE.DAY, "08:00 on the host")
	# The harness runs both peers in one tree, so the client's bodies would count as players for the
	# host's dogs, each standing on its host body: only the host's bodies stay in the players' group.
	for peer: int in papo.session.peer_ids():
		var mirror := papo.session.body(peer)
		if mirror != null:
			mirror.remove_from_group(PlayerBody.GROUP)
	var water: Vector2i = SOLO._shallows_near(host, SOLO._off_spot(host, 8.0))
	assert_ne(water, Vector2i(-1, -1), "shallows for Yuni")
	host.session.body(CoopSession.HOST_ID).global_position = IslandLayout.cell_center(water)
	SOLO._freeze_creatures(host)
	var dogs: Array[Creature] = SOLO._dogs(host)
	assert_between(dogs.size(), 3, 5, "the dogs stand on the host")
	var drawn := func() -> bool:
		for dog: Creature in dogs:
			if _copy(papo, dog.name) == null:
				return false
		return true
	assert_true(await shells.wait(drawn, SYNC_S), "and on Papo's screen")
	if dogs.is_empty() or not drawn.call():
		return []
	return [host, papo]


# The copy of the creature named `name` on `shell`'s screen, or null.
static func _copy(shell: GameShell, name: StringName) -> Creature:
	return shell.session.entities.get_node_or_null(NodePath(String(name))) as Creature


static func _sprite(creature: Creature) -> AnimatedSprite2D:
	return (creature.get_node("Look") as CreatureLook).sprite


static func _state(creature: Creature) -> StringName:
	return ApuntesKeeper.state_of(creature) if is_instance_valid(creature) else &""


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# Turns the shared sky's clock across the start of the phase that begins `start_s` after dawn, as a
# run's clock would (the host's spawner hears the phase change), and keeps the host's creatures'
# frames off.
static func _to_phase(host: GameShell, start_s: float) -> void:
	var clock: DayClock = WeatherManager.sky.clock
	clock.set_time(start_s - 0.5, clock.day)
	clock.advance(1.0)
	SOLO._freeze_creatures(host)


# Steps the host's dogs by hand, 0.1 s at a time, until `done` holds or `seconds` pass; true if it
# held. Nothing else runs meanwhile.
static func _run_until(host: GameShell, seconds: float, done: Callable) -> bool:
	for i: int in roundi(seconds / STEP_S):
		for dog: Creature in SOLO._dogs(host):
			dog.advance(STEP_S)
		if done.call():
			return true
	return false


# `count` raw fish into Papo's emptied bag through the host, and in his hand with the host told.
func _fish_in_hand(host: GameShell, papo: GameShell, count: int) -> bool:
	var peer: int = shells.peer_id(papo)
	var on_host := host.session.body(peer)
	var mine := papo.session.body(peer)
	_clear(on_host)
	on_host.inventory.add(FISH, count)
	if not await shells.wait(func() -> bool: return mine.inventory.count_id(FISH) == count and _slot_of(mine, FISH) == _slot_of(on_host, FISH), SYNC_S):
		return false
	var index: int = _slot_of(mine, FISH)
	mine.held_slot = index
	papo.session.hold_slot(index)
	return await shells.wait(func() -> bool: return on_host.held_slot == index, SYNC_S)


# Papo's own player presses interact: held for a few frames, then let go. The host reads the press
# from his intents.
func _press(mine: PlayerBody) -> void:
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await wait_physics_frames(PRESS_FRAMES)
	mine.intent = MoveIntent.create()
	await wait_physics_frames(PRESS_FRAMES)


# A cell 4 tiles from `dog`'s den and more than 3 from every other den, west of it if one is free.
static func _growl_spot(host: GameShell, dog: Creature) -> Vector2i:
	var dogs: Array[Creature] = SOLO._dogs(host)
	var four_off := func(at: Vector2) -> bool: return absf(dog.nest.distance_to(at) / TILE - 4.0) <= 0.5 and SOLO._den_tiles(dogs, at, dog) > 3.0
	var westward := func(at: Vector2) -> float: return dog.nest.x - at.x - absf(at.y - dog.nest.y)
	return SOLO._spot(host, four_off, westward)


func test_the_client_draws_the_dog_lying_growling_crouching_and_darting_and_its_bite_lands_on_the_host() -> void:
	var pair := await _pair_at_the_resort()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	var dog: Creature = SOLO._dogs(host)[0]
	var copy := _copy(papo, dog.name)
	# By day, Papo far off: it lies at its den.
	on_host.global_position = IslandLayout.cell_center(SOLO._off_spot(host, 8.0))
	_run_until(host, 1.0, func() -> bool: return false)
	assert_eq(dog.state_name(), &"DEN", "it lies at its den on the host")
	assert_true(await shells.wait(func() -> bool: return _state(copy) == &"DEN" and _sprite(copy).animation == &"den", SYNC_S), "Papo draws it lying at its den")
	# Papo 4 tiles from its den: it growls, facing him.
	var growl: Vector2i = _growl_spot(host, dog)
	assert_ne(growl, Vector2i(-1, -1), "a spot 4 tiles from its den")
	if growl.x < 0:
		return
	on_host.global_position = IslandLayout.cell_center(growl)
	_run_until(host, 1.0, func() -> bool: return false)
	assert_eq(dog.state_name(), &"GROWL", "it growls on the host")
	var side: float = signf(dog.facing.x)
	assert_ne(side, 0.0, "facing a side")
	var growling := func() -> bool: return _state(copy) == &"GROWL" and _sprite(copy).animation == &"growl" and signf(copy.facing.x) == side and _sprite(copy).flip_h == (side < 0.0)
	assert_true(await shells.wait(growling, SYNC_S), "Papo draws it growling, facing him (mirrored when left)")
	# By night Papo is hunted: the dog that crouches to spring is drawn in its warning (con-dientes), with the tell.
	_to_phase(host, DayClock.NIGHT_START_S)
	assert_eq(SOLO._world(host).phase, PHASE.NIGHT, "nightfall on the host")
	var hunt: Vector2i = SOLO._hunt_spot(host)
	assert_ne(hunt, Vector2i(-1, -1), "a roomy spot by the dens")
	if hunt.x < 0:
		return
	on_host.global_position = IslandLayout.cell_center(hunt)
	var crouched: Array[Creature] = []
	var crouching := func() -> bool:
		for each: Creature in SOLO._dogs(host):
			if each.state_name() == &"SET" and each.windup > 0.0:
				crouched.append(each)
				return true
		return false
	assert_true(_run_until(host, 30.0, crouching), "a dog crouches to spring at Papo on the host")
	if crouched.is_empty():
		return
	var springer: Creature = crouched[0]
	var theirs := _copy(papo, springer.name)
	assert_true(await shells.wait(func() -> bool: return _state(theirs) == &"SET" and _sprite(theirs).animation == &"windup" and theirs.windup > 0.0, SYNC_S), "Papo draws it crouched, with the tell")
	# The dart runs live on the host: Papo draws it leaping, and the bite lands on his body there.
	# bien-comio-y-dormio: hungry, so his health moves by the bite alone.
	on_host.meters.hunger = 40.0
	var health: float = on_host.meters.health
	springer.set_physics_process(true)
	assert_true(await shells.wait(func() -> bool: return _state(theirs) == &"DART" and _sprite(theirs).animation == &"dart", SYNC_S), "then darting, drawn in its leap")
	assert_true(await shells.wait(func() -> bool: return SOLO._brain(springer).bites >= 1, SYNC_S), "it bites")
	springer.set_physics_process(false)
	assert_almost_eq(on_host.meters.health, health - 6.0, 0.01, "6 off Papo's health on the host")
	assert_eq(on_host.meters._last_harm, DOG, "the cause is the feral dog")
	assert_true(await shells.wait(func() -> bool: return absf(mine.meters.health - (health - 6.0)) < 0.01, SYNC_S), "and on his own screen")


func test_a_dart_takes_the_fish_in_the_clients_hand_and_the_client_draws_the_dog_eating() -> void:
	var pair := await _pair_at_the_resort()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	assert_true(await _fish_in_hand(host, papo, 1), "a raw fish in Papo's hand")
	_to_phase(host, DayClock.NIGHT_START_S)
	var hunt: Vector2i = SOLO._hunt_spot(host)
	if hunt.x < 0:
		fail_test("no spot to be hunted on")
		return
	on_host.global_position = IslandLayout.cell_center(hunt)
	var health: float = on_host.meters.health
	var eaters: Array[Creature] = []
	var took := func() -> bool:
		for each: Creature in SOLO._dogs(host):
			if each.carried.get(FISH, 0) > 0:
				eaters.append(each)
				return true
		return false
	assert_true(_run_until(host, 30.0, took), "a dart takes the fish from Papo's hand on the host")
	if eaters.is_empty():
		return
	assert_eq(on_host.inventory.count_id(FISH), 0, "gone from his bag on the host")
	assert_eq(on_host.meters.health, health, "instead of a bite")
	var eater: Creature = eaters[0]
	assert_true(_run_until(host, 5.0, func() -> bool: return eater.state_name() == &"FEAST"), "it eats")
	var theirs := _copy(papo, eater.name)
	assert_true(await shells.wait(func() -> bool: return _state(theirs) == &"FEAST" and _sprite(theirs).animation == &"feast", SYNC_S), "Papo draws it eating, on its den frames")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(FISH) == 0, SYNC_S), "and the fish is gone from his own bag")


func test_by_day_the_client_hands_a_fish_over_with_his_own_press() -> void:
	var pair := await _pair_at_the_resort()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var on_host := host.session.body(papo_peer)
	var mine := papo.session.body(papo_peer)
	assert_true(await _fish_in_hand(host, papo, 2), "two raw fish, one in Papo's hand")
	# By day the dogs lie at their dens. Papo steps up beside one, just within a hand's reach.
	var dog: Creature = null
	var spot := Vector2.INF
	var nearby: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		nearby.append(node as Interactable)
	for each: Creature in SOLO._dogs(host):
		for side: float in [-12.0, 12.0]:
			var at: Vector2 = each.position + Vector2(side, 0.0)
			if dog == null and InteractionPicker.pick(at, nearby, on_host) == each.interactable:
				dog = each
				spot = at
	assert_not_null(dog, "a dog Papo's press reaches")
	if dog == null:
		return
	on_host.global_position = spot
	mine.global_position = spot
	await wait_physics_frames(2)
	assert_eq(dog.state_name(), &"DEN", "lying at its den")
	var handle := _copy(papo, dog.name).interactable as CreatureHandle
	assert_true(handle.enabled and handle.usable_by(mine), "Papo's screen offers it the fish")
	assert_ne(handle.prompt_id_for(mine), &"shoo", "to hand over, not to shoo")
	await _press(mine)
	assert_true(await shells.wait(func() -> bool: return on_host.inventory.count_id(FISH) == 1, SYNC_S), "the host took one fish from Papo's bag")
	assert_eq(dog.state_name(), &"FEAST", "the dog eats on the host")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(FISH) == 1, SYNC_S), "one gone from his own bag")
	assert_true(await shells.wait(func() -> bool: return _state(_copy(papo, dog.name)) == &"FEAST", SYNC_S), "and the dog eats on his screen")
