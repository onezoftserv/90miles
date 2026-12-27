extends GutTest
## a-la-medida (art-pass "Buildings at people's size", "Nobody is lost behind a building", "A porch
## under every roof"; npcs-dialogue "Who lives in a house stands before it"): every building is
## drawn as tall as it is beside a person and stands on its back edge; a tall picture goes see-through
## round whoever stands behind it and only then; a person placed at a house stands on its porch or
## beside it, never behind its wall. The 1-player cases run offline, through the game shell.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ART_DIR: String = "res://assets/art/structures/"
## A grown person's drawn height (docs/ART_RULES.md).
const PERSON_PX: float = 28.0
const TILE: float = 16.0
## The hull drawn over the freighter's camp is a ship's piece, not a house.
const NOT_A_HOUSE: Array[String] = ["res://scenes/art/casco_carguero.tscn"]
const CARIDAD: StringName = &"lighthouse_caridad"
const FAMILY: StringName = &"storm_family"
const SEEDS: Array[int] = [1, 2, 3, 7, 14]

var settings_path: String = UserTmp.path("test_a_la_medida_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(CoopSession.HOST_ID).player_input.enabled = false
	return shell


func _houses() -> Array[Sprite2D]:
	var seen: Dictionary[String, bool] = {}
	var houses: Array[Sprite2D] = []
	for scene: PackedScene in ShelterArtData.standard().shelters.values():
		if seen.has(scene.resource_path) or NOT_A_HOUSE.has(scene.resource_path):
			continue
		seen[scene.resource_path] = true
		houses.append(scene.instantiate() as Sprite2D)
	return houses


# --- the buildings -------------------------------------------------------------------------------

func test_every_building_is_as_tall_as_it_is_beside_a_person() -> void:
	for house: Sprite2D in _houses():
		add_child_autofree(house)
		var rect: Rect2 = house.get_rect()
		assert_gte(rect.size.y, PERSON_PX * 2.5, "%s: a roof over a grown person's door" % house.name)
		assert_eq(rect.end.y, 0.0, "%s stands on its foot" % house.name)
		assert_eq(rect.position.x, -rect.size.x / 2.0, "%s is centred on its foot" % house.name)
	var tower: Vector2 = (load(ART_DIR + "faro.png") as Texture2D).get_size()
	assert_gte(tower.y, PERSON_PX * 6.0, "a lighthouse is six people high")
	assert_eq((load(ART_DIR + "faro_apagado.png") as Texture2D).get_size(), tower, "lit or dark, one tower")


func test_a_porch_floor_lies_under_a_house_with_a_porch() -> void:
	var floors: int = 0
	for house: Sprite2D in _houses():
		add_child_autofree(house)
		var porch := house.get_node_or_null(^"Portal") as Sprite2D
		if porch == null:
			continue
		floors += 1
		assert_eq(porch.get_rect(), Rect2(-24.0, 0.0, 48.0, 48.0), "%s: the floor of its three by three roofed cells" % house.name)
		assert_lt(porch.z_index, -1, "%s: under the shadows and whoever stands on it" % house.name)
	assert_eq(floors, 7, "the family's, the fisherman's, the keeper's twice, the hotel's, the cave's and the yacht club's shed")


# --- nobody lost behind a building ---------------------------------------------------------------

func test_a_solo_player_behind_the_hut_shows_through_it() -> void:
	var shell := _shell()
	await wait_process_frames(2)
	var hut := shell.island.get_node(^"Shelter") as Sprite2D
	var shade := hut.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_not_null(shade, "the hut is tall enough to hide somebody")
	if shade == null:
		return
	var body := shell.session.body(CoopSession.HOST_ID)
	body.global_position = hut.global_position + Vector2(0.0, -TILE * 1.5)
	await wait_process_frames(2)
	var behind: PackedVector3Array = shade.points_behind()
	assert_true(_holds(behind, body.global_position), "whoever stands behind the wall is one of its points: %s" % [behind])
	var look := hut.material as ShaderMaterial
	assert_eq(look.get_shader_parameter(&"foot"), hut.global_position.y + SeeThrough.BEHIND_PX, "and it opens from its own foot on")
	body.global_position = hut.global_position + Vector2(0.0, TILE * 1.5)
	assert_false(_holds(shade.points_behind(), body.global_position), "in front of it, it stays whole")
	body.global_position = hut.global_position + Vector2(0.0, -TILE * 12.0)
	assert_false(_holds(shade.points_behind(), body.global_position), "and past its roof")


func _holds(points: PackedVector3Array, at: Vector2) -> bool:
	for point: Vector3 in points:
		if point.z > 0.0 and Vector2(point.x, point.y).distance_to(at) < 1.0:
			return true
	return false


func test_a_low_picture_never_goes_see_through() -> void:
	var low := Sprite2D.new()
	low.texture = load(ART_DIR + "workbench.png") as Texture2D
	add_child_autofree(low)
	assert_null(SeeThrough.over(low), "a bench hides nobody")
	var tall := Sprite2D.new()
	tall.texture = load(ART_DIR + "faro.png") as Texture2D
	add_child_autofree(tall)
	assert_not_null(SeeThrough.over(tall), "a tower does")
	assert_null(SeeThrough.over(tall), "once")


# --- the people of a house -----------------------------------------------------------------------

func test_who_lives_in_a_house_stands_before_it() -> void:
	for place: Array in [[CARIDAD, 4, &"keepers_house"], [FAMILY, 5, &"casa_de_la_familia"]]:
		var chain := GameState.content.get_entry(&"chains", place[0]) as ChainData
		for seed_value: int in SEEDS:
			var island := IslandGenerator.generate(seed_value, place[1], chain)
			var hidden: Array[Vector2i] = NpcPlacement.hidden_cells(island.built)
			assert_false(hidden.is_empty(), "%s seed %d: the house hides some ground" % [place[0], seed_value])
			var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, place[2])
			var stood: Array[Vector2i] = []
			for person: int in 3:
				var cell: Vector2i = NpcPlacement.cell_for(island.built, anchor, stood)
				assert_ne(cell, NpcPlacement.NO_CELL, "%s seed %d: somewhere to stand" % [place[0], seed_value])
				assert_false(hidden.has(cell), "%s seed %d: %s is not behind the wall" % [place[0], seed_value, cell])
				assert_lte(maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)), 2, "%s seed %d: and still at home" % [place[0], seed_value])
				stood.append(cell)


func test_an_island_with_no_roof_hides_nothing() -> void:
	var chain := GameState.content.get_entry(&"chains", &"reef_traps") as ChainData
	var built: IslandLayout = IslandGenerator.generate(SEEDS[0], 3, chain).built
	for cell: Vector2i in NpcPlacement.hidden_cells(built):
		assert_false(built.shelter_cells.has(cell), "a roofed cell is never hidden by its own roof")
	assert_eq(NpcPlacement.hidden_cells(built).is_empty(), built.shelter_cells.is_empty(), "no roof, nothing hidden")
