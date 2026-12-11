extends GutTest
## cocos-al-viento (island-generation "Coconuts in the wind"), with exactly 1 player, offline, on
## the real sandbar through the game shell: in a squall's gusts a palm near the player drops a
## coconut; a shadow shows where for `warn_s` first; the coconut is taken from the palm and laid as
## a pick-up by the host; on the first islands nobody is knocked, later a player under it loses a
## little health, never below the floor; still air, a bare palm and a far player drop nothing.
## The keeper is stepped by hand, so the times are exact.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_cocos_al_viento_settings.cfg")
var tuning: CocoDropTuning = CocoDropTuning.standard()
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var keeper: CocoDrops


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	WeatherManager.stop()
	session = shell.session
	body = session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	keeper = session.get_node_or_null(NodePath(CocoDrops.NAME)) as CocoDrops
	if keeper != null:
		keeper.set_physics_process(false)
		keeper.rng.seed = 7
		keeper.seeded = true
		keeper.gust_override = 0


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _step(seconds: float) -> void:
	var left: float = seconds
	while left > 0.0001:
		keeper.step(STEP_S)
		left -= STEP_S


func _cocos_on_the_ground() -> int:
	var count: int = 0
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == tuning.item_id and not item.is_queued_for_deletion():
			count += item.count
	return count


func _coconuts_up() -> int:
	var count: int = 0
	for palm: Palm in keeper.palms:
		count += palm.coconuts
	return count


# The first palm that holds a coconut and has dry ground beside it.
func _a_palm() -> int:
	for index: int in keeper.palms.size():
		if keeper.palms[index].coconuts > 0 and not keeper.landing_cells(index).is_empty():
			return index
	return -1


# The player stands near palm `index`, and every other palm is bare, so it is the one that drops.
func _stand_by(index: int) -> void:
	body.position = IslandLayout.cell_center(keeper.palm_cells[index] + Vector2i(0, 3))
	for other: int in keeper.palms.size():
		if other != index:
			keeper.palms[other].coconuts = 0


func test_the_numbers_are_data() -> void:
	assert_not_null(tuning, "coco_drops.tres loads")
	assert_not_null(GameState.content.get_entry(&"items", tuning.item_id), "the item exists")
	assert_true(WeatherManager.sky.weather.knows(tuning.weather_id), "the weather exists")
	assert_between(tuning.warn_s, 1.0, 2.5, "a second or two of warning")
	assert_eq(tuning.knock_from_island, 3, "no knock on the first two islands")
	assert_false(tuning.knocks_on(1))
	assert_false(tuning.knocks_on(2))
	assert_true(tuning.knocks_on(3))
	assert_eq(tuning.knock_for(100.0), tuning.knock_health)
	assert_eq(tuning.knock_for(tuning.knock_floor), 0.0, "never below the floor")
	assert_eq(tuning.knock_for(tuning.knock_floor + 1.0), 1.0)
	assert_lt(tuning.shadow_radius(tuning.warn_s), tuning.shadow_radius(0.0), "the shadow grows")
	assert_eq(tuning.shadow_radius(0.0), tuning.shadow_radius_px)


func test_the_island_has_its_keeper_and_it_lays_nothing_when_made() -> void:
	assert_not_null(keeper, "the sandbar has a CocoDrops keeper in the session")
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	assert_gt(keeper.palms.size(), 0, "with the island's palms")
	assert_eq(keeper.falling().size(), 0)
	assert_eq(keeper.journey_index, 1)


func test_still_air_drops_nothing() -> void:
	var index: int = _a_palm()
	_stand_by(index)
	var before: int = _cocos_on_the_ground()
	_step(120.0)
	assert_eq(keeper.falling().size(), 0)
	assert_eq(_cocos_on_the_ground(), before)
	assert_eq(keeper.dropped, 0)


func test_the_gusts_follow_the_sky_from_the_warning_to_the_end() -> void:
	keeper.gust_override = -1
	assert_false(keeper.gusting(), "calm")
	WeatherManager.sky.weather.warn_weather(tuning.weather_id)
	assert_true(keeper.gusting(), "from the warning")
	WeatherManager.sky.weather.start_weather(tuning.weather_id)
	assert_true(keeper.gusting(), "while it falls")
	WeatherManager.sky.weather.start_weather(&"calm")
	assert_false(keeper.gusting(), "and no longer")


func test_solo_a_shadow_warns_then_a_coconut_lies_there_and_nobody_is_knocked_on_island_1() -> void:
	var index: int = _a_palm()
	assert_gte(index, 0, "a palm with a coconut")
	_stand_by(index)
	var up: int = _coconuts_up()
	var ground: int = _cocos_on_the_ground()
	watch_signals(keeper)
	assert_eq(keeper.shake(), index, "the only palm near the player")
	assert_signal_emitted(keeper, "drop_warned")
	var falling: Array[Array] = keeper.falling()
	assert_eq(falling.size(), 1, "one coconut in the air")
	var at: Vector2 = falling[0][1]
	assert_true(keeper.landing_cells(index).has(Vector2i((at / 16.0).floor())), "it will land on dry ground beside the palm")
	assert_eq(_coconuts_up(), up, "still on the palm while the shadow shows")
	assert_eq(_cocos_on_the_ground(), ground)
	assert_eq(keeper.shake(), -1, "one at a time from a palm")
	# The player stands right under it.
	body.position = at
	var health: float = body.meters.health
	_step(tuning.warn_s - 0.3)
	assert_eq(keeper.falling().size(), 1, "the shadow is still there")
	_step(0.5)
	assert_eq(keeper.falling().size(), 0, "it landed")
	assert_eq(_coconuts_up(), up - 1, "taken from the palm")
	assert_eq(_cocos_on_the_ground(), ground + tuning.item_count, "and laid as a pick-up")
	assert_eq(body.meters.health, health, "island 1: no knock")
	assert_signal_emitted(keeper, "drop_landed")
	assert_eq(keeper.sent_count, 0, "solo: nothing is sent")
	# It is an ordinary pick-up: the player takes it.
	for node: Node in session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == tuning.item_id and item.position.distance_to(at) < 1.0:
			item.interactable.interacted.emit(body)
	assert_gte(body.inventory.count_id(tuning.item_id), 1, "free water in hand")


func test_from_island_3_it_knocks_who_stands_under_it_but_never_below_the_floor() -> void:
	keeper.journey_index = 3
	var index: int = _a_palm()
	_stand_by(index)
	assert_eq(keeper.shake(), index)
	var at: Vector2 = keeper.falling()[0][1]
	body.position = at
	body.meters.health = 50.0
	_step(tuning.warn_s + 0.2)
	assert_almost_eq(body.meters.health, 50.0 - tuning.knock_health, 0.001, "a small knock")
	assert_false(body.meters.downed or body.meters.last_stand or body.meters.dead)
	# Stepping aside is free.
	keeper.palms[index].coconuts = maxi(keeper.palms[index].coconuts, 1)
	assert_eq(keeper.shake(), index)
	at = keeper.falling()[0][1]
	body.position = at + Vector2(32.0, 0.0)
	var health: float = body.meters.health
	_step(tuning.warn_s + 0.2)
	assert_eq(body.meters.health, health, "out from under it: nothing")
	# At the floor a knock takes nothing.
	keeper.palms[index].coconuts = maxi(keeper.palms[index].coconuts, 1)
	assert_eq(keeper.shake(), index)
	body.position = keeper.falling()[0][1]
	body.meters.health = tuning.knock_floor
	_step(tuning.warn_s + 0.2)
	assert_eq(body.meters.health, tuning.knock_floor, "never below the floor")
	assert_false(body.meters.last_stand or body.meters.dead)


func test_a_bare_palm_a_far_player_and_a_climbed_palm_drop_nothing() -> void:
	var index: int = _a_palm()
	_stand_by(index)
	body.position += Vector2((tuning.near_tiles + 30.0) * 16.0, 0.0)
	var near_other: bool = false
	for other: int in keeper.palm_cells.size():
		near_other = near_other or IslandLayout.cell_center(keeper.palm_cells[other]).distance_to(body.position) <= tuning.near_tiles * 16.0
	if not near_other:
		assert_eq(keeper.shake(), -1, "nobody near: the wind drops nothing")
	_stand_by(index)
	var kept: Array[int] = []
	for palm: Palm in keeper.palms:
		kept.append(palm.coconuts)
		palm.coconuts = 0
	assert_eq(keeper.shake(), -1, "bare palms drop nothing")
	keeper.palms[index].coconuts = 1
	assert_eq(keeper.shake(), index)
	keeper.palms[index].coconuts = 0
	var ground: int = _cocos_on_the_ground()
	_step(tuning.warn_s + 0.2)
	assert_eq(_cocos_on_the_ground(), ground, "climbed bare while it fell: nothing lands")
	for i: int in kept.size():
		keeper.palms[i].coconuts = kept[i]


func test_a_squall_shakes_down_at_most_its_share() -> void:
	var index: int = _a_palm()
	_stand_by(index)
	keeper.palms[index].coconuts = 9
	var ground: int = _cocos_on_the_ground()
	keeper.gust_override = 1
	_step(tuning.first_max_s + tuning.warn_s + 0.5)
	assert_eq(_cocos_on_the_ground(), ground + tuning.item_count, "the first one within the first gusts")
	_step(600.0)
	assert_eq(keeper.dropped, tuning.max_per_squall, "no more than the squall's share")
	assert_eq(_cocos_on_the_ground(), ground + tuning.max_per_squall * tuning.item_count)
	keeper.gust_override = 0
	_step(5.0)
	keeper.gust_override = 1
	_step(tuning.first_max_s + tuning.warn_s + 0.5)
	assert_eq(keeper.dropped, 1, "the next squall counts again")
