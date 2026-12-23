extends GutTest
## con-quien-hablas: a person is stood where a player sees them and has nothing else to use beside them
## (NpcPlacement), and the button goes to them before a palm, a bench or a sign about as near
## (InteractionPicker). The rows a palm hides are measured here on its pictures, so new art that hides more
## fails this instead of a player. The trees of the growth, which the host knows nothing of, open round a camp.

const COAST: String = "res://resources/islands/coast_cay.tres"
const ART: String = "res://assets/art/structures/structure_art.tres"
const FIGURES: Array[StringName] = [&"ramon", &"senora_del_cayo", &"otros_balseros", &"marisol", &"fefa"]
const FIGURE_OFFSET: Vector2 = Vector2(-16.0, -27.0)
const TILE: float = 16.0
## A cell the table shuns hides at least this much, or people would step aside for nothing.
const NOT_IN_VAIN: float = 0.2
const WORLD_ITEM: PackedScene = preload("res://scenes/items/world_item.tscn")
const ISLAND: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")


func test_the_cells_behind_a_palm_are_the_ones_its_pictures_hide() -> void:
	var art := load(ART) as StructureArtData
	assert_gt(art.palm_look_count(), 1)
	var hidden: Array[Vector2i] = NpcPlacement.behind_palms([Vector2i.ZERO] as Array[Vector2i])
	for y: int in range(-7, 0):
		for x: int in range(-4, 5):
			var most: float = 0.0
			for look: int in art.palm_look_count():
				var palm := Sprite2D.new()
				palm.centered = false
				palm.texture = art.palm_texture(look)
				palm.offset = StructureArt.frame_offset(palm.texture.get_size())
				add_child(palm)
				for id: StringName in FIGURES:
					most = maxf(most, PeopleSpots.covered(Vector2(x, y) * TILE, NpcLookData.waiting_frame_of(id), FIGURE_OFFSET, [palm] as Array[Sprite2D]))
				palm.free()
			var told: String = "%s from the foot: %d%% of a person is covered" % [Vector2i(x, y), roundi(most * 100.0)]
			if hidden.has(Vector2i(x, y)):
				assert_gte(most, NOT_IN_VAIN, told)
			else:
				assert_lt(most, PeopleSpots.HIDDEN_SHARE, told)


func test_whoever_stands_by_a_palm_steps_out_from_behind_it() -> void:
	var built := IslandLayout.build(load(COAST) as IslandLayoutData)
	var shun: Dictionary[Vector2i, NpcPlacement.InView] = NpcPlacement.shunned(built, NpcPlacement.fixed_things(built))
	var moved: int = 0
	for palm: Vector2i in built.palms:
		var before: Vector2i = NpcPlacement.cell_for(built, palm)
		var after: Vector2i = NpcPlacement.cell_for(built, palm, [], [], [], 0, shun)
		assert_eq(shun.get(after, NpcPlacement.InView.CLEAR), NpcPlacement.InView.CLEAR, "by the palm on %s: %s" % [palm, after])
		assert_lte(Vector2(after - palm).length(), Vector2(before - palm).length() + NpcPlacement.SIDESTEP_TILES, "and still by it")
		moved += int(after != before)
	assert_eq(moved, built.palms.size(), "the nearest cell to a palm is always the one right behind it or beside it")


func test_the_rule_is_soft() -> void:
	var built := IslandLayout.build(load(COAST) as IslandLayoutData)
	var palm: Vector2i = built.palms[0]
	var before: Vector2i = NpcPlacement.cell_for(built, palm)
	var poor: Dictionary[Vector2i, NpcPlacement.InView] = {}
	for cell: Vector2i in NpcPlacement.free_cells(built):
		poor[cell] = NpcPlacement.InView.HIDDEN
	assert_eq(NpcPlacement.cell_for(built, palm, [], [], [], 0, poor), before, "hidden everywhere, they stand where they did")
	var far: Vector2i = NpcPlacement.NO_CELL
	for cell: Vector2i in NpcPlacement.free_cells(built):
		if Vector2(cell - palm).length() > Vector2(before - palm).length() + NpcPlacement.SIDESTEP_TILES:
			far = cell
	poor.erase(far)
	assert_eq(NpcPlacement.cell_for(built, palm, [], [], [], 0, poor), before, "nobody crosses the island to be seen")
	for cell: Vector2i in poor:
		if Vector2(cell - palm).length() < 3.0 and cell != before:
			poor[cell] = NpcPlacement.InView.CROWDED
	var seen: Vector2i = NpcPlacement.cell_for(built, palm, [], [], [], 0, poor)
	assert_eq(poor[seen], NpcPlacement.InView.CROWDED, "beside something is better than behind a palm")


func test_what_else_a_rule_asks_comes_first() -> void:
	var built := IslandLayout.build(load(COAST) as IslandLayoutData)
	var palm: Vector2i = built.palms[0]
	var shun: Dictionary[Vector2i, NpcPlacement.InView] = NpcPlacement.shunned(built, NpcPlacement.fixed_things(built))
	var scrub: Array[DataEnums.Terrain] = [DataEnums.Terrain.SCRUB]
	var hiding: Vector2i = NpcPlacement.cell_for(built, NpcPlacement.NO_CELL, [], scrub, [], 0, shun)
	assert_eq(built.terrain.terrain_at(hiding), DataEnums.Terrain.SCRUB, "who hides in the scrub is still in it")
	var others: Array[Vector2i] = [NpcPlacement.cell_for(built, palm)]
	var apart: Vector2i = NpcPlacement.cell_for(built, palm, [], [], others, 12, shun)
	assert_gte(Vector2(apart - others[0]).length(), 12.0, "a camp keeps its distance")
	assert_eq(shun.get(apart, NpcPlacement.InView.CLEAR), NpcPlacement.InView.CLEAR, "and is seen")


# The host walks an island once for everybody on it (`standing_ground`), and stops looking at cells too far to be
# chosen: the answer is the one a plain look at every cell gives.
func test_the_short_cuts_choose_the_same_cell() -> void:
	var built := IslandLayout.build(load(COAST) as IslandLayoutData)
	var ground: Array[Vector2i] = NpcPlacement.standing_ground(built)
	var free: Array[Vector2i] = NpcPlacement.free_cells(built)
	var shun: Dictionary[Vector2i, NpcPlacement.InView] = NpcPlacement.shunned(built, NpcPlacement.fixed_things(built))
	var others: Array[Vector2i] = [free[free.size() / 3], free[free.size() / 2]]
	for at: int in range(0, free.size(), 37):
		for apart: int in [0, 9]:
			var chosen: Vector2i = NpcPlacement.cell_for(built, free[at], others, [], others, apart, shun, ground)
			assert_eq(chosen, _plainly(free, free[at], others, apart, shun), "by %s, %d apart" % [free[at], apart])
			assert_eq(NpcPlacement.cell_for(built, free[at], others, [], others, apart, shun), chosen, "and with a walk of its own")


func _plainly(free: Array[Vector2i], anchor: Vector2i, others: Array[Vector2i], apart: int, shun: Dictionary[Vector2i, NpcPlacement.InView]) -> Vector2i:
	var able: Array[Vector2i] = free.filter(func(cell: Vector2i) -> bool:
		return cell != anchor and not others.has(cell) and others.all(func(other: Vector2i) -> bool: return Vector2(cell - other).length() >= apart))
	able.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var from: Array[int] = [a.distance_squared_to(anchor), b.distance_squared_to(anchor)]
		return from[0] < from[1] or (from[0] == from[1] and (a.y < b.y or (a.y == b.y and a.x < b.x))))
	var most: float = Vector2(able[0] - anchor).length() + NpcPlacement.SIDESTEP_TILES
	for sight: NpcPlacement.InView in [NpcPlacement.InView.CLEAR, NpcPlacement.InView.CROWDED]:
		for cell: Vector2i in able:
			if shun.get(cell, NpcPlacement.InView.CLEAR) == sight and Vector2(cell - anchor).length() <= most:
				return cell
	return able[0]


func test_a_thing_laid_by_dice_only_moves_off_a_person() -> void:
	var built := IslandLayout.build(load(COAST) as IslandLayoutData)
	var free: Array[Vector2i] = NpcPlacement.free_cells(built)
	var cell: Vector2i = free[free.size() / 2]
	assert_eq(NpcPlacement.off_people(built, cell, [free[0]] as Array[Vector2i], []), cell)
	var beside: Vector2i = NpcPlacement.off_people(built, cell, [cell] as Array[Vector2i], [])
	assert_ne(beside, cell)
	assert_lte(Vector2(beside - cell).length(), 3.0, "beside it")


# An interactable of its own at `at`, under a parent of its own so nothing stands between them.
func _thing(at: Vector2, person: bool = false) -> Interactable:
	var thing := Interactable.new()
	thing.is_person = person
	add_child_autofree(thing)
	thing.global_position = at
	return thing


func test_a_person_goes_before_a_thing_about_as_near() -> void:
	var person := _thing(Vector2.ZERO, true)
	var palm := _thing(Vector2(TILE, 0.0))
	for both: Array[Interactable] in [[person, palm] as Array[Interactable], [palm, person] as Array[Interactable]]:
		assert_same(InteractionPicker.pick(Vector2(-8.0, 0.0), both), person, "at their side")
		assert_same(InteractionPicker.pick(Vector2(8.0, 0.0), both), person, "between the two")
		assert_same(InteractionPicker.pick(Vector2(12.9, 0.0), both), person, "nearer the palm by less than the lead")
		assert_same(InteractionPicker.pick(Vector2(13.1, 0.0), both), palm, "nearer by more: at the palm's foot")
		assert_same(InteractionPicker.pick(Vector2(TILE + 8.0, 0.0), both), palm, "from its other side it is the palm")
		assert_same(InteractionPicker.pick(Vector2(TILE + 20.0, 0.0), both), palm, "and with the person out of reach")
	person.enabled = false
	assert_same(InteractionPicker.pick(Vector2.ZERO, [person, palm] as Array[Interactable]), palm, "with nobody to talk to, the palm")


func test_an_animal_a_find_and_what_presses_more_keep_their_rules() -> void:
	var person := _thing(Vector2.ZERO, true)
	var gull := _thing(Vector2(TILE, 0.0))
	gull.priority = 1
	assert_same(InteractionPicker.pick(Vector2(-4.0, 0.0), [person, gull] as Array[Interactable]), gull, "a higher priority wins as before")
	var find := WORLD_ITEM.instantiate() as WorldItem
	add_child_autofree(find)
	find.global_position = Vector2(TILE, 0.0)
	var lying: Interactable = find.interactable
	assert_same(InteractionPicker.pick(Vector2(9.0, 0.0), [person, lying] as Array[Interactable]), lying, "a find nearer than the person is picked up")
	assert_same(InteractionPicker.pick(Vector2(7.0, 0.0), [person, lying] as Array[Interactable]), person, "one farther is not")
	var drum := HeavyLoad.create(&"wreck_drum", Vector2(TILE, 0.0), self)
	add_child_autofree(drum)
	assert_same(InteractionPicker.pick(Vector2(9.0, 0.0), [person, drum.handle] as Array[Interactable]), drum.handle, "nor is a heavy one, set down beside somebody, lost to them")
	assert_same(InteractionPicker.pick(Vector2(7.0, 0.0), [person, drum.handle] as Array[Interactable]), person)
	var boat := RouteSighting.new()
	add_child_autofree(boat)
	boat.set_process(false)
	boat.enabled = true
	boat.global_position = Vector2(TILE, 0.0)
	assert_same(InteractionPicker.pick(Vector2(9.0, 0.0), [person, boat] as Array[Interactable]), boat, "nor does anybody stand in the way of a boat")


func test_the_trees_open_round_a_camp() -> void:
	var island := ISLAND.instantiate() as SandbarIsland
	island.layout = IslandSource.resolve(&"mangrove_maze", 3, 5)["layout"]
	island.with_creatures = false
	add_child_autofree(island)
	var view := island.get_node(^"Growth") as GrowthView
	var growth: Dictionary = (island.get_node(^"Terrain") as TerrainView).paint.growth
	var tree: Vector2i = growth.keys().filter(func(cell: Vector2i) -> bool: return growth[cell].z > 0)[0]
	var behind: Vector2 = IslandLayout.cell_center(tree + Vector2i.UP)
	var eye := Camera2D.new()
	eye.position = behind
	add_child_autofree(eye)
	eye.make_current()
	eye.force_update_scroll()
	var mate := BalseroMate.new()
	mate.setup(&"balsero_gorra", 0, behind)
	add_child_autofree(mate)
	var pile := BalserosPile.new()
	pile.position = behind + Vector2(4.0, 0.0)
	add_child_autofree(pile)
	pile.show_goods({&"coco": 2} as Dictionary[StringName, int])
	view._process(GrowthView.LOOK_EVERY_S)
	var points: PackedVector3Array = view.seen_points()
	for thing: Node2D in [mate, pile]:
		assert_true(points.has(Vector3(thing.position.x, thing.position.y, GrowthView.THING_RADIUS)), "round %s" % thing.name)
	pile.show_goods({} as Dictionary[StringName, int])
	view._process(GrowthView.LOOK_EVERY_S)
	assert_false(view.seen_points().has(Vector3(pile.position.x, pile.position.y, GrowthView.THING_RADIUS)), "an empty heap is not there")


func test_a_wait_is_told_in_the_clock_s_hours() -> void:
	var words := HudText.load_default()
	assert_eq(SetPieceSite.wait_words(360.0, words, "es"), "(faltan 12 h)", "a wedding half a day off")
	assert_eq(SetPieceSite.wait_words(355.0, words, "en"), "(in 12 h)")
	assert_eq(SetPieceSite.wait_words(150.0, words, "es"), "(faltan 5 h)", "a queue of five hours")
	assert_eq(SetPieceSite.wait_words(31.0, words, "es"), "(faltan 2 h)")
	assert_eq(SetPieceSite.wait_words(30.0, words, "es"), "(ya casi)")
	assert_eq(SetPieceSite.wait_words(1.0, words, "en"), "(any minute now)")
	assert_eq(SetPieceSite.wait_words(0.0, words, "es"), "(¡ya es hora!)")
	for left: float in [355.0, 200.0, 61.0]:
		assert_string_contains(DayStrip.span_text(left, words, "en"), "%dh" % DayStrip.hours_left(left), "as the row of the day counts them")
