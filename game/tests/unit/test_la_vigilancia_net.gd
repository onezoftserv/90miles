extends GutTest
## la-vigilancia on two peers: a host and a client over ENet on localhost (NetHarness), each with its own
## sandbar terrain and the host with the real creature spawner. The host decides the level from the
## party's stay; the client receives the boat's synced `vigilance` and derives the same period and the
## same searchlight reach from it, so its launch warning agrees with the host's launch check.

const LAYOUT: IslandLayoutData = preload("res://resources/islands/sandbar.tres")
const TIMEOUT_S: float = 5.0
const TILE: float = 16.0
const NIGHT := DataEnums.DayPhase.NIGHT

var net: NetHarness
var spawner: CreatureSpawner


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	spawner = null


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	session.terrain = IslandLayout.build(LAYOUT).terrain


func _spawn_boats(host: CoopSession) -> Array[Creature]:
	spawner = CreatureSpawner.new()
	spawner.name = SandbarIsland.CREATURES_NAME
	host.add_child(spawner)
	spawner.setup(host, LAYOUT)
	spawner.party_size = 1
	spawner.world.phase = NIGHT
	spawner.world.weather_override = GameState.content.get_entry(&"weather", &"calm") as WeatherData
	spawner.spawn_permanent()
	return spawner.creatures(&"patrol_boat")


func _theirs(client: CoopSession, boat: Creature) -> Creature:
	return client.entities.get_node_or_null(NodePath(boat.name)) as Creature


func test_vigilance_is_one_of_the_properties_a_patrol_boat_syncs() -> void:
	var host := net.add_host(_setup)
	var boat: Creature = _spawn_boats(host)[0]
	var sync := boat.get_node(NodePath(Creature.SYNC_NAME)) as MultiplayerSynchronizer
	assert_true(sync.replication_config.has_property(NodePath(".:vigilance")))


func test_the_client_gets_the_hosts_level_and_derives_the_same_period_and_reach() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	var boat: Creature = _spawn_boats(host)[0]
	var brain := boat.brain as PatrolRoute
	var patrol: PatrolData = boat.data.patrol
	boat.set_physics_process(false)
	brain.set_clock(patrol.horizon_warning_s + 10.0)
	boat.advance(0.0)
	assert_true(await wait_until(func() -> bool: return _theirs(client, boat) != null, TIMEOUT_S))
	var theirs: Creature = _theirs(client, boat)
	spawner.world.stay_s = patrol.vigil_after_s[1]
	boat.advance(0.0)
	assert_eq(boat.vigilance, 2, "the host decides the level")
	assert_true(await wait_until(func() -> bool: return theirs.vigilance == 2, TIMEOUT_S), "the client receives it")
	theirs.view().step_client(theirs, 0.0)
	assert_eq(theirs.view().period_s, brain._period_s, "the same period on both peers")
	# A launch 13 tiles down the host's beam: past the calm reach, inside the second level's.
	var point: Vector2 = boat.position + Vector2.from_angle(deg_to_rad(boat.beam)) * 13.0 * TILE
	var calm := GameState.content.get_entry(&"weather", &"calm") as WeatherData
	assert_eq(LaunchSight.seen_by([boat], NIGHT, calm, point), boat, "the host sees it")
	# The client's reach comes from its synced level alone: measured from the same pose and aim it agrees.
	var their_light: Searchlight = Searchlight.at_level(theirs.data.patrol, theirs.vigilance)
	assert_eq(their_light.range_tiles, 14.0)
	assert_true(their_light.is_lit(point / TILE, boat.position / TILE, boat.beam), "and the client's warning agrees")
