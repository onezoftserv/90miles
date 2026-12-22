extends GutTest
## cada-bicho-en-su-ley: nine creature and combat rules that were already decided, restored. The
## creatures stand on a CreatureRig (a sea with a beach strip), stepped by hand in 0.1 s steps; the
## squad's captive on a beach of its own with its boat. One offline player unless a rule needs two.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const STEP_S: float = 0.1
const TILE: float = 16.0

var rig: CreatureRig
var events: WorldEvents
var spawned: Array[Node2D] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(100.0)
	rig = CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	events = WorldEvents.new()
	add_child_autofree(events)
	rig.world.events = events
	rig.world.spawner = _spawn
	spawned = []


func after_each() -> void:
	NetManager.leave()


func _spawn(data: CreatureData, at: Vector2) -> Creature:
	var made := Creature.make(data)
	made.position = at
	rig.root.add_child(made)
	rig.creatures.append(made)
	spawned.append(made)
	return made


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# `body` runs on the spot for `seconds`, then stands where it was.
func _pace(body: PlayerBody, seconds: float) -> void:
	body.movement_state = MovementStep.Move.RUN
	var home: Vector2 = body.global_position
	for i: int in roundi(seconds / STEP_S):
		body.global_position = home + Vector2(0.0, 4.0 if i % 2 == 0 else 0.0)
		rig.run(STEP_S)
	body.global_position = home


# --- 1: the squad leaves with a captive still being led ------------------------------------------

# A 28x12 beach on deep water with a docked patrol boat and its three soldiers ashore. Co-op: with
# one player the first capture takes the whole party.
func test_a_captive_being_led_when_the_squad_leaves_rows_out_with_it() -> void:
	var size := Vector2i(48, 40)
	var beach := Rect2i(10, 14, 28, 12)
	var terrain := GridTerrain.new()
	terrain.default_terrain = DataEnums.Terrain.DEEP
	terrain.fill_rect(Rect2i(Vector2i.ZERO, size), DataEnums.Terrain.DEEP)
	terrain.fill_rect(beach, DataEnums.Terrain.BEACH)
	var world := CreatureWorld.new()
	world.terrain = terrain
	world.nav = CreatureNav.build(terrain, size)
	world.phase = DataEnums.DayPhase.DAY
	world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	world.island_id = &"test_beach"
	world.spawner = _spawn
	var watch := PatrolWatch.new()
	watch.world = world
	world.watch = watch
	var boat := Creature.make(GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData)
	boat.world = world
	rig.root.add_child(boat)
	var brain := boat.brain as PatrolRoute
	watch.boats.append(boat)
	brain.set_clock(boat.data.patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	var captive := rig.player(Vector2i(20, 15))
	captive.auto_advance = false
	var tick := func() -> void:
		captive.advance(STEP_S)
		boat.advance(STEP_S)
		for soldier: Creature in brain.soldiers.duplicate():
			if is_instance_valid(soldier):
				soldier.advance(STEP_S)
		watch.step(STEP_S)
	brain.spot(captive, &"sight")
	captive.global_position = Vector2(2.5, 2.5) * TILE
	captive.stealth_state = MovementStep.Stealth.SUBMERGED
	for i: int in 200:
		if boat.squad_state != PatrolRoute.Squad.ROWING_IN:
			break
		tick.call()
	assert_eq(brain.soldiers.size(), 3, "three soldiers step ashore")
	for at: int in 3:
		brain.soldiers[at].position = Vector2(36.5 - at, 24.5) * TILE
	var soldier: Creature = brain.soldiers[0]
	var toward: int = 1 if beach.get_center().x > boat.landing.x else -1
	captive.stealth_state = MovementStep.Stealth.VISIBLE
	captive.global_position = IslandLayout.cell_center(boat.landing + Vector2i(toward * 7, 0))
	soldier.position = captive.global_position
	(soldier.brain as SearchCapture)._capture(soldier, captive)
	assert_eq(soldier.state_name(), &"ESCORT")
	watch_signals(brain)
	world.weather_override = GameState.content.get_entry(&"weather", &"squall") as WeatherData
	for i: int in 900:
		if boat.state_name() == &"AWAY":
			break
		tick.call()
	assert_signal_emitted(brain, "rowed_out")
	var rowed: Variant = get_signal_parameters(brain, "rowed_out", 0)
	if rowed != null:
		assert_eq(rowed[0], [captive] as Array[PlayerBody], "with its captive")
	# The world and its watch hold each other.
	world.watch = null


# --- 2: noise during a swarm is not saved up ----------------------------------------------------

func test_blows_struck_while_it_swarms_do_not_set_it_off_again() -> void:
	for id: StringName in [&"crab_nest", &"gull_colony", &"fisherman_dog"]:
		var it := rig.creature(id, Vector2i(3, 10))
		var body := rig.player(Vector2i(3, 11))
		rig.run(STEP_S)
		_pace(body, 3.0)
		assert_eq(it.stir.swarms, 1, "%s swarms once" % id)
		for i: int in 2:
			events.make_noise(it.position, PeleaTuning.standard().hit_noise_tiles, &"fight")
		body.global_position = CreatureRig.center(Vector2i(28, 28))
		body.movement_state = MovementStep.Move.FLOAT
		rig.run(it.data.stir.swarm_s + 3.0)
		assert_eq(it.stir.swarms, 1, "%s: nobody near and nothing heard since" % id)
		it.queue_free()
		body.queue_free()
		await wait_physics_frames(1)


# --- 3: a patrol in port is not called ----------------------------------------------------------

func test_a_call_brings_no_boat_while_the_patrol_is_in_port() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.world_state = {"run_seed": 7}
	var spawner := CreatureSpawner.new()
	spawner.party_size = 1
	session.add_child(spawner)
	spawner.setup(session, load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	assert_false(spawner.creatures(&"patrol_boat").is_empty(), "the sandbar has its boat")
	spawner.send_patrol_to_port()
	var left: float = spawner.patrol_in_port_s()
	assert_gt(left, 0.0)
	assert_eq(spawner.call_patrol().size(), 0, "not even when called")
	assert_true(spawner.creatures(&"patrol_boat").is_empty())
	assert_eq(spawner.patrol_in_port_s(), left, "it goes on standing off")


# --- 4: a creature after somebody takes no sneak hit --------------------------------------------

func test_a_creature_after_a_player_takes_no_sneak_hit() -> void:
	var fish := rig.creature(&"picua", Vector2i(12, 10))
	var bather := rig.player(Vector2i(16, 10))
	bather.inventory.add(&"mirror", 1)
	rig.run(0.2)
	assert_eq(fish.state_name(), &"DART")
	assert_false(Pelea.is_unaware(fish), "the barracuda darts at them")
	var eel := rig.creature(&"morena", Vector2i(20, 20))
	var wader := rig.player(Vector2i(21, 20))
	eel.struck(1.0, wader)
	assert_false(Pelea.is_unaware(eel), "the moray rises at them")
	var guard := rig.creature(&"el_viejo", Vector2i(25, 5))
	var diver := rig.player(Vector2i(26, 5))
	guard.struck(1.0, diver)
	guard.windup = 0.0
	assert_false(Pelea.is_unaware(guard), "the old one rises at them")
	var shark := rig.creature(&"cornuda", Vector2i(20, 25))
	(shark.brain as EscortStrike).prey = diver
	assert_false(Pelea.is_unaware(shark), "the hammerhead stalks them")


# Co-op: the blow that frees a mate is a plain one.
func test_a_boa_squeezing_a_mate_takes_a_plain_knife_blow() -> void:
	var boa := rig.creature(&"boa", Vector2i(3, 20))
	var held := rig.player(Vector2i(4, 20))
	for i: int in 50:
		if held.pinned:
			break
		rig.run(STEP_S)
	assert_true(held.pinned)
	var friend := rig.player(Vector2i(2, 20))
	friend.inventory.add(&"knife", 1)
	assert_eq(Pelea.new().damage_for(friend, _item(&"knife"), boa), _item(&"knife").weapon_damage)


# --- 5: a struck shark turns on its attacker ----------------------------------------------------

func test_a_struck_shark_turns_on_the_swimmer_it_had_let_be() -> void:
	for id: StringName in [&"reef_shark", &"tiburon_toro"]:
		var shark := rig.creature(id, Vector2i(20, 12))
		var body := rig.player(Vector2i(21, 12))
		body.movement_state = MovementStep.Move.SWIM
		var brain := shark.brain as PatrolCircleStrike
		brain._ignored_until[body.get_instance_id()] = 20.0
		rig.run(STEP_S)
		assert_eq(shark.state_name(), &"PATROL", "it circled them and let them be")
		shark.struck(1.0, body)
		rig.run(STEP_S)
		assert_eq(brain.chase_target, body, "%s turns on its attacker" % id)
		assert_ne(shark.state_name(), &"PATROL")
		# A nose hit's flight is not cut short by the next blow.
		brain.flee_from(shark, body, 10.0)
		shark.struck(1.0, body)
		assert_eq(shark.state_name(), &"LEAVE", "%s still swims off" % id)
		shark.queue_free()
		body.queue_free()
		await wait_physics_frames(1)


# --- 6: two gulls, however often the colony screams ---------------------------------------------

func test_a_second_scream_adds_no_gulls_beyond_two() -> void:
	var colony := rig.creature(&"gull_colony", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	rig.run(STEP_S)
	_pace(body, 36.0)
	assert_gt(colony.stir.swarms, 1)
	assert_eq(spawned.size(), 2)


# --- 7: a kicked nest stays kicked until the night ends -----------------------------------------

func test_a_nest_kicked_by_day_is_not_kicked_again_after_its_raid() -> void:
	var nest := rig.creature(&"crab_nest", Vector2i(3, 10))
	var brain := nest.brain as Nest
	var body := rig.player(Vector2i(3, 11))
	rig.run(STEP_S)
	assert_true(nest.shoo(body), "the kick by day")
	# What the RaidDirector does that night: the warning, then the raiders are home.
	brain.stir()
	brain.settle()
	assert_eq(nest.state_name(), &"KICKED")
	assert_false(nest.shoo(body), "not until the night has ended")
	brain.grow()
	assert_true(nest.shoo(body), "whole again after the night")


# --- 8: what was stolen comes back as it was ----------------------------------------------------

func _stale_fish(cell: Vector2i) -> WorldItem:
	var stash := rig.pickup(&"fish_raw", 1, cell)
	stash.spoil_left_s = 5.0
	return stash


func _fish_in(body: PlayerBody) -> InventorySlot:
	for slot: InventorySlot in body.inventory.slots:
		if slot.item_id == &"fish_raw":
			return slot
	return null


func test_a_caught_rat_gives_back_the_stale_fish_it_took() -> void:
	var rat := rig.creature(&"rata", Vector2i(3, 10))
	var body := rig.player(Vector2i(3, 11))
	(rat.brain as NightThief)._steal(rat, rig.world, _stale_fish(Vector2i(3, 10)))
	assert_true(rat.brain.shoo(rat, body))
	assert_almost_eq(_fish_in(body).spoil_left_s, 5.0, 0.01)


# A creature under a session of its own, so what it drops at its death lies somewhere.
func _in_session(id: StringName, session: CoopSession) -> Creature:
	var made := Creature.make(GameState.content.get_entry(&"creatures", id) as CreatureData)
	made.world = rig.world
	made.position = CreatureRig.center(Vector2i(3, 10))
	session.add_child(made)
	return made


func _solo_session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	return session


func _assert_one_stale_fish_dropped(session: CoopSession) -> void:
	var found: Array[WorldItem] = []
	for node: Node in session.find_children("*", "", true, false):
		if node is WorldItem and (node as WorldItem).item_id == &"fish_raw":
			found.append(node as WorldItem)
	assert_eq(found.size(), 1)
	if found.size() == 1:
		assert_almost_eq(found[0].spoil_left_s, 5.0, 0.01)


func test_a_killed_raid_crab_drops_the_stale_fish_it_took() -> void:
	var session := _solo_session()
	var crab := _in_session(&"raid_crab", session)
	(crab.brain as NightRaid)._take_from_ground(crab, rig.world, _stale_fish(Vector2i(3, 10)))
	crab.struck(1000.0, session.body(1))
	_assert_one_stale_fish_dropped(session)


# A decoy taken out of the hand keeps its freshness too.
func test_a_stale_fish_given_to_a_dog_is_dropped_as_it_was() -> void:
	var session := _solo_session()
	var dog := _in_session(&"perro_jibaro", session)
	var body := rig.player(Vector2i(3, 11))
	body.inventory.add(&"fish_raw", 1, -1, 5.0)
	body.held_slot = 0
	assert_true(Feeding.feed(dog, body))
	dog.struck(1000.0, body)
	_assert_one_stale_fish_dropped(session)


# --- 9: the unit handed over is the one in hand -------------------------------------------------

# A fresh unit in the first slot, a nearly spoiled one in the second, which is in hand.
func _two_stacks(cell: Vector2i) -> PlayerBody:
	var body := rig.player(cell)
	body.inventory.add(&"fish_raw", 1, -1, 500.0)
	var other: InventorySlot = body.inventory.slots[1]
	other.item_id = &"fish_raw"
	other.count = 1
	other.spoil_left_s = 5.0
	body.held_slot = 1
	return body


func _assert_the_held_one_went(body: PlayerBody, what: String) -> void:
	assert_true(body.inventory.slots[1].is_empty(), "%s: the unit in hand went" % what)
	assert_eq(body.inventory.slots[0].count, 1, "%s: the fresh one stays" % what)


func test_feeding_uses_up_the_unit_in_hand() -> void:
	var stray := rig.creature(&"stray_dog", Vector2i(3, 10))
	var first := _two_stacks(Vector2i(3, 11))
	assert_true(Feeding.feed(stray, first))
	_assert_the_held_one_went(first, "the stray dog")
	var guard_dog := rig.creature(&"fisherman_dog", Vector2i(3, 20))
	var second := _two_stacks(Vector2i(3, 21))
	assert_true(Feeding.feed(guard_dog, second))
	_assert_the_held_one_went(second, "sleeping bait")
	var wild := rig.creature(&"perro_jibaro", Vector2i(3, 25))
	var third := _two_stacks(Vector2i(3, 26))
	(wild.brain as PackHunt)._land(wild, rig.world, third)
	_assert_the_held_one_went(third, "the dart's decoy")
