extends GutTest
## que-cuadre over ENet on localhost (NetHarness): what two screens say of one thing agrees. A friend reads who the
## smugglers robbed; whoever Rodríguez caught ashore writes no page about the American deck; a sky that comes while
## somebody speaks does not change what is said next; and whoever joins late does not say again what a friend just said.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TIMEOUT_S: float = 6.0
const LANCHEROS: StringName = &"lancheros"
const US_SCENE: StringName = &"beat_captura_us"
const COMMON: StringName = MeterVoices.CONTENT_ID
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")

var net: NetHarness
var profiles: Array[String] = []
var with_creatures: bool = false


func before_each() -> void:
	NetManager.start_solo()
	net = NetHarness.new(self)
	with_creatures = false
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in profiles:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	profiles.clear()


func _named(player_name: String) -> Callable:
	return func(session: CoopSession) -> void: _on_the_sandbar(session, player_name)


func _on_the_sandbar(session: CoopSession, player_name: String) -> void:
	session.local_name = player_name
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = with_creatures
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	NpcKeeper.attach(travel)


# Yuni, who hosts, and Papo on the sandbar.
func _pair() -> Array[CoopSession]:
	var host := net.add_host(_named("Yuni"))
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	var pair: Array[CoopSession] = []
	if client != null:
		pair.assign([host, client])
	return pair


func test_a_friend_reads_who_was_robbed() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var hosts := NpcKeeper.of(pair[0]).smugglers
	var clients := NpcKeeper.of(pair[1]).smugglers
	var yuni := pair[0].body(CoopSession.HOST_ID)
	yuni.inventory.add(&"rope", 2)
	var guest: int = net.peer_id(pair[1])
	pair[0].body(guest).inventory.add(&"coco", 1)
	assert_true(await wait_until(func() -> bool: return pair[1].body(guest).inventory.count_id(&"coco") == 1, TIMEOUT_S), "Papo has something to share")
	var crew := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	add_child_autofree(crew)
	crew.global_position = yuni.global_position
	var book := hosts.book_of(LANCHEROS)
	book.marks[CoopSession.HOST_ID] = 0.1
	hosts._step_robbery(LANCHEROS, SmugglersData.of(LANCHEROS), book, crew, 1.0)
	assert_eq(yuni.inventory.count_id(&"rope"), 0, "Yuni's bag is empty")
	assert_true(await wait_until(func() -> bool: return not clients.last_notice.is_empty(), TIMEOUT_S))
	assert_eq(clients.last_notice, "La lancha sin luces dejó a Yuni sin na' en la jaba y se fue. Comparte lo tuyo.")
	assert_eq(hosts.last_notice, NpcKeeper.of(pair[0]).talk_of(LANCHEROS).form_text(SmugglersKeeper.LEFT_NOTICE, "es"), "Yuni knows, and reads that they are gone")


# A friend who died has nothing to share, and one out at sea cannot.
func test_the_robbery_asks_nothing_of_whoever_cannot_share() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var hosts := NpcKeeper.of(pair[0]).smugglers
	var guest: int = net.peer_id(pair[1])
	var robbed := PackedInt32Array([guest])
	hosts.leave(String(LANCHEROS), false, robbed)
	assert_string_ends_with(hosts.last_notice, "y se fue.", "with an empty bag too")
	pair[0].body(CoopSession.HOST_ID).inventory.add(&"coco", 1)
	hosts.leave(String(LANCHEROS), false, robbed)
	assert_string_ends_with(hosts.last_notice, "Comparte lo tuyo.")
	pair[0].body(CoopSession.HOST_ID).meters.set_block_signals(true)
	pair[0].body(CoopSession.HOST_ID).meters.dead = true
	pair[0].body(CoopSession.HOST_ID).meters.set_block_signals(false)
	hosts.leave(String(LANCHEROS), false, robbed)
	assert_string_starts_with(hosts.last_notice, "La lancha sin luces dejó a ")
	assert_string_ends_with(hosts.last_notice, "sin na' en la jaba y se fue.")
	pair[0].body(CoopSession.HOST_ID).meters.set_block_signals(true)
	pair[0].body(CoopSession.HOST_ID).meters.dead = false
	pair[0].body(CoopSession.HOST_ID).meters.set_block_signals(false)
	(pair[0].get_node(^"Routes") as IslandRoutes).departed[CoopSession.HOST_ID] = &"raft"
	hosts.leave(String(LANCHEROS), false, robbed)
	assert_eq(hosts.last_notice, "", "nor is it news out at sea")


func test_a_robbery_that_found_nothing_names_nobody() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var hosts := NpcKeeper.of(pair[0]).smugglers
	var clients := NpcKeeper.of(pair[1]).smugglers
	hosts._leave(LANCHEROS, false)
	assert_true(await wait_until(func() -> bool: return not clients.last_notice.is_empty(), TIMEOUT_S))
	assert_eq(clients.last_notice, hosts.last_notice)


# Yuni was rowed off by the guard; then the American cutter rams Papo, who was out alone.
func test_whoever_was_caught_ashore_writes_no_page_of_the_american_deck() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var papo: int = net.peer_id(pair[1])
	var books: Array[LibretaKeeper] = []
	for session: CoopSession in pair:
		profiles.append(UserTmp.path("test_que_cuadre_%d.cfg" % profiles.size()))
		books.append(LibretaKeeper.attach(session.get_node("Travel") as IslandTravel, profiles[-1]))
	var host := pair[0]
	var patrol: PatrolData = (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol
	var yuni := host.body(CoopSession.HOST_ID)
	CaptureRules.capture(yuni, yuni, patrol)
	CaptureScene.of(host).on_rowed_out([yuni] as Array[PlayerBody], yuni.position)
	assert_true(await wait_until(func() -> bool: return pair[1].body(CoopSession.HOST_ID).left_island, TIMEOUT_S), "Yuni is gone with Rodríguez")
	for session: CoopSession in pair:
		(session.get_node(^"Routes") as IslandRoutes).departed[papo] = &"raft"
	assert_true(CaptureScene.caught_at_sea(host, papo))
	assert_false(CaptureScene.caught_at_sea(host, CoopSession.HOST_ID))
	CaptureScene.of(host).play_next(US_SCENE, CaptureScene.Backdrop.AMERICAN_CUTTER)
	host.body(papo).set_captive(true, null, true)
	CaptureScene.of(host).on_rowed_out([host.body(papo)] as Array[PlayerBody], yuni.position)
	assert_true(await wait_until(func() -> bool: return CaptureScene.of(host).playing and CaptureScene.of(pair[1]).playing, TIMEOUT_S), "one scene for both")
	var said: Array[StringName] = []
	for line: Dictionary in CaptureScene.of(host)._lines:
		said.append((line["line"] as DialogueLineData).id if line.has("line") else StringName(line.get("id", "")))
	assert_has(said, &"us_out_grupo", "Rodríguez says where the other one is")
	for i: int in 40:
		if not CaptureScene.of(host).playing:
			break
		CaptureScene.of(host).skip()
	assert_true(await wait_until(func() -> bool: return not CaptureScene.of(pair[1]).playing, TIMEOUT_S))
	assert_string_contains(_page_of(books[1]), "libreta_captured_us_", "Papo was on her deck")
	assert_string_contains(_page_of(books[0]), "libreta_captured_")
	assert_false(_page_of(books[0]).contains("_us_"), "Yuni was not: %s" % _page_of(books[0]))


func _page_of(keeper: LibretaKeeper) -> String:
	for entry: Dictionary in keeper.book().entries:
		if entry.get("note", &"") == &"captured_1":
			return String(entry["id"])
	return ""


# A line may wait on the client for a bubble to end: the host has counted it, and its sky must not skip it. What whoever
# is silent has said is taken all the same.
func test_a_sky_that_comes_while_somebody_speaks_leaves_the_counts() -> void:
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	for session: CoopSession in pair:
		session.sky = WorldSky.from_catalog(GameState.content)
	var papo := client.body(net.peer_id(client))
	var said := func(session: CoopSession, slot: int) -> int: return VoiceTurns.times(session.world_state, slot, COMMON, COMMON, &"heat_50", GameState.content)
	for slot: int in [0, papo.look_slot]:
		VoiceTurns.turn(host.world_state, slot, COMMON, COMMON, &"heat_50", GameState.content)
	client.show_bubble(papo, "Ya voy.", null, 30.0)
	client.world_state[VoiceTurns.COUNTS_KEY] = PackedByteArray()
	host.send_sky()
	assert_true(await wait_until(func() -> bool: return said.call(client, 0) == 1, TIMEOUT_S), "Yuni's, who is silent")
	assert_eq(said.call(client, papo.look_slot), 0, "Papo is talking: his wait")
	(papo.get_node(NodePath(CoopSession.BUBBLE_NAME)) as Node).free()
	host.send_sky()
	assert_true(await wait_until(func() -> bool: return client.world_state[VoiceTurns.COUNTS_KEY] == host.world_state[VoiceTurns.COUNTS_KEY], TIMEOUT_S), "and the next sky levels them")


# Yuni has burnt three times alone; Papo joins, and both burn at once.
func test_whoever_joins_late_does_not_say_what_a_friend_just_said() -> void:
	var host := net.add_host(_named("Yuni"))
	assert_true(await net.settle())
	var key: StringName = &"sunstroke"
	var count: int = DeathLines.from_catalog(GameState.content, COMMON).count(key)
	for already: int in count:
		VoiceTurns.turn(host.world_state, 0, COMMON, COMMON, key, GameState.content)
		VoiceTurns.turn(host.world_state, 0, COMMON, COMMON, MeterVoices.STILL_HINT_KEY, GameState.content)
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var slot: int = host.body(net.peer_id(client)).look_slot
	assert_gte(VoiceTurns.times(host.world_state, slot, COMMON, COMMON, key, GameState.content), count, "Papo goes on from where Yuni is")
	assert_eq(VoiceTurns.times(host.world_state, slot, COMMON, COMMON, MeterVoices.STILL_HINT_KEY, GameState.content), 0, "but for the advice each gives twice a run")
	assert_eq(client.world_state.get(VoiceTurns.COUNTS_KEY), host.world_state[VoiceTurns.COUNTS_KEY], "on both screens")


# Three of them: Lele joins Yuni and Papo, who has had no sky since; and a screen that is open keeps Yuni's count.
func test_the_friends_who_were_here_count_the_newcomer_from_there_too() -> void:
	var host := net.add_host(_named("Yuni"))
	assert_true(await net.settle())
	host.sky = WorldSky.from_catalog(GameState.content)
	for i: int in 3:
		VoiceTurns.turn(host.world_state, 0, COMMON, COMMON, &"swim_first", GameState.content)
	var papo := await net.join(_named("Papo"))
	assert_not_null(papo)
	if papo == null:
		return
	papo.sky = WorldSky.from_catalog(GameState.content)
	await wait_seconds(0.5)
	assert_gt(host._resync_left_s, TIMEOUT_S, "the next sky is far")
	var lele := await net.join(_named("Lele"))
	assert_not_null(lele)
	if lele == null:
		return
	assert_true(await net.settle())
	var slot: int = host.body(net.peer_id(lele)).look_slot
	var said := func(session: CoopSession, of: int) -> int: return VoiceTurns.times(session.world_state, of, COMMON, COMMON, &"swim_first", GameState.content)
	assert_gte(said.call(host, slot), 3)
	assert_true(await wait_until(func() -> bool: return said.call(papo, slot) == said.call(host, slot), TIMEOUT_S), "Papo's screen as well")
	papo.yet_to_say = func(who: PlayerBody) -> bool: return who.look_slot == 0
	VoiceTurns.turn(host.world_state, 0, COMMON, COMMON, &"swim_first", GameState.content)
	VoiceTurns.turn(host.world_state, slot, COMMON, COMMON, &"swim_first", GameState.content)
	host.send_sky()
	assert_true(await wait_until(func() -> bool: return said.call(papo, slot) == said.call(host, slot), TIMEOUT_S))
	assert_eq(said.call(papo, 0), 3, "Yuni's fourth has yet to be shown there")


# With the raft ready by day and nothing else to do: one of them watches the sea and the other lights the fire.
func test_the_watch_and_the_decoy_are_told_to_one_each() -> void:
	with_creatures = true
	var pair := await _pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var papo: int = net.peer_id(pair[1])
	WeatherManager.sky.weather.rolls_enabled = false
	host.climate.time_of_day_s = 240.0
	(host.get_node(NodePath(Objective.RAFT_SITE_NAME)) as BuildSite).built = true
	assert_false(LaunchSight.boats_of(host).is_empty(), "the island has its patrol boat")
	assert_true(Objective.launch_waits(host), "by day they wait")
	var watchers: Array[int] = []
	var lighters: Array[int] = []
	var in_squall: Array[int] = []
	for peer: int in [CoopSession.HOST_ID, papo]:
		var notice := NOTICE_SCENE.instantiate() as HudNotice
		host.add_child(notice)
		var jobs := ShoreJobs.new()
		jobs.set_process(false)
		host.add_child(jobs)
		jobs.bind(host, peer, notice)
		if jobs._is_open(ShoreJobs.Job.LOOKOUT):
			watchers.append(peer)
		if jobs._is_open(ShoreJobs.Job.DECOY):
			lighters.append(peer)
		WeatherManager.sky.weather.start_weather(&"squall")
		if jobs._is_open(ShoreJobs.Job.LOOKOUT):
			in_squall.append(peer)
		WeatherManager.sky.weather.start_weather(&"calm")
		var friend: int = papo if peer == CoopSession.HOST_ID else CoopSession.HOST_ID
		host.body(friend).rest_state = PlayerBody.REST_WAIT
		assert_true(jobs._is_open(ShoreJobs.Job.LOOKOUT) and jobs._is_open(ShoreJobs.Job.DECOY), "with the other one lying down, both are theirs")
		host.body(friend).rest_state = 0
	WeatherManager.sky.weather.rolls_enabled = true
	assert_eq(watchers.size(), 1, "one watches")
	assert_eq(lighters.size(), 1, "one lights the fire")
	assert_ne(watchers, lighters)
	assert_eq(in_squall.size(), 0, "in a squall there is no boat to watch for")
