extends GutTest
## el-cofre-del-capitan with exactly 1 player, offline, through the game shell on a journey whose second
## stop is the shipwreck reef (island-generation "The captain's chest"; crafting-inventory "The solar
## charger in the sun"): the chest is drawn shut in the cabin; the lone player's press opens its panel
## with three rows, none dimmed; a drawer picked puts its thing in the player's hands, the chest shows that
## drawer out and closes for the run, and an ask for another gives nothing; with full hands the thing lies
## at their feet; from across the cabin wall nothing is taken. The charger plays by day under a clear sky,
## once a day, and says it wants the sun otherwise.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const PIECE: StringName = &"cofre_del_capitan"
const SITE: NodePath = ^"SetPiece_cofre_del_capitan"
const CHARGER: StringName = &"cargador_solar"
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_el_cofre_del_capitan_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO_SOLO._carguero_journey())
	SetPieceSites.pin(PIECE, true)


func after_each() -> void:
	SetPieceSites.hold_off()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The lone player on the reef, in front of the chest; null when the reef was not reached.
func _at_the_chest() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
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
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	var site := _site()
	if site != null:
		body.global_position = site.global_position + Vector2(0.0, IslandLayout.TILE)
	return body


func _site() -> SetPieceSite:
	return shell.session.get_node_or_null(SITE) as SetPieceSite


func _frame_shown() -> int:
	var look := _site().look as SetPieceProp
	return look.frame if look != null else -1


func test_solo_a_drawer_is_taken_and_the_other_two_lock() -> void:
	var body: PlayerBody = await _at_the_chest()
	assert_not_null(body, "the lone player lands on the reef")
	if body == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var site := _site()
	assert_not_null(site, "the chest stands")
	if site == null:
		return
	assert_eq(PLAN.room_on(site.cell, shell.island.built.poi_cells[HULL]), &"camarote", "in the cabin")
	assert_eq(_frame_shown(), 0, "shut")
	assert_eq(site.prompt_target(body, "es"), "el cofre del capitán")
	var panel := shell.hud.get_node_or_null(^"SetPiecePanel") as SetPiecePanel
	assert_not_null(panel)
	assert_true(panel.show_for(site), "a press opens the panel")
	assert_eq(panel.choice_count(), 3, "three drawers")
	for index: int in 3:
		assert_false(panel.is_dimmed(index), "a lone player opens any of them")
	var before: int = body.inventory.count_id(&"net")
	assert_true(panel.choose(1), "the second drawer")
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(&"net"), before + 1, "the net is in their hands")
	assert_false(site.is_open(), "the chest closed")
	assert_eq(_frame_shown(), 2, "with its second drawer out")
	assert_true(shell.session.run_record.has_flag(SetPieceSites.flag_of(PIECE, &"atarraya")))
	assert_false(site.decide(CoopSession.HOST_ID, &"prismaticos"), "the other two are locked")
	assert_eq(body.inventory.count_id(&"binoculars"), 0)
	assert_false(panel.show_for(site), "and there is no panel any more")


func test_solo_with_no_room_it_lies_at_their_feet() -> void:
	var body: PlayerBody = await _at_the_chest()
	if body == null:
		fail_test("not on the reef")
		return
	for i: int in body.inventory.slots.size():
		body.inventory.slots[i].item_id = &"driftwood"
		body.inventory.slots[i].count = 99
	assert_true(_site().decide(CoopSession.HOST_ID, &"prismaticos"))
	await wait_process_frames(2)
	assert_eq(body.inventory.count_id(&"binoculars"), 0)
	var lying: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == &"binoculars" and item.global_position.distance_to(body.global_position) <= 2.0 * IslandLayout.TILE:
			lying += item.count
	assert_eq(lying, 1, "the binoculars lie beside them")


func test_solo_nothing_is_taken_from_out_in_the_passage() -> void:
	var body: PlayerBody = await _at_the_chest()
	if body == null:
		fail_test("not on the reef")
		return
	body.global_position = _site().global_position + Vector2(0.0, 4.0 * IslandLayout.TILE)
	assert_false(_site().decide(CoopSession.HOST_ID, &"prismaticos"), "out of reach")
	assert_true(_site().is_open())


func test_solo_the_charger_plays_by_day_under_a_clear_sky_once_a_day() -> void:
	var body: PlayerBody = await _at_the_chest()
	if body == null:
		fail_test("not on the reef")
		return
	assert_true(_site().decide(CoopSession.HOST_ID, &"cargador"))
	assert_eq(_frame_shown(), 3)
	var slot: int = -1
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == CHARGER:
			slot = i
	assert_gte(slot, 0, "the charger is carried")
	if slot < 0:
		return
	body.meters.morale = 50.0
	var words: String = HudText.load_default().refusal(&"need_sun", "es")
	assert_false(words.is_empty())
	body.climate.phase = DataEnums.DayPhase.NIGHT
	body.climate.weather_id = &"brisa"
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "not at night")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), words)
	body.climate.phase = DataEnums.DayPhase.DAY
	body.climate.weather_id = &"squall"
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "nor under a squall")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), words)
	body.climate.weather_id = &"brisa"
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.OK, "by day, clear")
	assert_true(ItemUser.use(body, slot, 0))
	assert_eq(body.meters.morale, 56.0, "a couple of songs")
	assert_eq(body.inventory.count_id(CHARGER), 1, "it is not spent")
	ItemUser.use(body, slot, 0)
	assert_eq(body.meters.morale, 56.0, "once a day")
