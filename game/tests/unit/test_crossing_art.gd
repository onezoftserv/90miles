extends GutTest
## art-pass "Crossing look" (task 9.1; design.md D12, D15, T5, T15, T18, T19): the crossing's sea
## is the island's sea shader with an all-deep mask, at z -40, following `Crossing.scroll_px()`;
## its deck at -20 shows the raft frame for the vessel's integrity and is gone once sunk; a rider
## thrown in is cut at the water line beside it. With a host and a client both draw it from the
## state they hold, the shark of the pass included, and a late joiner draws the host's deck. Solo
## cases run on the crossing rig, offline; the others over ENet on localhost (NetHarness).
## Every look here follows its state in `_process`, so the waits count process frames: after a slow
## frame the engine runs several physics steps before one process frame, and a physics-frame wait
## could end before the look had moved (the sea still at its spawn origin, seen once in CI).

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SEA_SHADER: String = "res://scenes/art/sea/world_sea.gdshader"
const SEA_Z: int = -40
const DECK_Z: int = -20
const SHARK := CrossingBeat.Kind.SHARK_PASS
const SQUALL := CrossingBeat.Kind.SQUALL
const TIMEOUT_S: float = 6.0
## A scroll period: two lengths of the 32 px water texture (design.md T18).
const SCROLL_WRAP_PX: float = 64.0

var net: NetHarness
var islands: Array[SandbarIsland] = []
var rng := RandomNumberGenerator.new()
var _solo: bool = false


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if net != null:
		net.teardown()
		net = null
	for island: SandbarIsland in islands:
		island.free()
	islands.clear()
	if _solo:
		NetManager.leave()
		_solo = false


func _start_solo() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	_solo = true


# The sandbar in `session`, with a crossing launched on every route start (the shell's job).
func _setup(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	add_child(island)
	islands.append(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var routes := session.get_node("Routes") as IslandRoutes
	routes.route_started.connect(func(id: StringName, peers: Array[int]) -> void:
		var route := GameState.content.get_entry(&"routes", id) as RouteData
		var integrity: float = routes.departure_integrity.get(id, float(route.vessel_integrity))
		Crossing.launch(session, route, peers, integrity, DataEnums.DistanceBand.COAST, rng))


# A host and a client, spawned and settled, with both on a raft the host launched; the host's
# crossing gets a 600 s plan with no beats. Empty on a timeout.
func _raft_pair() -> Array[CoopSession]:
	net = NetHarness.new(self)
	var host := net.add_host(_setup)
	var client := await net.join(_setup)
	assert_not_null(client)
	if client == null:
		return []
	assert_true(await net.settle())
	net.silence_input()
	var site := host.get_node("RaftSite") as BuildSite
	for id: int in host.peer_ids():
		host.body(id).global_position = site.global_position
	var builder := host.body(1)
	builder.inventory.add(&"driftwood", 6)
	builder.inventory.add(&"inner_tube", 2)
	builder.inventory.add(&"rope", 3)
	site.deposit(builder)
	site.work(1.0)
	# island-pressure: by day the island's patrol would see the launch; this test is about the crossing.
	for boat: Creature in LaunchSight.boats_of(host):
		boat.get_parent().remove_child(boat)
		boat.queue_free()
	assert_true(host.start_route_for(1, &"raft"), "the raft leaves with both")
	var crossing := host.get_node_or_null(^"Crossing0") as Crossing
	if crossing == null:
		return []
	crossing.plan = CrossingPlan.create(600.0)
	var pair: Array[CoopSession] = [host, client]
	return pair


# The crossing numbered 0 on `session` once it exists and has a plan, or null.
func _crossing_on(session: CoopSession) -> Crossing:
	var path := NodePath(Crossing.node_name_for(0))
	var built := func() -> bool:
		var found := session.get_node_or_null(path) as Crossing
		return found != null and found.plan != null
	if not await wait_until(built, TIMEOUT_S):
		return null
	return session.get_node(path) as Crossing


func _sea_of(crossing: Crossing) -> Polygon2D:
	return crossing.get_node_or_null(^"Sea") as Polygon2D


func _deck_of(crossing: Crossing) -> Sprite2D:
	return crossing.get_node_or_null(^"Deck") as Sprite2D


# The raft frame StructureArt picks for `integrity`, or null for no deck.
func _raft_texture(integrity: float) -> Texture2D:
	var frame: StringName = StructureArt.raft_frame(integrity)
	if frame == StructureArt.NO_FRAME:
		return null
	return StructureArtData.standard().raft.get_frame_texture(frame, 0)


# True when `crossing`'s deck shows the raft frame for `integrity` (hidden at 0).
func _deck_shows(crossing: Crossing, integrity: float) -> bool:
	var deck := _deck_of(crossing)
	if deck == null:
		return false
	var wanted := _raft_texture(integrity)
	if wanted == null:
		return not deck.visible
	return deck.visible and deck.texture == wanted


# The rect `crossing`'s deck sprite covers, in the crossing's space (its children sit at (0, 0)).
func _deck_drawn_rect(deck: Sprite2D) -> Rect2:
	return deck.get_transform() * deck.get_rect()


# la-balsa-de-verdad: the picture is bigger than the deck the rules know and has it in its middle.
func _assert_drawn_round(deck: Sprite2D, crossing: Crossing) -> void:
	var drawn: Rect2 = _deck_drawn_rect(deck)
	assert_true(drawn.encloses(crossing.deck_rect()), "the raft's frame holds the whole deck")
	assert_eq(drawn.get_center(), crossing.deck_rect().get_center(), "the deck is in its middle")


func _water_line_on(body: PlayerBody) -> bool:
	var sprite := body.get_node_or_null(^"Look/Sprite") as CanvasItem
	var material := sprite.material as ShaderMaterial if sprite != null else null
	return material != null and bool(material.get_shader_parameter(&"water_line_on"))


func _shark_look(shark: Creature) -> AnimatedSprite2D:
	return shark.get_node_or_null(^"Look/Sprite") as AnimatedSprite2D


# The reef sharks `session` shows inside `sea` (the crossing's, not the island's).
func _sharks_in(session: CoopSession, sea: Rect2) -> Array[Creature]:
	var found: Array[Creature] = []
	for child: Node in session.entities.get_children():
		var creature := child as Creature
		if creature != null and creature.data.id == &"reef_shark" and not creature.is_queued_for_deletion() and sea.has_point(creature.position):
			found.append(creature)
	return found


func _assert_sea_is_deep_shader(crossing: Crossing, peer: String) -> void:
	var sea := _sea_of(crossing)
	assert_not_null(sea, "%s: the crossing's sea is a polygon" % peer)
	if sea == null:
		return
	assert_true(sea.is_in_group(&"art_view"), "%s: the sea is art" % peer)
	assert_eq(DrawOrder.absolute_z(sea), SEA_Z, "%s: the sea at -40" % peer)
	var material := sea.material as ShaderMaterial
	assert_not_null(material, "%s: the sea has a shader material" % peer)
	if material == null:
		return
	assert_eq((material.shader as Shader).resource_path, SEA_SHADER, "%s: the island's sea shader" % peer)
	var deep: int = TerrainArt.data().depth_steps[DataEnums.Terrain.DEEP]
	assert_eq(int(material.get_shader_parameter(&"deep_row")), deep, "%s: deep is the ramps' deep row" % peer)
	var bytes := sea.get(&"depth_bytes") as PackedByteArray
	assert_eq(bytes.size(), Crossing.SEA_TILES.x * Crossing.SEA_TILES.y, "%s: one depth byte per sea cell" % peer)
	var not_deep: int = 0
	for step: int in bytes:
		if step != deep:
			not_deep += 1
	assert_eq(not_deep, 0, "%s: every cell is the deep step, the deck's included (design.md T19)" % peer)
	assert_not_null(material.get_shader_parameter(&"depth_mask"), "%s: the mask is set" % peer)
	assert_not_null(material.get_shader_parameter(&"water"), "%s: so is the water texture" % peer)
	assert_not_null(material.get_shader_parameter(&"ramps"), "%s: and its ramps" % peer)
	assert_eq(SeaShaderChecks.drift_of(material), Vector2(SeaShaderChecks.DRIFT_PX_PER_S, 0.0), "%s: it drifts 5 px/s east, as the islands' sea does" % peer)


# The sea moved with `crossing.scroll_px()` and covers the whole sea rect at this scroll.
func _assert_sea_follows(crossing: Crossing, peer: String) -> void:
	var sea := _sea_of(crossing)
	if sea == null:
		return
	assert_eq(sea.position, Vector2(0.0, crossing.scroll_px()), "%s: the sea sits at the crossing's scroll" % peer)
	var bounds := Rect2(sea.polygon[0], Vector2.ZERO)
	for point: Vector2 in sea.polygon:
		bounds = bounds.expand(point)
	bounds.position += sea.position
	assert_true(bounds.encloses(crossing.sea_rect()), "%s: the scrolled sea still covers the crossing's sea" % peer)


# --- solo -----------------------------------------------------------------------------------------

func test_a_solo_crossing_sea_is_the_deep_sea_shader_under_everything() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	await wait_process_frames(2)
	_assert_sea_is_deep_shader(crossing, "solo")
	var sea := _sea_of(crossing)
	if sea != null:
		assert_true(DrawOrder.drawn_after(crossing.body_of(1), sea), "the rider over the sea")


func test_a_solo_crossing_sea_follows_the_crossing_scroll() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	await wait_process_frames(2)
	var first: float = crossing.scroll_px()
	_assert_sea_follows(crossing, "solo")
	await wait_seconds(0.3)
	assert_ne(crossing.scroll_px(), first, "the crossing scrolls")
	assert_between(crossing.scroll_px(), 0.0, SCROLL_WRAP_PX, "and wraps at 64 px")
	_assert_sea_follows(crossing, "solo")


# la-isla-de-nuevo: the water's texture repeats where the scroll wraps, its calm patches do not.
func test_a_solo_crossings_calm_patches_do_not_jump_when_the_scroll_wraps() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	await wait_process_frames(2)
	crossing.set_process(false)
	var sea := _sea_of(crossing) as CrossingSea
	sea.set_process(false)
	crossing.set(&"_scroll_px", 60.0)
	sea.call(&"_follow")
	var before: Vector2 = sea.position - sea.laps
	crossing.set(&"_scroll_px", 2.0)
	sea.call(&"_follow")
	assert_eq(sea.position.y, 2.0, "the scroll wrapped")
	assert_almost_eq((sea.position - sea.laps).y - before.y, 6.0, 0.001, "and the patches went on 6 px")
	assert_eq((sea.material as ShaderMaterial).get_shader_parameter(&"laps"), sea.laps)


func test_the_deck_shows_the_raft_frame_for_its_integrity_and_is_gone_once_sunk() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	await wait_process_frames(2)
	var deck := _deck_of(crossing)
	assert_not_null(deck, "the deck is a sprite")
	if deck == null:
		return
	assert_true(deck.is_in_group(&"art_view"))
	assert_eq(DrawOrder.absolute_z(deck), DECK_Z)
	var sea := _sea_of(crossing)
	if sea != null:
		assert_true(DrawOrder.drawn_after(deck, sea), "the deck over the sea")
	assert_true(DrawOrder.drawn_after(crossing.body_of(1), deck), "the rider aboard over the deck")
	_assert_drawn_round(deck, crossing)
	for value: float in [100.0, 50.0, 20.0, 0.0]:
		crossing.hit_vessel(crossing.integrity.value - value)
		await wait_process_frames(2)
		assert_eq(crossing.integrity.value, value)
		assert_true(_deck_shows(crossing, value), "at %d the deck shows %s" % [value, StructureArt.raft_frame(value)])
	assert_true(crossing.integrity.broken)
	assert_false(deck.visible, "a sunk deck is not drawn")


## art-terrain-polish D3 (C14): the raft leans toward land on the beach only. The crossing deck reads
## the raft's frames itself and never the look offset, so it stays on deck_rect.
func test_the_deck_ignores_the_beachs_look_offset() -> void:
	var offsets: Variant = StructureArtData.standard().get(&"look_offsets")
	assert_true(offsets is Dictionary and (offsets as Dictionary).get(StructureArt.KIND_RAFT, Vector2.ZERO) != Vector2.ZERO, "the beach raft has a look offset")
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	await wait_process_frames(2)
	var deck := _deck_of(crossing)
	assert_not_null(deck, "the deck")
	if deck == null:
		return
	_assert_drawn_round(deck, crossing)


# --- art-mood-pass C35 (D6, D7, D8): life on the open sea ----------------------------------------

const CRESTS_Z: int = -38
const WAKE_Z: int = -35
## The deep ramp and the one lighter blue a crest may hold: never the fin's, the ring's or the
## wake's white and pale blue.
const CREST_COLOURS: PackedStringArray = ["#1f649c", "#2670a8", "#2b93bd", "#45a9cf", "#8fe0f0"]
const WAKE_COLOURS: PackedStringArray = ["#cbdbfc", "#9badb7"]
const FLOTSAM := CrossingBeat.Kind.FLOTSAM


# The colours of every opaque texel of `texture`.
func _colours_of(texture: Texture2D) -> PackedStringArray:
	var image: Image = ArtChecks.read_png(texture.resource_path)
	var seen: PackedStringArray = []
	for y: int in image.get_height():
		for x: int in image.get_width():
			var colour: Color = image.get_pixel(x, y)
			if colour.a8 > 0 and not seen.has(ArtChecks.hex(colour)):
				seen.append(ArtChecks.hex(colour))
	return seen


func _only(colours: PackedStringArray, allowed: PackedStringArray) -> PackedStringArray:
	var other: PackedStringArray = []
	for colour: String in colours:
		if not allowed.has(colour):
			other.append(colour)
	return other


## art-mood-pass 5.1, one player offline: on a raft crossing at 100, CrossingCrests at z -38 shows
## crests in the deep ramp and #4a85a8 only, inside the sea, moving with the water.
func test_a_solo_raft_crossing_shows_crests_in_deep_colours_that_move_with_the_water() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	CrossingRig.run(crossing, 1.0)
	await wait_process_frames(2)
	var crests := crossing.get_node_or_null(^"Crests") as CrossingCrests
	assert_not_null(crests, "the crossing has its crests")
	if crests == null:
		return
	assert_true(crests.is_in_group(&"art_view"))
	assert_eq(DrawOrder.absolute_z(crests), CRESTS_Z)
	assert_eq(_only(_colours_of(crests.texture), CREST_COLOURS), PackedStringArray(), "crests in the deep ramp and #4a85a8 only")
	var shown: Array = crests.shown()
	assert_gt(shown.size(), 3, "crests on the open sea")
	for crest: Dictionary in shown:
		assert_true(crossing.sea_rect().has_point(crest["at"]), "%s inside the sea" % crest["at"])
		assert_between(int(crest["frame"]), 0, 2)
	var before: Array = shown.duplicate(true)
	CrossingRig.run(crossing, 0.5)
	assert_ne(crests.shown(), before, "the crests move with the water")


## art-mood-pass 5.1, one player offline: CrossingWake at z -35 shows a bow wake on the deck's north
## edge and a stern wake trailing south, both inside the deck's x span, in #cbdbfc and #9badb7.
func test_a_solo_raft_crossing_shows_a_bow_and_a_stern_wake_inside_the_deck() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	CrossingRig.run(crossing, 0.5)
	await wait_process_frames(2)
	var wake := crossing.get_node_or_null(^"Wake") as CrossingWake
	assert_not_null(wake, "the crossing has its wake")
	if wake == null:
		return
	assert_true(wake.is_in_group(&"art_view"))
	assert_eq(DrawOrder.absolute_z(wake), WAKE_Z)
	for texture: Texture2D in [wake.bow_texture, wake.stern_texture]:
		assert_eq(_only(_colours_of(texture), WAKE_COLOURS), PackedStringArray(), "%s in #cbdbfc and #9badb7 only" % texture.resource_path)
	assert_eq(ArtTuning.standard().wake_steps % 6, 0, "the wake's steps per wrap divide by its 2 bow and 3 stern frames")
	var shown: Array = wake.shown()
	assert_eq(shown.size(), 1, "one wake for the raft")
	if shown.is_empty():
		return
	# la-balsa-de-verdad: the wake runs round what the picture has in the water, not the 4x2 deck.
	var deck := crossing.deck_rect()
	var hull: Rect2 = DeckArt.hull(StructureArtData.standard().raft, deck)
	hull.position += deck.get_center()
	assert_true(hull.encloses(Rect2(deck.position, Vector2(deck.size.x, deck.size.y - 4.0))), "the hull is at least the deck: %s" % hull)
	var one: Dictionary = shown[0]
	assert_false(bool(one["small"]), "the raft's is the full wake")
	for part: String in ["bow", "stern"]:
		var rect: Rect2 = one[part]
		assert_true(rect.position.x >= hull.position.x and rect.end.x <= hull.end.x, "the %s wake %s inside the hull's x span %s" % [part, rect, hull])
	assert_lte((one["bow"] as Rect2).end.y, hull.position.y + 1.0, "the bow wake on the hull's north edge")
	assert_gte((one["stern"] as Rect2).end.y, hull.end.y + 12.0, "the stern wake trails south of the hull")


## art-mood-pass 5.1, one player offline: a swimmers' route and a sunk deck show no wake.
func test_no_wake_on_a_swim_or_once_the_deck_has_sunk() -> void:
	_start_solo()
	var swim := CrossingRig.make(self, &"binoculars_swim", 1, 0.0, 90.0)
	CrossingRig.run(swim, 0.5)
	assert_true((swim.get_node(^"Wake") as CrossingWake).shown().is_empty(), "no vessel, no wake")
	var raft := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	raft.hit_vessel(100.0)
	CrossingRig.run(raft, 0.2)
	assert_true((raft.get_node(^"Wake") as CrossingWake).shown().is_empty(), "a sunk deck has no wake")


## art-mood-pass 5.1: a board route shows one small wake per intact board, inside that board's span.
func test_a_board_route_shows_one_small_wake_per_intact_board() -> void:
	_start_solo()
	FixtureRoutes.put_in()
	var crossing := CrossingRig.make(self, &"test_board", 2, 0.0, 90.0)
	CrossingRig.run(crossing, 0.2)
	var wake := crossing.get_node(^"Wake") as CrossingWake
	var shown: Array = wake.shown()
	assert_eq(shown.size(), 2, "one per board")
	for one: Dictionary in shown:
		assert_true(bool(one["small"]), "a board's wake is small")
		var deck: Rect2 = one["deck"]
		for part: String in ["bow", "stern"]:
			var rect: Rect2 = one[part]
			assert_true(rect.position.x >= deck.position.x and rect.end.x <= deck.end.x, "the board's %s wake inside its span" % part)
	crossing.boards[2].hit(crossing.boards[2].maximum)
	assert_eq(wake.shown().size(), 1, "a broken board has none")
	FixtureRoutes.take_out()


# A solo raft crossing with flotsam of `item` in lane 3 reaching the deck at 6 s, run until it is on
# the sea; the crossing and the beat.
func _flotsam_crossing(item: StringName) -> Array:
	_start_solo()
	var index: int = CrossingTuning.standard().flotsam_items.find(item) if item != CrossingTuning.PLANK_ID else CrossingTuning.standard().flotsam_items.find(CrossingTuning.PLANK_ID)
	var beat := CrossingBeat.create(6.0, FLOTSAM, 3, index)
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [beat])
	CrossingRig.run(crossing, 3.0)
	return [crossing, beat]


## art-mood-pass 5.1 (D8), one player offline: a coconut in lane 3 is drawn from the coconut's icon,
## cut at its waterline with at least 9 rows above it, with a ring at the line, bobbing at most 1 px,
## centred on the beat where the GRAB point's piece is, or as few px aside as it takes to float clear of the hull.
func test_a_solo_coconut_piece_is_drawn_from_its_icon_above_its_waterline_with_a_ring() -> void:
	var made := _flotsam_crossing(&"coco")
	var crossing: Crossing = made[0]
	var beat: CrossingBeat = made[1]
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	var coco := GameState.content.get_entry(&"items", &"coco") as ItemData
	var bobs: Dictionary[int, bool] = {}
	for step: int in 12:
		var look: Dictionary = hazards.piece_look(beat)
		assert_same(look["texture"], coco.sprite, "drawn from the coconut's own icon")
		var region: Rect2 = look["region"]
		var image: Image = ArtChecks.read_png(coco.sprite.resource_path)
		var top: int = int(region.end.y)
		for y: int in image.get_height():
			for x: int in image.get_width():
				if image.get_pixel(x, y).a8 > 0:
					top = mini(top, y)
		assert_gte(int(region.end.y) - top, 9, "at least 9 rows of the icon above the line")
		assert_lt(int(region.end.y), image.get_height(), "the rows under the line are cut")
		assert_not_null(look["ring"], "a ring at the line")
		var centre: Vector2 = (look["at"] as Vector2) + Vector2(image.get_width(), 0.0) / 2.0 + Vector2(0.0, image.get_height() / 2.0)
		var drawn_off: Vector2 = centre - (crossing.beat_center(beat) - hazards.global_position)
		# la-balsa-de-verdad: the few px that keep it off the hull it goes by.
		drawn_off.x -= CrossingHits.of(crossing).aside_of(crossing, crossing.beat_center(beat).x, image.get_width() / 2.0, crossing.elapsed_s - beat.time_s)
		assert_lte(absf(drawn_off.x), 0.5, "centred on the beat")
		assert_lte(absf(drawn_off.y), 1.5, "bobbing at most 1 px off the beat")
		bobs[int(look["bob"])] = true
		CrossingRig.run(crossing, 0.1)
	assert_true(bobs.keys().all(func(b: int) -> bool: return b == 0 or b == 1), "a 1 px bob: %s" % [bobs.keys()])


## art-mood-pass D8: every flotsam item keeps at least 9 rows of its icon above the line.
func test_every_flotsam_item_keeps_9_rows_above_its_waterline() -> void:
	var tuning := CrossingTuning.standard()
	for item: StringName in tuning.flotsam_items:
		if item == CrossingTuning.PLANK_ID:
			continue
		# Re-pinned 2026-12-10 (botella-al-mar): the bottle is no item; it floats with the icon its
		# tuning names, which keeps the same rule.
		if item == BottleTuning.PIECE_ID:
			item = BottleTuning.standard().icon_item
		# crossing-encounters: a castaway or a turtle floats as its own sprite, under the same rule.
		var encounter := EncounterTuning.of(tuning, item)
		var image: Image
		if encounter != null and not encounter.crew_npc.is_empty():
			# la-balsa-de-al-lao: another raft is composed with its people, under the same rule.
			image = OtherRaftArt.of_group(encounter.crew_npc, 0).get_image()
		else:
			image = ArtChecks.read_png(encounter.float_sprite.resource_path if encounter != null else (GameState.content.get_entry(&"items", item) as ItemData).sprite.resource_path)
		var cut: Rect2i = CrossingArt.waterline_cut(image, ArtTuning.standard())
		var top: int = image.get_height()
		for y: int in image.get_height():
			for x: int in image.get_width():
				if image.get_pixel(x, y).a8 > 0:
					top = mini(top, y)
		assert_gte(cut.end.y - top, 9, "%s keeps 9 rows above its line" % item)


## art-mood-pass 5.1 (D8), one player offline: the plank piece is drawn from sea/plank.png.
func test_a_solo_plank_piece_uses_the_plank_art() -> void:
	var made := _flotsam_crossing(CrossingTuning.PLANK_ID)
	var hazards := (made[0] as Crossing).get_node(^"Hazards") as CrossingHazards
	var look: Dictionary = hazards.piece_look(made[1])
	assert_eq((look["texture"] as Texture2D).resource_path, "res://assets/art/sea/plank.png")


# --- art-crossing-hazards (D1-D5): rocks, debris and leaks ------------------------------------

const ROCK := CrossingBeat.Kind.ROCK
const DEBRIS := CrossingBeat.Kind.DEBRIS
const SPURT_Z: int = -19
## The collars' foam: the wake's colours, never the fin's #ffffff.
const COLLAR_COLOURS: PackedStringArray = ["#cbdbfc", "#9badb7"]
## The jet: a black and #222034 crack, #cbdbfc water with a #639bff core.
const JET_COLOURS: PackedStringArray = ["#000000", "#222034", "#cbdbfc", "#639bff"]
const ROCK_ART: String = "res://assets/art/sea/rock.png"
const DEBRIS_ART: String = "res://assets/art/sea/debris.png"
const PLANK_ART: String = "res://assets/art/sea/plank.png"
const SPURT_ART: String = "res://assets/art/fx/leak_spurt.png"


# The smallest rect holding every opaque texel of `image`.
func _opaque_bounds(image: Image) -> Rect2i:
	var bounds := Rect2i()
	var found: bool = false
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a8 > 0:
				var cell := Rect2i(x, y, 1, 1)
				bounds = bounds.merge(cell) if found else cell
				found = true
	return bounds


# A solo raft crossing with a rock in lane 2 reaching the deck at 6 s and debris in lane -1 at 6.5 s,
# run until both are on the sea: [crossing, rock, debris].
func _hazard_crossing() -> Array:
	_start_solo()
	var rock := CrossingBeat.create(6.0, ROCK, 2)
	var debris := CrossingBeat.create(6.5, DEBRIS, -1)
	var beats: Array[RefCounted] = [rock, debris]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
	CrossingRig.run(crossing, 2.0)
	return [crossing, rock, debris]


## art-crossing-hazards 1.1 (D1-D3), one player offline: a rock in lane 2 and debris in lane -1 are
## drawn from their own art, never the flotsam plank, standing where the crossing places them, each
## outlined body exactly its lane's width at the raft's pixel scale, with a collar centred on its
## waterline (the body's bottom row) that reaches at most hazard_collar_px past it a side, in foam
## colours that are not the fin's white.
func test_a_solo_raft_crossings_rock_and_debris_are_drawn_from_their_art_at_lane_width() -> void:
	var made := _hazard_crossing()
	var crossing: Crossing = made[0]
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	var art := ArtTuning.standard()
	assert_eq(hazards.shown_beats().size(), 2, "the rock and the debris are on the sea")
	var cases: Array = [[made[1], ROCK_ART, crossing.tuning.rock_width_tiles], [made[2], DEBRIS_ART, crossing.tuning.debris_width_tiles]]
	for one: Array in cases:
		var beat: CrossingBeat = one[0]
		var kind: String = CrossingBeat.Kind.keys()[beat.kind]
		var look: Dictionary = CrossingArt.hazard_look(crossing, beat)
		assert_false(look.is_empty(), "%s: a look" % kind)
		if look.is_empty():
			continue
		var texture := look["texture"] as Texture2D
		assert_eq(texture.resource_path, one[1], "%s: drawn from its own art" % kind)
		assert_ne(texture.resource_path, PLANK_ART, "%s: never the flotsam plank" % kind)
		var image: Image = ArtChecks.read_png(texture.resource_path)
		var body: Rect2i = _opaque_bounds(image)
		assert_eq(body.size.x, roundi(float(one[2]) * Crossing.TILE_PX), "%s: its outlined body exactly its lane's width" % kind)
		var at: Vector2 = look["at"]
		var centre: Vector2 = at + texture.get_size() / 2.0
		var place: Vector2 = crossing.beat_center(beat) - hazards.global_position
		assert_lte(absf(centre.x - place.x), 0.5, "%s: centred on its lane, %s against %s" % [kind, centre, place])
		# la-balsa-de-verdad: a tall body stands on its waterline, half a tile south of its place.
		assert_lte(absf(at.y + texture.get_size().y - Crossing.TILE_PX / 2.0 - place.y), 0.5, "%s: its waterline at its place down the sea" % kind)
		var surf := look["surf"] as Texture2D
		assert_not_null(surf, "%s: a collar" % kind)
		if surf == null:
			continue
		var frame: Vector2 = look["surf_size"]
		var surf_at: Vector2 = look["surf_at"]
		var line_y: float = at.y + float(body.end.y - 1)
		assert_eq(surf_at.y + floorf(frame.y / 2.0), line_y, "%s: the collar centred on its waterline" % kind)
		var reach: float = (frame.x - float(body.size.x)) / 2.0
		assert_between(reach, 0.0, float(art.hazard_collar_px), "%s: the collar reaches at most %d px past it a side" % [kind, art.hazard_collar_px])
		assert_eq(surf_at.x, at.x + float(body.position.x) - reach, "%s: the collar centred under it" % kind)
		assert_eq(_only(_colours_of(surf), COLLAR_COLOURS), PackedStringArray(), "%s: the collar in foam colours, never the fin's white" % kind)
		var frames: int = roundi(surf.get_width() / frame.x)
		assert_between(int(look["surf_frame"]), 0, frames - 1, "%s: a collar frame" % kind)


## art-crossing-hazards 1.1 (D4), one player offline: an open leak is a jet from fx/leak_spurt.png,
## in its crack and water colours, its bottom middle on the leak's place, over the deck and under the
## rider aboard.
func test_a_solo_raft_crossings_leak_is_a_jet_over_the_deck_and_under_the_rider() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	crossing.hole_vessel(CrossingBeat.create(1.0, DEBRIS, 1))
	CrossingRig.run(crossing, 0.2)
	await wait_process_frames(2)
	assert_eq(crossing.leaks.list.size(), 1, "an open leak")
	assert_eq(crossing.rider_state(1), Crossing.Rider.ABOARD, "the rider is aboard")
	if crossing.leaks.list.is_empty():
		return
	var hazards := crossing.get_node(^"Hazards") as CrossingHazards
	var leak: Dictionary = crossing.leaks.list[0]
	var look: Dictionary = CrossingArt.spurt_look(crossing, 0)
	assert_false(look.is_empty(), "a jet")
	if look.is_empty():
		return
	var texture := look["texture"] as Texture2D
	assert_eq(texture.resource_path, SPURT_ART)
	assert_eq(_only(_colours_of(texture), JET_COLOURS), PackedStringArray(), "a dark crack and a jet of water")
	var size: Vector2 = look["size"]
	var foot: Vector2 = (look["at"] as Vector2) + Vector2(size.x / 2.0, size.y)
	var spot: Vector2 = crossing.leak_position(leak) - hazards.global_position
	assert_lte(foot.distance_to(spot), 1.0, "its bottom middle on the leak's place: %s against %s" % [foot, spot])
	var spurts := hazards.get_node_or_null(^"Spurts") as CanvasItem
	assert_not_null(spurts, "the spurts' own child")
	if spurts == null:
		return
	assert_eq(DrawOrder.absolute_z(spurts), SPURT_Z)
	assert_true(DrawOrder.drawn_after(spurts, _deck_of(crossing)), "over the deck")
	assert_true(DrawOrder.drawn_after(crossing.body_of(1), spurts), "under the rider")


## art-crossing-hazards 1.1 (D2, D4, D5), one player offline: the collars' and the jet's frames step
## with the plan clock at hazard_fps, offset by the beat's index in the plan or the leak's place in
## the crossing's list of leaks, so two leaks open at one time never pulse together.
func test_hazard_frames_step_with_the_plan_clock_and_two_leaks_differ() -> void:
	var art := ArtTuning.standard()
	assert_gt(art.hazard_fps, 0.0)
	var step: float = 1.0 / art.hazard_fps
	for frames: int in [2, 3]:
		assert_eq(CrossingArt.hazard_frame(0, frames, 0.0), 0, "%d frames: the first at 0 s" % frames)
		assert_eq(CrossingArt.hazard_frame(0, frames, step * 1.5), 1, "%d frames: the next a frame later" % frames)
		assert_eq(CrossingArt.hazard_frame(0, frames, step * (frames + 0.5)), 0, "%d frames: and round again" % frames)
		assert_eq(CrossingArt.hazard_frame(1, frames, step * 0.5), 1, "%d frames: offset by the index" % frames)
	var made := _hazard_crossing()
	var crossing: Crossing = made[0]
	var rock: CrossingBeat = made[1]
	var seen: Dictionary[int, bool] = {}
	for i: int in 6:
		var look: Dictionary = CrossingArt.hazard_look(crossing, rock)
		assert_eq(int(look["surf_frame"]), CrossingArt.hazard_frame(crossing.plan.index_of(rock), 3, crossing.elapsed_s), "the rock's collar frame is the plan clock's")
		seen[int(look["surf_frame"])] = true
		CrossingRig.run(crossing, 0.1)
	assert_eq(seen.size(), 3, "the rock's collar steps through its 3 frames: %s" % [seen.keys()])
	crossing.hole_vessel(CrossingBeat.create(1.0, DEBRIS, 1))
	crossing.hole_vessel(CrossingBeat.create(1.0, DEBRIS, -1))
	assert_eq(crossing.leaks.list.size(), 2, "two leaks open")
	if crossing.leaks.list.size() < 2:
		return
	var first: Dictionary = CrossingArt.spurt_look(crossing, 0)
	var second: Dictionary = CrossingArt.spurt_look(crossing, 1)
	assert_eq(int(first["frame"]), CrossingArt.hazard_frame(0, 3, crossing.elapsed_s), "the jet's frame is the plan clock's")
	assert_eq(int(second["frame"]), CrossingArt.hazard_frame(1, 3, crossing.elapsed_s), "offset by its place in the list")
	assert_ne(first["frame"], second["frame"], "two leaks never pulse together")


## art-crossing-hazards 1.1 (D1-D3): the rock's and the debris's outline rings reach 3:1 on the deep
## and on the shallows, and every collar frame on the deep, the crossing's own ground.
func test_rocks_debris_and_their_collars_stand_out_on_the_deep() -> void:
	var tuning := ArtTuning.standard()
	var both: Dictionary[StringName, Color] = {&"shallows": tuning.water_grounds[&"shallows"], &"deep": tuning.water_grounds[&"deep"]}
	var deep: Dictionary[StringName, Color] = {&"deep": tuning.water_grounds[&"deep"]}
	var failures: PackedStringArray = []
	for path: String in [ROCK_ART, DEBRIS_ART]:
		var image: Image = ArtChecks.read_png(path)
		failures.append_array(ArtChecks.check_water_contrast(path, image, Rect2i(Vector2i.ZERO, image.get_size()), both, tuning.contrast_min))
	for pair: Array in [["res://assets/art/sea/rock_surf.png", 3], ["res://assets/art/sea/debris_surf.png", 2]]:
		var image: Image = ArtChecks.read_png(pair[0])
		var width: int = image.get_width() / int(pair[1])
		for index: int in int(pair[1]):
			var frame := Rect2i(index * width, 0, width, image.get_height())
			failures.append_array(ArtChecks.check_water_contrast("%s[%d]" % [pair[0], index], image, frame, deep, tuning.contrast_min))
	assert_eq(failures, PackedStringArray())


## art-crossing-hazards (spec "Crossing hazard frames and drawing only"), one player offline: a raft
## crossing with rocks, debris and the leak it opens runs the same with its hazards drawn and with
## its Hazards node gone.
func test_a_solo_crossing_runs_the_same_with_and_without_its_hazards_drawn() -> void:
	_start_solo()
	var runs: Array[Dictionary] = []
	for drawn: bool in [true, false]:
		var beats: Array[RefCounted] = [CrossingBeat.create(1.5, DEBRIS, 1), CrossingBeat.create(2.5, ROCK, 0), CrossingBeat.create(3.0, ROCK, 5)]
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
		# Only the test's own steps advance the crossing, so the frames waited for the look to draw add
		# no time to either run.
		crossing.set_physics_process(false)
		if not drawn:
			crossing.get_node(^"Hazards").free()
		for second: int in 4:
			CrossingRig.run(crossing, 1.0)
			await wait_process_frames(1)
		var placed: Array = []
		for event: RefCounted in crossing.plan.events:
			var beat := event as CrossingBeat
			placed.append([beat.kind, beat.lane, beat.time_s])
		runs.append({"integrity": crossing.integrity.value, "leaks": crossing.leaks.to_array(), "rider": crossing.rider_state(1), "beats": placed, "elapsed": crossing.elapsed_s})
	assert_eq(runs[0], runs[1], "the same crossing with and without its hazards drawn")
	assert_lt(float(runs[0]["integrity"]), 100.0, "the debris and the rock hit the raft")
	assert_false((runs[0]["leaks"] as Array).is_empty(), "the debris opened a leak")


# --- art-sprite-polish D2 (C22, SP5): a swimmer north of the deck goes under it ------------------

## Between the crossing's sea (-40) and its deck (-20): a swimmer just north of a drawn deck.
const UNDER_DECK_Z: int = -21


func _player_look(body: PlayerBody) -> PlayerLook:
	return body.get_node(^"Look") as PlayerLook


# Puts `body` at `at` and draws its look there now.
func _swim_at(body: PlayerBody, at: Vector2) -> PlayerLook:
	body.global_position = at
	var look := _player_look(body)
	look.step(0.0)
	return look


# A solo raft crossing with its rider thrown in and swimming.
func _solo_swimmer(route: StringName, integrity: float) -> Crossing:
	_start_solo()
	var crossing := CrossingRig.make(self, route, 1, integrity, 90.0)
	crossing.throw_in(1)
	CrossingRig.run(crossing, 0.2)
	await wait_process_frames(2)
	return crossing


## art-sprite-polish 7.1, one player offline: a swimmer 1 px north of the deck's top edge, within its
## span, is drawn after the sea and before the deck; beside the deck (east), south of it and aboard
## the rider keeps z 0; and once the deck has sunk the north swimmer is back at z 0.
func test_a_solo_swimmer_north_of_the_deck_goes_under_it_and_nowhere_else() -> void:
	var crossing: Crossing = await _solo_swimmer(&"raft", 100.0)
	var body := crossing.body_of(1)
	var deck := crossing.deck_rect()
	var look := _swim_at(body, Vector2(deck.get_center().x, deck.position.y - 1.0))
	assert_true(PlayerPose.shows_swim_ring(look.pose), "swimming: %s" % PlayerPose.Pose.keys()[look.pose])
	assert_eq(look.z_index, UNDER_DECK_Z, "north of the deck: under it")
	assert_true(DrawOrder.drawn_after(look, _sea_of(crossing)), "over the sea")
	assert_true(DrawOrder.drawn_after(_deck_of(crossing), look), "under the deck")
	look = _swim_at(body, Vector2(deck.position.x - 4.0, deck.position.y - 1.0))
	assert_eq(look.z_index, UNDER_DECK_Z, "north of the deck's west corner, within the sprite's half-width")
	CrossingRig.put_beside_deck(crossing, body, 6.0)
	look = _swim_at(body, body.global_position)
	assert_eq(look.z_index, 0, "beside the deck, east")
	look = _swim_at(body, Vector2(deck.get_center().x, deck.end.y + 6.0))
	assert_eq(look.z_index, 0, "south of the deck")
	look = _swim_at(body, Vector2(deck.end.x + 40.0, deck.position.y - 1.0))
	assert_eq(look.z_index, 0, "north but well east of the deck")
	crossing.bring_aboard(1)
	CrossingRig.run(crossing, 0.2)
	look = _player_look(body)
	look.step(0.0)
	assert_false(PlayerPose.shows_swim_ring(look.pose), "aboard")
	assert_eq(look.z_index, 0, "a rider aboard")
	crossing.throw_in(1)
	CrossingRig.run(crossing, 0.2)
	crossing.hit_vessel(crossing.integrity.value)
	assert_false(crossing.integrity.intact(), "the deck has sunk")
	look = _swim_at(crossing.body_of(1), Vector2(deck.get_center().x, deck.position.y - 1.0))
	assert_eq(look.z_index, 0, "no deck: back at z 0")


## art-sprite-polish 7.1, one player offline: on a board route a swimmer north of a board goes under
## that board.
func test_a_solo_swimmer_north_of_a_board_goes_under_it() -> void:
	FixtureRoutes.put_in()
	var crossing: Crossing = await _solo_swimmer(&"test_board", 0.0)
	var board := crossing.deck_rect_of(1)
	assert_true(crossing.boards[1].intact(), "the board is afloat")
	var look := _swim_at(crossing.body_of(1), Vector2(board.get_center().x, board.position.y - 1.0))
	FixtureRoutes.take_out()
	assert_true(PlayerPose.shows_swim_ring(look.pose), "swimming")
	assert_eq(look.z_index, UNDER_DECK_Z, "north of the board: under it")


## art-sprite-polish 7.1, one player offline: an island swimmer, with no crossing, keeps z 0.
func test_a_solo_island_swimmer_keeps_z_0() -> void:
	_start_solo()
	var rig := CreatureRig.make(self)
	var body := rig.player(Vector2i(20, 10))
	body.movement_state = MovementStep.Move.SWIM
	var look := _player_look(body)
	look.step(0.0)
	assert_true(PlayerPose.shows_swim_ring(look.pose), "swimming")
	assert_eq(look.z_index, 0, "no crossing, no deck")


# --- art-sprite-polish D3 (SP1): the fin stays off the deck -------------------------------------

## The rows the water-line shader draws under the line (art_common.gdshaderinc ART_FADE_ROWS).
const FIN_FADE_ROWS: int = 4


# The box of the drawn pixels of `shark`'s current frame, where its look draws it: the frame's
# non-clear texels down to the water line's last faded row, mirrored as the sprite is.
func _fin_box(shark: Creature) -> Rect2:
	var sprite := shark.get_node(^"Look/Sprite") as AnimatedSprite2D
	var atlas := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame) as AtlasTexture
	var cell: Image = ArtChecks.read_png(atlas.atlas.resource_path).get_region(Rect2i(atlas.region))
	var entry := (load("res://assets/art/creatures/creature_art.tres") as CreatureArt).entry(&"reef_shark")
	var rows: int = mini(cell.get_height(), int(entry.water_line_px) + FIN_FADE_ROWS)
	var low := Vector2i(cell.get_width(), rows)
	var high := Vector2i(-1, -1)
	for y: int in rows:
		for x: int in cell.get_width():
			if cell.get_pixel(x, y).a8 > 0:
				var drawn_x: int = cell.get_width() - 1 - x if sprite.flip_h else x
				low = Vector2i(mini(low.x, drawn_x), mini(low.y, y))
				high = Vector2i(maxi(high.x, drawn_x), maxi(high.y, y))
	var top_left: Vector2 = sprite.global_position - Vector2(cell.get_size()) / 2.0
	return Rect2(top_left + Vector2(low), Vector2(high - low + Vector2i.ONE))


func _crossing_sharks(crossing: Crossing) -> Array[Creature]:
	var found: Array[Creature] = []
	for child: Node in (crossing.get_parent() as CoopSession).entities.get_children():
		if child is Creature and (child as Creature).data.id == &"reef_shark" and not child.is_queued_for_deletion():
			found.append(child as Creature)
	return found


# Runs `crossing` past its shark pass at 6 s and the shark's circle, drawing each shark every step,
# and returns what the fin's drawn box did: the steps it was drawn, and every overlap of an intact
# deck or board rect or step outside the sea.
func _fin_pass(crossing: Crossing, rects: Callable) -> Dictionary:
	var drawn: int = 0
	var spots: Dictionary[Vector2i, bool] = {}
	var bad: PackedStringArray = []
	for step: int in 140:
		crossing.advance(CrossingRig.STEP_S)
		for peer: int in crossing.peers():
			crossing.body_of(peer).advance(CrossingRig.STEP_S)
		for shark: Creature in _crossing_sharks(crossing):
			shark.advance(CrossingRig.STEP_S)
			if shark.is_queued_for_deletion():
				continue
			(shark.get_node(^"Look") as CreatureLook).step(CrossingRig.STEP_S)
			var box := _fin_box(shark)
			drawn += 1
			spots[Vector2i(shark.position.round())] = true
			for rect: Rect2 in rects.call():
				if box.intersects(rect):
					bad.append("%.1f s: %s over %s (%s)" % [crossing.elapsed_s, box, rect, (shark.get_node(^"Look/Sprite") as AnimatedSprite2D).animation])
			if not crossing.sea_rect().encloses(box):
				bad.append("%.1f s: %s outside the sea" % [crossing.elapsed_s, box])
	return {"drawn": drawn, "spots": spots.size(), "bad": bad}


## art-sprite-polish 6.1 (D3, SP1), one player offline: in a raft crossing whose shark pass names the
## east side, the fin's drawn box never overlaps the intact deck from the warning (5 s before the
## pass) through its circle and strike to its retreat, and stays inside the sea.
func test_a_solo_raft_crossings_fin_never_draws_over_the_deck() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(6.0, SHARK, 0, CrossingBeat.Side.EAST)])
	var deck := func() -> Array[Rect2]:
		var rects: Array[Rect2] = []
		if crossing.integrity.intact():
			rects.append(crossing.deck_rect())
		return rects
	var result := _fin_pass(crossing, deck)
	assert_gt(int(result["drawn"]), 50, "the fin was drawn from its warning to its retreat")
	assert_gt(int(result["spots"]), 2, "it circled and then struck")
	assert_eq(result["bad"], PackedStringArray(), "the fin's drawn box stays off the deck and in the sea")


## art-sprite-polish 6.1 (D3, SP1), one player offline: on a board crossing the fin's drawn box never
## overlaps the intact board.
func test_a_solo_board_crossings_fin_never_draws_over_the_board() -> void:
	_start_solo()
	FixtureRoutes.put_in()
	var crossing := CrossingRig.make(self, &"test_board", 1, 0.0, 90.0, [CrossingBeat.create(6.0, SHARK, 0, CrossingBeat.Side.EAST)])
	var boards := func() -> Array[Rect2]:
		var rects: Array[Rect2] = []
		for peer: int in crossing.boards:
			if crossing.boards[peer].intact():
				rects.append(crossing.deck_rect_of(peer))
		return rects
	var result := _fin_pass(crossing, boards)
	FixtureRoutes.take_out()
	assert_gt(int(result["drawn"]), 50, "the fin was drawn from its warning to its retreat")
	assert_eq(result["bad"], PackedStringArray(), "the fin's drawn box stays off the board and in the sea")


func test_a_solo_raft_crossing_with_a_squall_throw_in() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(0.5, SQUALL)])
	var body := crossing.body_of(1)
	CrossingRig.run(crossing, 0.6)
	assert_eq(crossing.rider_state(1), Crossing.Rider.IN_WATER, "the squall throws the rider in")
	CrossingRig.put_beside_deck(crossing, body, 6.0)
	CrossingRig.run(crossing, 0.3)
	await wait_process_frames(2)
	assert_true(_deck_shows(crossing, crossing.integrity.value), "the deck at the vessel's integrity")
	assert_false(crossing.deck_rect().has_point(body.global_position), "the swimmer beside the deck")
	assert_true(_water_line_on(body), "the swimmer is cut at the water line")
	var shadow := body.get_node_or_null(^"Look/Shadow") as CanvasItem
	assert_true(shadow != null and not shadow.visible, "with no shadow")
	var sea := _sea_of(crossing)
	if sea != null:
		assert_true(DrawOrder.drawn_after(body, sea), "drawn over the sea")
	_assert_sea_follows(crossing, "solo")


func test_drawing_the_crossing_changes_nothing_it_simulates() -> void:
	_start_solo()
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
	var cells: int = crossing.sea.cells.size()
	var deck_terrain: DataEnums.Terrain = crossing.sea.terrain_at(Vector2i((crossing.deck_center() / Crossing.TILE_PX).floor()))
	var spot := crossing.body_of(1).global_position
	crossing.set_physics_process(false)
	await wait_process_frames(3)
	assert_eq(crossing.integrity.value, 100.0)
	assert_eq(crossing.elapsed_s, 0.0, "the clock is the host's step, not the look's")
	assert_eq(crossing.sea.cells.size(), cells)
	assert_eq(crossing.sea.terrain_at(Vector2i((crossing.deck_center() / Crossing.TILE_PX).floor())), deck_terrain)
	assert_eq(crossing.body_of(1).global_position, spot)
	var methods: PackedStringArray = []
	for method: Dictionary in (crossing.get_script() as Script).get_script_method_list():
		methods.append(method[&"name"])
	assert_false(methods.has("_draw"), "the crossing draws nothing itself (design.md T18)")


# --- host and client --------------------------------------------------------------------------

func test_host_and_client_draw_riders_and_the_shark_over_the_sea_and_the_deck() -> void:
	var pair := await _raft_pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var client := pair[1]
	var client_id: int = net.peer_id(client)
	var host_crossing := host.get_node(^"Crossing0") as Crossing
	var client_crossing := await _crossing_on(client)
	assert_not_null(client_crossing, "the client has the crossing")
	if client_crossing == null:
		return
	host_crossing.hit_vessel(40.0)
	host_crossing.throw_in(client_id)
	var swimmer := host_crossing.body_of(client_id)
	swimmer.meters.energy = 15.0
	CrossingRig.put_beside_deck(host_crossing, swimmer, 20.0)
	host_crossing.threats.resolve(CrossingBeat.create(1.0, SHARK), host_crossing)
	var sea := host_crossing.sea_rect()
	var states := func() -> bool:
		var theirs := client_crossing.body_of(client_id)
		return client_crossing.rider_state(client_id) == Crossing.Rider.IN_WATER and theirs != null and not client_crossing.deck_rect().has_point(theirs.global_position) \
				and _sharks_in(client, sea).size() == 1 and _deck_shows(client_crossing, host_crossing.integrity.value)
	assert_true(await wait_until(states, TIMEOUT_S), "the client has the swimmer where the host put it, the shark and the worn deck")
	await wait_process_frames(3)
	for side: Array in [["host", host, host_crossing], ["client", client, client_crossing]]:
		var peer: String = side[0]
		var session: CoopSession = side[1]
		var crossing: Crossing = side[2]
		_assert_sea_is_deep_shader(crossing, peer)
		_assert_sea_follows(crossing, peer)
		assert_true(_deck_shows(crossing, 60.0), "%s: the worn raft at the host's 60" % peer)
		var water := _sea_of(crossing)
		var deck := _deck_of(crossing)
		if water == null or deck == null:
			continue
		assert_true(DrawOrder.drawn_after(crossing.body_of(1), deck), "%s: the rider aboard over the deck" % peer)
		assert_true(DrawOrder.drawn_after(crossing.body_of(client_id), water), "%s: the swimmer over the sea" % peer)
		assert_false(crossing.deck_rect().has_point(crossing.body_of(client_id).global_position), "%s: the swimmer beside the deck" % peer)
		var sharks := _sharks_in(session, sea)
		assert_eq(sharks.size(), 1, "%s: one shark in the crossing's sea" % peer)
		if sharks.is_empty():
			continue
		assert_true(DrawOrder.drawn_after(sharks[0], water), "%s: the shark over the sea" % peer)
		assert_false(crossing.deck_rect().has_point(sharks[0].position), "%s: the shark of a bite is off the deck (design.md T15)" % peer)
		var look := _shark_look(sharks[0])
		assert_not_null(look, "%s: the shark has its look" % peer)
		if look != null:
			# art-sprite-polish D4: patrol comes by facing; a passing shark keeps a new creature's down.
			assert_eq(look.animation, &"patrol_down", "%s: the passing shark glides" % peer)
			assert_true(look.is_playing(), "%s: and the glide plays" % peer)
	var line := func() -> bool: return _water_line_on(client_crossing.body_of(client_id))
	assert_true(await wait_until(line, TIMEOUT_S), "the client draws its own swimmer at the water line")
	assert_true(_water_line_on(host_crossing.body_of(client_id)), "so does the host")
	# art-mood-pass D6: the client's crests are the host's at the client's plan time and position, so
	# both peers draw the same crests from the clock and the position they share.
	var client_crests: Array = (client_crossing.get_node(^"Crests") as CrossingCrests).shown()
	assert_false(client_crests.is_empty(), "the client draws crests")
	assert_eq(CrossingArt.crests_at(host_crossing, client_crossing.elapsed_s, client_crossing.steer.position), client_crests, "the host's crests at the client's time and position")
	# art-crossing-hazards D5: with a rock on the sea and an open leak, the client's rock and jet are
	# the host's at the client's plan time and position, as both draw them from the clock they share.
	var beats: Array[RefCounted] = [CrossingBeat.create(host_crossing.elapsed_s + 3.0, ROCK, 3)]
	host_crossing.plan = CrossingPlan.create(600.0, beats)
	client_crossing.plan = CrossingPlan.from_array(host_crossing.plan.to_array())
	host_crossing.hole_vessel(CrossingBeat.create(1.0, DEBRIS, -1))
	var leaked := func() -> bool: return not client_crossing.leaks.list.is_empty() and client_crossing.leaks.to_array() == host_crossing.leaks.to_array()
	assert_true(await wait_until(leaked, TIMEOUT_S), "the client has the host's leak")
	await wait_process_frames(2)
	var client_hazards := client_crossing.get_node(^"Hazards") as CrossingHazards
	assert_eq(client_hazards.shown_beats().size(), 1, "the client draws the rock on its sea")
	var client_rock: Dictionary = CrossingArt.hazard_look(client_crossing, client_crossing.plan.beat_at(0))
	assert_false(client_rock.is_empty(), "the client's rock has a look")
	assert_eq(CrossingArt.hazard_look_at(host_crossing, host_crossing.plan.beat_at(0), client_crossing.elapsed_s, client_crossing.steer.position), client_rock, "the host's rock and collar at the client's time and position")
	if not client_crossing.leaks.list.is_empty():
		var client_jet: Dictionary = CrossingArt.spurt_look(client_crossing, 0)
		assert_false(client_jet.is_empty(), "the client's leak has a jet")
		assert_eq(CrossingArt.spurt_look_at(host_crossing, 0, client_crossing.elapsed_s), client_jet, "the host's jet at the client's time")


func test_a_late_joiner_draws_the_deck_at_the_host_integrity() -> void:
	var pair := await _raft_pair()
	if pair.is_empty():
		return
	var host := pair[0]
	var host_crossing := host.get_node(^"Crossing0") as Crossing
	host_crossing.hit_vessel(75.0)
	host_crossing.throw_in(net.peer_id(pair[1]))
	var late := await net.join(_setup)
	assert_not_null(late)
	if late == null:
		return
	var theirs := await _crossing_on(late)
	assert_not_null(theirs, "the late joiner builds the crossing")
	if theirs == null:
		return
	await wait_process_frames(3)
	assert_eq(theirs.integrity.value, 25.0)
	assert_true(_deck_shows(theirs, 25.0), "the late joiner's deck is the breaking raft")
	_assert_sea_is_deep_shader(theirs, "late joiner")
	_assert_sea_follows(theirs, "late joiner")
