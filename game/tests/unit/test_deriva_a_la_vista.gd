extends GutTest
## deriva-a-la-vista with exactly 1 player, offline (no hosting, no port, no second peer): the drift
## is seen at sea (the sea and its crests slide west under a vessel pushed east, by the drift's
## offset), clients run it forward at the rate the host's mode names, the crossing HUD grows a drift
## gauge on a route that drifts and warns "¡Nos vamos pa'l este!" past the warn share, a navigator
## aboard cancels the warning with its own tell, and the lancha varada of wreck-repair shows its stage
## (half sunk, bailed, mended) at its sighting and the mended launch's deck at sea.

const NAVIGATOR_ITEMS: Array[StringName] = [&"compass", &"charts"]
const FRAMES_TO_SETTLE: int = 2

var _solo: bool = false


func after_each() -> void:
	if _solo:
		NetManager.leave()
		_solo = false


func _hud(crossing: Crossing) -> CrossingHud:
	var hud := crossing.get_node_or_null("Hud") as CrossingHud
	hud.local_peer = 1
	return hud


func _sea(crossing: Crossing) -> CrossingSea:
	return crossing.get_node("Sea") as CrossingSea


func _make_navigator(body: PlayerBody) -> void:
	for id: StringName in NAVIGATOR_ITEMS:
		body.inventory.add(id, 1)


# --- the drift at sea -------------------------------------------------------------------------

func test_the_sea_and_its_crests_slide_with_the_drift() -> void:
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 60.0)
	CrossingRig.run(crossing, 2.0)
	var offset: float = crossing.drift.offset_tiles
	assert_gt(offset, 0.0, "the trade wind pushes the steered raft east")
	await wait_process_frames(FRAMES_TO_SETTLE)
	# la-balsa-se-mece: with the way the vessel has been rowed, and in whole pixels.
	var shift: float = fposmod(roundf((crossing.steer.position + crossing.drift.offset_tiles) * Crossing.TILE_PX), CrossingArt.SCROLL_WRAP_PX)
	assert_almost_eq(CrossingArt.sea_shift_px(crossing), shift, 0.01, "the drift and the paddles in whole px, wrapped")
	# The sea reads the drift in its own _process, which can run before or after the crossing's in a
	# frame: at most one frame of drift behind (about half a pixel at 2 tiles/s and 60 fps).
	assert_almost_eq(_sea(crossing).position.x, -shift, 1.0, "the sea slides west under the raft")
	var lateral: float = crossing.steer.position + crossing.drift.offset_tiles
	assert_eq(CrossingArt.crests(crossing), CrossingArt.crests_at(crossing, crossing.elapsed_s, lateral), "the crests ride the drift too")
	assert_ne(CrossingArt.crests_at(crossing, 30.0, 0.0), CrossingArt.crests_at(crossing, 30.0, 3.0), "and a drifted lattice is another one")


func test_a_coast_route_never_slides() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	crossing.throw_in(1)
	CrossingRig.run(crossing, 5.0)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.NONE)
	assert_eq(CrossingArt.sea_shift_px(crossing), 0.0)
	assert_almost_eq(_sea(crossing).position.x, 0.0, 0.01, "the coast raft's sea stands")


func test_the_host_names_the_mode_and_a_client_runs_it_forward() -> void:
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 60.0)
	var push: float = crossing.route.current_tiles_per_s * crossing.route.drift_multiplier
	CrossingRig.run(crossing, 0.1)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.STEERED, "a rider aboard steers")
	assert_eq(int(crossing.play_state().get("drift_mode")), CrossingDrift.Mode.STEERED, "sent in the play state")
	crossing.throw_in(1)
	CrossingRig.run(crossing, 0.1)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.PUSHED, "nobody aboard: the whole push")
	# A client's drift: the host's offset and mode, then run forward between messages.
	var client := CrossingDrift.new()
	client.read(4.0, crossing)
	client.read_mode(CrossingDrift.Mode.PUSHED, crossing)
	client.extrapolate(crossing, 1.0)
	assert_almost_eq(client.offset_tiles, 4.0 + push, 0.001, "run forward at the whole push")
	client.read_mode(CrossingDrift.Mode.STEERED, crossing)
	client.extrapolate(crossing, 1.0)
	assert_almost_eq(client.offset_tiles, 4.0 + push * (1.0 + client.tuning.steered_factor), 0.001, "then the steered share")
	client.read_mode(CrossingDrift.Mode.HELD, crossing)
	var held: float = client.offset_tiles
	client.extrapolate(crossing, 5.0)
	assert_almost_eq(client.offset_tiles, held, 0.001, "held: it stands")
	client.read_mode(CrossingDrift.Mode.WRONG_WIND, crossing)
	client.extrapolate(crossing, 1000.0)
	assert_eq(client.offset_tiles, CrossingDrift.cap_of(crossing.route), "never past the line")
	client.read_mode(99, crossing)
	client.read_mode("held", crossing)
	assert_eq(client.mode, CrossingDrift.Mode.WRONG_WIND, "a malformed mode is dropped")


# --- the HUD ----------------------------------------------------------------------------------

func test_solo_the_warning_shows_near_the_line_and_a_navigator_cancels_it() -> void:
	# Exactly 1 player, offline: the rider steers, the raft drifts toward the line, the HUD warns;
	# compass and charts aboard hold the course, the HUD tells it, then says nothing.
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 120.0)
	var hud := _hud(crossing)
	var cap: float = CrossingDrift.cap_of(crossing.route)
	CrossingRig.run(crossing, 1.0)
	assert_eq(hud.current_line(), "", "far from the line: no warning")
	crossing.drift.offset_tiles = cap * crossing.drift.tuning.warn_share - 0.01
	assert_eq(hud.current_line(), "", "just short of the warn share")
	CrossingRig.run(crossing, 0.5)
	assert_true(crossing.drift.warning(crossing.route))
	assert_eq(hud.current_line("es"), "¡Nos vamos pa'l este!")
	assert_eq(hud.current_line("en"), "We're drifting east!")
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_true((hud.get_node("LinePanel") as Control).visible, "the line row shows it")
	assert_eq(hud.drift_color(), HudStyle.ALERT, "the gauge turns alert red")
	_make_navigator(crossing.body_of(1))
	CrossingRig.run(crossing, 0.1)
	assert_eq(crossing.drift.mode, CrossingDrift.Mode.HELD)
	assert_eq(hud.current_line("es"), "¡Rumbo aguantao, asere!", "the navigator's tell")
	var held: float = crossing.drift.offset_tiles
	CrossingRig.run(crossing, hud.text.line_s + 0.2)
	assert_eq(hud.current_line(), "", "held: the warning is gone once the tell has been said")
	assert_almost_eq(crossing.drift.offset_tiles, held, 0.001, "and the raft drifts no more")


func test_the_strip_grows_a_drift_gauge_only_where_it_drifts() -> void:
	var coast := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var coast_hud := _hud(coast)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_false(coast_hud.shows_drift())
	assert_eq(coast_hud.strip_rect(), CrossingHud.STRIP_RECT, "the coast strip is as before")
	assert_eq((coast_hud.get_node("Strip") as Control).size, CrossingHud.STRIP_RECT.size)
	var crossing := CrossingRig.make(self, &"tarp_sail", 1, 100.0, 60.0)
	var hud := _hud(crossing)
	# Held there: the current goes on pulling while the HUD settles, the more the slower the computer draws.
	crossing.set_physics_process(false)
	crossing.drift.offset_tiles = CrossingDrift.cap_of(crossing.route) * 0.25
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_true(hud.shows_drift())
	var strip := hud.get_node("Strip") as Control
	assert_eq(Rect2(strip.position, strip.size), hud.strip_rect(), "the strip grew")
	assert_eq(hud.strip_rect().size.y, CrossingHud.STRIP_RECT.size.y + CrossingHud.DRIFT_GROW_PX)
	var line := hud.get_node("LinePanel") as Control
	assert_eq(line.position, hud.line_rect().position, "the line row moved under it")
	assert_false(hud.strip_rect().intersects(hud.line_rect()), "and clear of it")
	assert_false(hud.strip_rect().intersects(Rect2(200.0, 22.0, 240.0, 38.0)), "still clear of the sign note")
	var gauge: Rect2 = hud.drift_rect()
	assert_true(Rect2(Vector2.ZERO, hud.strip_rect().size).grow(-3.0).encloses(gauge.grow(1.0)), "the gauge and its outline inside the window's frame")
	assert_gt(gauge.position.y, hud.track_rect().end.y, "under the track")
	# The stream goes on pulling while the frames pass, more of it on a slow machine.
	assert_almost_eq(hud.drift_share(), 0.25, 0.02)
	assert_eq(hud.drift_color(), HudStyle.ORANGE, "orange short of the warn share")


func test_the_drift_lines_fit_the_line_row() -> void:
	var text := CrossingText.standard()
	# con-mas-cuento: the plain way of each, its first pair (the others: test_letra_entera).
	for ways: PackedStringArray in [text.drift_warn, text.drift_held]:
		var pair: PackedStringArray = ways.slice(0, 2)
		assert_eq(pair.size(), 2, "Spanish and English")
		for line: String in pair:
			assert_lte(line.length(), 29, "fits the row: %s" % line)
	assert_true(text.drift_warn[0].contains("pa'l"), "Cuban speech")


# --- the wreck --------------------------------------------------------------------------------

func _wreck_sighting() -> RouteSighting:
	var route := (GameState.content.get_entry(&"routes", &"wreck_repair") as RouteData).duplicate() as RouteData
	route.requirements = [] as Array[ConditionData]
	var sighting := RouteSighting.new()
	sighting.name = RouteSighting.node_name(route.id)
	sighting.route = route
	sighting.climate = ClimateState.new()
	add_child_autofree(sighting)
	return sighting


func test_the_wreck_sheet_loads_with_its_three_stages() -> void:
	var art := SightingArt.standard()
	var frames: SpriteFrames = art.route_frames.get(&"wreck_repair")
	assert_not_null(frames, "the lancha varada's own frames")
	if frames == null:
		return
	for name: StringName in [SightingArt.WRECK_SUNK, SightingArt.WRECK_BAILED, SightingArt.WRECK_MENDED]:
		assert_true(frames.has_animation(name), name)
		if frames.has_animation(name):
			assert_eq(frames.get_frame_count(name), 2, "%s bobs over two frames" % name)
			assert_eq(frames.get_frame_texture(name, 0).get_size(), art.fishing_boat.get_frame_texture(SightingArt.BOAT_IDLE, 0).get_size(), "the fishing boat's cell")


func test_solo_the_wreck_picks_its_stage_frames() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_solo = true
	var sighting := _wreck_sighting()
	var look := sighting.get_node("Look") as RouteSightingLook
	var art := SightingArt.standard()
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(sighting.stage(), RouteSighting.Stage.FREE)
	assert_true(look.visible)
	assert_eq(look.sprite_frames, art.route_frames[&"wreck_repair"], "its own sheet, not the fishing boat's")
	assert_eq(look.animation, SightingArt.WRECK_SUNK, "half sunk until bailed")
	sighting.set_care(true, 0, false)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(look.animation, SightingArt.WRECK_BAILED, "bailed while the parts go in")
	sighting.set_care(true, sighting.route.care_units() - 1, false)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(look.animation, SightingArt.WRECK_BAILED, "still bailed with one part to go")
	sighting.set_care(true, sighting.route.care_units(), false)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(look.animation, SightingArt.WRECK_MENDED, "mended once it takes riders")
	assert_eq(look.offset, art.offset_for_route(GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData), "floating as the boat does")
	sighting.set_care(true, sighting.route.care_units(), true)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_false(look.visible, "gone once it sails")


func test_other_routes_keep_their_vessels_frames() -> void:
	var art := SightingArt.standard()
	var boat := GameState.content.get_entry(&"routes", &"fishing_boat") as RouteData
	assert_eq(art.frames_for_route(boat), art.fishing_boat)
	assert_eq(art.animation_for_route(boat, RouteSighting.Stage.RIDE), SightingArt.BOAT_IDLE)
	var turtle := GameState.content.get_entry(&"routes", &"turtle") as RouteData
	if turtle != null:
		assert_eq(art.animation_for_route(turtle, RouteSighting.Stage.FREE), SightingArt.TURTLE_NETTED)


func test_the_launch_sails_on_its_own_mended_deck() -> void:
	var crossing := CrossingRig.make(self, &"wreck_repair", 1, 200.0, 60.0)
	await wait_process_frames(FRAMES_TO_SETTLE)
	var deck := crossing.get_node("Deck") as CrossingDeck
	var art := StructureArtData.standard()
	var launch: SpriteFrames = art.route_decks.get(&"wreck_repair")
	assert_not_null(launch, "the launch's deck")
	if launch == null:
		return
	assert_true(deck.visible)
	assert_eq(deck.frame_name, StructureArt.RAFT_WHOLE)
	assert_eq(deck.texture, launch.get_frame_texture(StructureArt.RAFT_WHOLE, 0), "the mended launch, not the fishing boat")
	assert_eq(deck.texture.get_size(), Vector2(96, 80), "a boat's frame, the 4x2 deck in its middle")
	var boat := CrossingRig.make(self, &"fishing_boat", 1, 100.0, 60.0)
	await wait_process_frames(FRAMES_TO_SETTLE)
	var boat_deck := boat.get_node("Deck") as CrossingDeck
	assert_eq(boat_deck.texture, art.boat.get_frame_texture(boat_deck.frame_name, 0), "the fishing boat keeps its deck")
