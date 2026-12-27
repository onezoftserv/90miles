extends GutTest
## lo-que-el-ciclon-se-lleva with exactly 1 player, offline: no site is laid out of sight on any island with a
## bench, every sign and every building opens round who is behind it, the hurricane is seen to take what it takes,
## what is tied down looks it, and what the storm leaves is uncovered by the sea.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const TILE: float = 16.0
const CHAIN: StringName = &"storm_family"
## The storm key's own walk and clock.
const STORM := preload("res://tests/unit/test_el_ciclon_solo.gd")
const BOAT: StringName = &"bote_familia"
const LAND_S: float = 20.0
const STEP_S: float = 1.0 / 12.0
## Island id, journey index, run seed and variant: every kind of ground a bench stands on, the rental shack's too.
const BENCHES: Array[Array] = [
	[&"sandbar", 1, 1, &""], [&"sandbar", 1, 1, &"gemelos"], [&"coast_cay", 2, 1, &""], [&"coast_cay", 2, 1, &"caserio"],
	[&"storm_family", 5, 1, &"hotel"], [&"storm_family", 5, 2, &"hotel"], [&"reef_traps", 3, 4, &""], [&"reef_traps", 3, 4, &"hoyo"],
]
## The islands whose buildings hide somebody, one of each kind the game draws.
const HOUSES: Array[Array] = [
	[&"sandbar", 1, 3, &""], [&"cayo_sin_norte", 7, 3, &""], [&"coast_cay", 2, 3, &""], [&"coast_cay", 2, 3, &"caserio"],
	[&"mangrove_maze", 3, 5, &""], [&"lighthouse_caridad", 4, 3, &""], [&"lighthouse_caridad", 4, 3, &"apagado"], [&"rock_colony", 4, 3, &""],
	[&"storm_family", 5, 3, &""], [&"storm_family", 5, 3, &"hotel"], [&"wreck_freighter", 5, 3, &""], [&"wreck_freighter", 5, 6, &"yates"],
]
## As much of a thing a tile big as may be under a picture before it is out of sight, and over one before it hides it.
const SEEN: float = 0.35

var settings_path: String = UserTmp.path("test_lo_que_el_ciclon_se_lleva_solo.cfg")
# Each picture's pixels, by path.
var _images: Dictionary[String, Image] = {}


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	HurtCues.reduce_flashes = false
	if RunSave.enabled:
		RunSave.new(Perfil.path_beside(settings_path)).forget()
		RunSave.enabled = false
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	return session


func _solo_shell(run_seed: int) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return run_seed
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


# --- nothing is laid out of sight ----------------------------------------------------------------

# An island drawn without its ground's paint.
func _island(place: Array) -> SandbarIsland:
	ChainVariants.unpin_all()
	ChainVariants.pin(place[0], place[3])
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = IslandSource.resolve(place[0], place[1], place[2])["layout"]
	for view: String in ["Terrain", "Growth", "Wildlife"]:
		island.get_node(view).free()
	add_child(island)
	return island


# Every picture that stands on `island`, each [name, pixels, its corner, its foot].
func _standing(island: SandbarIsland) -> Array[Array]:
	var found: Array[Array] = []
	for piece: Node in _buildings(island) + island.get_node("Decor/%s" % DecorView.PIECES_NAME).get_children():
		var sprite := piece as Sprite2D
		if sprite != null and sprite.texture != null:
			found.append([String(sprite.name), _pixels(sprite.texture), sprite.global_position + sprite.get_rect().position, sprite.global_position.y + sprite.get_rect().end.y])
	var art: StructureArtData = StructureArtData.standard()
	var stills: Array[Array] = []
	for palm: Vector2i in island.built.palms:
		for look: int in art.palm_look_count():
			stills.append(["palm", palm, art.palm_texture(look)])
	for entry: Dictionary in island.built.signs:
		if DecorArtData.standard().words_on(island.built, entry) == DecorArtData.NOWHERE:
			stills.append(["sign", entry["cell"], art.sign_texture((entry["sign"] as IslandSignData).look)])
	for still: Array in stills:
		var foot: Vector2 = IslandLayout.cell_center(still[1])
		var texture: Texture2D = still[2]
		found.append(["%s %s" % [still[0], still[1]], _pixels(texture), foot + StructureArt.frame_offset(texture.get_size()), foot.y])
	return found


func _buildings(island: SandbarIsland) -> Array[Node]:
	var found: Array[Node] = []
	for child: Node in island.get_children():
		if String(child.name).begins_with(SandbarIsland.SHELTER_NAME):
			found.append_array([child] if child is Sprite2D else child.get_children().filter(func(piece: Node) -> bool: return piece is Sprite2D))
	return found


func _pixels(texture: Texture2D) -> Image:
	if not _images.has(texture.resource_path):
		_images[texture.resource_path] = ArtChecks.read_png(texture.resource_path)
	return _images[texture.resource_path]


# How much of a thing a tile big on `cell` lies under or over `picture`, 0 to 1.
func _share(picture: Array, cell: Vector2i) -> float:
	var image: Image = picture[1]
	var hit: int = 0
	for y: int in int(TILE):
		for x: int in int(TILE):
			var at := Vector2i((IslandLayout.cell_center(cell) + Vector2(x - TILE / 2.0, -y - 1.0) - (picture[2] as Vector2)).floor())
			if at.x >= 0 and at.y >= 0 and at.x < image.get_width() and at.y < image.get_height() and image.get_pixelv(at).a > 0.5:
				hit += 1
	return hit / (TILE * TILE)


## solo1-1: whatever a lone player in reach of a bench asks it for, the site is where they see it.
func test_solo_no_site_is_laid_behind_a_picture() -> void:
	var fire := GameState.content.get_entry(&"recipes", &"fire") as RecipeData
	for place: Array in BENCHES:
		var island: SandbarIsland = _island(place)
		var built: IslandLayout = island.built
		var bench: Vector2 = IslandLayout.cell_center(built.workbench)
		assert_gte(built.workbench.x, 0, "%s has a bench" % [place])
		built.terrain.covered = CoveredGround.of(built)
		var spots: Dictionary[Vector2i, Vector2] = {}
		for y: int in range(-60, 61, 6):
			for x: int in range(-60, 61, 6):
				var at: Vector2 = bench + Vector2(x, y)
				if Workbench.reaches(bench, at) and IslandLayout.WALKABLE.has(built.terrain.terrain_at(SitePlacer.cell_at(at))):
					for cell: Vector2i in SitePlacer.free_cell(at, built.workbench, fire, built.terrain, [] as Array[Vector2]):
						spots[cell] = at
		assert_gt(spots.size(), 3, "%s: there is room round it" % [place])
		for picture: Array in _standing(island):
			for cell: Vector2i in spots:
				if IslandLayout.cell_center(cell).y <= picture[3]:
					assert_lt(_share(picture, cell), SEEN, "%s: from %s the site goes to %s, by %s" % [place, spots[cell], cell, picture[0]])
		remove_child(island)
		island.free()


## The first fire of a run, on both shapes of the first cay, as the bench lays it.
func test_solo_the_first_fire_is_not_behind_the_sign() -> void:
	for shape: StringName in [&"", &"gemelos"]:
		ChainVariants.unpin_all()
		ChainVariants.pin(&"sandbar", shape)
		NetManager.start_solo()
		var shell: GameShell = _solo_shell(2)
		var built: IslandLayout = shell.island.built
		var bench := shell.session.get_node(NodePath(SandbarIsland.BENCH_NAME)) as Workbench
		var south: Vector2i = built.workbench + Vector2i.DOWN
		assert_true(built.signs.any(func(entry: Dictionary) -> bool: return entry["cell"] == south + Vector2i.DOWN), "the sign two cells south of the bench")
		shell.session.body(1).global_position = shell.session.to_global(IslandLayout.cell_center(south))
		assert_true(shell.session._place_site(shell.session.body(1), GameState.content.get_entry(&"recipes", &"fire") as RecipeData, bench))
		var site := get_tree().get_nodes_in_group(BuildSite.GROUP).filter(func(node: Node) -> bool: return (node as BuildSite).recipe.id == &"fire")[0] as BuildSite
		assert_ne(SitePlacer.cell_at(site.position), south, "'%s': not between the bench and the sign" % shape)
		assert_eq(absi(SitePlacer.cell_at(site.position).x - south.x), 1, "beside it")
		remove_child(shell)
		shell.free()


## The press after the order goes to the site that lies beside whoever ordered it, from right against the bench too;
## with nothing for it, and once it is built, the bench answers.
func test_solo_the_press_after_the_order_is_the_sites() -> void:
	for shape: StringName in [&"", &"gemelos"]:
		ChainVariants.unpin_all()
		ChainVariants.pin(&"sandbar", shape)
		NetManager.start_solo()
		var shell: GameShell = _solo_shell(2)
		var bench := shell.session.get_node(NodePath(SandbarIsland.BENCH_NAME)) as Workbench
		var body := shell.session.body(1)
		var things: Array[Interactable] = [bench.interactable]
		for far: float in [10.0, 16.0]:
			body.global_position = bench.global_position + Vector2(0.0, far)
			if far == 10.0:
				assert_true(shell.session._place_site(body, GameState.content.get_entry(&"recipes", &"fire") as RecipeData, bench))
				var laid := get_tree().get_nodes_in_group(BuildSite.GROUP).filter(func(node: Node) -> bool: return (node as BuildSite).recipe.id == &"fire")[0] as BuildSite
				things.append(laid.interactable)
			body.inventory.remove_id(&"driftwood", body.inventory.count_id(&"driftwood"))
			body.inventory.remove_id(&"dry_grass", body.inventory.count_id(&"dry_grass"))
			assert_same(InteractionPicker.pick(body.global_position, things, body), bench.interactable, "'%s', %d px off with empty hands: the bench" % [shape, far])
			body.inventory.add(&"driftwood", 3)
			assert_same(InteractionPicker.pick(body.global_position, things, body), things[1], "with the wood: the site")
		var site := things[1].get_parent() as BuildSite
		body.inventory.add(&"dry_grass", 1)
		site.deposit(body)
		assert_true(site.inputs_complete())
		assert_same(InteractionPicker.pick(body.global_position, things, body), things[1], "and to build it")
		remove_child(shell)
		shell.free()


## A second thing goes neither right behind the first nor right before it, while there is room.
func test_solo_what_is_built_does_not_hide_what_is_built() -> void:
	var catcher := GameState.content.get_entry(&"recipes", &"rain_catcher") as RecipeData
	var ground := TerrainQuery.new()
	var fire_at := Vector2i(10, 10)
	var taken: Array[Vector2] = [IslandLayout.cell_center(fire_at)]
	for beside: Vector2i in [Vector2i.UP, Vector2i.DOWN]:
		var laid: Array[Vector2i] = SitePlacer.free_cell(IslandLayout.cell_center(fire_at + beside), Vector2i(-9, -9), catcher, ground, taken)
		assert_eq(laid.size(), 1)
		assert_false(laid[0].x == fire_at.x and absi(laid[0].y - fire_at.y) <= 1, "asked from %s: %s" % [fire_at + beside, laid])
	# With room nowhere else it is still built.
	var walls := GridTerrain.new()
	walls.default_terrain = DataEnums.Terrain.DEEP
	walls.set_cell(fire_at + Vector2i.UP, DataEnums.Terrain.BEACH)
	assert_eq(SitePlacer.free_cell(IslandLayout.cell_center(fire_at + Vector2i.UP), Vector2i(-9, -9), catcher, walls, taken), [fire_at + Vector2i.UP] as Array[Vector2i])


# --- nothing is lost behind a board or a wall --------------------------------------------------------

## A person, a fire and a fish right behind a sign show through it, whatever it looks like and however it is sorted.
func test_solo_a_sign_hides_nobody_and_nothing() -> void:
	var session: CoopSession = _session()
	var body: PlayerBody = session.body(1)
	var fire: Node2D = SitePlacer.make_structure(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, "Fire", Vector2.ZERO, session.climate, true)
	session.add_child(fire)
	var fish: WorldItem = session.spawn_pickup(&"fish_raw", 1, Vector2.ZERO)
	var looks: Array[StringName] = [&""]
	looks.append_array(StructureArtData.standard().sign_looks.keys())
	for look: StringName in looks:
		for depth: float in ([0.0, DecorArtData.DEEP_PX] if look.is_empty() else [0.0]):
			var board := IslandSign.new()
			board.look = look
			board.position = Vector2(400.0, 400.0)
			(board.get_node(^"Look") as StructureLook).depth = depth
			session.add_child(board)
			var drawn := board.get_node(^"Look") as StructureLook
			drawn.step()
			var through := drawn.still.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
			assert_not_null(through, "'%s'" % look)
			if through == null:
				continue
			var tall: float = drawn.still.texture.get_height()
			for past: float in [1.0, 6.0, tall - depth - 1.0]:
				var spot: Vector2 = board.position + Vector2(4.0, -depth - past)
				for thing: Node2D in [body, fire, fish]:
					thing.global_position = session.to_global(spot)
				SeeThrough._looked_at_ms = -1
				var told: String = "'%s', sorted %d px back: %d px past it" % [look, int(depth), int(past)]
				assert_eq(through.points_behind().size(), 2, "%s: the player and the fire" % told)
				assert_eq(through.finds_behind().size(), 1, "%s: the fish" % told)
			for clear: float in [2.0, -tall - 1.0]:
				body.global_position = session.to_global(board.position + Vector2(4.0, clear))
				fire.global_position = body.global_position
				assert_eq(through.points_behind().size(), 0, "'%s': whole for who stands clear of it" % look)
			board.free()


## solo4-3: every building the game draws opens from the first pixel past its foot, where it is drawn over whoever is there.
func test_solo_every_building_opens_at_its_first_pixel() -> void:
	var body: PlayerBody = _session().body(1)
	var seen: Dictionary[String, bool] = {}
	for place: Array in HOUSES:
		var island: SandbarIsland = _island(place)
		var walls: Array[Node] = _buildings(island)
		for piece: Node in island.get_node("Decor/%s" % DecorView.PIECES_NAME).get_children():
			if piece is Sprite2D and (piece as Sprite2D).texture != null and (piece as Sprite2D).get_rect().size.y >= SeeThrough.TALL_PX:
				walls.append(piece)
		for wall: Sprite2D in walls:
			if wall.z_index != 0 or wall.get_rect().size.y < SeeThrough.TALL_PX or not wall.is_visible_in_tree():
				continue
			seen[wall.texture.resource_path.get_file()] = true
			var through := wall.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
			assert_not_null(through, "%s: %s" % [place, wall.name])
			if through == null:
				continue
			for past: float in [0.5, 1.0, 4.0, 7.0, 8.0, 16.0]:
				body.global_position = wall.global_position + Vector2(wall.get_rect().get_center().x, -past)
				assert_true(_opens(through, body), "%s: %s, %s px past its foot" % [place, wall.name, past])
		remove_child(island)
		island.free()
	assert_gt(seen.size(), 12, "%s" % [seen.keys()])


# Whether `through`'s picture has a hole round `body`, as its shader reads what it is given.
func _opens(through: SeeThrough, body: PlayerBody) -> bool:
	through.look_behind()
	var look := (through.get_parent() as CanvasItem).material as ShaderMaterial
	var foot: float = look.get_shader_parameter(&"foot")
	var points: Variant = look.get_shader_parameter(&"seen")
	return points is PackedVector3Array and Array(points).any(func(point: Vector3) -> bool:
		return point.z > 0.0 and Vector2(point.x, point.y).is_equal_approx(body.global_position) and foot > point.y + SeeThrough.BEHIND_PX)


# --- what the storm takes ------------------------------------------------------------------------

# A solo shell on the storm key with the sky's clock stopped; null when it did not land there.
func _on_the_key() -> GameShell:
	Journey.use(STORM.storm_journey())
	ChainVariants.pin(CHAIN, &"")
	var shell: GameShell = _solo_shell(STORM.RUN_SEED)
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return STORM.on_the_key(shell), LAND_S)
	assert_true(STORM.on_the_key(shell), "the lone player lands on the storm key")
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


# The lone player stands at `at` and their camera is there.
func _stand(shell: GameShell, at: Vector2) -> void:
	var body := shell.session.body(1)
	body.global_position = at
	body.camera.reset_smoothing()
	await wait_process_frames(2)
	body.camera.force_update_scroll()


static func _taken(shell: GameShell) -> Array[StormTaken]:
	var found: Array[StormTaken] = []
	for node: Node in shell.session.get_children():
		if node is StormTaken and not node.is_queued_for_deletion():
			found.append(node as StormTaken)
	return found


static func _site_look(shell: GameShell) -> CanvasItem:
	return shell.session.get_node_or_null(NodePath("%s/%s" % [SandbarIsland.RAFT_SITE_NAME, StructureLook.NODE_NAME])) as CanvasItem


static func _boat(shell: GameShell) -> RouteSighting:
	return (shell.session.get_node(^"Routes") as IslandRoutes).sightings.get(BOAT) as RouteSighting


## The host stands the camp piece `id` on the first dry cell near the raft's site with nothing on it; null with none.
static func by_the_raft(shell: GameShell, id: StringName) -> Node2D:
	var terrain := shell.session.terrain
	var site: Vector2i = shell.island.built.raft_site
	for far: int in range(2, 9):
		for step: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
			var at: Vector2 = IslandLayout.cell_center(site + step * far)
			var free: bool = not shell.session.entities.get_children().any(func(node: Node) -> bool: return node is Node2D and (node as Node2D).position == at)
			if free and not TerrainQuery.is_water(terrain.terrain_at(site + step * far)) and not RaftBed.under(terrain, site).has(site + step * far):
				return shell.session.spawn_structure(GameState.content.get_entry(&"recipes", id) as RecipeData, at)
	return null


## solo4-2: the raft, the catcher and the still are seen going, the site after them; the rule waits for none of it.
func test_solo_the_hurricane_is_seen_to_take_the_raft_and_the_catchers() -> void:
	var shell: GameShell = await _on_the_key()
	var raft: Raft = STORM._build_raft(shell)
	var catcher: Node2D = by_the_raft(shell, &"rain_catcher")
	var still := by_the_raft(shell, &"destilador") as SolarStill
	assert_not_null(raft)
	assert_not_null(catcher)
	assert_not_null(still)
	if raft == null or catcher == null or still == null:
		return
	await _stand(shell, raft.global_position)
	still.set_physics_process(false)
	still.cups = 1
	still.dripping = true
	var stood: Vector2 = still.position + PropLook.top_left(PropLook.frame_of(SolarStill.ART, &"one").get_size(), SolarStill.ART_FOOT_PX)
	STORM._turn(shell, STORM.WARNING_S - 0.5)
	await wait_process_frames(2)
	assert_eq(_taken(shell).size(), 0)
	STORM._turn(shell, 1.0)
	assert_true(STORM._gone(raft), "taken in the moment it always was")
	assert_true(STORM._gone(catcher))
	assert_true(STORM._gone(still))
	var site := shell.session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)) as BuildSite
	assert_true(site != null and site.interactable.enabled, "and the new site can be used at once")
	var going: Array[StormTaken] = _taken(shell)
	assert_eq(going.size(), 3, "the raft, the catcher and the still are drawn going")
	# A still draws itself, so it had no picture to copy and blinked out.
	var stills: Array[StormTaken] = going.filter(func(one: StormTaken) -> bool: return one.pieces[0].picture == PropLook.frame_of(SolarStill.ART, &"one"))
	assert_eq(stills.size(), 1, "the still as it stood, without its drop")
	if stills.size() == 1:
		var whole: StormTaken.Piece = stills[0].pieces[0]
		assert_eq(whole.from - (whole.part.size / 2.0).floor(), stood, "from the very spot it stood on")
	assert_false(_site_look(shell).visible, "with no empty site under the raft")
	var wreck: StormTaken = null
	for one: StormTaken in going:
		one.set_process(false)
		if wreck == null or one.pieces.size() > wreck.pieces.size():
			wreck = one
	assert_gt(wreck.pieces.size(), 10, "it comes apart")
	assert_true(wreck.get_viewport_rect().intersects(wreck.busy_rect()))
	var terrain := shell.session.terrain
	for piece: StormTaken.Piece in wreck.pieces:
		assert_eq(piece.to, piece.to.round(), "whole pixels")
		assert_true(TerrainQuery.is_water(terrain.terrain_at(CreatureNav.cell_of(piece.to))), "into the sea: %s to %s" % [piece.from / TILE, piece.to / TILE])
	var steps: int = 0
	while steps < 40 and _taken(shell).any(func(one: StormTaken) -> bool: return one.is_in_group(StormTaken.GROUP)):
		assert_false(_site_look(shell).visible and wreck.is_in_group(StormTaken.GROUP), "no site under what is left of the raft, step %d" % steps)
		for one: StormTaken in _taken(shell):
			one.step(STEP_S)
		steps += 1
	assert_between(steps * STEP_S, 1.2, StormTaken.LONGEST_S, "in about a second and a half")
	assert_true(_site_look(shell).visible, "then the empty site shows")


## Nothing is made of what no screen has in view, and the site is there when they come back.
func test_solo_what_is_out_of_the_picture_goes_unseen() -> void:
	var shell: GameShell = await _on_the_key()
	var raft: Raft = STORM._build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	await _stand(shell, raft.global_position + Vector2(0.0, 900.0))
	STORM._turn(shell, STORM.WARNING_S + 1.0)
	assert_true(STORM._gone(raft))
	assert_eq(_taken(shell).size(), 0)
	assert_true(_site_look(shell).visible)
	shell.hud.hurricane_watch.step()
	assert_true(shell.hud.hurricane_watch.told.has(HurricaneWatch.STARTED), "with nothing to see going, the line waits for nothing")


## The storm's bar and the player's line come once the raft has gone: the bubble hangs down over a raft at their feet as
## well. And the joke about the storm comes after what to do about it.
func test_solo_the_bar_and_the_line_wait_for_what_goes() -> void:
	var shell: GameShell = await _on_the_key()
	var raft: Raft = STORM._build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	var bar: StormBar = shell.hud.storm_bar
	var watch: HurricaneWatch = shell.hud.hurricane_watch
	var album := AlbumKeeper.of(shell.session)
	for own: Node in [bar, watch, album]:
		own.set_process(false)
	watch.step()
	AlbumRig.hush(album)
	album.perfil.album_seen = PackedStringArray()
	# The raft right under the bar's place, and the player's bubble over it.
	var by_it: Vector2 = raft.global_position
	await _stand(shell, by_it + Vector2(0.0, 56.0))
	STORM._turn(shell, STORM.WARNING_S + 0.5)
	var wreck: StormTaken = _taken(shell)[0]
	wreck.set_process(false)
	bar.step()
	watch.step()
	assert_true(bar.plate.get_global_rect().intersects(wreck.busy_rect()), "the bar would lie over it")
	assert_false(bar.shown, "so it waits")
	assert_false(watch.told.has(HurricaneWatch.STARTED), "and so does the line")
	# North of the raft the bar is free to come, and leaves the bubble no room but under their feet.
	for off: Vector2 in [Vector2(0.0, -80.0), Vector2(32.0, -64.0), Vector2(-32.0, -48.0)]:
		await _stand(shell, by_it + off)
		watch.step()
		album.step(AlbumKeeper.LOOK_S)
		assert_false(watch.told.has(HurricaneWatch.STARTED), "nor does it hang over it, from %s" % off)
	# The world runs faster while a party rests, and what goes does not: they wait for it, not for the storm's clock.
	await _stand(shell, by_it + Vector2(0.0, 56.0))
	STORM._turn(shell, StormTaken.LONGEST_S)
	var steps: int = 0
	while steps < 20 and wreck.is_in_group(StormTaken.GROUP):
		bar.step()
		watch.step()
		assert_false(bar.shown or watch.told.has(HurricaneWatch.STARTED), "still going")
		# Frames of a fifth of a second.
		wreck.step(0.2)
		album.step(0.2)
		steps += 1
	assert_gt(steps, 5)
	album.step(AlbumKeeper.LOOK_S)
	assert_eq(album.said, [] as Array[String], "the joke does not come first, not even in the frame that the raft is gone")
	bar.step()
	watch.step()
	assert_true(bar.shown)
	assert_eq(watch.told.back(), HurricaneWatch.STARTED, "told a moment later, once")
	album.step(AlbumKeeper.LOOK_S)
	assert_eq(album.said, [] as Array[String], "nor over what to do about it")
	AlbumRig.free_bubble(album)
	album.step(AlbumKeeper.LOOK_S)
	assert_true(album.perfil.has_seen(&"el_ciclon"), "but it comes")


## duo4-11: the family's boat drifts out over the sea before it is gone; whoever comes after sees none.
func test_solo_the_boat_nobody_tied_drifts_out() -> void:
	var shell: GameShell = await _on_the_key()
	var boat: RouteSighting = _boat(shell)
	assert_not_null(boat)
	if boat == null:
		return
	await _stand(shell, boat.global_position + Vector2(48.0, 0.0))
	var look := boat.get_node(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	look.set_process(false)
	look.step(RouteSightingLook.SEEN_AFTER_S + 0.1)
	assert_true(look.visible, "moored")
	var from: Vector2 = look.position
	STORM._turn(shell, STORM.WARNING_S + 1.0)
	assert_eq(boat.stage(), RouteSighting.Stage.GONE)
	assert_false(boat.enabled, "nobody can use it any more")
	var far: float = 0.0
	var seconds: float = 0.0
	while seconds < 5.0:
		look.step(STEP_S)
		seconds += STEP_S
		if not look.visible:
			break
		assert_eq(look.position, look.position.round())
		far = maxf(far, look.position.distance_to(from))
	assert_between(seconds, 1.0, 2.0, "a second and a half")
	assert_gt(far, 48.0, "well out to sea")
	var late := RouteSightingLook.create()
	boat.add_child(late)
	late.set_process(false)
	late.step(0.0)
	assert_false(late.visible, "a look that comes later shows no boat")


## solo4-6: the tarp goes on in a puff, and a boat found tied has none.
func test_solo_the_tarp_goes_on_in_a_puff() -> void:
	var shell: GameShell = await _on_the_key()
	var boat: RouteSighting = _boat(shell)
	assert_not_null(boat)
	if boat == null:
		return
	var look := boat.get_node(NodePath(RouteSightingLook.NODE_NAME)) as RouteSightingLook
	look.set_process(false)
	look.step(RouteSightingLook.SEEN_AFTER_S + 0.1)
	var open: StringName = look.animation
	assert_eq(look.find_children("*", "BuildPuff", true, false).size(), 0)
	assert_true((shell.session.get_node(^"Routes") as IslandRoutes).tie_against_storm(BOAT))
	look.step(STEP_S)
	assert_ne(look.animation, open, "covered and roped")
	assert_eq(_puffs(look), RouteSightingLook.PUFFS_AT.size(), "in a puff, in that same frame")
	assert_true(look.get_children().all(func(node: Node) -> bool: return not node is BuildPuff or (node as BuildPuff).half), "its dust, and not the knocks of something built")
	look.step(STEP_S)
	assert_eq(_puffs(look), RouteSightingLook.PUFFS_AT.size(), "one")
	var late := RouteSightingLook.create()
	boat.add_child(late)
	late.set_process(false)
	for i: int in 30:
		late.step(STEP_S)
	assert_eq(late.animation, look.animation)
	assert_eq(_puffs(late), 0, "a boat found tied has none")


static func _puffs(look: Node) -> int:
	var found: int = 0
	for node: Node in look.get_children():
		found += int(node is BuildPuff and not node.is_queued_for_deletion())
	return found


## solo4-4: the ropes of a tied raft, on every shape of the storm key; none before it is tied.
func test_solo_a_tied_raft_is_roped_to_pegs_on_land() -> void:
	var shell: GameShell = await _on_the_key()
	var raft: Raft = STORM._build_raft(shell)
	assert_not_null(raft)
	if raft == null:
		return
	var look := raft.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	assert_null(look.moorings, "loose")
	assert_true(STORM._tie(shell, raft))
	look.step()
	assert_not_null(look.moorings)
	if look.moorings == null:
		return
	assert_gt(look.moorings.ropes.size(), 1, "roped")
	STORM._turn(shell, STORM.WARNING_S + STORM.STORM_S / 2.0)
	look.step()
	assert_gt(look.moorings.ropes.size(), 1, "through the surge")
	for place: Array in [[CHAIN, 5, 1, &""], [CHAIN, 5, 2, &""], [CHAIN, 5, 21, &""], [CHAIN, 5, 1, &"hotel"], [CHAIN, 5, 21, &"hotel"]]:
		var island: SandbarIsland = _island(place)
		var built: IslandLayout = island.built
		var at: Vector2 = IslandLayout.cell_center(built.raft_site)
		var data: StructureArtData = StructureArtData.standard()
		var side: int = RaftBed.side(built.terrain, built.raft_site)
		var size: Vector2 = data.raft.get_frame_texture(StructureArt.RAFT_WHOLE, 0).get_size()
		var middle: Vector2 = StructureArt.frame_offset(size) + size / 2.0 + data.look_offset(StructureArt.KIND_RAFT, side) + Vector2(0.0, StructureArt.land_drop(built.terrain, built.raft_site, side))
		var ropes: Array[Array] = RaftMoorings.laid(built.terrain, at, middle)
		assert_gt(ropes.size(), 1, "%s: at least two ropes hold it" % [place])
		for rope: Array in ropes:
			assert_false(TerrainQuery.is_water(built.terrain.terrain_at(CreatureNav.cell_of(at + (rope[1] as Vector2)))), "%s: a peg on land" % [place])
		remove_child(island)
		island.free()


# --- what the storm leaves -----------------------------------------------------------------------

# The specs that the storm lays again and where nothing lies, by their place in the list.
static func _finds(island: SandbarIsland) -> Array[Dictionary]:
	return island._placed.filter(func(entry: Dictionary) -> bool: return [DataEnums.RespawnTrigger.SQUALL, DataEnums.RespawnTrigger.HURRICANE].has(entry["spec"]["respawn"]))


static func _lies(entry: Dictionary) -> bool:
	var node: Variant = entry["node"]
	return is_instance_valid(node) and not (node as Node).is_queued_for_deletion()


# The ground's drawing, `tenths` of a second on.
func _draw_ground(view: TerrainView, tenths: int) -> void:
	for i: int in tenths:
		view._process(0.1)
		if view.is_working():
			await wait_process_frames(1)


## solo4-8: each find is laid as the water leaves its ring, once, and drawn as the edge passes it; the ones farther in
## while nobody looks, or thrown in by the last gust.
func test_solo_what_the_storm_leaves_is_uncovered_by_the_sea() -> void:
	var shell: GameShell = await _on_the_key()
	var tide := TideKeeper.of(shell.session)
	var finds := shell.session.get_node_or_null(NodePath(StormFinds.NAME)) as StormFinds
	assert_not_null(finds)
	if finds == null:
		return
	finds.set_process(false)
	var entries: Array[Dictionary] = _finds(shell.island)
	for entry: Dictionary in entries:
		if _lies(entry):
			(entry["node"] as Node).free()
	# The family's porch, by the beach.
	var inland: Array[Dictionary] = entries.filter(func(entry: Dictionary) -> bool: return tide.rings.get(entry["spec"]["cell"], 0) > 3)
	var shore: Array[Dictionary] = entries.filter(func(entry: Dictionary) -> bool: return tide.rings.get(entry["spec"]["cell"], 0) <= 3)
	assert_gt(inland.size(), 2)
	assert_gt(shore.size(), 8)
	# They look at one of the inland places all the while.
	var watched: Dictionary = inland[0]
	await _stand(shell, IslandLayout.cell_center(watched["spec"]["cell"]))
	STORM._turn(shell, STORM.WARNING_S + 175.0)
	await wait_process_frames(2)
	assert_eq(tide.surge_level, 3)
	assert_eq(entries.filter(_lies).size(), 0, "nothing yet")
	var view := shell.island.get_node(^"Terrain") as TerrainView
	await _draw_ground(view, 60)
	var body := shell.session.body(1)
	for fall: Array in [[10.0, 3], [30.0, 2]]:
		STORM._turn(shell, fall[0])
		for entry: Dictionary in shore:
			var ring: int = tide.rings.get(entry["spec"]["cell"], 0)
			if ring == fall[1]:
				assert_true(_lies(entry), "%s of ring %d lies there as the sea leaves it" % [entry["spec"]["item_id"], ring])
				if _lies(entry):
					assert_true(finds.is_under(entry["spec"]["cell"]), "with the water still drawn over it")
					var item := entry["node"] as WorldItem
					assert_false(item.look.visible, "so it is not drawn yet")
					assert_null(InteractionPicker.pick(item.global_position, [item.interactable] as Array[Interactable], body), "nor offered to whoever stands there")
			elif ring < fall[1]:
				assert_false(_lies(entry), "ring %d is still under water" % ring)
		if fall[1] == 3:
			_lay_from_the_hand(shell, finds)
		finds._process(StormFinds.LOOK_EVERY_S)
		await _draw_ground(view, 100)
	for entry: Dictionary in inland:
		assert_eq(_lies(entry), not finds.in_view(entry["spec"]["cell"]), "%s: laid while nobody sees its place" % entry["spec"]["cell"])
	assert_false(_lies(watched))
	# Somebody takes one meanwhile: the storm leaves it once.
	var early: Dictionary = shore.filter(func(entry: Dictionary) -> bool: return tide.rings.get(entry["spec"]["cell"], 0) == 3)[0]
	(early["node"] as Node).free()
	STORM._turn(shell, 40.0)
	assert_true(HurricaneKeeper.of(shell.session).gone)
	assert_false(_lies(early), "never twice")
	for entry: Dictionary in entries:
		if entry != early:
			assert_true(_lies(entry), "%s at %s" % [entry["spec"]["item_id"], entry["spec"]["cell"]])
			assert_false(entry.has(SandbarIsland.BY_STORM), "ready for the next storm")
	if _lies(watched):
		assert_true((watched["node"] as WorldItem).fly_from.is_finite(), "the one they looked at is thrown in by the wind")
	# The edge runs off, and all of it is seen.
	for i: int in 13:
		await _draw_ground(view, 10)
		finds._process(1.0)
	for entry: Dictionary in shore:
		if entry != early:
			var item := entry["node"] as WorldItem
			assert_true(item.look.visible, "%s is seen" % entry["spec"]["cell"])
			assert_same(InteractionPicker.pick(item.global_position, [item.interactable] as Array[Interactable], body), item.interactable, "and offered")


# What the player lays from their hands on sand that the sea is still drawn over, or lets fall there, is no find: it is
# seen, and theirs to take up again, at once.
func _lay_from_the_hand(shell: GameShell, finds: StormFinds) -> void:
	var tide := TideKeeper.of(shell.session)
	var body := shell.session.body(1)
	var stood: Vector2 = body.global_position
	var cells: Array = tide.rings.keys().filter(func(cell: Vector2i) -> bool: return tide.rings[cell] == 3 and tide.live.terrain_at(cell) == DataEnums.Terrain.BEACH and finds.is_under(cell))
	assert_gt(cells.size(), 0)
	var laid: Array[WorldItem] = []
	var hear := func(node: Node) -> void: laid.append(node as WorldItem)
	shell.session.pickups.child_entered_tree.connect(hear)
	# On the very middle of the cell, where the island lays its own.
	body.global_position = shell.session.to_global(IslandLayout.cell_center(cells[0]))
	for id: StringName in [&"torch", &"snare"]:
		body.inventory.add(id, 1)
	assert_true(LightKeeper.of(shell.session).set_down(body, &"torch"))
	var snare: int = body.inventory.slots.find_custom(func(slot: InventorySlot) -> bool: return slot.item_id == &"snare")
	(body.find_children("*", "HandWork", true, false)[0] as HandWork)._set_trap(body, snare)
	shell.session.spawn_pickup(&"rope", 1, body.position + Vector2(3.0, 0.0))
	shell.session.pickups.child_entered_tree.disconnect(hear)
	assert_eq(laid.map(func(item: WorldItem) -> StringName: return item.item_id), [&"torch", &"snare", &"rope"])
	for item: WorldItem in laid:
		assert_true(item.look.visible, "%s is seen as it is laid" % item.item_id)
		assert_true(item.interactable.usable_by(body))
		item.free()
	body.global_position = stood


# Every pick-up lying on the island.
static func _lying(shell: GameShell) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		if node is WorldItem and not node.is_queued_for_deletion():
			found.append(node as WorldItem)
	return found


# Those of them that are not drawn.
static func _unseen(items: Array[WorldItem]) -> Array[WorldItem]:
	return items.filter(func(item: WorldItem) -> bool: return not item.look.visible)


## A run put away in mid-storm and gone on with: what the landing lays on the flooded beach is not seen lying on the sea,
## however long that stands, but as the water leaves it. And a party that lands elsewhere while it stands (an arrest)
## finds that island whole.
func test_solo_in_mid_storm_nothing_lies_on_the_sea_and_nothing_stays_hidden() -> void:
	RunSave.enabled = true
	var shell: GameShell = await _on_the_key()
	STORM._turn(shell, STORM.WARNING_S + 130.0)
	await wait_process_frames(2)
	assert_true(RunSaveKeeper.of(shell.session).save())
	RunSaveKeeper.of(shell.session)._done = true
	shell.back_to_title()
	await wait_process_frames(2)
	assert_true(shell.go_on_solo())
	await wait_process_frames(3)
	WeatherManager.stop()
	var tide := TideKeeper.of(shell.session)
	assert_eq(tide.surge_level, 3)
	var finds := shell.session.get_node(NodePath(StormFinds.NAME)) as StormFinds
	finds.set_process(false)
	var flooded: Array[WorldItem] = _lying(shell).filter(func(item: WorldItem) -> bool: return tide.is_surged(StormFinds._cell_of(item)))
	assert_gt(flooded.size(), 8, "the landing lays the beach again")
	assert_eq(_unseen(_lying(shell)), flooded, "of all that lies there, what the sea is over is not drawn")
	finds._process(StormFinds.WAIT_MOST_S + 1.0)
	assert_eq(_unseen(flooded).size(), flooded.size(), "nor when they have waited long: the sea is still over it")
	STORM._turn(shell, 55.0)
	assert_eq(tide.surge_level, 2)
	await _draw_ground(shell.island.get_node(^"Terrain") as TerrainView, 100)
	finds._process(0.1)
	for item: WorldItem in flooded:
		var cell: Vector2i = StormFinds._cell_of(item)
		assert_eq(item.look.visible, tide.rings[cell] == 3, "%s, ring %d, with the sea at 2" % [cell, tide.rings[cell]])
	shell.travel.restart()
	await wait_process_frames(3)
	assert_gt(_lying(shell).size(), 8)
	assert_eq(_unseen(_lying(shell)), [] as Array[WorldItem], "all of the island they land on is seen")
	shell._end_run()


## The edge of a sea that goes out is over a cell until it has passed its middle, the ones by the land first.
func test_the_edge_tells_what_it_is_still_over() -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	ground.fill_rect(Rect2i(0, 0, 2, 5), DataEnums.Terrain.SHALLOWS)
	var bare: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2)]
	var creep := TideCreep.new()
	assert_false(creep.still_over(IslandLayout.cell_center(bare[0])))
	creep.begin(TideCreep.Way.UNCOVER, bare, ground, Vector2i(8, 5))
	var left: Array[float] = [INF, INF, INF]
	var clock: float = 0.0
	while clock < TideCreep.TURN_S + 1.0:
		for index: int in bare.size():
			if left[index] == INF and not creep.still_over(IslandLayout.cell_center(bare[index])):
				left[index] = clock
		creep.advance(0.1)
		clock += 0.1
	assert_lt(left[2], left[1], "the landward one first")
	assert_lt(left[1], left[0])
	assert_lt(left[0], TideCreep.TURN_S + 0.2, "and all of them in the end")
	assert_gt(left[2], 0.0)


# --- the storm's first frame ---------------------------------------------------------------------

## The gust that was half way over the view as the storm broke is not drawn; the next ones come in from the east.
func test_solo_the_first_gust_comes_in_from_the_side() -> void:
	var sky: WorldSky = WeatherManager.sky
	var storm: StormRampTuning = StormRampTuning.for_weather(&"huracan")
	var tint := (load("res://scenes/world/day_night_tint.tscn") as PackedScene).instantiate() as DayNightTint
	add_child_autofree(tint)
	var vfx := tint.get_node(^"WeatherVfx") as WeatherVfx
	var overlay := vfx.get_node(NodePath(StormOverlay.NODE_NAME)) as StormOverlay
	overlay.set_process(false)
	overlay.shelter_override = 0
	var met: int = 0
	for tick: int in 8:
		var now_s: float = 60.0 + tick * storm.gust_period_s / 8.0
		sky.weather.start_weather(&"calm")
		sky.start_at(now_s)
		sky.weather.warn_weather(&"huracan")
		overlay._process(0.1)
		vfx.follow()
		sky.weather.start_weather(&"huracan")
		overlay._process(1.0 / 30.0)
		vfx.follow()
		var rain := vfx.shown as RainOverlay
		assert_not_null(rain)
		if rain == null:
			return
		var view: Rect2 = overlay._view
		var blowing: bool = not WindGust.rows(sky.clock.time_of_day_s, view, storm.gust_period_s, storm.gust_px_s).is_empty()
		met += int(blowing)
		assert_eq(overlay.gust_rows().size(), 0, "no sheet over the first frame")
		assert_eq(rain.gust_rows(storm).size(), 0, "and no thick rain")
		var last: float = INF
		var seen: bool = false
		for i: int in roundi((storm.gust_period_s + 3.0) * 10.0):
			sky.advance(0.1)
			overlay._process(0.1)
			var rows: Array[Rect2] = overlay.gust_rows()
			if rows.is_empty():
				last = INF
				continue
			var front: float = INF
			for row: Rect2 in rows:
				front = minf(front, row.position.x)
			if not seen:
				assert_gt(front, view.end.x - storm.gust_px_s * 0.1 - WindGust.edge_of(view) + view.end.x - 1.0, "the first one seen comes in from the east")
				seen = true
			last = front
		assert_true(seen, "and gusts do come")
	assert_gt(met, 1, "some of those storms broke with a gust over the view")
