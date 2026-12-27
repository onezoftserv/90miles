extends GutTest
## letra-fresca in co-op, over ENet on localhost (NetHarness), each peer with its own HUD and profile: two players
## before the same board read different words and nothing is sent; the host hands each reader the page of a found
## text they have not read; and a landing the coast guard makes is in both libretas.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const TIMEOUT_S: float = 6.0
const DIARY: StringName = &"diario_periodo_especial"
const PROFILE: String = "test_letra_fresca_net_%d.cfg"

var net: NetHarness
# Freed before the sessions they read.
var huds: Array[Node] = []
var made: int = 0


func before_each() -> void:
	_forget()
	made = 0
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	# The second peer's player has read the first page and the plain board in an earlier run.
	var text := GameState.content.get_entry(&"items", DIARY) as TextData
	var known := Perfil.load_from(UserTmp.path(PROFILE % 1))
	known.keep_heard(["letrero_primero_1", String(Lectura.page_key(DIARY, text.entries[0].id))])
	known.save()


func after_each() -> void:
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()
	WeatherManager.stop()
	_forget()


func _forget() -> void:
	for n: int in 2:
		for end: String in SafeConfig.ALL_ENDS:
			var path: String = UserTmp.path(PROFILE % n) + end
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)
	Lectura.attach(travel)
	LibretaKeeper.attach(travel, UserTmp.path(PROFILE % made))
	made += 1


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	Lectura.of(session).sign_note = hud.sign_note
	LibretaKeeper.of(session).open(hud)
	RecuerdosKeeper.of(session).bring(session.body(net.peer_id(session)))
	return hud


func _pair() -> Array[CoopSession]:
	var host := net.add_host(_setup)
	host.world_state["run_seed"] = 7
	var client := await net.join(_setup)
	if client == null or not await net.settle():
		return []
	net.silence_input()
	_hud(host)
	_hud(client)
	return [host, client] as Array[CoopSession]


func _board(session: CoopSession) -> IslandSign:
	var plain: String = (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).signs[0].text_es
	for child: Node in session.get_children():
		if child is IslandSign and (child as IslandSign).line_es == plain:
			return child as IslandSign
	return null


func test_each_player_reads_what_they_have_not() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined")
	if pair.size() != 2:
		return
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var board: IslandSignData = (GameState.content.get_entry(&"islands", &"sandbar") as IslandLayoutData).signs[0]
	# The board: each peer on its own.
	var said: Array[String] = []
	for session: CoopSession in pair:
		var at: IslandSign = _board(session)
		session.body(net.peer_id(session)).global_position = at.global_position
		var note: SignNote = Lectura.of(session).sign_note
		note.open(at)
		said.append(note.text_shown())
		note.close()
	assert_eq(said, [board.text_es, board.more_texts[0]] as Array[String], "the host's player new to it, the client's not")
	# The page: the host hands it, by what each reader's profile brought.
	var text := GameState.content.get_entry(&"items", DIARY) as TextData
	var reader: PlayerBody = host.body(net.peer_id(client))
	assert_true(await wait_until(func() -> bool: return not reader.heard_before.is_empty(), TIMEOUT_S), "what the client's player read came along")
	assert_eq(Lectura.of(host).read(host.body(CoopSession.HOST_ID), text)[0], text.entries[0])
	assert_eq(Lectura.of(host).read(reader, text)[0], text.entries[1], "whoever read the first page gets the second")
	assert_true(await wait_until(func() -> bool: return Lectura.of(client).is_reading(), TIMEOUT_S), "on the client's own card")
	assert_true(RecuerdosKeeper.of(client).heard().has(String(Lectura.page_key(DIARY, text.entries[1].id))), "and their profile will keep it")


func test_let_go_by_the_guard_is_in_both_libretas() -> void:
	var pair: Array[CoopSession] = await _pair()
	assert_eq(pair.size(), 2, "the client joined")
	if pair.size() != 2:
		return
	assert_true(await wait_until(func() -> bool: return LibretaKeeper.of(pair[1])._taken_up, TIMEOUT_S), "the guest is in the run")
	IslandTravel.of(pair[0]).release()
	for session: CoopSession in pair:
		var keeper := LibretaKeeper.of(session)
		assert_true(await wait_until(func() -> bool: return keeper.travel.history.current_index() == 2, TIMEOUT_S), "set down on island 2")
		assert_true(keeper.book().has_note(Libreta.LET_GO), "it is written")
		assert_true(keeper.book().has_entry(2), "beside the cay's own line")
