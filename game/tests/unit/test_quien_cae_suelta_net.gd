extends GutTest
## quien-cae-suelta (crafting-inventory "What a bench placed lands on every peer") over ENet on localhost (NetHarness): a
## client that saw a rain catcher being built sees it land in its dust, as the host does, though the spawner brings it a
## moment after the site is done; and one who joins after sees it stand there. And (art-pass "Companions work beside
## you") on both screens Papo stays at a mend while whoever began it holds something else beside it.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const BENCH_NAME: StringName = &"HutWorkbench"
const BENCH_CELL: Vector2i = Vector2i(6, 6)
const AT_BENCH: Vector2 = Vector2(0.0, 10.0)
const CATCHER: StringName = &"rain_catcher"
const PAPO: StringName = &"papo"
const TIMEOUT_S: float = 5.0

var net: NetHarness


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var bench := Workbench.new()
	bench.name = BENCH_NAME
	bench.position = IslandLayout.cell_center(BENCH_CELL)
	session.add_child(bench)


func _site_in(session: CoopSession) -> BuildSite:
	for node: Node in session.entities.get_children():
		if node is BuildSite and not node.is_queued_for_deletion():
			return node as BuildSite
	return null


func _catcher_in(session: CoopSession) -> RainCatcher:
	for node: Node in session.entities.get_children():
		if node is RainCatcher and not node.is_queued_for_deletion():
			return node as RainCatcher
	return null


func test_a_client_sees_what_a_bench_placed_land_in_its_dust() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var landed: Dictionary[String, bool] = {}
	var bounced := func(puff: BuildPuff) -> void:
		var who: String = String(puff.get_parent().get_parent().get_parent().name)
		landed[who] = landed.get(who, false) or is_instance_valid(puff.look) and puff.look.scale != Vector2.ONE
	var puffs: Array[BuildPuff] = []
	var seen := func(node: Node) -> void:
		if node is BuildPuff:
			puffs.append(node as BuildPuff)
	get_tree().node_added.connect(seen)
	var builder := host.body(CoopSession.HOST_ID)
	var bench := host.get_node(NodePath(BENCH_NAME)) as Workbench
	builder.global_position = bench.global_position + AT_BENCH
	assert_true(host.craft_for(CoopSession.HOST_ID, CATCHER, host.get_path_to(bench)))
	assert_true(await wait_until(func() -> bool: return _site_in(client) != null, TIMEOUT_S))
	var site := _site_in(host)
	site.put_in(site.recipe.inputs)
	site.work(0.4)
	assert_true(await wait_until(func() -> bool: return _site_in(client).progress() > 0.3, TIMEOUT_S))
	site.work(1.0)
	for i: int in 240:
		await wait_process_frames(1)
		for puff: Variant in puffs:
			if is_instance_valid(puff):
				bounced.call(puff)
		if landed.get("Client1", false):
			break
	get_tree().node_added.disconnect(seen)
	assert_eq(puffs.size(), 2, "one a peer")
	assert_true(landed.get("Host", false), "the host's lands")
	assert_true(landed.get("Client1", false), "and the client's")
	await wait_seconds(BuildPuff.LIFE_S + 0.2)
	assert_eq((_catcher_in(client).get_node(^"Look") as Node2D).scale, Vector2.ONE, "and stands as it is")
	var late := await net.join(_setup)
	assert_not_null(late)
	if late != null:
		assert_true(await wait_until(func() -> bool: return _catcher_in(late) != null, TIMEOUT_S))
		assert_eq(late.entities.get_children().filter(func(node: Node) -> bool: return node is BuildPuff).size(), 0, "one who joins sees no dust")


# A mend at the same place and path on every peer, and Papo beside it.
func _mend(session: CoopSession) -> BuildSite:
	var site := (load("res://scenes/structures/build_site.tscn") as PackedScene).instantiate() as BuildSite
	site.name = "Mend"
	site.recipe = GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData
	site.synced = true
	site.position = Vector2(64.0, 64.0)
	session.add_child(site)
	session.add_child(CompanionBody.make(PAPO, "Papo", Vector2(84.0, 64.0), GameState.content))
	return site


func test_papo_stays_at_a_mend_on_every_screen_while_whoever_began_it_holds_something_else() -> void:
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return
	var site := _mend(host)
	_mend(client)
	assert_true(await net.settle())
	net.silence_input()
	var builder := host.body(CoopSession.HOST_ID)
	var mirror := client.body(CoopSession.HOST_ID)
	builder.global_position = site.global_position + Vector2(0.0, 8.0)
	host.body(net.peer_id(client)).global_position = site.global_position + Vector2(200.0, 0.0)
	site.put_in(site.recipe.inputs)
	assert_true(await wait_until(func() -> bool: return (client.get_node(^"Mend") as BuildSite).inputs_complete(), TIMEOUT_S))
	assert_true(builder.crafter.start_work(site))
	var hands: Dictionary[CoopSession, HelpingHand] = {host: HelpingHand.new(), client: HelpingHand.new()}
	var helped := func() -> bool:
		for session: CoopSession in hands:
			hands[session].step(get_process_delta_time(), session.get_node(^"Papo") as CompanionBody)
		return hands.values().all(func(hand: HelpingHand) -> bool: return hand.at != HelpingHand.NOWHERE)
	assert_true(await wait_until(helped, TIMEOUT_S), "he is at it on both screens")
	var fire := Interactable.new()
	fire.prompt_id = &"dismantle"
	fire.hold_time_s = 1.5
	host.add_child(fire)
	fire.global_position = builder.global_position
	# The press is for the other thing, which is nearer.
	site.interactable.enabled = false
	builder.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var other := func() -> bool: return bool(helped.call()) and mirror.work_shown.active() and mirror.work_shown.prompt_id != BodyTask.SITE
	assert_true(await wait_until(other, TIMEOUT_S), "their hands go to the other thing, on the guest's screen too")
	var frames: int = 0
	while mirror.work_shown.active() and mirror.work_shown.prompt_id != BodyTask.SITE and mirror.work_shown.fraction() < 0.8:
		await wait_process_frames(1)
		assert_true(bool(helped.call()), "and he stays")
		frames += 1
	assert_gt(frames, 10)
	assert_false(site.built, "it goes on meanwhile")
