extends GutTest
## loot-fling, creatures-ai "Struck": what a killed creature drops lands a short way round its body,
## one piece apart from the next, and every peer draws it flying there in a short arc. Drawing only:
## it can be taken from the first frame. Exactly 1 player, offline.

var settings_path: String = UserTmp.path("test_loot_fling_settings.cfg")
var reef: FoodReef


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func test_pieces_land_apart_and_close() -> void:
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := Creature.SCENE.instantiate() as Creature
	crab.data = data
	crab.name = &"Creature7"
	var spots: Array[Vector2] = []
	for piece: int in 4:
		var offset: Vector2 = crab.loot_offset(piece)
		assert_almost_eq(offset.length(), Creature.LOOT_THROW_PX, 0.01, "thrown the same short way")
		assert_lt(offset.length(), 16.0, "under a tile")
		for other: Vector2 in spots:
			assert_gt(offset.distance_to(other), 4.0, "pieces land apart")
		spots.append(offset)
	crab.free()


func test_a_thrown_item_flies_then_lies_still() -> void:
	var item := (load("res://scenes/items/world_item.tscn") as PackedScene).instantiate() as WorldItem
	item.item_id = &"crab_raw"
	item.position = Vector2(100, 100)
	item.fly_from = Vector2(90, 100)
	add_child_autofree(item)
	assert_almost_eq(item.fly_left_s, WorldItem.FLY_S, 0.001, "it starts in the air")
	assert_eq(item.look.position, Vector2(-10, 0), "drawn where it was thrown from")
	assert_true(item.interactable.enabled, "it can be taken at once")
	item.step(WorldItem.FLY_S / 2.0)
	assert_lt(item.look.position.y, -WorldItem.FLY_HOP_PX + 0.5, "at the top of its arc halfway")
	item.step(WorldItem.FLY_S)
	assert_eq(item.look.position, Vector2.ZERO, "it lies where it lies")


func test_a_far_throw_is_not_drawn() -> void:
	var item := (load("res://scenes/items/world_item.tscn") as PackedScene).instantiate() as WorldItem
	item.item_id = &"crab_raw"
	item.position = Vector2(100, 100)
	item.fly_from = Vector2(500, 100)
	add_child_autofree(item)
	assert_eq(item.fly_left_s, 0.0)


func test_one_player_kills_a_crab_and_its_meat_flies_out() -> void:
	await reef.land(self, settings_path)
	var session := reef.session
	reef.stand_on(reef.built().landing_cells()[0])
	reef.in_hand(&"knife")
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var at: Vector2 = session.to_local(reef.body.global_position) + Vector2(14, 0)
	var crab := session.spawn_creature(data, at)
	crab.set_physics_process(false)
	assert_eq(session.attack_for(1), Pelea.Outcome.KILLED)
	await wait_process_frames(1)
	var meat: Array[WorldItem] = reef.pickups(&"crab_raw")
	assert_eq(meat.size(), 1)
	assert_eq(meat[0].fly_from, at, "thrown from the body")
	assert_almost_eq(meat[0].position.distance_to(at), Creature.LOOT_THROW_PX, 0.01, "lands a short way out")
