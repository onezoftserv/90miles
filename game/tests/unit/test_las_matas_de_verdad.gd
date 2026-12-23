extends GutTest
## las-matas-de-verdad (art-pass "Palms", "Palms vary", "Trees at people's size", "Nobody is lost behind
## a tree"): how tall a palm, a tree and a shrub stand beside a person of 28 px, that each stands on its
## foot, that a palm's coconuts, nest and gull go with the crown of its own look, that a palm and the
## manchineel turn see-through round whoever is behind them, and a solo run on the sandbar.

const PALM_SCENE: PackedScene = preload("res://scenes/levels/palm.tscn")
const GROWTH: TileSet = preload("res://assets/art/terrain/growth_tiles.tres")
const ART: CreatureArt = preload("res://assets/art/creatures/creature_art.tres")
const PERSON_PX: int = 28
const TREES: int = 0
const SHRUBS: int = 1
const LOW: int = 2
## The fallen trunk's cell on the sheet of low plants.
const FALLEN_LOG: int = 3
const PERCH: int = SwoopSteal.State.PERCH
## The ending pictures that show palms.
const ENDINGS: Array[DataEnums.Ending] = [DataEnums.Ending.TODOS, DataEnums.Ending.EL_NINO, DataEnums.Ending.SOLO]

var data: StructureArtData = StructureArtData.standard()
var rig: PeopleRig = PeopleRig.new(self, "test_las_matas_de_verdad")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	rig.after()


func _image(texture: Texture2D) -> Image:
	return ArtChecks.read_png(texture.resource_path)


func _is_edge(image: Image, x: int, y: int) -> bool:
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var at: Vector2i = Vector2i(x, y) + step
		if not Rect2i(Vector2i.ZERO, image.get_size()).has_point(at) or image.get_pixelv(at).a == 0.0:
			return true
	return false


func _palm(coconuts: int) -> Palm:
	var palm := PALM_SCENE.instantiate() as Palm
	palm.position = Vector2(200.0, 136.0)
	palm.coconuts = coconuts
	add_child_autofree(palm)
	return palm


func _look(palm: Node) -> StructureLook:
	var look := palm.get_node(NodePath(StructureLook.NODE_NAME)) as StructureLook
	look.step()
	return look


# --- sizes --------------------------------------------------------------------------------------

func test_a_palm_is_three_people_tall_on_a_slim_trunk() -> void:
	for look: int in data.palm_look_count():
		var image: Image = _image(data.palm_texture(look))
		var drawn: Rect2i = image.get_used_rect()
		assert_between(drawn.size.y, int(2.75 * PERSON_PX), int(3.25 * PERSON_PX), "look %d: about three people tall" % look)
		assert_eq(drawn.end.y, image.get_height(), "look %d: it stands on its frame's bottom" % look)
		assert_between(drawn.size.x, 48, 64, "look %d: a crown of three or four tiles" % look)
		var trunk: Rect2i = image.get_region(Rect2i(0, 64, image.get_width(), 8)).get_used_rect()
		assert_lte(trunk.size.x, 12, "look %d: a slim trunk at a person's chest" % look)


func test_the_coconuts_can_be_counted() -> void:
	var before: int = 0
	for overlay: Texture2D in data.coconut_overlays:
		var pixels: int = 0
		var image: Image = _image(overlay)
		for y: int in image.get_height():
			for x: int in image.get_width():
				if image.get_pixel(x, y).a > 0.0:
					pixels += 1
		assert_gte(pixels - before, 25, "%s: one more whole coconut" % overlay.resource_path.get_file())
		before = pixels


func test_trees_and_shrubs_stand_over_a_person_and_on_their_foot() -> void:
	for source_id: int in [TREES, SHRUBS]:
		var source := GROWTH.get_source(source_id) as TileSetAtlasSource
		var image: Image = _image(source.texture)
		var tallest: int = 0
		for index: int in source.get_tiles_count():
			var tile: Vector2i = source.get_tile_id(index)
			var region: Rect2i = source.get_tile_texture_region(tile)
			var drawn: Rect2i = image.get_region(region).get_used_rect()
			var label: String = "source %d tile %s" % [source_id, tile]
			tallest = maxi(tallest, drawn.size.y)
			assert_eq(drawn.end.y, region.size.y, "%s stands on its frame's bottom" % label)
			assert_gte(drawn.size.y, 2 * PERSON_PX if source_id == TREES else PERSON_PX, "%s: how tall beside a person" % label)
			# The tile hangs from the cell's middle: its foot is the cell's last row but one.
			var origin: Vector2i = source.get_tile_data(tile, 0).texture_origin
			assert_eq(GROWTH.tile_size.y / 2 + region.size.y / 2 - origin.y, GROWTH.tile_size.y - 1, "%s: its foot in its cell" % label)
		assert_gte(tallest, 64 if source_id == TREES else 48, "source %d: its tallest" % source_id)
		# Nothing of play may be covered by a tall piece: the rule keeps as many rows clear.
		assert_gte(GrowthRule.COVER_ROWS * GROWTH.tile_size.y, 48, "the rows kept clear north of a tall piece")


func test_low_plants_stay_in_their_cell() -> void:
	var source := GROWTH.get_source(LOW) as TileSetAtlasSource
	assert_eq(source.get_tiles_count(), 12)
	for index: int in source.get_tiles_count():
		assert_eq(source.get_tile_texture_region(source.get_tile_id(index)).size, Vector2i(16, 16))


## What lies on the ground as scenery never looks like a find: an item has a closed black line round it,
## a low plant has no closed line at all, and the fallen log's wood (all but its moss) keeps to the mud's own
## dark tones.
func test_low_plants_do_not_look_like_finds() -> void:
	var source := GROWTH.get_source(LOW) as TileSetAtlasSource
	var image: Image = _image(source.texture)
	for index: int in source.get_tiles_count():
		var cell: Image = image.get_region(source.get_tile_texture_region(Vector2i(index, 0)))
		var edge: int = 0
		var dark: int = 0
		for y: int in 16:
			for x: int in 16:
				var colour: Color = cell.get_pixel(x, y)
				if colour.a == 0.0:
					continue
				assert_ne(colour, Color.BLACK, "cell %d: black is for what acts or can be picked up" % index)
				if _is_edge(cell, x, y):
					edge += 1
					dark += 1 if colour.get_luminance() < 0.16 else 0
				if index == FALLEN_LOG and colour.r > colour.g:
					assert_lt(colour.get_luminance(), 0.45, "the log's wood is no brighter than the roots'")
		assert_lt(float(dark) / edge, 0.5, "cell %d: no dark line round it" % index)


func test_the_manchineel_is_a_tree_with_its_foot_and_its_frames() -> void:
	var creature := GameState.content.get_entry(&"creatures", &"manzanillo_arbol") as CreatureData
	assert_true(ART.entry(&"manzanillo_arbol").see_through, "nobody is lost behind it")
	for animation: StringName in [&"idle", &"prick"]:
		assert_eq(creature.sprite_frames.get_frame_count(animation), 2, "%s: two frames" % animation)
		for frame: int in 2:
			var drawn := creature.sprite_frames.get_frame_texture(animation, frame) as AtlasTexture
			assert_gte(int(drawn.region.size.y), 2 * PERSON_PX, "%s %d: two people tall" % [animation, frame])
			assert_eq(_image(drawn.atlas).get_region(Rect2i(drawn.region)).get_used_rect().end.y, int(drawn.region.size.y), "%s %d: on its foot" % [animation, frame])


# --- the crown ----------------------------------------------------------------------------------

func test_each_looks_nest_and_coconuts_are_on_its_own_crown() -> void:
	var palm := _palm(3)
	var look := _look(palm)
	for index: int in data.palm_look_count():
		look.palm_look = index
		look.step()
		assert_eq(look.coconuts.offset - look.still.offset, data.palm_crown(index), "look %d: the coconuts" % index)
		assert_eq(look.nest_point(), palm.global_position + data.perch_point(index), "look %d: the nest point" % index)
		assert_between(-data.perch_point(index).y, 60.0, 72.0, "look %d: the nest is up in the crown" % index)
	assert_eq(data.palm_crown(99), Vector2.ZERO, "a look the table does not hold")


func test_a_palm_is_see_through_with_its_coconuts_and_nest() -> void:
	var look := _look(_palm(2))
	var through := look.still.get_node_or_null(NodePath(SeeThrough.NODE)) as SeeThrough
	assert_not_null(through, "a palm hides whoever stands behind it")
	assert_not_null(look.still.material)
	assert_same(look.coconuts.material, look.still.material, "the coconuts open with it")
	assert_same(look.nest.material, look.still.material, "and the nest")
	look.step()
	look.step()
	assert_eq(look.still.find_children("*", "Node", false, false).size(), 1, "one see-through however often it is drawn")


func test_the_palms_of_the_ending_pictures_show_trunk_and_crown() -> void:
	var palms: int = 0
	for ending: DataEnums.Ending in ENDINGS:
		var art: EndingArtData = EndingArtData.of(ending)
		for prop: EndingPropData in art.props:
			if not prop.texture.resource_path.get_file().begins_with("palm"):
				continue
			palms += 1
			assert_gte(prop.at.y, 64.0, "%s: most of the crown is in the picture" % DataEnums.Ending.find_key(ending))
			assert_gt(absf(prop.at.x - art.party_at.x), 48.0, "%s: beside the party, not over it" % DataEnums.Ending.find_key(ending))
	assert_eq(palms, 8, "four, three and one")


# --- a solo run ---------------------------------------------------------------------------------

## One offline player on the sandbar: behind a palm they show through it; a gull up in its palm opens
## nothing at the trunk's foot; scared, it comes down from the crown over a few frames.
func test_a_solo_player_shows_behind_a_palm_and_its_gull_comes_down_from_the_crown() -> void:
	var shell := rig.shell()
	shell.island.with_creatures = true
	var body := shell.session.body(1)
	body.player_input.enabled = false
	await wait_physics_frames(2)
	var gull: Creature = null
	for each: Creature in (shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures(&"seagull"):
		if each.state_id == PERCH:
			gull = each
	assert_not_null(gull, "a perched gull")
	if gull == null:
		return
	for each: Node in shell.island.get_node(^"Palms").get_children():
		_look(each)
	var palm: Node2D = PalmWind.palm_at(get_tree(), gull.global_position)
	assert_not_null(palm, "on a drawn palm")
	if palm == null:
		return
	var look := palm as StructureLook
	look.step()
	body.global_position = look.global_position + Vector2(0.0, -20.0)
	var through := look.still.get_node(NodePath(SeeThrough.NODE)) as SeeThrough
	var points: PackedVector3Array = through.points_behind()
	assert_gt(points.size(), 0, "the palm opens")
	if points.size() > 0:
		assert_eq(Vector2(points[0].x, points[0].y), body.global_position, "round the player's feet")
	body.global_position = look.global_position + Vector2(0.0, 20.0)
	for point: Vector3 in through.points_behind():
		assert_ne(Vector2(point.x, point.y), body.global_position, "in front of it nothing opens for them")
	var drawn := gull.get_node(^"Look") as CreatureLook
	drawn.step(0.0)
	assert_true(drawn.is_up(), "the gull is up in the nest")
	assert_not_null(drawn.sprite.material, "and it opens with its crown")
	assert_same(drawn.sprite.material, look.nest.material, "as its nest does, so it never stands on air")
	assert_null(GrowthView.thing_of(gull), "so it opens nothing at the trunk's foot")
	var up: float = drawn.sprite.global_position.y
	gull.state_id = SwoopSteal.State.FLEE
	drawn.step(CreatureLook.PERCH_GLIDE_S / 3.0)
	var between: float = drawn.sprite.global_position.y
	drawn.step(CreatureLook.PERCH_GLIDE_S)
	var down: float = drawn.sprite.global_position.y
	assert_gt(between, up, "it starts down")
	assert_lt(between, down, "without a jump")
	assert_false(drawn.is_up(), "and flies at its own height")
	assert_null(drawn.sprite.material, "solid again, now that it is out of the crown")
	assert_eq(GrowthView.thing_of(gull), gull as Node2D, "where a tree opens for it again")
