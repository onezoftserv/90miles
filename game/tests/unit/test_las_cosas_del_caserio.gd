extends GutTest
## las-cosas-del-caserio (art-pass "No two houses alike", "What people brought", "The village's dock"):
## the fishing village's three houses in three coats, the middle one still the raft's; the wrecked dock
## over the water; the wedding's arch, table and radio and the queue's jugs and list, gone with their
## people. Drawing only. The shell tests play with exactly 1 player, offline.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HOUSE_SCENE: PackedScene = preload("res://scenes/art/casa_pescador.tscn")
const BODA: PackedScene = preload("res://scenes/art/la_boda_look.tscn")
const COLA: PackedScene = preload("res://scenes/art/la_cola_look.tscn")
const ART_DIR: String = "res://assets/art/structures/"
const COAST: StringName = &"coast_cay"
const VILLAGE: StringName = &"caserio"
const TILE: float = 16.0
## How far (tiles) everyone of a set piece stands from where Ramón ties his boat.
const BOAT_CLEAR_TILES: float = 4.0

var settings_path: String = UserTmp.path("test_las_cosas_del_caserio_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(120.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	SetPieceSites.hold_off()
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _look(scene: PackedScene) -> SetPiecePeople:
	var look := scene.instantiate() as SetPiecePeople
	add_child_autofree(look)
	return look


# --- the houses ----------------------------------------------------------------------------------

func test_each_place_in_the_street_has_its_coat() -> void:
	var house := HOUSE_SCENE.instantiate() as VillageHouse
	add_child_autofree(house)
	var seen: Dictionary[String, bool] = {}
	for place: int in house.coats.size():
		house.take_place(place)
		seen[house.texture.resource_path] = true
		assert_eq(house.texture.get_size(), Vector2(80.0, 84.0), "on the same foot")
		var windows := house.get_node(^"WindowLights") as WindowLights
		assert_eq(windows.lit_pixels().size(), 80, "coat %d: its window lights whole" % place)
	assert_eq(seen.size(), 3, "three houses, three coats")
	house.take_place(1)
	assert_eq(house.texture.resource_path, ART_DIR + "casa_pescador.png", "the middle one is the one whose raft has pictures")
	house.take_place(3)
	assert_eq(house.texture, house.coats[0], "past the last they start again")


# --- what they brought ---------------------------------------------------------------------------

func test_the_wedding_has_an_arch_behind_them_a_table_and_music() -> void:
	var look := _look(BODA)
	assert_eq(look.props.size(), 3)
	var arch: Sprite2D = look.props[0]
	assert_eq(arch.texture.resource_path, ART_DIR + "boda_arco.png")
	for figure: BalseroMate in look.figures:
		assert_lt(arch.position.y, figure.position.y, "sorted behind everyone")
	for prop: Sprite2D in look.props:
		assert_true(prop.is_in_group(&"art_view"))
		assert_almost_eq(prop.offset.y + prop.texture.get_height(), SetPiecePeople.FOOT_PX, 0.01, "stands where the feet are")
	for choice: StringName in [&"", &"quedarse", &"brindar", &"felicitarlos"]:
		look.show_state(choice)
		assert_true(look.visible, "the party goes on")


func test_the_queue_has_a_vessel_each_a_kept_turn_and_the_list() -> void:
	var look := _look(COLA)
	assert_eq(look.props.size(), look.figures.size() + 2, "one a head, the stone that keeps a turn, the list")
	var last: float = 0.0
	for figure: BalseroMate in look.figures:
		last = maxf(last, figure.position.y)
	assert_gt(look.props[3].position.y, last, "the turn is kept at the end of the line")
	assert_eq(look.props[4].texture.resource_path, ART_DIR + "cola_lista.png")
	look.show_state(&"organizarla")
	assert_false(look.visible, "they go home with their jugs")
	for prop: Sprite2D in look.props:
		assert_false(prop.is_visible_in_tree())


func test_a_look_with_no_things_is_only_people() -> void:
	var look := SetPiecePeople.new()
	look.looks = [&"balsero_viejo"]
	look.places = PackedVector2Array([Vector2.ZERO])
	add_child_autofree(look)
	assert_eq(look.figures.size(), 1)
	assert_eq(look.props.size(), 0)


# --- exactly 1 player, offline -------------------------------------------------------------------

func test_alone_in_the_village_the_street_the_dock_and_the_party() -> void:
	ChainVariants.pin(COAST, VILLAGE)
	for piece: StringName in [&"the_wedding", &"la_cola"]:
		SetPieceSites.pin(piece, true)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	shell.island.with_creatures = false
	shell.travel.travel(COAST)
	await wait_process_frames(4)
	shell.session.body(1).player_input.enabled = false
	var island: SandbarIsland = shell.island
	var worn: Array[String] = []
	for house_name: String in ["Shelter", "Shelter2", "Shelter3"]:
		worn.append((island.get_node(NodePath(house_name)) as Sprite2D).texture.resource_path.get_file())
	assert_eq(worn, ["casa_pescador_azul.png", "casa_pescador.png", "casa_pescador_guano.png"] as Array[String], "north to south")
	var decor := island.get_node(^"Decor") as DecorView
	var docks: Array[Dictionary] = island.built.decor.filter(func(entry: Dictionary) -> bool: return entry["decor_id"] == &"muelle")
	assert_eq(docks.size(), 1)
	var dock: Vector2i = docks[0]["cell"]
	var piece: Dictionary = decor.piece_for(docks[0])
	# barcos-de-verdad: it stands on its piles (Pier), a swimmer passes under it, and only its land end is flat.
	assert_eq(piece["kind"], DecorView.PIECE_UPRIGHT)
	var laid: Array[Node] = get_tree().get_nodes_in_group(Pier.GROUP).filter(func(node: Node) -> bool: return island.is_ancestor_of(node))
	assert_eq(laid.size(), 1, "one dock laid")
	var boards: Rect2 = (laid[0] as Pier).boards_rect()
	var end := Vector2i(floori((boards.position.x - island.global_position.x) / TILE), dock.y)
	assert_true(TerrainQuery.is_water(island.built.terrain.terrain_at(end)), "its far end stands in the sea")
	assert_false(TerrainQuery.is_water(island.built.terrain.terrain_at(dock)), "and its near end on land")
	for site_name: String in ["SetPiece_the_wedding", "SetPiece_la_cola"]:
		var site := shell.session.get_node_or_null(NodePath(site_name)) as SetPieceSite
		assert_not_null(site, site_name)
		if site == null:
			continue
		for prop: Sprite2D in (site.look as SetPiecePeople).props:
			var cell := Vector2i((prop.global_position / TILE).floor())
			assert_false(TerrainQuery.is_water(island.built.terrain.terrain_at(cell)), "%s: %s on dry land" % [site_name, prop.name])
			assert_false(island.built.shelter_cells.has(cell), "%s: %s not in a house" % [site_name, prop.name])
		# el-que-no-tenia-bote: a guest stood in the bay, and the party stood round Ramón's boat.
		for figure: BalseroMate in (site.look as SetPiecePeople).figures:
			var cell := Vector2i((figure.global_position / TILE).floor())
			assert_false(TerrainQuery.is_water(island.built.terrain.terrain_at(cell)), "%s: %s on dry land" % [site_name, figure.name])
			assert_gt(figure.global_position.distance_to(IslandLayout.cell_center(island.built.route_starts[&"esperanza_ii"])), BOAT_CLEAR_TILES * TILE, "%s: %s leaves Ramón's boat alone" % [site_name, figure.name])
