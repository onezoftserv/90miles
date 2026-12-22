extends GutTest
## el-farol-del-carguero with exactly 1 player, offline, through the game shell on a journey whose second
## stop is the shipwreck reef (island-generation "The freighter's lamp"): the ship's lamp stands in the
## captain's cabin and says it needs fuel; a jug poured in lights it and it cannot be put out; by day
## nobody sees it; at night it lights the cabin, the Miami fisherman sees it, and the Strait will have him.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const PLAN: HullPlanData = preload("res://resources/hull_carguero.tres")
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const FUEL: StringName = &"bidon"
const LAMP_FLAG: StringName = &"pescador_farol"
const RUN_SEED: int = 3
const LAND_S: float = 20.0

var settings_path: String = UserTmp.path("test_el_farol_del_carguero_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO_SOLO._carguero_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _aboard() -> PlayerBody:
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
	body.set_physics_process(false)
	return body


func test_the_lamp_has_its_spot_in_the_captains_cabin() -> void:
	var spot: Vector2i = PLAN.spot(&"farol")
	assert_eq(PLAN.room_at(spot), &"camarote")
	assert_ne(spot, PLAN.spot(&"cofre"), "not on the chest")
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	assert_eq(ContentValidator._check_hull(GameState.content, "chain", chain), PackedStringArray())
	var poi := GameState.content.get_entry(&"pois", HULL) as PoiData
	var kept: StringName = poi.generator.spot
	poi.generator.spot = &"no_existe"
	assert_eq(ContentValidator._check_hull(GameState.content, "chain", chain).size(), 1, "a spot the plan lacks is reported")
	poi.generator.spot = kept


func test_the_lone_player_lights_it_and_the_fisherman_sees_it_at_night() -> void:
	var body: PlayerBody = await _aboard()
	assert_not_null(body, "the lone player lands on the reef")
	if body == null:
		return
	var lamp := shell.session.get_node_or_null("Generator_%s" % HULL) as Generator
	assert_not_null(lamp)
	if lamp == null:
		return
	var cell: Vector2i = PLAN.origin_from(shell.island.built.poi_cells[HULL]) + PLAN.spot(&"farol")
	assert_eq(CreatureNav.cell_of(lamp.global_position), cell, "in the captain's cabin")
	assert_true(IslandLayout.WALKABLE.has(shell.island.built.terrain.terrain_at(cell)), "on a floor they can reach")
	body.global_position = lamp.global_position
	var words := HudText.load_default()
	assert_eq(InteractPrompt.head_text(lamp, body, "E", words, "es"), "[E] Falta combustible para el farol")
	lamp.use(body)
	assert_eq(lamp.state, Generator.State.OFF, "nothing without a jug")
	body.inventory.add(FUEL, 1)
	assert_eq(InteractPrompt.head_text(lamp, body, "E", words, "es"), "[E] Prender el farol del barco")
	assert_eq(lamp.hold_time_for(body), 6.0)
	lamp.use(body)
	assert_eq(lamp.state, Generator.State.RUNNING)
	assert_eq(body.inventory.count_id(FUEL), 0, "the jug poured in")
	assert_gt(lamp.fuel_s, 290.0, "a whole night")
	assert_string_contains(shell.hud.note_label.shown_text(), "Prendió el farol del barco")
	assert_false(lamp.usable_by(body), "it burns till its fuel is gone")
	lamp.advance(1.0)
	assert_false(shell.session.run_record.has_flag(LAMP_FLAG), "by day nobody sees it")
	LightKeeper.of(shell.session).phase_override = DataEnums.DayPhase.NIGHT
	assert_true(await wait_until(func() -> bool: return shell.session.run_record.has_flag(LAMP_FLAG), 3.0), "at night the fisherman sees it")
	assert_eq(shell.hud.note_label.shown_text(), words.flag_line(LAMP_FLAG, "es"))
	assert_true(EstrechoTuning.standard().met_by(shell.session.run_record), "the Strait will have him")
	assert_true(await wait_until(func() -> bool: return LightSpot.all(shell.session).any(func(spot: LightSpot) -> bool: return spot.source == LightSpot.Source.FIXED and spot.global_position == lamp.global_position), 3.0), "and the cabin has light")
	assert_eq(shell.session.peer_ids().size(), 1, "nobody else needed")
