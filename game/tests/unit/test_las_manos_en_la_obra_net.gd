extends GutTest
## las-manos-en-la-obra (coop-networking "A teammate's work is shown"; art-pass "What is made shows on the
## bench", "Fishing is seen", "What is won flies to the hands") for a host and a client over ENet on localhost
## (NetHarness): the host's craft at a bench shows on the client with the recipe's own thing, and the client's
## own craft, which only the host runs, shows on the client too; a teammate's cast is drawn on the client from
## the row the host already sends; and a gift flies from hand to hand on both.

const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const T := DataEnums.Terrain
const TIMEOUT_S: float = 6.0
const RECIPE: StringName = &"snare"

var net: NetHarness
# Freed before the sessions they read.
var views: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)
	views.clear()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	HandWork.roll = Callable()
	for view: Node in views:
		if is_instance_valid(view):
			view.free()
	views.clear()
	net.teardown()
	WeatherManager.stop()


# Every body stands on a beach with deep water from the ninth column on.
func _shore(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var terrain := GridTerrain.new()
	terrain.default_terrain = T.BEACH
	for x: int in range(9, 16):
		for y: int in range(-8, 12):
			terrain.set_cell(Vector2i(x, y), T.DEEP)
	session.terrain = terrain


func _look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


func _still(body: PlayerBody, held: bool = false) -> void:
	body.player_input.enabled = false
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, held)


# The same bench on both peers, `gap` from the host's copy of `peer`'s body.
func _benches(host: CoopSession, client: CoopSession, peer: int) -> void:
	for session: CoopSession in [host, client]:
		var bench := Workbench.new()
		bench.name = "Bench"
		session.add_child(bench)
		bench.global_position = host.body(peer).global_position + Vector2(0.0, -10.0)


func _give_inputs(body: PlayerBody) -> void:
	body.inventory.from_net([])
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"rope", 1)


func _fx(session: CoopSession) -> WorkFx:
	var recorder: Node = (load("res://scripts/autoload/audio_manager.gd") as Script).new()
	add_child(recorder)
	var fx := WorkFx.new()
	fx.audio = recorder
	add_child(fx)
	views.append(fx)
	views.append(recorder)
	fx.bind(session, net.peer_id(session))
	return fx


func test_the_client_sees_what_the_host_makes_at_the_bench() -> void:
	var host := net.add_host(_shore)
	var client := await net.join(_shore)
	assert_not_null(client)
	if client == null:
		return
	_benches(host, client, CoopSession.HOST_ID)
	var maker := host.body(CoopSession.HOST_ID)
	_still(maker)
	_still(net.own_body(client))
	_give_inputs(maker)
	var fx := _fx(client)
	var seen := client.body(CoopSession.HOST_ID)
	assert_false(_look(seen).hands.making.visible)
	assert_true(host.craft_for(CoopSession.HOST_ID, RECIPE, NodePath("Bench")), "the host's player starts")
	var making: MakingLook = _look(seen).hands.making
	assert_true(await wait_until(func() -> bool: return making.visible and making.rows > 1, TIMEOUT_S), "the client sees it fill")
	assert_eq(seen.work_shown.prompt_id, BodyTask.BENCH)
	assert_eq(seen.work_shown.recipe_id, RECIPE, "the row names what is made")
	assert_almost_eq(seen.work_shown.duration_s, maker.crafter.bench_time_s(), 0.001)
	assert_eq(making.texture, PlantLooks.shown_icon(GameState.content.get_entry(&"items", RECIPE) as ItemData, making), "its own picture")
	assert_eq(_look(seen).gesture.now, BodyGesture.WORK, "and the hands on it")
	assert_eq(seen.work_fraction(), -1.0, "with no ring: the host sees none over a client either")
	assert_true(await wait_until(func() -> bool: return fx.tick_count > 0, TIMEOUT_S), "the client's bench ticks")
	maker.crafter.cancel()
	assert_true(await wait_until(func() -> bool: return not making.visible, TIMEOUT_S), "and is clear when the host stops")
	assert_eq(_look(net.own_body(client)).hands.making.visible, false, "never on the client's own")


func test_a_client_sees_its_own_craft_and_the_thing_made_come_to_its_hands() -> void:
	var host := net.add_host(_shore)
	var client := await net.join(_shore)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	_benches(host, client, id)
	_still(host.body(CoopSession.HOST_ID))
	_still(net.own_body(client))
	_give_inputs(host.body(id))
	client.craft(RECIPE, NodePath("Bench"))
	var making: MakingLook = _look(net.own_body(client)).hands.making
	assert_true(await wait_until(func() -> bool: return making.visible, TIMEOUT_S), "the client sees its own work, which the host runs")
	assert_false(net.own_body(client).crafter.is_crafting(), "and runs none of it")
	assert_true(await wait_until(func() -> bool: return _look(host.body(id)).hands.making.visible, TIMEOUT_S), "so does the host")
	# The last of it.
	host.body(id).crafter.advance(host.body(id).crafter.bench_time_s())
	assert_eq(host.body(id).inventory.count_id(RECIPE), 1)
	var flies := func() -> bool: return client.get_children().any(func(child: Node) -> bool: return child is TakeFly)
	assert_true(await wait_until(flies, TIMEOUT_S), "and it flies to the client's hands on the client")


func test_the_client_sees_who_works_a_build_itself_included() -> void:
	var host := net.add_host(_shore)
	var client := await net.join(_shore)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var own_id: int = net.peer_id(client)
	_still(host.body(CoopSession.HOST_ID))
	_still(net.own_body(client))
	for id: int in [CoopSession.HOST_ID, own_id]:
		var builder := host.body(id)
		var site := builder.crafter.place_site(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, builder.position + Vector2(0.0, -10.0), host.entities)
		site.put_in({&"driftwood": 9})
		assert_true(builder.crafter.start_work(site))
		assert_true(WorkShown.craft_to_net(builder.crafter).is_empty(), "nobody works at what waits for its tinder")
		site.tags_deposited[DataEnums.ItemTag.TINDER] = 1
		var who: String = "the client itself" if id == own_id else "the host's player"
		assert_true(builder.crafter.start_work(site), who)
		var drawn := client.body(id)
		var works := func() -> bool: return _look(drawn).gesture.now == BodyGesture.WORK
		assert_true(await wait_until(works, TIMEOUT_S), "%s is seen at work on the client" % who)
		assert_true(builder.crafter.is_at_site(), "while the host has them at it")
		assert_false(drawn.crafter.is_crafting(), "which runs none of it")
		assert_eq(drawn.work_shown.prompt_id, BodyTask.SITE)
		assert_eq(drawn.work_shown.at, site.global_position, "at the build")
		assert_eq(drawn.work_fraction(), -1.0, "with no ring")
		assert_false(_look(drawn).hands.making.visible, "and nothing on a bench")
		builder.crafter.cancel()
		var stopped := func() -> bool: return _look(drawn).gesture.now != BodyGesture.WORK
		assert_true(await wait_until(stopped, TIMEOUT_S), "and seen to stop")
		site.queue_free()


func test_the_client_sees_the_hosts_line_in_the_water() -> void:
	var host := net.add_host(_shore)
	var client := await net.join(_shore)
	assert_not_null(client)
	if client == null:
		return
	var angler := host.body(CoopSession.HOST_ID)
	_still(angler)
	_still(net.own_body(client))
	angler.global_position = Vector2(136.0, 72.0)
	angler.inventory.from_net([])
	angler.inventory.add(&"fishing_line", 1)
	angler.held_slot = 0
	var seen := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return seen.global_position.distance_to(angler.global_position) < 1.0, TIMEOUT_S))
	_still(angler, true)
	var fishing: FishingLook = _look(seen).hands.fishing
	assert_true(await wait_until(func() -> bool: return fishing.kind == FishingLook.Kind.LINE and fishing.out(), TIMEOUT_S), "the client sees the float on the water")
	assert_eq(fishing.water, _look(angler).hands.fishing.water, "where the host drew it")
	_still(angler)
	assert_true(await wait_until(func() -> bool: return fishing.kind == FishingLook.Kind.NONE, TIMEOUT_S), "and the line come in")


## la-pita-en-lo-hondo: whoever has just come out of the deep is still seen over it when their line goes out, a
## moment ahead of where they are drawn. The client's game stopped for good there.
func test_the_client_sees_the_line_of_one_who_has_just_come_out_of_the_deep() -> void:
	var host := net.add_host(_shore)
	var client := await net.join(_shore)
	assert_not_null(client)
	if client == null:
		return
	var angler := host.body(CoopSession.HOST_ID)
	_still(angler)
	_still(net.own_body(client))
	angler.global_position = Vector2(152.0, 72.0)
	angler.inventory.from_net([])
	angler.inventory.add(&"fishing_line", 1)
	angler.held_slot = 0
	var seen := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return seen.global_position.distance_to(angler.global_position) < 1.0, TIMEOUT_S))
	assert_eq(client.terrain.terrain_at(seen.cell()), T.DEEP, "swimming")
	angler.global_position = Vector2(136.0, 72.0)
	await wait_physics_frames(1)
	_still(angler, true)
	var fishing: FishingLook = _look(seen).hands.fishing
	assert_true(await wait_until(func() -> bool: return fishing.kind == FishingLook.Kind.LINE and fishing.out(), TIMEOUT_S), "the client sees the float on the water")
	assert_eq(fishing.water, _look(angler).hands.fishing.water, "where the host drew it")
	assert_eq(client.terrain.terrain_at(Vector2i((fishing.water / 16.0).floor())), T.DEEP, "deep water")


func test_the_client_sees_the_jug_the_host_dips() -> void:
	var host := net.add_host(_shore)
	var client := await net.join(_shore)
	assert_not_null(client)
	if client == null:
		return
	var dipper := host.body(CoopSession.HOST_ID)
	_still(dipper)
	_still(net.own_body(client))
	for session: CoopSession in [host, client]:
		for y: int in range(-8, 12):
			(session.terrain as GridTerrain).set_cell(Vector2i(8, y), T.SHALLOWS)
	dipper.global_position = Vector2(136.0, 72.0)
	dipper.inventory.from_net([])
	dipper.inventory.add(&"plastic_jug", 1)
	dipper.held_slot = 0
	var seen := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return seen.global_position.distance_to(dipper.global_position) < 1.0 and seen.inventory.count_id(&"plastic_jug") == 1, TIMEOUT_S))
	assert_null(ToolVerbs.held_item(seen), "the client is not told what the hand holds")
	_still(dipper, true)
	var fishing: FishingLook = _look(seen).hands.fishing
	assert_true(await wait_until(func() -> bool: return fishing.kind == FishingLook.Kind.SCOOP, TIMEOUT_S), "the client sees the dip")
	assert_eq(fishing._icon, (GameState.content.get_entry(&"items", &"plastic_jug") as ItemData).sprite, "with the jug in it")


func test_a_gift_flies_from_hand_to_hand_on_both() -> void:
	var host := net.add_host(_shore)
	var client := await net.join(_shore)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	var id: int = net.peer_id(client)
	var seen: Dictionary[CoopSession, TakeFly] = {}
	for session: CoopSession in [host, client]:
		session.child_entered_tree.connect(func(child: Node) -> void:
			if child is TakeFly:
				seen[session] = child as TakeFly)
	host.show_handed.rpc(CoopSession.HOST_ID, id, "coco")
	assert_true(await wait_until(func() -> bool: return seen.size() == 2, TIMEOUT_S), "both draw it")
	assert_eq(_look(client.body(id)).gesture.now, BodyGesture.TAKE, "and hands reach for it")
