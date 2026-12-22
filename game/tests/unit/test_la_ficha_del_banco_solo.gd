extends GutTest
## la-ficha-del-banco (inventory-hud "The list says what a recipe is for") with exactly 1 player, offline,
## at the sandbar's bench: the highlighted recipe's own words stand beside the list and follow the
## highlight; every recipe has words in both languages, and at either letter size they fit on the screen,
## over the notice row and clear of the list.

const LIST: GDScript = preload("res://tests/unit/test_craft_list.gd")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
## The player at the picture's centre, whom the note must not cover at the usual size.
const PLAYER_FEET_Y: float = 196.0

var hud: RunHud
var bench: Workbench


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var island := LIST.ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	var session := LIST.SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	session.body(1).player_input.enabled = false
	bench = session.get_node("HutWorkbench") as Workbench
	session.body(1).global_position = bench.global_position + LIST.AT_BENCH
	hud = LIST.HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


func after_each() -> void:
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()


func test_solo_the_words_follow_the_highlight() -> void:
	hud.craft_list.open(bench)
	var said: Dictionary[String, bool] = {}
	for index: int in hud.craft_list.recipe_count():
		hud.craft_list.highlight(index)
		var words: String = " ".join(hud.craft_list.note.texts())
		assert_eq(words, hud.craft_list._recipes[index].get_description("es"), "row %d" % index)
		said[words] = true
	assert_eq(said.size(), hud.craft_list.recipe_count(), "each its own")


func test_every_recipe_has_words_that_fit() -> void:
	for size: Letra.Size in [Letra.Size.NORMAL, Letra.Size.LARGE]:
		Letra.size = size
		for id: StringName in GameState.content.list_ids(&"recipes"):
			var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
			for locale: String in ["es", "en"]:
				var rows: PackedStringArray = RecipeNote.rows_of(recipe.get_description(locale), CraftList.window())
				assert_gt(rows.size(), 0, "%s (%s)" % [id, locale])
				var rect: Rect2 = RecipeNote.rect_for(rows.size(), CraftList.window())
				assert_true(VIEW.encloses(rect), "%s (%s) on the screen" % [id, locale])
				assert_false(rect.intersects(CraftList.window()), "beside the list")
				if size == Letra.Size.NORMAL:
					assert_gt(rect.position.y, PLAYER_FEET_Y, "%s (%s) under the player" % [id, locale])
