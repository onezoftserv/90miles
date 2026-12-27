extends GutTest
## aqui-no: whoever has all that a still, a rack or a small fire takes and presses where the ground will not have
## it reads why, with the thing's name; and the way off in a thing's use has one name on the whole screen. Through
## the shell with exactly 1 player, offline (no hosting, no port, no second peer).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_aqui_no_settings.cfg")
var shell: GameShell
var hud: RunHud
var body: PlayerBody


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.sky.weather.rolls_enabled = false
	hud = shell.hud
	body = shell.session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	hud.prompt.set_physics_process(false)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# Only `held` first in the bag and `others` after it, with `held` in hand.
func _carry(held: StringName, others: Array[StringName] = []) -> void:
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(held, 1)
	for id: StringName in others:
		body.inventory.add(id, 1)
	body.held_slot = 0


# An open patch of one ground with nothing standing on it, and the player in the middle.
func _stand_on(kind: DataEnums.Terrain, tidal: bool = false) -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = kind
	if tidal:
		for x: int in range(-60, -40):
			for y: int in range(-60, -40):
				ground.tidal[Vector2i(x, y)] = true
	body.terrain = ground
	body.position = IslandLayout.cell_center(Vector2i(-50, -50))
	body.crafter.ground_point._follow()
	body.crafter.hand_work._follow()


# One tap on the button; the notice row's line after it ("" when it says nothing).
func _press() -> String:
	hud.notice.clear()
	body.intent.interact_held = false
	hud.prompt.tick(0.1)
	hud.prompt.tick(InteractPrompt.OFFER_GONE_S)
	hud.prompt.tick(0.1)
	body.intent.interact_held = true
	hud.prompt.tick(0.1)
	body.intent.interact_held = false
	hud.prompt.tick(0.1)
	return hud.notice.shown_text()


func test_solo_the_tide_s_sand_says_so() -> void:
	_carry(&"plastic_jug", [&"nailon"])
	_stand_on(DataEnums.Terrain.BEACH, true)
	assert_eq(_press(), "Destilador: aquí no, que la mar sube hasta acá. Busca lo alto.")
	assert_eq(body.inventory.count_id(&"nailon"), 1, "and nothing is spent")


func test_solo_dry_sand_offers_it() -> void:
	_carry(&"plastic_jug", [&"nailon"])
	_stand_on(DataEnums.Terrain.BEACH)
	assert_eq(_press(), hud._hold_line(), "a tap reads that this work is held")
	assert_true(hud.prompt.offers_press(), "the still is on the prompt")


func test_solo_water_wrong_ground_and_a_neighbor_each_say_their_own() -> void:
	_carry(&"plastic_jug", [&"nailon"])
	# The jug in the shallows is filled; the sheet has nothing to do there.
	_carry(&"nailon", [&"plastic_jug"])
	_stand_on(DataEnums.Terrain.SHALLOWS)
	assert_eq(_press(), "Destilador: en el agua no, eso va en tierra.")
	_stand_on(DataEnums.Terrain.MANGROVE)
	assert_eq(_press(), "Destilador: en este suelo no. Prueba en otro lao.")
	_stand_on(DataEnums.Terrain.BEACH)
	var near := Node2D.new()
	near.add_to_group(PlayerBody.STRUCTURE_GROUP)
	add_child_autofree(near)
	near.global_position = body.global_position + Vector2(IslandLayout.TILE, 0.0)
	assert_eq(_press(), "Destilador: aquí 'tá muy pegao a lo otro. Córrete un poco.")


func test_solo_on_the_steel_buoy_there_is_no_ground_for_it() -> void:
	_carry(&"plastic_jug", [&"nailon"])
	_stand_on(DataEnums.Terrain.STEEL_DECK)
	var grid := body.terrain as GridTerrain
	grid.cells[body.cell()] = DataEnums.Terrain.STEEL_DECK
	assert_eq(_press(), "Destilador: aquí no hay suelo pa' eso.")
	_carry(&"nailon", [&"plastic_jug"])
	grid.cells[body.cell()] = DataEnums.Terrain.SHALLOWS
	assert_eq(_press(), "Destilador: aquí no hay suelo pa' eso.", "nor in the water beside it")


func test_solo_at_sea_no_ground_is_looked_for() -> void:
	_carry(&"nailon", [&"plastic_jug"])
	_stand_on(DataEnums.Terrain.SHALLOWS)
	assert_eq(_press(), "Destilador: en el agua no, eso va en tierra.")
	(hud.session.get_node("Routes") as IslandRoutes).departed[hud.session.peer_of(body)] = &"raft"
	assert_eq(_press(), "")


func test_solo_with_nothing_to_set_up_a_press_says_nothing() -> void:
	_carry(&"plastic_jug")
	_stand_on(DataEnums.Terrain.BEACH, true)
	assert_eq(_press(), "", "no sheet, no still: the ground is not what stops them")
	_carry(&"rope", [&"nailon", &"plastic_jug"])
	assert_eq(_press(), "", "and what is asked for is what is in hand")


func test_solo_what_is_in_hand_says_where_it_works() -> void:
	var lines: Dictionary[StringName, String] = {
		&"fishing_line": "Nylon y anzuelo: arrímate a donde el agua es honda.",
		&"spear": "%s: eso es en lo bajito, con los pies en el fondo.",
		&"net": "%s: eso es en lo bajito, con los pies en el fondo.",
		&"snare": "%s: eso se arma en la arena.",
	}
	for id: StringName in lines:
		_carry(id)
		_stand_on(DataEnums.Terrain.ROCK)
		var item := GameState.content.get_entry(&"items", id) as ItemData
		var line: String = lines[id]
		assert_eq(_press(), line % item.get_display_name("es") if line.contains("%s") else line, String(id))
	_carry(&"spear")
	_stand_on(DataEnums.Terrain.SHALLOWS)
	_press()
	assert_true(hud.prompt.offers_press(), "in the shallows the spear has its own prompt")


func test_solo_a_press_that_comes_late_says_nothing() -> void:
	_carry(&"spear")
	_stand_on(DataEnums.Terrain.SHALLOWS)
	hud.prompt.tick(0.1)
	assert_true(hud.prompt.offers_press())
	_stand_on(DataEnums.Terrain.ROCK)
	hud.prompt.tick(0.1)
	hud.notice.clear()
	body.intent.interact_held = true
	hud.prompt.tick(0.1)
	assert_eq(hud.notice.shown_text(), "", "what was there a moment ago is what the press was for")


func test_solo_the_lines_fit_the_row_in_both_languages() -> void:
	var text := HudText.load_default()
	var font: Font = hud.notice.get_theme_default_font()
	for locale: String in ["es", "en"]:
		for id: StringName in GameState.content.list_ids(&"recipes"):
			var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
			if not SitePlacer.grounds(recipe):
				continue
			for key: StringName in [&"ground_tide", &"ground_wrong", &"ground_near", &"ground_water", &"ground_none"]:
				var line: String = text.refusal(key, locale) % recipe.get_display_name(locale)
				assert_lte(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, 2.0 * 392.0 * 0.9, line)


func test_solo_a_line_of_two_rows_is_read_over_an_open_window() -> void:
	assert_gt(hud.notice.z_index, hud.set_piece_panel.z_index, "a refusal goes over the window it answers")
	assert_gt(hud.notice.z_index, hud.craft_list.z_index, "and over the list")


func test_the_card_and_the_bag_line_name_a_way_off_alike() -> void:
	var text := HudText.load_default()
	var tuning := load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning
	for id: StringName in [&"binoculars", &"tabla_vela"]:
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item == null:
			fail_test("no item %s" % id)
			continue
		for locale: String in ["es", "en"]:
			var verb: String = text.slot_use_verb(item.uses[0], null, locale)
			assert_true(ItemCardText.use_parts(item.uses[0], body, tuning, text, locale)[0].begins_with(verb), "%s in %s" % [id, locale])
