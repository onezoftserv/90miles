extends GutTest
## con-su-dibujo, with exactly 1 player, offline: every recipe the bench and the raft offer shows a picture of
## what it makes and one of each thing it asks for, in its own column beside the names, inside the window and
## clear of each other, in both languages and at both letter sizes.

const LIST: GDScript = preload("res://tests/unit/test_craft_list.gd")
const CARD: PackedScene = preload("res://scenes/ui/libreta_card.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const LOCALES: PackedStringArray = ["es", "en"]

var session: CoopSession
var hud: RunHud
var body: PlayerBody
var bench: Workbench
var raft: Raft


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()


func _run() -> void:
	var island := LIST.ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	session = LIST.SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.beach_raft(48.0)
	raft = session.get_node("Raft") as Raft
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	bench = Workbench.new()
	hud = LIST.HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, CoopSession.HOST_ID, true)


func _recipes(for_raft: bool) -> Array[RecipeData]:
	var found: Array[RecipeData] = []
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		var makes_item: bool = recipe.station == RecipeData.Station.WORKBENCH and recipe.output_kind == RecipeData.OutputKind.ITEM
		if Raft.is_job_recipe(recipe) if for_raft else (SitePlacer.places(recipe) or (makes_item and not recipe.build_site)):
			found.append(recipe)
	return found


# What stands wrong in the highlighted recipe's column: "" when all is whole and in its place.
func _wrong(list: CraftList, recipe: RecipeData) -> String:
	var rect: Rect2 = CraftList.window()
	var foot: float = rect.end.y - CraftList.PADDING.y - Letra.list_row_px()
	var column := Rect2(CraftList.sheet_left(), rect.position.y + CraftList.PADDING.y, CraftList.sheet_px(), foot - rect.position.y - CraftList.PADDING.y)
	var taken: Array[Rect2] = []
	for label: Label in ([list._title] as Array[Label]) + list._details:
		if not label.visible:
			continue
		# The rows as they are read: a label is a little taller than its last one.
		var at := Rect2(label.position, Vector2(label.size.x, (label.text.count("\n") + 1) * Letra.list_row_px()))
		if not column.encloses(at):
			return "%s: '%s' %s outside %s" % [recipe.id, label.text, at, column]
		for row: String in label.text.split("\n"):
			if Letra.width_px(row) > label.size.x:
				return "%s: '%s' cut" % [recipe.id, row]
		for other: Rect2 in taken:
			if other.intersects(at):
				return "%s: '%s' over another line" % [recipe.id, label.text]
		taken.append(at)
	for well: Panel in ([list._title_well] as Array[Panel]) + list._wells:
		if well.visible and not column.encloses(Rect2(well.position, well.size)):
			return "%s: a picture outside" % recipe.id
	return ""


func test_solo_every_recipe_fits_its_own_column() -> void:
	_run()
	var wrong := PackedStringArray()
	var seen: int = 0
	var list := hud.craft_list
	# The most the raft's head can say: the state and two lines of fittings.
	raft.fittings = [&"raft_cajon", &"raft_clavazon", &"raft_defensas", &"raft_farol", &"raft_fogon", &"raft_relleno", &"raft_tanque", &"raft_toldo", &"raft_vela"] as Array[StringName]
	for for_raft: bool in [false, true]:
		for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
			Letra.size = size
			for locale: String in LOCALES:
				session.locale = locale
				list.close()
				if for_raft:
					body.global_position = raft.work_point.global_position
					list.open_raft(raft)
				else:
					body.global_position = Vector2.ZERO
					list.open(bench)
				list._recipes = _recipes(for_raft)
				list.highlighted = 0
				for index: int in list.recipe_count():
					list.highlighted = index
					list._show()
					seen += 1
					var said: String = _wrong(list, list._recipes[index])
					if not said.is_empty():
						wrong.append("%s, %s, %s" % [said, locale, "grande" if size == Letra.Size.LARGE else "normal"])
	list.close()
	bench.free()
	assert_gt(seen, 100, "every recipe, four ways")
	assert_eq(wrong, PackedStringArray())


func test_every_recipe_and_what_it_asks_for_has_a_picture() -> void:
	var without := PackedStringArray()
	for recipe: RecipeData in _recipes(false) + _recipes(true):
		if CraftList.picture_of(recipe) == null:
			without.append(String(recipe.id))
		for id: StringName in recipe.inputs:
			if HudText.item_picture(id) == null:
				without.append("%s: %s" % [recipe.id, id])
		for tag: DataEnums.ItemTag in recipe.input_tags:
			if HudText.tag_picture(tag) == null:
				without.append("%s: tag %d" % [recipe.id, tag])
		for capability: DataEnums.Capability in recipe.tools:
			if HudText.tool_picture(capability) == null:
				without.append("%s: tool %d" % [recipe.id, capability])
	assert_eq(without, PackedStringArray())


func test_solo_a_slot_is_lit_for_what_is_carried_and_dark_for_what_is_short() -> void:
	_run()
	body.inventory.add(&"driftwood", 3)
	body.global_position = Vector2.ZERO
	var list := hud.craft_list
	list.open(bench)
	assert_eq(list.title_text(), "Fogata")
	# la-primera-pagina: and how long the work takes.
	assert_eq(list.detail_texts(), PackedStringArray(["3/3 Madera de la costa", "0/1 Yesca", "Más rápido con: Fosforera", "Toma 30 s"]))
	assert_eq(list._wells[0].theme_type_variation, CraftList.WELL)
	assert_eq(list._wells[1].theme_type_variation, CraftList.WELL_SHORT)
	assert_eq(list._wells[2].theme_type_variation, CraftList.WELL, "the speed-up is never a lack")
	assert_same((list._wells[0].get_child(0) as TextureRect).texture, HudText.item_picture(&"driftwood"))
	list.close()
	bench.free()


func test_solo_a_picture_of_a_tag_is_of_what_the_player_holds() -> void:
	_run()
	var first: Texture2D = HudText.tag_picture(DataEnums.ItemTag.TINDER)
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item.tags.has(DataEnums.ItemTag.TINDER) and item.sprite != first:
			body.inventory.add(id, 1)
			assert_same(HudText.tag_picture(DataEnums.ItemTag.TINDER, body.inventory), item.sprite, "%s is in the bag" % id)
			break
	bench.free()


# The raft's prompt, 1 player, offline: what the raft is in the quiet gray, what to do and to mind in white.
func test_solo_the_rafts_prompt_tells_facts_from_warnings() -> void:
	_run()
	raft.fittings = [&"raft_clavazon", &"raft_toldo"] as Array[StringName]
	body.global_position = raft.interactable.global_position
	hud.prompt.tick(0.0)
	assert_eq(hud.prompt.target, raft.interactable, "the raft is in reach")
	var quiet := PackedStringArray()
	var plain := PackedStringArray()
	for label: Label in hud.prompt._labels:
		if label.visible:
			(quiet if label.modulate == HudStyle.QUIET else plain).append(label.text)
	assert_eq(quiet, PackedStringArray(["Balsa 48/100", "Clavazón · Toldo"]))
	assert_true(plain[0].ends_with("Zarpar en la balsa"), plain[0])
	assert_gt(plain.size(), 1, "48 of 100: it is warned of, in white")
	bench.free()


# What raft work brings has no picture: its words stand under the other lines' words.
func test_solo_words_without_a_picture_stand_under_the_others() -> void:
	_run()
	raft.fittings = [&"raft_toldo"] as Array[StringName]
	body.global_position = raft.work_point.global_position
	var list := hud.craft_list
	list.open_raft(raft)
	assert_eq(list._details[0].text, "Balsa +35")
	assert_eq(list._details[0].position.x, list._details[1].position.x)
	assert_eq(list._heads[1].text, "Toldo")
	assert_eq(list._heads[1].modulate, HudStyle.QUIET)
	list.close()
	bench.free()


# The window of a trade, 1 player, offline: its foot where the list's is and no taller than what it says.
func test_solo_a_window_is_as_tall_as_what_it_says() -> void:
	var panel := HudHoldPanel.new()
	add_child_autofree(panel)
	for index: int in 3:
		panel._set_row(index, "Fila %d" % index)
	panel._lay_out()
	var short: Rect2 = panel.panel_rect()
	assert_eq(short.end.y, HudHoldPanel.RECT.end.y)
	assert_lt(short.size.y, HudHoldPanel.RECT.size.y / 2.0)
	for index: int in HudHoldPanel.PANEL_LINES:
		panel._set_row(index, "Fila %d" % index)
	panel._lay_out()
	assert_eq(panel.panel_rect().end.y, HudHoldPanel.RECT.end.y)
	assert_gt(panel.panel_rect().size.y, short.size.y)
	assert_true(HudHoldPanel.tallest().encloses(panel.panel_rect()))


# 1 player, offline, large letters: a window that reaches the libreta's card is read over it.
func test_solo_a_window_stands_over_the_libretas_card() -> void:
	Letra.size = Letra.Size.LARGE
	var layer := CanvasLayer.new()
	add_child_autofree(layer)
	var panel := HudHoldPanel.new()
	var card := CARD.instantiate() as LibretaCard
	layer.add_child(panel)
	layer.add_child(card)
	assert_gt(panel.z_index, card.z_index, "though the card came later")
