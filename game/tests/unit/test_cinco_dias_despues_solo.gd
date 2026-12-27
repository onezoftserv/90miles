extends GutTest
## cinco-dias-despues, with exactly 1 player, offline: what a second whole reading of the texts found no longer true.
##
## - whoever is sent out of the sun is sent to the shade that their island has: a roof, the mangroves, the beached
##   car, a pit they dug; where there is none nobody is sent looking for a roof
## - no hammerhead rides along with whoever leaves with the dolphins; one does beside a raft
## - "it's saved up to here" is not said in a window whose run is in no file

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const FADE_SCENE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")
const SHELL: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const N := RestKeeper.Note
const S := RestKeeper.State
const Shade := TerrainQuery.Shade
const HERE: Vector2i = Vector2i(4, 4)
const FAR_OFF: Vector2i = Vector2i(30, 30)
const NOON_S: float = 200.0
const REST_KEYS: Array[StringName] = [&"rest_hint_roof", &"rest_hint_wait_shade", &"rest_no_shade", &"rest_wait_sun", &"rest_party_shade"]

var _path: String = UserTmp.path("test_cinco_dias_despues.cfg")
var _now_s: float = 1000.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_now_s = 1000.0
	_forget()


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	get_tree().paused = false
	_forget()
	RunSave.enabled = false


func _forget() -> void:
	RunSave.new(Perfil.path_beside(_path)).forget()
	for base: String in [_path, Perfil.path_beside(_path)]:
		for end: String in SafeConfig.ALL_ENDS:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(base + end))


# --- where the shade is -------------------------------------------------------------------------------

# One worn-out player at noon, on foot in the sun of `ground`, with nobody else to wait for.
func _at_noon_on(ground: GridTerrain) -> RestKeeper:
	var holder := Node.new()
	add_child_autofree(holder)
	holder.add_child(FADE_SCENE.instantiate())
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.climate = ClimateState.new()
	holder.add_child(session)
	session.start()
	await wait_process_frames(2)
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	body.meters.energy = 15.0
	body.global_position = session.to_global(IslandLayout.cell_center(HERE))
	var keeper := RestKeeper.new()
	keeper.name = RestKeeper.NODE_NAME
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.threat_source = func() -> bool: return false
	session.add_child(keeper)
	keeper.set_physics_process(false)
	keeper.setup(session, [] as Array[Vector2i])
	session.climate.phase = DataEnums.DayPhase.DAY
	session.climate.time_of_day_s = NOON_S
	session.climate.midday = true
	return keeper


func test_a_roof_is_still_a_roof() -> void:
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(FAR_OFF, Vector2i.ONE))
	ground.set_cell(FAR_OFF + Vector2i.DOWN, DataEnums.Terrain.MANGROVE)
	assert_eq(ground.shade_kind(), Shade.ROOF, "the roof first, wherever there is one")
	var keeper := await _at_noon_on(ground)
	assert_eq(keeper.hint_text(), "Pa' una siesta, [R] bajo techo")
	assert_eq(keeper.note_text(N.NO_SHADE), "Al sol no hay siesta: busca un techo.")
	assert_eq(keeper.note_text(N.WAIT_SUN), "Al sol te achicharras esperando: busca un techo.")


func test_among_the_mangroves_it_is_the_mangroves() -> void:
	var ground := GridTerrain.new()
	ground.set_cell(HERE, DataEnums.Terrain.BEACH)
	ground.set_cell(FAR_OFF, DataEnums.Terrain.MANGROVE)
	assert_eq(ground.shade_kind(), Shade.ROOTS)
	var keeper := await _at_noon_on(ground)
	assert_eq(keeper.hint_text(), "Pa' una siesta, [R] entre los mangles")
	assert_eq(keeper.note_text(N.NO_SHADE), "Al sol no hay siesta: métete entre los mangles.")
	assert_eq(keeper.note_text(N.WAIT_SUN), "Al sol te achicharras esperando: métete entre los mangles.")
	var body := keeper._session.body(1)
	body.global_position = keeper._session.to_global(IslandLayout.cell_center(FAR_OFF))
	assert_eq(keeper.refusal_for(body), N.NONE, "and there the siesta is taken")


func test_with_no_shade_nobody_is_sent_to_a_roof() -> void:
	var ground := GridTerrain.new()
	ground.set_cell(HERE, DataEnums.Terrain.BEACH)
	assert_eq(ground.shade_kind(), Shade.NONE)
	var keeper := await _at_noon_on(ground)
	assert_eq(keeper.hint_text(), "", "nothing to send them to")
	assert_eq(keeper.note_text(N.NO_SHADE), "Al sol no hay siesta, y aquí no hay ni un techo.")
	assert_eq(keeper.note_text(N.WAIT_SUN), "Al sol te achicharras esperando, y aquí no hay ni un techo.")
	# They dig one.
	ground.shade_by_structure(FAR_OFF, true)
	assert_eq(ground.shade_kind(), Shade.PIT)
	assert_eq(keeper.hint_text(), "Pa' una siesta, [R] en el hueco")
	assert_eq(keeper.note_text(N.NO_SHADE), "Al sol no hay siesta: métete en el hueco.")
	# The sea takes the pit, and gives it back at low tide.
	ground.set_cell(FAR_OFF, DataEnums.Terrain.SHALLOWS)
	assert_eq(ground.shade_kind(), Shade.NONE, "nobody sleeps in the water")
	assert_eq(keeper.hint_text(), "")
	assert_eq(keeper.note_text(N.NO_SHADE), "Al sol no hay siesta, y aquí no hay ni un techo.")
	ground.set_cell(FAR_OFF, DataEnums.Terrain.BEACH)
	assert_eq(keeper.hint_text(), "Pa' una siesta, [R] en el hueco")
	# The sand fills it.
	ground.shade_by_structure(FAR_OFF, false)
	assert_eq(keeper.hint_text(), "")


func test_the_beached_car_is_shade_and_no_roof() -> void:
	var ground := GridTerrain.new()
	ground.set_shaded(Rect2i(FAR_OFF, Vector2i.ONE))
	ground.open_shade[FAR_OFF] = true
	assert_eq(ground.shade_kind(), Shade.CAR)
	var keeper := await _at_noon_on(ground)
	assert_eq(keeper.hint_text(), "Pa' una siesta, [R] junto al almendrón")
	assert_eq(keeper.note_text(N.NO_SHADE), "Al sol no hay siesta: métete a la sombra del almendrón.")
	ground.set_shaded(Rect2i(FAR_OFF + Vector2i(5, 0), Vector2i.ONE))
	assert_eq(ground.shade_kind(), Shade.ROOF, "a hut beside it is a roof")


## The bus stop dressed on rock leaves its cells out of `shaded`, and the hideout's tarp hangs among the roots.
func test_a_roof_on_bare_rock_is_a_roof() -> void:
	var ground := GridTerrain.new()
	ground.set_cell(FAR_OFF, DataEnums.Terrain.ROCK)
	ground.indoors[FAR_OFF] = true
	assert_eq(ground.shade_kind(), Shade.ROOF)
	ground.set_cell(FAR_OFF, DataEnums.Terrain.MANGROVE)
	assert_eq(ground.shade_kind(), Shade.ROOTS)


func test_every_line_of_the_shade_is_there_in_both_languages() -> void:
	var words := HudText.load_default()
	for key: StringName in REST_KEYS:
		for kind: int in RestKeeper.SHADE_SUFFIXES:
			var there := StringName(key + RestKeeper.SHADE_SUFFIXES[kind])
			var hint: bool = not key in [&"rest_no_shade", &"rest_wait_sun"]
			assert_eq(words.lines.has(there), not (hint and kind == Shade.NONE), "%s: with no shade there is nowhere to send them" % there)
			if not words.lines.has(there):
				continue
			for locale: String in ["es", "en"]:
				assert_eq(words.line(there, locale).count("%"), words.line(key, locale).count("%"), "%s in %s takes the same words" % [there, locale])


## The ground of the game itself, dressed as a run dresses it. The blue hole and the yachts have no roof of their own,
## and on some runs the bus stop, the bad-weather hut or the club's shed stands there.
func test_the_islands_of_the_game() -> void:
	assert_eq(_ground_of(&"sandbar", 1, 1).shade_kind(), Shade.ROOF, "the hut")
	assert_eq(_ground_of(&"final_sandbar", 6, 1).shade_kind(), Shade.NONE, "the last bar")
	assert_eq(_ground_of(&"reef_traps", 4, 1).shade_kind(), Shade.ROOF, "the cave")
	assert_eq(_ground_of(&"mangrove_maze", 4, 1).shade_kind(), Shade.ROOTS, "roots, and maybe a tarp hung among them")
	var bare: int = 0
	for run_seed: int in range(1, 7):
		for place: Array in [[&"reef_traps", 3, &"hoyo"], [&"wreck_freighter", 5, &"yates"]]:
			var ground := _ground_of(place[0], place[1], run_seed, place[2])
			assert_eq(ground.shade_kind() == Shade.NONE, not ground.has_shade(), "%s seed %d: no shade is said where there is none" % [place[2], run_seed])
			bare += 1 if ground.shade_kind() == Shade.NONE else 0
	assert_gt(bare, 0, "on some runs there is none")


func _ground_of(place_id: StringName, index: int, run_seed: int, variant_id: StringName = &"") -> GridTerrain:
	ChainVariants.unpin_all()
	ChainVariants.pin(place_id, variant_id)
	return IslandLayout.build(IslandSource.resolve(place_id, index, run_seed)["layout"] as IslandLayoutData).terrain


# --- the dolphins ----------------------------------------------------------------------------------------

func _sure(id: StringName) -> CreatureData:
	var data := (GameState.content.get_entry(&"creatures", id) as CreatureData).duplicate() as CreatureData
	var rules: Array[CreatureSpawnRuleData] = []
	for rule: CreatureSpawnRuleData in data.spawn_rules:
		var sure := rule.duplicate() as CreatureSpawnRuleData
		sure.chance = 1.0
		rules.append(sure)
	data.spawn_rules = rules
	return data


func _riding_along(route_id: StringName) -> Array[StringName]:
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 10.0)
	WeatherManager.sky.weather.apply(&"calm", 600.0, &"", -1.0)
	var session := CrossingRig.make_session(self, 1)
	session.creature_catalog = GameState.content
	var crossing := CrossingRig.launch_on(session, route_id, [1] as Array[int], 100.0, 60.0)
	assert_eq(crossing.route.id, route_id)
	var riders := CrossingCreatures.attach(crossing, DataEnums.ChainFamily.COAST, DataEnums.DistanceBand.FAR, [_sure(&"cornuda"), _sure(&"cachalote")] as Array[CreatureData])
	var ids: Array[StringName] = []
	for creature: Creature in riders.creatures():
		ids.append(creature.data.id)
	return ids


func test_no_shark_rides_along_with_the_dolphins() -> void:
	var beside_raft := _riding_along(&"raft")
	assert_has(beside_raft, &"cornuda", "beside a raft it does")
	assert_has(beside_raft, &"cachalote")


func test_whoever_swims_with_the_dolphins_meets_none() -> void:
	var beside_pod := _riding_along(&"dolphins")
	assert_does_not_have(beside_pod, &"cornuda", "\"not even the sharks mess with that crew\"")
	assert_has(beside_pod, &"cachalote", "the rest of the sea is as it was")


# --- it is saved up to here ------------------------------------------------------------------------------

func test_a_window_that_saves_nothing_does_not_say_saved() -> void:
	RunSave.enabled = true
	var shell := SHELL.instantiate() as GameShell
	shell.settings_path = _path
	shell.port = 0
	shell.seed_source = func() -> int: return 7
	shell.clock = func() -> float: return _now_s
	add_child_autofree(shell)
	shell.settings.name_asked = true
	shell.settings.save()
	shell.show_title()
	shell.start_solo()
	var saving := RunSaveKeeper.of(shell.session)
	assert_not_null(saving)
	var held: Array[bool] = [true]
	saving.is_free = func() -> bool: return not held[0]
	assert_true(saving.waits(), "another window's run is in the file")
	_now_s += GameShell.STOP_AFTER_S + 1.0
	var sat_down_s: float = shell._sat_down_s
	shell.hud.notice.clear()
	shell._offer_a_stop()
	await wait_seconds(GameShell.STOP_WAITS_S + 0.3)
	assert_false(shell.hud.notice.has_line(GameShell.STOP_HERE), "nothing of this one is saved")
	assert_eq(shell._sat_down_s, sat_down_s, "and the word is still owed")
	held[0] = false
	shell._offer_a_stop()
	await wait_seconds(GameShell.STOP_WAITS_S + 0.3)
	assert_true(shell.hud.notice.has_line(GameShell.STOP_HERE), "the file is free: now it is true")
	shell._end_run()
