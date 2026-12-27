extends GutTest
## ultima-vuelta, with exactly 1 player offline: what is said while a list or a sign's paper is open is read whole
## beside it, the line at the foot of the screen stands clear of it, a run's first picture is as dark as its clock
## says, and a language changed in the middle of a run reaches all that is on the screen.

const LIST: GDScript = preload("res://tests/unit/test_craft_list.gd")
const LINE: String = "Dos bancos y un canal por el medio... Aquí alguien se va a mojar."
## The sign beside the bench, as the row at the foot of the screen says it (sandbar.tres).
const HINT: String = "Hay noches que Ramón pasa con su barco por el banco: temprano y de madrugada. Candela en la orilla."

var session: CoopSession
var hud: RunHud
var bench: Workbench


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var island := LIST.ISLAND_SCENE.instantiate() as SandbarIsland
	add_child_autofree(island)
	session = LIST.SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	session.body(1).player_input.enabled = false
	bench = session.get_node(^"HutWorkbench") as Workbench
	hud = LIST.HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	await wait_process_frames(2)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


# The lone player's feet are at this point of the HUD, and they say the line.
func _say_at(at: Vector2) -> SpeechBubble:
	var body: PlayerBody = session.body(1)
	body.set_physics_process(false)
	var camera: Camera2D = body.get_viewport().get_camera_2d()
	if camera != null:
		camera.enabled = false
		await wait_process_frames(1)
	body.global_position += (at - hud.world_to_hud(body.get_global_transform_with_canvas().origin))
	var bubble: SpeechBubble = session.show_bubble(body, LINE)
	bubble.set_process(false)
	return bubble


# A paper right over the player's head, as the libreta's card is on the first island: the line hangs under them.
func _paper_over_the_head() -> void:
	var paper := Panel.new()
	paper.position = Vector2(215.0, 45.0)
	paper.size = Vector2(210.0, 65.0)
	paper.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(paper)


func test_solo_a_line_said_beside_the_open_list_is_read_whole() -> void:
	_paper_over_the_head()
	var bubble: SpeechBubble = await _say_at(Vector2(320.0, 182.0))
	# The bench goes with them: the list closes far from it.
	bench.global_position = session.body(1).global_position - LIST.AT_BENCH
	hud.craft_list.open(bench)
	assert_true(hud.craft_list.is_open(), "the list is open")
	bubble.refresh()
	var said: Rect2 = hud.local_bubble_rect()
	var usual := Rect2(320.0 - said.size.x / 2.0, said.position.y, said.size.x, said.size.y)
	assert_true(usual.intersects(CraftList.window()), "in the middle the list's edge would cut it")
	for window: Rect2 in hud.words_avoid_rects():
		assert_false(window.intersects(said), "%s is clear of %s" % [said, window])
	assert_between(320.0, said.position.x, said.end.x, "and its tail is still over the player")
	hud.craft_list.close()
	bubble.refresh()
	assert_almost_eq(hud.local_bubble_rect().get_center().x, 320.0, 1.0, "with the list gone it stands in the middle again")


# What the sign beside the bench leaves at the foot of the screen, in two rows, in both sizes of letters.
func test_solo_a_line_at_the_foot_is_not_cut_by_the_list() -> void:
	for large: bool in [false, true]:
		Letra.size = Letra.Size.LARGE if large else Letra.Size.NORMAL
		hud.strip.refresh()
		hud.notice.show_line(HINT, 20.0, HudNotice.Priority.ALERT)
		hud.notice._process(0.5)
		hud.refresh_raft("es")
		assert_eq(hud.notice.rows(), 2)
		var usual: Rect2 = hud.notice.panel.get_global_rect()
		hud.craft_list.open(bench)
		assert_true(CraftList.window().intersects(usual), "in its usual place the list's foot cuts it")
		hud.refresh_raft("es")
		var row: Rect2 = hud.notice.panel.get_global_rect()
		for window: Rect2 in [CraftList.window(), hud.craft_list.note.get_global_rect(), hud.strip.strip_rect()]:
			assert_false(window.intersects(row), "large %s: %s is clear of %s" % [large, row, window])
		assert_eq(hud.strip.item_line.modulate.a, 0.0, "the item's line waits")
		hud.craft_list.close()
		hud.refresh_raft("es")
		assert_eq(hud.notice.panel.get_global_rect().position.y, usual.position.y, "with the list gone it is as it was")
		assert_eq(hud.strip.item_line.modulate.a, 1.0)
	Letra.size = Letra.Size.NORMAL


func test_solo_a_line_of_one_row_leaves_the_items_line_alone() -> void:
	hud.notice.show_line("Te falta yesca.", 20.0)
	hud.craft_list.open(bench)
	hud.refresh_raft("es")
	assert_false(hud.notice.stands_low())
	assert_eq(hud.strip.item_line.modulate.a, 1.0)


func test_solo_a_run_opens_as_dark_as_its_dawn_and_only_clears() -> void:
	var dark := NightDarkness.make(session)
	dark.sky = WeatherManager.sky
	add_child_autofree(dark)
	dark.set_process(false)
	var levels: Array[float] = []
	for tenth: int in 130:
		WeatherManager.sky.start_at(tenth * 0.1)
		dark._process(0.1)
		levels.append(dark.level)
	assert_almost_eq(levels[0], dark.tuning.darkness, 0.02, "the first picture is the end of the night")
	for i: int in range(1, levels.size()):
		assert_lte(levels[i], levels[i - 1] + 0.0001, "it never goes darker as the sun comes up")
	assert_eq(levels[-1], 0.0)


func test_solo_a_new_language_reaches_the_whole_hud_at_once() -> void:
	hud.strip.refresh()
	hud.refresh()
	assert_string_starts_with(hud.strip.weight_label.text, "Peso")
	session.locale = "en"
	hud.say_again()
	assert_string_starts_with(hud.strip.weight_label.text, "Load")
	assert_false(hud.objective_row.label.text.contains("balsa"), hud.objective_row.label.text)
	session.locale = "es"


# The windows of people and things are made once a run: they ask for the language each time they say something.
func test_solo_people_and_boxes_speak_the_language_chosen_now() -> void:
	var talk := NpcTalkPanel.new()
	hud.add_child(talk)
	talk.bind(session, hud)
	var trade := TradePanel.new()
	hud.add_child(trade)
	trade.bind(session, hud)
	var ramon := GameState.content.get_entry(&"npcs", &"ramon") as NpcData
	var line: DialogueLineData = NpcTalk.create(ramon, GameState.content).dialogue.states[0].lines[0]
	talk.play(ramon, [line] as Array[DialogueLineData])
	assert_eq(talk.shown_text(), DeathLines.text(line, "es"))
	talk.close()
	# As GameShell.apply_language does.
	Habla.set_locale("en")
	session.locale = "en"
	hud.say_again()
	talk.play(ramon, [line] as Array[DialogueLineData])
	assert_ne(DeathLines.text(line, "en"), DeathLines.text(line, "es"))
	assert_eq(talk.shown_text(), DeathLines.text(line, "en"), "he answers in the new one")
	var asked: int = 0
	for node: Node in hud.find_children("*", "", true, false):
		if &"locale" in node:
			asked += 1
			assert_eq(String(node.get(&"locale")), "en", String(hud.get_path_to(node)))
	assert_gte(asked, 4, "the talk, the trade, the capture's scene and the words that float up")
	session.locale = "es"
	Habla.set_locale("es")


# Whoever and whatever is on the row of the first island's bench and board, or on the one behind, is drawn over them.
func test_solo_nobody_vanishes_behind_the_bench_or_the_board() -> void:
	var board := session.get_node(^"Sign0") as IslandSign
	for thing: Node2D in [bench, board]:
		var look := thing.get_node(^"Look") as StructureLook
		look.step()
		look.step()
		assert_true(look.still.visible and thing.y_sort_enabled)
		assert_lt(look.global_position.y, thing.global_position.y - IslandLayout.TILE, "sorted from behind the row behind it")
		assert_almost_eq(look.still.global_position.y, thing.global_position.y, 0.01, "and drawn where it stands")
		# Past that, more than a head shows over it: a figure is 28 px tall.
		assert_gte(look.depth + 28.0 - look.still.texture.get_height(), 14.0)
		if look.shadow.visible:
			assert_almost_eq(look.shadow.global_position.y - thing.global_position.y, StructureArtData.standard().shadow_offsets[StructureArt.kind_of(thing)].y, 0.01)
	var on_its_own := Workbench.new()
	add_child_autofree(on_its_own)
	var plain := on_its_own.get_node(^"Look") as StructureLook
	plain.step()
	assert_eq(plain.position, Vector2.ZERO, "one no island placed is sorted by its foot")


# Scenery that stands right behind keeps its place there, but for the rental shack, which goes back with its bench.
func test_solo_a_bench_with_something_tall_behind_it_stays_as_it_was() -> void:
	var data := DecorArtData.standard()
	var built := IslandLayout.build(load("res://resources/islands/sandbar.tres") as IslandLayoutData)
	var at: Vector2i = built.workbench
	built.decor = []
	assert_eq(data.depth_at(built, at), DecorArtData.DEEP_PX)
	var tall: StringName = &""
	for look: DecorLook in data.looks:
		if look.upright and look.width_px() >= 32.0 and look.depth <= 0.0 and look.terrain < 0:
			tall = look.decor_id
			break
	assert_false(tall.is_empty())
	for off: Vector2i in [Vector2i.ZERO, Vector2i(1, -1)]:
		built.decor = [{"cell": at + off, "decor_id": tall}] as Array[Dictionary]
		assert_eq(data.depth_at(built, at), 0.0, "%s at %s" % [tall, off])
	for off: Vector2i in [Vector2i(0, 1), Vector2i(0, -2), Vector2i(12, 0)]:
		built.decor = [{"cell": at + off, "decor_id": tall}] as Array[Dictionary]
		assert_eq(data.depth_at(built, at), DecorArtData.DEEP_PX, "%s at %s" % [tall, off])
	built.decor = [{"cell": at, "decor_id": &"caseta_alquiler"}] as Array[Dictionary]
	assert_eq(data.depth_at(built, at), DecorArtData.DEEP_PX, "the shack's own bench")
	assert_gt(data.look_for(&"caseta_alquiler", DataEnums.Terrain.BEACH).depth, DecorArtData.DEEP_PX, "which stands before it")


# Four rays lay in a row and all looked right, like a pattern.
func test_solo_animals_that_have_not_turned_look_to_both_sides() -> void:
	var left: int = 0
	for column: int in 40:
		var at := Vector2(column * 7 * 16.0 + 8.0, 200.0)
		left += 1 if CreatureAnim.rests_left(at) else 0
		assert_eq(CreatureAnim.rests_left(at), CreatureAnim.rests_left(at + Vector2(3.0, -5.0)), "the tile decides, not the pixel")
	assert_between(left, 10, 30, "some to each side")
	assert_true(CreatureAnim.flipped(&"idle", Vector2.ZERO, true))
	assert_false(CreatureAnim.flipped(&"idle", Vector2.ZERO, false))
	assert_false(CreatureAnim.flipped(&"idle", Vector2.RIGHT, true), "one that turned looks where it turned")
	assert_false(CreatureAnim.flipped(&"idle_down", Vector2.DOWN, true), "nor is one seen from the front")


func test_solo_the_raft_s_site_shows_each_thing_that_was_put_in() -> void:
	var site := session.get_node(^"RaftSite") as BuildSite
	var look := site.get_node(NodePath(String(StructureLook.NODE_NAME))) as StructureLook
	look.step()
	assert_true(look.pieces.visible, "the raft is drawn in the sand before anything is brought")
	assert_eq(look.pieces.lying, _lying(0, 0, 0), "with nothing in it")
	var body: PlayerBody = session.body(1)
	for row: Array in [[&"driftwood", 1, _lying(0, 1, 0)], [&"rope", 1, _lying(0, 1, 1)], [&"inner_tube", 2, _lying(2, 1, 1)], [&"driftwood", 5, _lying(2, 6, 1)]]:
		body.inventory.add(row[0], row[1])
		site.deposit(body)
		_let_it_land()
		look.step()
		assert_eq(look.pieces.lying, row[2], "after %d of %s" % [row[1], row[0]])
	body.inventory.add(&"rope", 2)
	site.deposit(body)
	_let_it_land()
	look.step()
	assert_eq(look.pieces.lying, _lying(2, 6, 3), "the whole raft")
	assert_true((autofree(WorkFx.new()) as WorkFx)._sprites_of(site).has(look.pieces), "they shake with the work")
	site.work(0.5)
	look.step()
	assert_false(look.pieces.visible, "the half-built raft stands where they lay")


func test_the_site_has_a_place_for_all_the_raft_asks_for() -> void:
	var data := StructureArtData.standard()
	var raft := GameState.content.get_entry(&"recipes", &"raft") as RecipeData
	var frames := int(data.site_pieces.get_size().x) / data.site_piece_size.x
	var room := Rect2(Vector2.ZERO, data.site_plan.get_size())
	assert_eq(raft.inputs.size(), RaftPieces.ORDER.size())
	for id: StringName in raft.inputs:
		assert_true(RaftPieces.ORDER.has(id), "%s is drawn" % id)
		assert_eq(data.site_places[id].size(), raft.inputs[id], "a place for each %s" % id)
		assert_true(data.site_piece_frames[id].x + data.site_piece_frames[id].y <= frames, "%s is in the sheet" % id)
		for place: Vector2 in data.site_places[id]:
			assert_true(room.has_point(place), "%s lies inside the line" % id)


func test_a_party_s_site_shows_that_something_is_missing_until_all_is_in() -> void:
	assert_eq(RaftPieces.heaped(6, 6, 6), PackedInt32Array([1, 1, 1, 1, 1, 1]), "one player's boards")
	assert_eq(RaftPieces.heaped(4, 6, 6), PackedInt32Array([1, 1, 1, 1, 0, 0]))
	assert_eq(RaftPieces.heaped(6, 8, 6), PackedInt32Array([2, 2, 1, 1, 0, 0]), "two players: six boards are not all")
	assert_eq(RaftPieces.heaped(8, 8, 6), PackedInt32Array([2, 2, 1, 1, 1, 1]))
	assert_eq(RaftPieces.heaped(3, 4, 3), PackedInt32Array([2, 1, 0]), "their ropes")
	assert_eq(RaftPieces.heaped(11, 12, 6), PackedInt32Array([2, 2, 2, 2, 2, 1]), "four players, one board short")
	assert_eq(RaftPieces.heaped(0, 0, 3), PackedInt32Array([0, 0, 0]))
	var site := session.get_node(^"RaftSite") as BuildSite
	var look := site.get_node(NodePath(String(StructureLook.NODE_NAME))) as StructureLook
	site.set_party(4)
	var body: PlayerBody = session.body(1)
	for row: Array in [[&"driftwood", 12], [&"rope", 6], [&"inner_tube", 2]]:
		for one: int in row[1]:
			body.inventory.add(row[0], 1)
			site.deposit(body)
			_let_it_land()
			look.step()
			assert_eq(look.pieces.lying[row[0]], one + 1, "%s number %d is drawn" % [row[0], one + 1])
	assert_true(site.inputs_complete())


func test_solo_nothing_loose_lies_in_the_site_as_if_it_were_put_in() -> void:
	var sandbar := load("res://resources/islands/sandbar.tres") as IslandLayoutData
	var built := IslandLayout.build(sandbar)
	var bed: Array[Vector2i] = RaftBed.under(built.terrain, built.raft_site)
	var from: Dictionary[Vector2i, int] = built.walk_distances_from(built.raft_site)
	var cells: Dictionary[Vector2i, bool] = {}
	for pickup: Dictionary in built.pickups:
		var cell: Vector2i = pickup["cell"]
		assert_false(bed.has(cell), "%s at %s lies in the site" % [pickup["item_id"], cell])
		assert_false(cells.has(cell), "two finds on %s" % cell)
		cells[cell] = true
	for glyph: String in ["w", "r"]:
		assert_true(bed.any(func(cell: Vector2i) -> bool: return sandbar.rows[cell.y][cell.x] == glyph), "the map draws a %s where the raft goes up" % glyph)
	for id: StringName in [&"driftwood", &"rope"]:
		var near: bool = built.pickups.any(func(pickup: Dictionary) -> bool: return pickup["item_id"] == id and from.get(pickup["cell"], 99) <= 8)
		assert_true(near, "a %s still lies close by" % id)


# The salt and the old net are laid by dice after everything else, and lay in the site now and then: whoever came to
# work at the raft was offered the salt instead.
func test_solo_no_salt_is_laid_in_the_site_either() -> void:
	var tuning: FoodTuning = Spoilage.tuning()
	var laid: int = 0
	for row: Array in [[&"sandbar", 1], [&"lighthouse_caridad", 4], [&"final_sandbar", 6]]:
		for dice: int in 12:
			var layout := IslandSource.resolve(row[0], row[1], dice)["layout"] as IslandLayoutData
			var built := IslandLayout.build(layout)
			var rng := RandomNumberGenerator.new()
			rng.seed = BuriedCaches.layout_seed(layout, row[1]) ^ FoodSpots.SEED_SALT
			var site: Array[Vector2i] = IslandLayout.with_round(RaftBed.under(built.terrain, built.raft_site))
			var finds: Array = built.pickups.map(func(pickup: Dictionary) -> Vector2i: return pickup["cell"])
			for cell: Vector2i in FoodSpots.salt_cells(built, tuning, rng):
				laid += 1
				assert_false(site.has(cell), "%s, seed %d: salt at %s in the raft's site" % [row[0], dice, cell])
				assert_false(finds.has(cell), "%s, seed %d: salt at %s on another find" % [row[0], dice, cell])
	assert_gt(laid, 36, "and it is laid all the same")


func _lying(tubes: int, boards: int, ropes: int) -> Dictionary[StringName, int]:
	return {&"inner_tube": tubes, &"driftwood": boards, &"rope": ropes}


func test_a_picture_fitted_to_a_size_the_window_no_longer_has_is_fitted_again() -> void:
	var whole := Vector2i(1920, 1080)
	assert_true(DisplayFit.is_misfit(Vector2i(1920, 1056), whole), "the window grew a title bar's worth and nobody said so")
	assert_eq(DisplayFit.best_scale(Vector2i(1920, 1056)), 2, "which is a picture a third smaller")
	assert_eq(DisplayFit.best_scale(whole), 3)
	assert_false(DisplayFit.is_misfit(whole, whole), "nothing to do")
	assert_false(DisplayFit.is_misfit(whole, Vector2i.ZERO), "a window put away has no size to fit to")


func test_solo_nothing_open_adds_nothing() -> void:
	assert_eq(hud.words_avoid_rects(), hud.panel_rects())


# de-la-mano-al-sitio: what is put in is seen in the site once it has come from the hands.
func _let_it_land() -> void:
	for fly: Node in get_tree().get_nodes_in_group(PutFly.GROUP):
		for i: int in 60:
			(fly as PutFly).step(0.05)
