extends GutTest
## danger-music over ENet on localhost (NetHarness), a host and one client, closing the change's
## task 4.1 ("each peer reads only synced state", as test_sound_pass_net.gd proves for RunSounds),
## with el-ambiente's boss stem on the client (its task 4.2 asks for a host and a client). Each peer
## gets its own DangerMusic and its own AudioManager instance as a recorder, so what each peer asked
## for can be told apart in one process. The players stand 40 tiles apart and the host's creatures
## have no world, so they hold the state the test gives them and only the synced copy reaches the
## client:
## - a chase beside the client's player starts the danger on the client only, and a DangerMusic the
##   host runs for the client's player from the host's own state agrees with the client's;
## - a chase beside the host's player starts it on the host only;
## - a raid wave out of its nest is a threat on both peers, except for a client whose player the
##   host's synced meters say is dead;
## - the client's boss stem follows the boss bar its own copy of the boss shows, and takes the
##   danger stem's place.

const MANAGER_SCRIPT: Script = preload("res://scripts/autoload/audio_manager.gd")
const TILE: float = 16.0
const TIMEOUT_S: float = 5.0
const HOST_AT: Vector2 = Vector2(40.0, 56.0)
const CLIENT_AT: Vector2 = Vector2(40.0 + 40.0 * TILE, 56.0)
const DAY := DataEnums.DayPhase.DAY

var net: NetHarness
var host: CoopSession
var client: CoopSession
var client_id: int = 0
## The DangerMusic of each recorder, by the recorder's instance id.
var recorders: Dictionary[int, Node] = {}
# Freed before the sessions they read, newest first.
var listeners: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	recorders.clear()
	listeners.clear()


func after_each() -> void:
	listeners.reverse()
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	listeners.clear()
	recorders.clear()
	net.teardown()
	WeatherManager.stop()


func _setup(session: CoopSession) -> void:
	session.spawn_points = [HOST_AT, CLIENT_AT, HOST_AT + Vector2(0.0, 2.0 * TILE), CLIENT_AT + Vector2(0.0, 2.0 * TILE)] as Array[Vector2]


# The host and one client, each player on its own spot on both peers.
func _pair() -> bool:
	host = net.add_host(_setup)
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return false
	assert_true(await net.settle())
	net.silence_input()
	client_id = net.peer_id(client)
	host.body(CoopSession.HOST_ID).global_position = HOST_AT
	host.body(client_id).global_position = CLIENT_AT
	var placed := func() -> bool:
		return net.own_body(client).global_position.distance_to(CLIENT_AT) < 1.0 \
			and client.body(CoopSession.HOST_ID).global_position.distance_to(HOST_AT) < 1.0
	assert_true(await wait_until(placed, TIMEOUT_S), "both players stand where the host has them, on the client too")
	return true


# A DangerMusic on `session` for `peer`'s player, playing into a recorder of its own, by day.
func _music(session: CoopSession, peer: int) -> DangerMusic:
	var recorder: Node = MANAGER_SCRIPT.new()
	add_child(recorder)
	listeners.append(recorder)
	var music := DangerMusic.new()
	music.audio = recorder
	music.phase_source = func() -> DataEnums.DayPhase: return DAY
	add_child(music)
	listeners.append(music)
	music.bind(session, peer)
	recorders[music.get_instance_id()] = recorder
	return music


func _stem(music: DangerMusic, id: StringName) -> float:
	return recorders[music.get_instance_id()].music_target(id)


func _data(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


# The host's creature of `id` at `at`, in the state named `state_name`, and the client's copy of it
# once it has that state.
func _spawn(id: StringName, at: Vector2, state_name: StringName) -> Array[Creature]:
	var made: Creature = host.spawn_creature(_data(id), at)
	assert_not_null(made)
	if made == null:
		return []
	made.state_id = made.brain.names().find(state_name)
	assert_gt(made.state_id, -1, "%s has the state %s" % [id, state_name])
	var copied := func() -> bool:
		var theirs := client.entities.get_node_or_null(NodePath(made.name)) as Creature
		return theirs != null and theirs.state_id == made.state_id and theirs.global_position.distance_to(at) < 1.0
	assert_true(await wait_until(copied, TIMEOUT_S), "the client's copy has the host's state and place")
	var theirs := client.entities.get_node_or_null(NodePath(made.name)) as Creature
	if theirs == null:
		return []
	return [made, theirs]


func test_a_chase_beside_the_clients_player_starts_the_danger_on_the_client_only() -> void:
	if not await _pair():
		return
	var host_music := _music(host, CoopSession.HOST_ID)
	var client_music := _music(client, client_id)
	var hosts_view := _music(host, client_id)
	var tuning: DangerMusicTuning = client_music.tuning
	var pair := await _spawn(&"land_crab", CLIENT_AT + Vector2(2.0 * TILE, 0.0), &"CHASE")
	if pair.is_empty():
		return
	var heard := func() -> bool: return client_music.in_danger() and _stem(client_music, tuning.danger_id) == tuning.danger_level
	assert_true(await wait_until(heard, TIMEOUT_S), "the client hears the chase on its own player")
	assert_true(hosts_view.in_danger(), "the host's state, read for the client's player, says the same")
	assert_false(host_music.threat_now(), "the chase is 40 tiles from the host's player")
	assert_false(host_music.in_danger())
	assert_eq(_stem(host_music, tuning.danger_id), 0.0, "the host hears no danger stem")


func test_a_chase_beside_the_hosts_player_starts_the_danger_on_the_host_only() -> void:
	if not await _pair():
		return
	var host_music := _music(host, CoopSession.HOST_ID)
	var client_music := _music(client, client_id)
	var tuning: DangerMusicTuning = host_music.tuning
	var pair := await _spawn(&"land_crab", HOST_AT + Vector2(2.0 * TILE, 0.0), &"CHASE")
	if pair.is_empty():
		return
	var heard := func() -> bool: return host_music.in_danger() and _stem(host_music, tuning.danger_id) == tuning.danger_level
	assert_true(await wait_until(heard, TIMEOUT_S), "the host hears the chase on its own player")
	await wait_seconds(tuning.enter_after_s + 0.2)
	assert_false(client_music.threat_now(), "the client's copy of the chase is 40 tiles from its player")
	assert_false(client_music.in_danger())
	assert_eq(_stem(client_music, tuning.danger_id), 0.0, "the client hears no danger stem")


func test_a_raid_wave_reaches_both_peers_but_not_a_client_whose_player_is_dead() -> void:
	if not await _pair():
		return
	var host_music := _music(host, CoopSession.HOST_ID)
	var client_music := _music(client, client_id)
	var tuning: DangerMusicTuning = host_music.tuning
	var pair := await _spawn(&"raid_crab", (HOST_AT + CLIENT_AT) / 2.0 + Vector2(0.0, 20.0 * TILE), &"MARCH")
	if pair.is_empty():
		return
	var both := func() -> bool: return host_music.in_danger() and client_music.in_danger()
	assert_true(await wait_until(both, TIMEOUT_S), "a wave out of its nest is a threat anywhere on the island, on both peers")
	host.body(client_id).meters.dead = true
	var told := func() -> bool: return net.own_body(client).meters.dead
	assert_true(await wait_until(told, TIMEOUT_S), "the host's meters reach the client")
	assert_false(client_music.threat_now(), "a dead player hears no danger")
	assert_eq(client_music.patrol_raw(), 0.0)
	assert_true(host_music.threat_now(), "the host's living player still does")


func test_the_clients_boss_stem_follows_the_boss_bar_of_its_own_copy() -> void:
	if not await _pair():
		return
	# BossBar looks for the local player through the whole scene tree, which both branches share
	# here; only the client's own player takes input, so the bar measures from it. The host's bar
	# would find the same body, so only the client is checked.
	net.own_body(client).player_input.enabled = true
	var client_music := _music(client, client_id)
	var tuning: DangerMusicTuning = client_music.tuning
	assert_false(tuning.boss_id.is_empty(), "the tuning has a boss stem")
	var pair := await _spawn(&"el_tigre", CLIENT_AT + Vector2(4.0 * TILE, 0.0), &"CIRCLE")
	if pair.is_empty():
		return
	var tiger: Creature = pair[0]
	var theirs: Creature = pair[1]
	var bar := theirs.get_node_or_null(NodePath(String(BossBar.NODE_NAME))) as BossBar
	assert_not_null(bar, "the client's copy of the boss has its bar")
	var boss := func() -> bool: return client_music.boss_near() and _stem(client_music, tuning.boss_id) == tuning.boss_level
	assert_true(await wait_until(boss, TIMEOUT_S), "the boss stem plays while the bar shows")
	assert_true(bar.shown)
	assert_eq(_stem(client_music, tuning.danger_id), 0.0, "the boss stem takes the danger stem's place")
	assert_eq(_stem(client_music, tuning.patrol_id), 0.0)
	tiger.global_position = CLIENT_AT + Vector2((BossBar.NEAR_TILES + 6.0) * TILE, 0.0)
	var gone := func() -> bool: return not bar.shown and _stem(client_music, tuning.boss_id) == 0.0
	assert_true(await wait_until(gone, TIMEOUT_S), "the boss moves away on the host: the bar and the stem go on the client")
