extends GutTest
## el-milordo with exactly 1 player, offline (no hosting, no port, no second peer), through the game
## shell (balsero-lore "The milordo"): on a journey whose second stop is the shipwreck reef, the lone
## player lands there and picks up the galley's sugar by the freighter's hull. With only a seawater cup
## in the bag the sugar has nothing to do; with a rain cup its Batir use stirs the cup into a milordo,
## with no bench. Drunk, the milordo gives +20 thirst and +3 Ánimo; a second one the same day gives
## the thirst and no more Ánimo.

const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const SUGAR: StringName = &"azucar"
const MILORDO: StringName = &"milordo"
const RAIN_CUP: StringName = &"rain_cup"
const SEAWATER_CUP: StringName = &"seawater_cup"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const LOW: float = 40.0

var settings_path: String = UserTmp.path("test_el_milordo_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(_carguero_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The sandbar, the shipwreck reef, then a reef: a line, so one crossing reaches the wreck.
static func _carguero_journey() -> JourneyData:
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	return journey


# A solo shell on the shipwreck reef, its creatures off. Null when the travel did not land there.
func _on_the_wreck() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	shell.session.body(1).player_input.enabled = false
	return shell


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func test_solo_picks_up_the_galley_sugar_and_stirs_a_milordo() -> void:
	var shell: GameShell = await _on_the_wreck()
	assert_not_null(shell, "the lone player lands on the shipwreck reef")
	if shell == null or not shell.island.built.poi_cells.has(HULL):
		return
	var body := shell.session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var hull: Vector2i = shell.island.built.poi_cells[HULL]
	var picked: int = 0
	for node: Node in shell.session.pickups.get_children():
		var find := node as WorldItem
		if find == null or find.item_id != SUGAR or find.is_queued_for_deletion():
			continue
		var cell := Vector2i((find.global_position / IslandLayout.TILE).floor())
		assert_eq(PLAN.room_on(cell, hull), &"cocina", "the sugar lies in the galley")
		picked += find.count
		body.global_position = find.global_position
		find.interactable.interacted.emit(body)
	await wait_process_frames(1)
	assert_between(picked, 1, 2, "the galley lays 1 to 2 sugars")
	assert_eq(body.inventory.count_id(SUGAR), picked, "picked up alone")
	var slot: int = _slot_of(body, SUGAR)
	if slot < 0:
		return
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "no cup, nothing to stir it into")
	body.inventory.add(SEAWATER_CUP, 1)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "seawater makes no milordo")
	body.inventory.add(RAIN_CUP, 2)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK, "a rain cup in the bag")
	assert_true(shell.session.use_for(1, slot, 0, 0), "stirred, anywhere, with no bench")
	assert_eq(body.inventory.count_id(MILORDO), 1, "a milordo")
	assert_eq(body.inventory.count_id(RAIN_CUP), 1, "one rain cup went into it")
	assert_eq(body.inventory.count_id(SEAWATER_CUP), 1, "the seawater cup stays")
	assert_eq(body.inventory.count_id(SUGAR), picked - 1, "and one sugar")


func test_solo_the_milordo_quenches_and_cheers_once_a_day() -> void:
	var shell: GameShell = await _on_the_wreck()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(MILORDO, 2)
	body.meters.thirst = LOW
	body.meters.morale = LOW
	var slot: int = _slot_of(body, MILORDO)
	assert_true(shell.session.use_for(1, slot, 0, 0), "drunk")
	assert_almost_eq(body.meters.thirst, LOW + 20.0 * body.meters.thirst_boost_factor, 0.5, "+20 thirst")
	assert_almost_eq(body.meters.morale, LOW + 3.0, 0.5, "+3 Ánimo")
	assert_eq(body.inventory.count_id(MILORDO), 1, "one cup drunk")
	var thirst_after: float = body.meters.thirst
	var morale_after: float = body.meters.morale
	slot = _slot_of(body, MILORDO)
	assert_true(shell.session.use_for(1, slot, 0, 0), "a second the same day")
	assert_gt(body.meters.thirst, thirst_after + 15.0, "the thirst again")
	assert_almost_eq(body.meters.morale, morale_after, 0.5, "no more Ánimo today")
	assert_eq(body.inventory.count_id(MILORDO), 0)
