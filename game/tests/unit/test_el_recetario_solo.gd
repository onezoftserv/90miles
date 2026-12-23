extends GutTest
## el-recetario (libreta "What can be made, in the libreta") with exactly 1 player, offline, through the
## real shell: away from any bench the libreta page says what can be made where one stands and at a
## bench, with have/need of each thing; the basics with an empty bag, the rest once something they use
## is carried; what can be made now first and ticked; at sea nothing.

const PAGE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const FIRE: String = "%s Fogatica: %d/2 Madera de la costa, %d/1 Yesca."

var rig: PeopleRig = PeopleRig.new(self, "test_el_recetario_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _empty(who: PlayerBody) -> void:
	for i: int in who.inventory.slots.size():
		who.inventory.take_whole(i)


func _starts(lines: PackedStringArray, with: String) -> bool:
	for line: String in lines:
		if line.begins_with(with):
			return true
	return false


func test_solo_the_basics_are_there_with_an_empty_bag() -> void:
	var shell := rig.shell(7)
	_empty(shell.session.body(1))
	var here: PackedStringArray = shell.hud.recipe_lines(false)
	assert_eq(here, PackedStringArray([FIRE % ["·", 0, 0]]))
	var bench: PackedStringArray = shell.hud.recipe_lines(true)
	assert_eq(bench.size(), 4, "the fire, the rain catcher and the two ropes")
	assert_true(_starts(bench, "· Torcer soga (Soga): 0/"), "a recipe named for the work says what comes out")


func test_solo_the_bag_brings_the_rest_and_the_ready_ones_go_first() -> void:
	var shell := rig.shell(7)
	var body := shell.session.body(1)
	_empty(body)
	body.inventory.add(&"rope", 1)
	var here: PackedStringArray = shell.hud.recipe_lines(false)
	assert_true(_starts(here, "· Nasa: "), "rope is what a nasa takes")
	assert_true("\n".join(here).contains("1/1 Soga en la mano"), "and it has to be in hand")
	var nasa := GameState.content.get_entry(&"recipes", &"nasa") as RecipeData
	for id: StringName in nasa.inputs:
		body.inventory.add(id, nasa.inputs[id])
	here = shell.hud.recipe_lines(false)
	assert_true(here[0].begins_with("✓ Nasa: "), "what can be made now goes first, before the basics")


func test_solo_the_page_shows_them_and_follows_the_bag() -> void:
	var shell := rig.shell(7)
	var body := shell.session.body(1)
	_empty(body)
	var page := PAGE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.bind(shell.session, shell.hud)
	assert_true(_labels(page).has("Pa' armar donde estés"))
	assert_true(_labels(page).has("Pa' hacer en un banco"))
	assert_true(_labels(page).has(LibretaPage._counts_kept(FIRE % ["·", 0, 0])))
	body.inventory.add(&"driftwood", 2)
	page._ways_at_ms = 0
	page.follow()
	assert_true(_labels(page).has(LibretaPage._counts_kept(FIRE % ["·", 2, 0])))


func test_solo_once_off_the_island_there_is_nothing_to_make() -> void:
	var shell := rig.shell(7)
	var body := shell.session.body(1)
	assert_false(shell.hud.recipe_lines(false).is_empty())
	body.left_island = true
	assert_true(shell.hud.recipe_lines(false).is_empty())
	assert_true(shell.hud.recipe_lines(true).is_empty())


func test_every_line_is_whole_in_both_languages() -> void:
	var shell := rig.shell(7)
	var body := shell.session.body(1)
	var text := HudText.load_default()
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := GameState.content.get_entry(&"recipes", id) as RecipeData
		if not CraftList.offers(recipe) and not SitePlacer.grounds(recipe):
			continue
		for locale: String in ["es", "en"]:
			assert_false(Recetario._needs(recipe, body.inventory, text, locale).is_empty(), "%s says what it takes" % id)
			assert_false(", ".join(Recetario._needs(recipe, body.inventory, text, locale)).contains("%"), String(id))


func _labels(page: LibretaPage) -> PackedStringArray:
	var shown := PackedStringArray()
	for label: Node in page.find_children("*", "Label", true, false):
		shown.append((label as Label).text)
	return shown
