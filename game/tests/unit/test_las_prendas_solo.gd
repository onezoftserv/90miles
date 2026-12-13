extends GutTest
## las-prendas with exactly 1 player, offline, through the game shell: the lone player cuts cloth
## gloves from a rag at the sandbar's bench with the sandbar's knife, puts them on, and pulls an
## oyster without the cut; then, in the scorching calm at 14:00, the binoculars refuse the swim with
## the glare's line, and with sunglasses on the same press swims off.

const BENCH: NodePath = ^"HutWorkbench"
const SWIM: StringName = &"binoculars_swim"
const WORLD_ITEM_SCENE: PackedScene = preload("res://scenes/items/world_item.tscn")

var rig: PeopleRig = PeopleRig.new(self, "test_las_prendas_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _slot_of(body: PlayerBody, item_id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == item_id:
			return i
	return -1


func _pick_up(shell: GameShell, item_id: StringName) -> bool:
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion() or item.item_id != item_id:
			continue
		var body := shell.session.body(1)
		var before: int = body.inventory.count_id(item_id)
		body.global_position = item.global_position + Vector2(4.0, 0.0)
		item.interactable.use(body)
		return body.inventory.count_id(item_id) > before
	return false


func _look_out(shell: GameShell) -> void:
	var body := shell.session.body(1)
	ItemUser.use(body, _slot_of(body, &"binoculars"), 0)


func test_one_offline_player_and_no_one_else() -> void:
	var shell := rig.shell()
	assert_eq(shell.session.peer_ids().size(), 1)
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_solo_cuts_gloves_from_a_rag_and_pulls_an_oyster_clean() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	assert_true(_pick_up(shell, &"knife"), "the sandbar's knife")
	body.inventory.add(&"cloth", 1)
	var bench := shell.session.get_node(BENCH) as Workbench
	body.global_position = bench.global_position + Vector2(0.0, 10.0)
	assert_true(shell.session.craft_for(1, &"guantes", shell.session.get_path_to(bench)), "the bench makes gloves of a rag")
	body.crafter.advance((GameState.content.get_entry(&"recipes", &"guantes") as RecipeData).time_s + 0.1)
	assert_eq(body.inventory.count_id(&"gloves"), 1, "a pair of cloth gloves")
	assert_eq(body.inventory.count_id(&"cloth"), 0, "the rag went into them")
	assert_eq(body.inventory.count_id(&"knife"), 1, "the knife is the tool")
	assert_true(shell.session.use_for(1, _slot_of(body, &"gloves"), 0, 0), "Ponerse")
	assert_true(body.inventory.slots[_slot_of(body, &"gloves")].worn)
	var oyster := WORLD_ITEM_SCENE.instantiate() as WorldItem
	oyster.item_id = &"oysters"
	oyster.position = body.global_position
	shell.session.pickups.add_child(oyster)
	oyster._on_interacted(body)
	assert_eq(body.inventory.count_id(&"oysters"), 1, "the oyster comes off the rock")
	assert_false(body.meters.has_status(DataEnums.Status.BLEEDING), "and the gloved hand does not bleed")


func test_solo_the_calm_glare_needs_sunglasses_to_swim_off() -> void:
	var shell := rig.shell()
	var body := shell.session.body(1)
	var routes := shell.session.get_node("Routes") as IslandRoutes
	WeatherManager.sky.start_at(8.0 * DayClock.HOUR_S)
	WeatherManager.sky.weather.apply(&"calm", 100.0, &"", -1.0)
	assert_true(body.climate.midday, "14:00: the sun from 10 to 4")
	body.meters.energy = 100.0
	PeopleRig.hold(body, &"binoculars")
	_look_out(shell)
	assert_false(routes.has_left(1), "the glare: no cay in sight, no swim")
	assert_false(routes.is_discovered(SWIM), "nor found")
	assert_eq(shell.hud.notice.shown_text(), "Con esta resolana no se ve na'. Hacen falta espejuelos.", "and the lone player reads why")
	body.inventory.add(&"sunglasses", 1)
	assert_true(shell.session.use_for(1, _slot_of(body, &"sunglasses"), 0, 0), "the sunglasses go on")
	body.held_slot = _slot_of(body, &"binoculars")
	_look_out(shell)
	assert_true(routes.is_discovered(SWIM), "through dark lenses the next cay shows")
	assert_true(routes.has_left(1), "and the lone balsero swims off")
