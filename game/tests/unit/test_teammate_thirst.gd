extends GutTest
## la-travesia, ui-shell "Teammates show thirst": a teammate block stacks a thirst bar under the
## health bar inside its 22x10 bar cell, on the Sed ramp, from the thirst every peer already receives
## (player.tscn's synchronizer lists SurvivalMeters:thirst, so nothing new is sent); a dead teammate
## shows none. Solo has no teammate list at all (ui-shell "Solo has no rows"), so with exactly 1
## player, offline, there is nothing to show: the first test pins that.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const BLOCK_SCENE: PackedScene = preload("res://scenes/ui/teammate_block.tscn")
const PLAYER_SCENE_PATH: String = "res://scenes/player/player.tscn"
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0)]
const TIMEOUT_S: float = 5.0


func _block() -> TeammateBlock:
	var block := BLOCK_SCENE.instantiate() as TeammateBlock
	add_child_autofree(block)
	return block


func test_solo_has_no_teammate_list_and_so_no_thirst_bar() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.climate = WeatherManager.sky.climate
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	hud.refresh()
	assert_false(hud.teammates_panel.is_visible_in_tree())
	assert_eq(hud.teammate_blocks().size(), 0)
	WeatherManager.stop()
	NetManager.leave()


func test_thirst_is_already_replicated_to_every_peer() -> void:
	# The bar adds no sync: the player's synchronizer already carries thirst.
	var text: String = FileAccess.get_file_as_string(PLAYER_SCENE_PATH)
	assert_string_contains(text, "NodePath(\"SurvivalMeters:thirst\")")


func test_the_thirst_bar_sits_under_the_health_bar() -> void:
	var block := _block()
	block.show_teammate("Papo", 80.0, "", 0)
	block.show_thirst(35.0, true)
	await wait_process_frames(2)
	assert_true(block.thirst_box.is_visible_in_tree())
	assert_eq(block.thirst_bar.value, 35.0)
	assert_eq(block.thirst, 35.0)
	var cell: Rect2 = (block.get_node(^"Row/BarCell") as Control).get_global_rect()
	var health: Rect2 = (block.get_node(^"Row/BarCell/Outline") as Control).get_global_rect()
	var thirst: Rect2 = block.thirst_box.get_global_rect()
	assert_eq(health.size, Vector2(22.0, 6.0), "the health bar keeps its 22x6")
	assert_eq(thirst.size, Vector2(22.0, 4.0), "the thirst bar is thinner")
	assert_eq(thirst.position.x, health.position.x, "the same column")
	assert_eq(thirst.position.y, health.end.y - 1.0, "under it, sharing one line")
	assert_true(cell.encloses(health) and cell.encloses(thirst), "both inside the 22x10 cell")
	assert_eq(block.get_combined_minimum_size(), Vector2(128.0, 20.0), "the block keeps its 128x20")
	var fill := block.thirst_bar.get_theme_stylebox(&"fill") as StyleBoxTexture
	assert_not_null(fill)
	if fill != null:
		assert_eq(fill.texture.resource_path, "res://assets/art/ui/ramp_thirst.png", "the Sed ramp")


func test_a_sliver_of_thirst_never_reads_as_empty() -> void:
	var block := _block()
	block.show_teammate("Papo", 80.0, "", 0)
	await wait_process_frames(2)
	block.show_thirst(1.0, true)
	assert_gte(block.thirst_bar.value, 100.0 / block.thirst_bar.size.x, "at least one whole pixel")
	block.show_thirst(0.0, true)
	assert_eq(block.thirst_bar.value, 0.0, "empty is empty")


func test_a_dead_teammate_shows_no_thirst() -> void:
	var block := _block()
	block.show_teammate("Papo", 0.0, "Muerto", 0)
	block.show_thirst(40.0, false)
	assert_false(block.thirst_box.visible)
	assert_false(block.thirst_shown)
	assert_eq(block.summary(), "Papo 0 Muerto", "the row text is unchanged")


func test_a_client_reads_the_hosts_thirst_and_the_host_the_clients() -> void:
	# Co-op over ENet on localhost (NetHarness): each peer's block of the other fills from the thirst
	# the host replicates, with nothing added to the sync.
	var net := NetHarness.new(self)
	var named := func(player_name: String) -> Callable:
		return func(session: CoopSession) -> void:
			session.spawn_points = SPAWNS.duplicate()
			session.local_identity = PlayerIdentity.create()
			session.local_name = player_name
	var host := net.add_host(named.call("Yuni"))
	var client := await net.join(named.call("Papo"))
	assert_not_null(client)
	if client == null:
		net.teardown()
		return
	assert_true(await net.settle())
	net.silence_input()
	var papo_id: int = net.peer_id(client)
	var huds: Array[RunHud] = []
	for session: CoopSession in [host, client]:
		var hud := HUD_SCENE.instantiate() as RunHud
		add_child(hud)
		hud.bind(session, net.peer_id(session), false)
		huds.append(hud)
	host.body(papo_id).meters.thirst = 35.0
	host.body(CoopSession.HOST_ID).meters.thirst = 80.0
	var replicated := func() -> bool:
		return absf(client.body(papo_id).meters.thirst - 35.0) < 1.0 and absf(client.body(CoopSession.HOST_ID).meters.thirst - 80.0) < 1.0
	assert_true(await wait_until(replicated, TIMEOUT_S), "the client has both thirsts from the host")
	for hud: RunHud in huds:
		hud.refresh()
	var papo_on_host: TeammateBlock = huds[0].teammate_blocks()[0]
	var yuni_on_client: TeammateBlock = huds[1].teammate_blocks()[0]
	assert_true(papo_on_host.thirst_shown)
	assert_almost_eq(papo_on_host.thirst_bar.value, 35.0, 1.0, "Papo's thirst on the host")
	assert_true(yuni_on_client.thirst_shown)
	assert_almost_eq(yuni_on_client.thirst_bar.value, 80.0, 1.0, "Yuni's thirst on the client")
	for hud: RunHud in huds:
		hud.free()
	net.teardown()
