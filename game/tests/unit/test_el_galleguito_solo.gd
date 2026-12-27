extends GutTest
## el-galleguito with exactly 1 player, offline, through the game shell (creatures-ai "Final gull",
## "The final gull's lines"): on a journey whose second and last stop is the final bar, the tide's last
## step sends the lone player out on the last crossing, and the shipped galleguito rides it. It lands on
## the player's head, pays them +10 Ánimo and sets the run flag, and the HUD's watch puts the rider line
## over them; on their head it drops on them at 40 s and takes its toll at the first sure roll, each
## said over them, with no teammate to answer; with the gull feather nothing is taken and no theft is
## said. The player rides tied down the whole way, shoos every fin and keeps the raft whole (as hands
## at the leaks would), so nothing puts them in the water, where a gull hovers and takes nothing: the
## tests are about the gull, not the sea.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MILLAS_SOLO: GDScript = preload("res://tests/unit/test_las_noventa_millas_solo.gd")
const GULL: StringName = &"galleguito"
const FLAG: StringName = &"galleguito_a_bordo"
const FEATHER: StringName = &"pluma_galleguito"
const RIDER_ES: String = "Una gaviota se me sentó en la cabeza como si tuviera visa."
const THEFT_ES: String = "¡Oye, que eso era mío! ...Bueno. Peaje es peaje."
const DROPPING_ES: String = "¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte."
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const STEP_S: float = 0.1

var settings_path: String = UserTmp.path("test_el_galleguito_solo_settings.cfg")
var shell: GameShell
var crossing: Crossing
var gull: Creature
var watch: PerchWatch


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Habla.soft = false
	Journey.use(MILLAS_SOLO.final_journey())
	shell = null
	crossing = null
	gull = null
	watch = null


func after_each() -> void:
	get_tree().paused = false
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	Habla.soft = false
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the final bar with 3 coconuts (and the feather when `feather`), its raft beached;
# the tide's last step sends the lone player out. Fills `shell`, `crossing` (its clock stopped: the
# test runs it), `gull` (the shipped one, stopped too; every die taking when `sure_theft`) and
# `watch` (the HUD's, stepped by the test). False when any of them is missing.
func _out_on_the_last_crossing(feather: bool = false, sure_theft: bool = false) -> bool:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return MILLAS_SOLO.on_the_bar(shell), LAND_S)
	if not MILLAS_SOLO.on_the_bar(shell):
		return false
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	body.inventory.add(&"coco", 3)
	if feather:
		body.inventory.add(FEATHER, 1)
	shell.island.beach_raft(100.0)
	var keeper: TideKeeper = MILLAS_SOLO.tide_of(shell)
	body.global_position = IslandLayout.cell_center(MILLAS_SOLO.ring_cell(keeper, 1))
	keeper.advance_bar(360.0 - keeper.bar_clock_s)
	await wait_until(func() -> bool: return Crossing.ridden_by(shell.session, 1) != null, 5.0)
	crossing = Crossing.ridden_by(shell.session, 1)
	if crossing == null:
		return false
	crossing.set_physics_process(false)
	var riders := crossing.get_node_or_null(NodePath(CrossingCreatures.NODE_NAME)) as CrossingCreatures
	if riders != null:
		for creature: Creature in riders.creatures():
			creature.set_physics_process(false)
			if creature.data.id == GULL:
				gull = creature
	if gull == null:
		return false
	if sure_theft:
		var sure := gull.data.duplicate() as CreatureData
		sure.steal_chance = 1.0
		gull.data = sure
	watch = shell.hud.perch_watch
	watch.set_process(false)
	body.meters.morale = 50.0
	return true


# `seconds` of the crossing, the gull and the watch, the lone player tied down, shooing every fin,
# the raft kept whole. A bubble over the player goes after each step when `clear_bubbles` (as its
# time running out would; nothing runs the tree's frames here).
func _ride(seconds: float, clear_bubbles: bool = true) -> void:
	for i: int in roundi(seconds / STEP_S):
		if crossing.finished:
			return
		if crossing.rider_state(1) == Crossing.Rider.ABOARD:
			crossing.tie(1)
		crossing.integrity.repair(crossing.integrity.maximum)
		for index: int in crossing.fins:
			crossing.shoo_shark(index)
		CrossingRig.run(crossing, STEP_S)
		if is_instance_valid(gull):
			gull.advance(STEP_S)
		watch.step(STEP_S)
		if clear_bubbles:
			_clear_bubble()


# The bubble over the lone player, or null.
func _bubble() -> SpeechBubble:
	return crossing.body_of(1).get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble


func _clear_bubble() -> void:
	var bubble := _bubble()
	if bubble != null:
		bubble.get_parent().remove_child(bubble)
		bubble.free()


# Rides until the gull sits on the lone player (at most 30 s), bubbles cleared until then; the morale
# the player had just before it landed.
func _until_it_lands() -> float:
	var before: float = crossing.body_of(1).meters.morale
	var waited: float = 0.0
	while gull.perch_peer == 0 and waited < 30.0 and not crossing.finished:
		_clear_bubble()
		before = crossing.body_of(1).meters.morale
		_ride(STEP_S, false)
		waited += STEP_S
	return before


func test_the_last_crossing_carries_the_gull_to_the_lone_players_head() -> void:
	assert_true(await _out_on_the_last_crossing(), "out on the last crossing with the gull aboard")
	if gull == null:
		return
	var body := crossing.body_of(1)
	assert_false(shell.session.run_record.has_flag(FLAG), "no flag while it circles")
	var before: float = _until_it_lands()
	assert_eq(gull.perch_peer, 1, "it lands on the lone player")
	assert_almost_eq(body.meters.morale - before, 10.0, 0.5, "+10 Ánimo as it lands")
	assert_true(shell.session.run_record.has_flag(FLAG), "the run flag the endings read")
	assert_eq(watch.said, [&"galleguito_rider"] as Array[StringName], "the HUD's watch says the rider line")
	assert_eq(watch.said_by, [1] as Array[int])
	assert_eq(_bubble().text if _bubble() != null else "", RIDER_ES, "over the lone player's head")
	_clear_bubble()
	_ride(5.0)
	assert_eq(watch.said.size(), 1, "nobody else aboard to answer it")


func test_on_the_lone_players_head_it_drops_on_them_then_takes_its_toll() -> void:
	assert_true(await _out_on_the_last_crossing(false, true), "out on the last crossing with the gull aboard")
	if gull == null:
		return
	var body := crossing.body_of(1)
	_until_it_lands()
	_clear_bubble()
	var food: int = body.inventory.count_tag(DataEnums.ItemTag.FOOD)
	_ride(39.8)
	assert_false(watch.said.has(&"galleguito_dropping"), "not before 40 s on the head")
	_ride(0.4)
	assert_false(crossing.finished, "still at sea")
	assert_eq(crossing.rider_state(1), Crossing.Rider.TIED, "tied down on the deck")
	assert_eq(gull.perch_peer, 1, "still on the head")
	assert_eq(watch.said.back() if not watch.said.is_empty() else &"", &"galleguito_dropping", "the dropping at 40 s")
	assert_eq(watch.last_line, DROPPING_ES)
	_ride(20.0)
	assert_false(crossing.finished, "still at sea at the first roll")
	assert_eq(gull.perch_peer, 1, "still on the head")
	assert_eq(gull.theft_serial, 1, "the first sure roll takes")
	assert_eq(gull.theft_peer, 1)
	assert_eq(body.inventory.count_tag(DataEnums.ItemTag.FOOD), food - 1, "one food item gone")
	assert_eq(watch.said.back() if not watch.said.is_empty() else &"", &"galleguito_theft", "the robbed player says it")
	assert_eq(watch.last_line, THEFT_ES)
	assert_eq(watch.said_by, [1, 1, 1] as Array[int], "every line the lone player's")


func test_the_feather_spares_the_lone_player() -> void:
	assert_true(await _out_on_the_last_crossing(true, true), "out on the last crossing with the gull aboard")
	if gull == null:
		return
	var body := crossing.body_of(1)
	_until_it_lands()
	assert_eq(gull.perch_peer, 1, "it still rides the feather holder's head")
	var food: int = body.inventory.count_tag(DataEnums.ItemTag.FOOD)
	_ride(62.0)
	assert_false(crossing.finished, "still at sea past the first roll")
	assert_eq(gull.perch_peer, 1, "still on the head")
	assert_eq(body.inventory.count_tag(DataEnums.ItemTag.FOOD), food, "a sure roll took nothing")
	assert_eq(gull.theft_serial, 0)
	assert_false(watch.said.has(&"galleguito_theft"), "and no theft is said")
