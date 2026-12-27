extends GutTest
## inventory-hud "Workbench crafting list", "Crafting list contents", "Choosing a recipe" and
## "Screens take input first" with exactly 1 player, offline, on the sandbar: E at the hut's bench
## opens the list at the left edge without pausing; it lists the known workbench recipes and the
## build-site structures by list order and Spanish name with what each needs, dimmed where short; arrows, the
## D-pad, the wheel and the pointer move the highlight and E, A or a click choose; a refused choice
## keeps it open with its reason; walking away, going down, a screen, a sent choice or Esc close
## it, Esc before it can pause; and while it is open interact reaches the list alone. The body,
## the prompt and the list are stepped by hand from the real input state, with no frame awaited.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const GUT_LAYER: NodePath = ^"/root/GutRunner/GutLayer"
const STEP_S: float = 0.1
const TILE: float = 16.0
const LIST_RECT: Rect2 = Rect2(4.0, 154.0, 284.0, 148.0)
const SENT: String = "craft_sent"
## Off-centre in the hut cell south of the bench (51, 15), so the bench is the nearest thing and the
## rope lying one cell east is out of reach.
const AT_BENCH: Vector2 = Vector2(0.0, 10.0)

var island: SandbarIsland
var session: CoopSession
var hud: RunHud
var body: PlayerBody
var bench: Workbench
var _hid_gut_layer: bool = false


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	for keycode: Key in [KEY_E, KEY_ESCAPE, KEY_UP, KEY_DOWN, KEY_F]:
		_key(keycode, false)
	for button: JoyButton in [JOY_BUTTON_A, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
		_joy(button, false)
	get_tree().paused = false
	var gut_layer := get_node_or_null(GUT_LAYER) as CanvasLayer
	if gut_layer != null and _hid_gut_layer:
		gut_layer.visible = true
	_hid_gut_layer = false
	WeatherManager.stop()
	NetManager.leave()


func _run() -> void:
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.place_pickups(session)
	body = session.body(1)
	# The test steps the body itself, from the same input state PlayerInput reads.
	body.player_input.enabled = false
	bench = session.get_node("HutWorkbench") as Workbench
	body.global_position = bench.global_position + AT_BENCH
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	watch_signals(hud.craft_list)


# One frame: the intent from the input, the body (the host's interaction), the prompt, the list.
func _frame() -> void:
	body.intent = body.player_input.build_intent()
	body.advance(STEP_S)
	hud.prompt.tick(STEP_S)
	hud.craft_list._process(STEP_S)


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _joy(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(keycode: Key) -> void:
	_key(keycode, true)
	_frame()
	_key(keycode, false)
	_frame()


func _tap_joy(button: JoyButton) -> void:
	_joy(button, true)
	_frame()
	_joy(button, false)
	_frame()


func _wheel(down: bool) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_WHEEL_DOWN if down else MOUSE_BUTTON_WHEEL_UP
		event.pressed = pressed
		event.position = Vector2(320.0, 150.0)
		event.global_position = event.position
		get_viewport().push_input(event, true)


func _hide_gut_layer() -> void:
	var gut_layer := get_node_or_null(GUT_LAYER) as CanvasLayer
	if gut_layer != null and gut_layer.visible:
		gut_layer.visible = false
		_hid_gut_layer = true


# The pointer over `at` (HUD coordinates), through the GUI.
func _point(at: Vector2) -> void:
	_hide_gut_layer()
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	get_viewport().push_input(event, true)


func _click(at: Vector2) -> void:
	_hide_gut_layer()
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = at
		event.global_position = at
		get_viewport().push_input(event, true)


# E at the bench: the list opens on the press.
func _open() -> void:
	_frame()
	assert_same(hud.prompt.target, bench.interactable, "the bench is the candidate")
	_tap(KEY_E)
	assert_true(hud.craft_list.is_open(), "E at the bench opens the list")


func _row_center(index: int) -> Vector2:
	return hud.craft_list.row_label(index).get_global_rect().get_center()


func _fire() -> RecipeData:
	return GameState.content.get_entry(&"recipes", &"fire") as RecipeData


# `count` workbench recipes known only to this player's crafter, "Prueba 00" first, each with three
# inputs, a tool and a speed-up: five detail lines under the highlighted one.
func _register_many(count: int) -> void:
	for i: int in count:
		var recipe := RecipeData.new()
		recipe.id = StringName("test_many_%02d" % i)
		recipe.name_es = "Prueba %02d" % i
		recipe.station = RecipeData.Station.WORKBENCH
		recipe.output_kind = RecipeData.OutputKind.ITEM
		recipe.output_item_id = &"rope"
		recipe.inputs = {&"driftwood": 1, &"tarp": 1, &"rope": 1}
		recipe.tools = [DataEnums.Capability.OPEN_COCONUT]
		recipe.fast_tool = DataEnums.Capability.PRY_NAILS
		recipe.time_s = 5.0
		body.crafter.register(recipe)


# Every row and detail line on show lies inside the list's panel.
func _assert_inside(where: String) -> void:
	for child: Node in hud.craft_list.get_children():
		var label := child as Label
		if label != null and label.visible:
			assert_true(LIST_RECT.encloses(label.get_global_rect()), "%s %s inside %s %s" % [label.text, label.get_global_rect(), LIST_RECT, where])


# A workbench recipe known only to this player's crafter, with a name longer than a row.
func _hook() -> RecipeData:
	var recipe := RecipeData.new()
	recipe.id = &"test_hook"
	recipe.name_es = "Anzuelo de alambre de la Esquina del Bote Viejo"
	recipe.station = RecipeData.Station.WORKBENCH
	recipe.output_kind = RecipeData.OutputKind.ITEM
	recipe.output_item_id = &"rope"
	recipe.inputs = {&"driftwood": 1, &"tarp": 1}
	recipe.time_s = 5.0
	return recipe


func _sites(recipe_id: StringName) -> Array[BuildSite]:
	var found: Array[BuildSite] = []
	for node: Node in get_tree().get_nodes_in_group(BuildSite.GROUP):
		var site := node as BuildSite
		if site != null and session.is_ancestor_of(site) and site.recipe.id == recipe_id and not site.is_queued_for_deletion():
			found.append(site)
	return found


# --- opening ----------------------------------------------------------------------------------------

func test_e_at_the_bench_opens_the_list_and_the_clock_keeps_running() -> void:
	_run()
	_open()
	assert_false(get_tree().paused, "the list does not pause")
	assert_true(session.can_process())
	assert_eq(hud.craft_list.panel.get_global_rect(), LIST_RECT, "4,154 to 288,302")
	assert_eq(hud.craft_list.panel.theme_type_variation, &"HudPanel")
	assert_true(hud.list_open, "the HUD knows the list holds the input")
	assert_false(hud.prompt.visible, "no prompt while it is open")
	assert_true(body.hud_holds_interact, "the intent carries no interact press meanwhile")
	assert_signal_emit_count(hud.craft_list, SENT, 0, "opening sends no craft request")


# --- contents ---------------------------------------------------------------------------------------

func test_the_sandbars_list_carrying_3_driftwood() -> void:
	_run()
	body.inventory.add(&"driftwood", 3)
	_open()
	var list := hud.craft_list
	# rope-refining (2026-12-10): the bench also offers this wave's item recipes (Carnada dormilona,
	# Chismosa, Mechón, Rajar madera dura, Torcer soga, Trenzar trapos). They sort after the two
	# structures a new player needs first, which the recipes' `list_order` keeps on top with the fire
	# highlighted (inventory-hud "Crafting list contents").
	# Re-pinned 2026-12-12 (todo-aparece): the bench also makes the spear (Lanza) and the snare (Lazo),
	# which sort in by Spanish name; the grass row this test dims moves from 6 to 8 (9 with la-tabla's
	# rigged board, Tabla con vela, 2026-12-12).
	# With the rigged board the eleventh row no longer fits beside the detail lines: the panel shows
	# the first ten, and the list holds all eleven.
	# 2026-12-13 (las-prendas): the cloth gloves (Guantes de trapo) sort in after Chismosa, so the
	# panel's ten rows end at Tabla con vela and the list holds twelve. (los-erizos): the tire sandals
	# (Chancletas de goma) sort in after Carnada: the rows end at Rajar madera dura, thirteen in all.
	# 2026-12-14 (el-caserio): the bicycle tubes (Empatar cámaras de bici) sort in after Chismosa: the
	# rows end at Mechón, fourteen in all, and the grass row this test dims moves to 12.
	# 2026-12-14 (cabos-sueltos): the rows leave room for the longest recipe's four lines, not the
	# fire's three, so the panel shows nine rows and Mechón goes below the fold too.
	# 2026-12-22 (dicho-a-tiempo): the foot line with the keys takes one row, so eight show.
	# 2026-12-22 (con-su-dibujo): what the highlighted recipe asks for has its own column, so all thirteen show.
	assert_eq(list.row_texts(), PackedStringArray(["Fogata", "Recogedor de lluvia", "Torcer soga", "Trenzar trapos", "Chancletas de goma", "Chismosa", "Empatar cámaras de bici", "Guantes de trapo", "Lanza", "Lazo", "Mechón", "Rajar madera dura", "Tabla con vela"]), "the two structures, the two ropes (la-lista-entera), then by Spanish name")
	# 2026-12-22 (cada-cosa-sirve): the sleepy bait is no bench recipe any more: thirteen in all.
	assert_eq(list.recipe_count(), 13, "all on show")
	assert_eq(list.more_texts(), PackedStringArray(["", ""]), "nothing lies past them")
	assert_eq(list.highlighted, 0)
	assert_eq(list.detail_texts(), PackedStringArray(["3/3 Madera de la costa", "0/1 Yesca", "Más rápido con: Fosforera", "Toma 30 s"]), "la-primera-pagina: a build says how long it takes too")
	assert_false(list.detail_dimmed(0), "3/3 is carried")
	assert_true(list.detail_dimmed(1), "no tinder")
	assert_false(list.detail_dimmed(2), "the speed-up tool is never dimmed")
	assert_false(list.row_dimmed(0), "a build-site row with something for it in the bag is not dimmed")
	assert_false(list.row_dimmed(1), "nor the catcher, with a stick for it")
	assert_true(list.row_dimmed(2), "a refining recipe with no grass carried is dimmed")
	_assert_inside("for the sandbar")


func test_a_long_list_scrolls_inside_its_panel_and_keeps_the_highlight_shown() -> void:
	_run()
	_register_many(10)
	_open()
	var list := hud.craft_list
	# rope-refining (2026-12-10): the bench also offers this wave's item recipes (Carnada dormilona,
	# Chismosa, Mechón, Rajar madera dura, Torcer soga, Trenzar trapos). They sort after the two
	# structures a new player needs first, which the recipes' `list_order` keeps on top with the fire
	# highlighted (inventory-hud "Crafting list contents").
	# Re-pinned 2026-12-12 (todo-aparece): the spear (Lanza) and the snare (Lazo) make twenty rows; the
	# pointer and the click move to rows 18 and 17 so two presses down still end on the last row.
	# 2026-12-13 (las-prendas, los-erizos): the cloth gloves and the tire sandals make twenty-three;
	# the pointer and the click move to rows 20 and 19.
	# 2026-12-14 (el-caserio): the bicycle tubes make twenty-four; the pointer and the click move to
	# rows 21 and 20.
	var names: PackedStringArray = ["Fogata", "Recogedor de lluvia", "Torcer soga", "Trenzar trapos", "Chancletas de goma", "Chismosa", "Empatar cámaras de bici", "Guantes de trapo", "Lanza", "Lazo", "Mechón"]
	for i: int in 10:
		names.append("Prueba %02d" % i)
	names.append_array(PackedStringArray(["Rajar madera dura", "Tabla con vela"]))
	# 2026-12-12 (la-tabla): the rigged board is a workbench item recipe too: twenty-one.
	# 2026-12-22 (cada-cosa-sirve): without the sleepy bait, twenty-three; rows 20 and 19.
	assert_eq(list.recipe_count(), 23, "all twenty-three are offered")
	# Down through every row and round again to the first.
	for at: int in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 0]:
		assert_eq(list.highlighted, at)
		_assert_shown(at, names[at])
		_assert_inside("with row %d highlighted" % at)
		if at == 22:
			assert_true(list.row_texts().size() < 23, "not every row fits the column")
			assert_eq(list.row_texts()[list.row_texts().size() - 1], "Tabla con vela", "scrolled to the last")
			assert_eq(list.more_texts(), PackedStringArray(["↑ 10", ""]))
			_point(_row_center(20))
			assert_eq(list.highlighted, 20, "the pointer picks the row under it in a scrolled list")
			_click(_row_center(19))
			assert_eq(list.highlighted, 19, "a click picks the row under it")
			assert_eq(hud.notice.shown_text(), "Te faltan materiales.", "and chooses that recipe")
			_tap(KEY_DOWN)
			_tap(KEY_DOWN)
			_tap(KEY_DOWN)
		_tap(KEY_DOWN)
	assert_eq(list.row_texts()[0], "Fogata", "back at the top")
	assert_true(list.is_open())
	assert_signal_emit_count(list, SENT, 0)
	# The pointer leaves the rows before the HUD is freed.
	_point(Vector2(600.0, 100.0))


func _assert_shown(index: int, text: String) -> void:
	var shown := hud.craft_list.row_label(index)
	assert_not_null(shown, "row %d is on show while highlighted" % index)
	if shown != null:
		assert_true(shown.visible)
		assert_eq(shown.text, text)


func test_holding_f_with_the_list_open_uses_nothing_and_leaves_it_open() -> void:
	_run()
	body.meters.thirst = 50.0
	body.inventory.add(&"rain_cup", 1)
	hud.strip.select(0)
	watch_signals(hud.strip)
	_open()
	_key(KEY_F, true)
	for i: int in roundi(1.0 / STEP_S):
		_frame()
		hud.strip._process(STEP_S)
	assert_true(hud.craft_list.is_open(), "the list stays open")
	assert_eq(body.inventory.count_id(&"rain_cup"), 1, "nothing is used")
	assert_true(body.meters.thirst <= 50.0, "no drink")
	assert_signal_emit_count(hud.strip, "use_sent", 0, "nothing is sent")
	_key(KEY_F, false)
	_frame()


func test_a_partly_carried_input_is_dimmed() -> void:
	_run()
	body.inventory.add(&"driftwood", 2)
	_open()
	assert_eq(hud.craft_list.detail_texts()[0], "2/3 Madera de la costa")
	assert_true(hud.craft_list.detail_dimmed(0))


func test_a_new_workbench_recipe_shows_dimmed_cut_and_refused() -> void:
	_run()
	body.crafter.register(_hook())
	body.inventory.add(&"driftwood", 1)
	_open()
	var list := hud.craft_list
	var rows := list.row_texts()
	# rope-refining (2026-12-10): the bench also offers this wave's item recipes (Carnada dormilona,
	# Chismosa, Mechón, Rajar madera dura, Torcer soga, Trenzar trapos). They sort after the two
	# structures a new player needs first, which the recipes' `list_order` keeps on top with the fire
	# highlighted (inventory-hud "Crafting list contents").
	# The registered recipe sets no order, so it is the first of the item recipes after the ropes: row 4.
	# Re-pinned 2026-12-12 (todo-aparece): the spear and the snare make eleven recipes (twelve with la-tabla's rigged board), more than the
	# panel shows at once beside the detail lines, so the count is the list's, not the rows drawn.
	# 2026-12-13 (las-prendas, los-erizos): fourteen with the cloth gloves and the tire sandals.
	# 2026-12-14 (el-caserio): fifteen with the bicycle tubes.
	# 2026-12-22 (cada-cosa-sirve): fourteen without the sleepy bait.
	assert_eq(list.recipe_count(), 14, "the registered recipe joins the list with no script change")
	# letra-propia: cut by its width, not by its letters.
	assert_true(rows[4].begins_with("Anzuelo de alambre") and rows[4].ends_with("…"), "a name too wide for the row ends in …: %s" % rows[4])
	assert_lte(Letra.width_px(rows[4]), CraftList.names_px(), "inside its column")
	assert_true(list.row_dimmed(4), "a workbench recipe missing an input is dimmed")
	for i: int in 4:
		_tap(KEY_DOWN)
	assert_eq(list.highlighted, 4)
	assert_eq(list.title_text(), "Anzuelo de alambre de la Esquina del Bote Viejo", "con-su-dibujo: the recipe's own column says it whole")
	assert_eq(list.detail_texts(), PackedStringArray(["1/1 Madera de la costa", "0/1 Lona", "Sale: 1 Soga", "Toma 5 s"]), "la-primera-pagina: and how long it takes")
	_tap(KEY_E)
	assert_eq(hud.notice.shown_text(), "Te faltan materiales.")
	assert_signal_emit_count(list, SENT, 0, "nothing is sent")
	assert_true(list.is_open(), "the list stays open")
	assert_eq(body.inventory.count_id(&"driftwood"), 1, "nothing is consumed")


func test_a_second_unfinished_fire_is_refused() -> void:
	_run()
	body.crafter.place_site(_fire(), IslandLayout.cell_center(Vector2i(50, 18)), session)
	_open()
	assert_eq(hud.craft_list.highlighted, 0, "Fogata")
	_tap(KEY_E)
	assert_eq(hud.notice.shown_text(), "Eso ya está en obra.")
	assert_signal_emit_count(hud.craft_list, SENT, 0, "no craft request")
	assert_true(hud.craft_list.is_open())
	assert_eq(_sites(&"fire").size(), 1, "no second site")


# --- moving and choosing -------------------------------------------------------------------------------

func test_arrows_the_d_pad_the_wheel_and_the_pointer_move_the_highlight() -> void:
	_run()
	_open()
	var list := hud.craft_list
	_tap(KEY_DOWN)
	assert_eq(list.highlighted, 1, "arrow down")
	_tap(KEY_UP)
	assert_eq(list.highlighted, 0, "arrow up")
	_tap_joy(JOY_BUTTON_DPAD_DOWN)
	assert_eq(list.highlighted, 1, "D-pad down")
	_tap_joy(JOY_BUTTON_DPAD_UP)
	assert_eq(list.highlighted, 0, "D-pad up")
	var selected: int = hud.strip.selected
	_wheel(true)
	assert_eq(list.highlighted, 1, "the wheel moves the list while it is open")
	assert_eq(hud.strip.selected, selected, "and not the strip")
	_wheel(false)
	assert_eq(list.highlighted, 0)
	_point(_row_center(1))
	assert_eq(list.highlighted, 1, "the pointer over a row")
	for i: int in list.row_texts().size():
		assert_eq(list.row_label(i).focus_mode, Control.FOCUS_NONE, "row %d takes no focus" % i)
	assert_null(get_viewport().gui_get_focus_owner(), "nothing took focus")
	assert_true(list.is_open(), "moving chooses nothing")
	assert_signal_emit_count(list, SENT, 0)


func test_e_chooses() -> void:
	_run()
	body.inventory.add(&"driftwood", 1)
	_open()
	_tap(KEY_E)
	assert_signal_emitted_with_parameters(hud.craft_list, SENT, [&"fire", session.get_path_to(bench)])
	assert_false(hud.craft_list.is_open(), "a sent choice closes the list")
	assert_eq(_sites(&"fire").size(), 1, "the host placed the site")


func test_a_on_a_gamepad_chooses() -> void:
	_run()
	body.inventory.add(&"driftwood", 1)
	_open()
	_tap(KEY_DOWN)
	_tap_joy(JOY_BUTTON_A)
	assert_signal_emitted_with_parameters(hud.craft_list, SENT, [&"rain_catcher", session.get_path_to(bench)])
	assert_false(hud.craft_list.is_open())


func test_a_click_chooses() -> void:
	_run()
	body.inventory.add(&"driftwood", 1)
	_open()
	_click(_row_center(1))
	assert_signal_emitted_with_parameters(hud.craft_list, SENT, [&"rain_catcher", session.get_path_to(bench)])
	assert_false(hud.craft_list.is_open())


# --- closing ----------------------------------------------------------------------------------------

func test_walking_away_going_down_or_a_screen_closes_it() -> void:
	_run()
	_open()
	body.global_position = bench.global_position + Vector2(0.0, 2.0 * TILE)
	_frame()
	assert_false(hud.craft_list.is_open(), "2 tiles away")
	body.global_position = bench.global_position + AT_BENCH
	_open()
	body.set_downed(true)
	_frame()
	assert_false(hud.craft_list.is_open(), "down")
	body.set_downed(false)
	_frame()
	_open()
	hud.set_screen_shown(true)
	_frame()
	assert_false(hud.craft_list.is_open(), "a screen")
	assert_false(hud.list_open)
	assert_signal_emit_count(hud.craft_list, SENT, 0)


func test_the_first_esc_closes_it_and_the_second_pauses() -> void:
	_run()
	_open()
	_tap(KEY_ESCAPE)
	assert_false(hud.craft_list.is_open(), "the first Esc closes the list")
	assert_false(get_tree().paused, "and does not pause")
	assert_false(hud.pause_menu.visible)
	_tap(KEY_ESCAPE)
	assert_true(hud.pause_menu.visible, "the second opens the pause menu")
	assert_true(get_tree().paused)


func test_with_the_list_open_e_reaches_the_list_alone() -> void:
	_run()
	# lo-que-el-ciclon-se-lleva: a cell to the west, for the one south of the bench is behind the sign and takes no site.
	body.global_position.x -= IslandLayout.TILE
	body.inventory.add(&"driftwood", 3)
	body.inventory.add(&"dry_grass", 1)
	_open()
	var wood := session.spawn_pickup(&"driftwood", 1, body.global_position + Vector2(-9.0, 0.0))
	_key(KEY_E, true)
	for i: int in 3:
		_frame()
	assert_signal_emitted(hud.craft_list, SENT, "the E chose Fogata")
	var sites := _sites(&"fire")
	assert_eq(sites.size(), 1)
	if sites.is_empty():
		return
	var site := sites[0]
	assert_eq(site.position, IslandLayout.cell_center(body.cell()), "on the cell under the player")
	_key(KEY_E, false)
	_frame()
	assert_true(is_instance_valid(wood) and wood.interactable.enabled, "the driftwood stays on the ground")
	assert_true(site.deposited.is_empty() and site.tags_deposited.is_empty(), "the E that chose deposits nothing")
	assert_eq(body.inventory.count_id(&"driftwood"), 3)
	assert_false(body.hud_holds_interact, "released, interact is the player's again")
	assert_eq(hud.prompt.lines()[0], "[E] Construir Fogata")
	_tap(KEY_E)
	assert_eq(site.deposited.get(&"driftwood", 0), 3, "a fresh press deposits into the new site")


# --- la-lista ------------------------------------------------------------------------------------------

func test_la_lista_the_highlight_stands_out_and_a_solo_refusal_shakes_its_row() -> void:
	_run()
	body.crafter.register(_hook())
	_open()
	var list := hud.craft_list
	var left: float = list.row_label(1).position.x
	assert_eq(list.row_label(0).position.x, left + CraftList.NUDGE_PX, "the highlighted row stands out")
	_tap(KEY_DOWN)
	_tap(KEY_DOWN)
	assert_eq(list.row_label(0).position.x, left, "and goes back when it is left")
	assert_eq(list.row_label(2).position.x, left + CraftList.NUDGE_PX)
	assert_true(list.row_dimmed(2))
	_key(KEY_E, true)
	assert_true(list.is_open(), "refused, it stays open")
	# The shake steps every two frames; the test's frames are longer, so step it at its own rate.
	var seen: Dictionary[float, bool] = {}
	for i: int in CraftList.SHAKE_STEPS.size() + 1:
		list._process(0.0)
		seen[list.row_label(2).position.x - left] = true
		list.shake_step(CraftList.SHAKE_STEP_S)
	list._process(0.0)
	_key(KEY_E, false)
	_frame()
	assert_gt(seen.size(), 2, "the refused row shook sideways: %s" % [seen.keys()])
	for nudge: float in seen.keys():
		assert_eq(nudge, roundf(nudge), "whole pixels only")
	assert_eq(list.row_label(2).position.x, left + CraftList.NUDGE_PX, "then it settles")
	assert_eq(list.row_label(1).position.x, left, "no other row moved")


# cabos-sueltos "Rows stay put under the pointer": a recipe with more detail lines than the one
# before it never moves the rows (con-su-dibujo: the lines have their own column). "Prueba 00" sorts right after Mechón with six detail lines; the
# others have two. Pointing at each row on show, bottom first, leaves every row where it was, so the
# row under the pointer is the one it highlighted.
func test_cabos_sueltos_the_rows_stay_put_as_the_pointer_moves_the_highlight() -> void:
	_run()
	for i: int in 6:
		var recipe := RecipeData.new()
		recipe.id = StringName("test_short_%02d" % i)
		recipe.name_es = "Prueba %02d" % i
		recipe.station = RecipeData.Station.WORKBENCH
		recipe.output_kind = RecipeData.OutputKind.ITEM
		recipe.output_item_id = &"rope"
		recipe.inputs = {&"driftwood": 1}
		if i == 0:
			recipe.inputs = {&"driftwood": 1, &"tarp": 1, &"rope": 1}
			recipe.tools = [DataEnums.Capability.OPEN_COCONUT]
			recipe.fast_tool = DataEnums.Capability.PRY_NAILS
		recipe.time_s = 5.0
		body.crafter.register(recipe)
	_open()
	var list := hud.craft_list
	var rows: PackedStringArray = list.row_texts()
	var long_row: int = -1
	for i: int in list.recipe_count():
		if list._recipes[i].name_es == "Prueba 00":
			long_row = i
	assert_eq(rows.size(), CraftList.PANEL_LINES, "the names have every line of their column")
	for slot: int in range(rows.size() - 1, -1, -1):
		var index: int = list._first_row + slot
		var at: Vector2 = _row_center(index)
		_point(at)
		_frame()
		assert_eq(list.highlighted, index, "the pointer highlights row %d" % index)
		assert_eq(list.row_texts(), rows, "pointing at %s moves no row" % rows[slot])
		var label := list.row_label(index)
		assert_not_null(label, "row %d is still on show" % index)
		if label != null:
			assert_eq(label.text, rows[slot], "%s is still under the pointer" % rows[slot])
			assert_eq(label.get_global_rect().get_center().y, at.y, "on the same line")
		_assert_inside("with %s pointed at" % rows[slot])
	list.highlight(long_row)
	assert_eq(list.detail_texts().size(), 7, "every one of the long recipe's lines shows, la-primera-pagina: its time with them")
	assert_eq(list.row_label(long_row).text, "Prueba 00", "on show by the keyboard's way too")
	_assert_inside("with the long recipe highlighted")
	_point(Vector2(600.0, 100.0))


# la-lista-entera: what the lone player can make now comes right after the first four, set as the list opens.
func test_what_can_be_made_now_is_near_the_top() -> void:
	_run()
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"cloth", 1)
	body.inventory.add(&"dry_grass", 1)
	_open()
	var list := hud.craft_list
	assert_eq(list.row_texts()[4], "Mechón", "the torch, with all three in the bag")
	assert_false(list.row_dimmed(4))
	body.inventory.remove_id(&"cloth", 1)
	await wait_process_frames(2)
	assert_eq(list.row_texts()[4], "Mechón", "it keeps its place while the list is open")
	assert_true(list.row_dimmed(4))


func test_a_recipe_named_for_the_work_says_what_comes_out() -> void:
	_run()
	_open()
	var list := hud.craft_list
	_tap(KEY_DOWN)
	_tap(KEY_DOWN)
	assert_eq(list.detail_texts(), PackedStringArray(["0/2 Hierba seca", "Sale: 1 Soga", "Toma 20 s · Energía -10"]))
	_tap(KEY_UP)
	assert_eq(list.detail_texts(), PackedStringArray(["0/4 Madera de la costa", "0/1 Lona", "Toma 20 s"]), "the rain catcher's name already says what it is")
