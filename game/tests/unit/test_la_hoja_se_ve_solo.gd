extends GutTest
## la-hoja-se-ve and en-su-propia-fila with exactly 1 player, offline, through the game shell (art-pass "What is
## used where it lies is seen past a tree", "Whoever stands on a place's own row is before it"): the soaked
## manual's pages show through the mangroves, and El Loco stands before his cave.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MANGROVE: StringName = &"mangrove_maze"
const ROCKY: StringName = &"rock_colony"
const CAVE: String = "cueva_de_la_radio"
const LOCO: String = "NpcElLoco"
## A run whose mangrove holds the manual with pages under its crowns, and one whose rocky key has El Loco.
const PAGES_SEED: int = 42
const LOCO_SEED: int = 16

var settings_path: String = UserTmp.path("test_la_hoja_se_ve_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell(seed_value: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return seed_value
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(CoopSession.HOST_ID).player_input.enabled = false
	return shell


# The cells of `view` a thing in plain sight lies on.
func _plain_cells(view: GrowthView) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for node: Node in get_tree().get_nodes_in_group(GrowthView.PLAIN_SIGHT):
		cells.append(view.local_to_map(view.to_local((node as Node2D).global_position)))
	return cells


func test_solo_the_pages_under_the_mangroves_show_through_them() -> void:
	ChainVariants.pin(MANGROVE, &"")
	var shell := _shell(PAGES_SEED)
	shell.travel.call(&"_relocate", MANGROVE, ManualPuzzle.island_for(ManualTuning.standard(), PAGES_SEED))
	await wait_physics_frames(3)
	var manual := ManualPuzzle.of(shell.session)
	assert_not_null(manual, "the run's manual lies here")
	if manual == null:
		return
	var view := shell.island.find_children("*", "GrowthView", true, false)[0] as GrowthView
	var body: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	var things: Array[Node2D] = [manual.stand]
	things.append_array(manual.pages)
	var covered: int = 0
	for thing: Node2D in things:
		body.global_position = thing.global_position + Vector2(0.0, 40.0)
		body.reset_physics_interpolation()
		await wait_seconds(GrowthView.LOOK_EVERY_S * 2.0)
		if not view.is_covered(view.local_to_map(view.to_local(thing.global_position))):
			continue
		covered += 1
		assert_true(view.seen_points().has(Vector3(thing.global_position.x, thing.global_position.y, GrowthView.THING_RADIUS)), "%s shows through the tree before it" % thing.name)
	assert_gt(covered, 1, "this mangrove hangs over more than one of them")
	for cell: Vector2i in _plain_cells(view):
		assert_eq(view.get_cell_source_id(cell), -1, "nothing grows on %s, where something lies in plain sight" % cell)


func test_a_place_with_nothing_of_its_own_to_show_opens_nothing() -> void:
	var shore := RitePoint.new()
	autofree(shore)
	assert_true(shore.is_in_group(GrowthView.PLAIN_SIGHT), "the wild flowers of the shore")
	assert_true(shore.picture_rect().has_area(), "and where they are drawn")
	var memorial := AnimoPlace.new()
	autofree(memorial)
	var beside := RitePoint.new()
	autofree(beside)
	beside.memorial = memorial
	assert_false(beside.is_in_group(GrowthView.PLAIN_SIGHT), "beside a memorial there is nothing of its own")
	beside.flowers = 1
	assert_true(beside.is_in_group(GrowthView.PLAIN_SIGHT), "until a flower is cast")


func test_every_thing_that_joins_says_where_it_is_drawn() -> void:
	for thing: Node2D in [ManualPage.new(), ManualStand.new(), RumboPost.new()] as Array[Node2D]:
		autofree(thing)
		assert_true(thing.is_in_group(GrowthView.PLAIN_SIGHT), "%s is in plain sight" % thing.get_script().get_global_name())
		assert_true(SeeThrough.picture_of(thing).has_area(), "%s has a picture" % thing.get_script().get_global_name())


func test_solo_el_loco_stands_before_his_cave() -> void:
	ChainVariants.pin(ROCKY, &"cantera")
	var shell := _shell(LOCO_SEED)
	assert_lt(shell.island.get_index(), shell.session.get_index(), "the first island comes before the people")
	shell.travel.call(&"_relocate", ROCKY, 4)
	await wait_physics_frames(3)
	assert_lt(shell.island.get_index(), shell.session.get_index(), "and so does every later one")
	var loco := shell.session.find_child(LOCO, true, false) as Node2D
	assert_not_null(loco, "he waits on this key")
	var cave: Sprite2D = null
	for node: Node in shell.island.find_children(CAVE + "*", "Sprite2D", true, false):
		cave = node as Sprite2D
	assert_not_null(cave, "with his cave drawn")
	if loco == null or cave == null:
		return
	assert_eq(loco.global_position.y, cave.global_position.y, "on the very row it stands on")
	assert_true((cave.global_transform * cave.get_rect()).has_point(loco.global_position + Vector2.UP), "where its picture would hide him")
	assert_true(loco.is_greater_than(cave), "he is drawn after it")
