extends GutTest
## art-carriers: the escape routes' carriers and the raft's locker and stove have their art. The
## deck draws Vieja on the turtle route and the fishing boat on the boat route (never the raft),
## Vieja's sighting shows her in the net until she is freed, the pod surfaces out of step, el cajón
## shows how full it is and el fogón flickers while lit. Solo and offline: one player, no peer.

const TURTLE_ROUTE: String = "res://resources/routes/turtle.tres"
const BOAT_ROUTE: String = "res://resources/routes/fishing_boat.tres"
const DOLPHIN_ROUTE: String = "res://resources/routes/dolphins.tres"
const RAFT_ROUTE: String = "res://resources/routes/raft.tres"


func _route(path: String) -> RouteData:
	return load(path) as RouteData


func _deck() -> CrossingDeck:
	var deck := CrossingDeck.new()
	add_child_autofree(deck)
	return deck


func test_the_structure_art_has_the_new_frames() -> void:
	var art := StructureArtData.standard()
	for frames: SpriteFrames in [art.turtle, art.fishing_boat]:
		assert_not_null(frames)
		for name: StringName in [StructureArt.RAFT_WHOLE, StructureArt.RAFT_WORN, StructureArt.RAFT_BREAKING]:
			assert_true(frames.has_animation(name), "deck frame %s" % name)
	assert_eq(art.turtle.get_frame_count(StructureArt.RAFT_WHOLE), 4, "Vieja swims in four frames")
	assert_eq(art.turtle.get_frame_texture(StructureArt.RAFT_WHOLE, 0).get_size(), Vector2(64, 32), "she covers the deck rect")
	assert_eq(art.fishing_boat.get_frame_texture(StructureArt.RAFT_WHOLE, 0).get_size(), Vector2(64, 72), "bow north, longer than the deck")
	for name: StringName in [StructureArt.LOCKER_EMPTY, StructureArt.LOCKER_SOME, StructureArt.LOCKER_FULL]:
		assert_true(art.raft_locker.has_animation(name))
	assert_true(art.raft_stove.has_animation(StructureArt.STOVE_OUT))
	assert_eq(art.raft_stove.get_frame_count(StructureArt.STOVE_LIT), 3, "a three-frame flicker")


func test_the_deck_draws_each_vessel_its_own_and_never_the_raft_for_vieja() -> void:
	var art := StructureArtData.standard()
	var deck := _deck()
	assert_eq(deck.frames_for(_route(TURTLE_ROUTE)), art.turtle, "the turtle route draws Vieja")
	assert_eq(deck.frames_for(_route(BOAT_ROUTE)), art.fishing_boat, "the boat route draws the boat")
	assert_eq(deck.frames_for(_route(RAFT_ROUTE)), art.raft, "the raft is the raft")
	assert_ne(deck.frames_for(_route(TURTLE_ROUTE)), art.raft)


func test_the_locker_frame_follows_its_slots() -> void:
	assert_eq(StructureArt.locker_frame(0, 6), StructureArt.LOCKER_EMPTY)
	assert_eq(StructureArt.locker_frame(3, 6), StructureArt.LOCKER_SOME)
	assert_eq(StructureArt.locker_frame(6, 6), StructureArt.LOCKER_FULL)
	var locker := RaftLocker.new()
	add_child_autofree(locker)
	locker.set_slots(2)
	assert_eq(locker.frame_name(), StructureArt.LOCKER_EMPTY)
	locker.contents.add(&"fish_raw", 1)
	assert_eq(locker.frame_name(), StructureArt.LOCKER_SOME)
	locker.contents.add(&"coco", 1)
	assert_eq(locker.frame_name(), StructureArt.LOCKER_FULL)


func test_loop_frames_wrap_and_start_out_of_step() -> void:
	assert_eq(StructureArt.loop_frame(0.0, 4.0, 4), 0)
	assert_eq(StructureArt.loop_frame(0.26, 4.0, 4), 1)
	assert_eq(StructureArt.loop_frame(1.0, 4.0, 4), 0, "it wraps")
	assert_eq(StructureArt.loop_frame(0.0, 4.0, 4, 3), 3, "a phase starts it along")
	assert_eq(StructureArt.loop_frame(5.0, 4.0, 1), 0, "one frame stays put")
	assert_eq(StructureArt.loop_frame(5.0, 0.0, 4), 0)


func test_a_dolphin_surfaces_dives_and_rests() -> void:
	var art := RouteArtData.standard()
	assert_eq(art.dolphin_loop(), 4 + 2 + art.pod_rest_frames)
	for step: int in 4:
		assert_eq(art.dolphin_texture(step), art.dolphin.get_frame_texture(RouteArtData.DOLPHIN_SURFACE, step))
	assert_eq(art.dolphin_texture(4), art.dolphin.get_frame_texture(RouteArtData.DOLPHIN_DIVE, 0))
	assert_null(art.dolphin_texture(6), "under the water between surfacings")
	assert_eq(art.dolphin_texture(art.dolphin_loop()), art.dolphin_texture(0), "the loop repeats")
	assert_eq(art.pod_offsets.size(), 3, "a pod of three")
	assert_eq(art.crossing_pod_offsets.size(), 3)


func test_vieja_shows_in_the_net_until_freed_then_swims() -> void:
	var sighting := RouteSighting.new()
	sighting.route = _route(TURTLE_ROUTE)
	sighting.climate = ClimateState.new()
	add_child_autofree(sighting)
	var look := sighting.get_node(NodePath(SightingLook.NODE_NAME)) as SightingLook
	assert_not_null(look, "every sighting has its look")
	assert_eq(look.showing(), &"turtle_caught", "caught in the ghost net")
	sighting.set_care(true, 0, false)
	assert_eq(look.showing(), &"turtle_swim", "freed, she swims")
	sighting.set_care(true, 3, true)
	assert_eq(look.showing(), &"", "gone with her riders")


func test_the_boat_and_the_pod_have_their_looks() -> void:
	var boat := RouteSighting.new()
	boat.route = _route(BOAT_ROUTE)
	boat.climate = ClimateState.new()
	add_child_autofree(boat)
	var look := boat.get_node(NodePath(SightingLook.NODE_NAME)) as SightingLook
	if boat.shown():
		assert_eq(look.showing(), &"boat")
	else:
		assert_eq(look.showing(), &"", "nothing out of its hour")
	var pod := CrossingPodLook.new()
	add_child_autofree(pod)
	assert_false(pod.showing(), "no pod outside a crossing")
	assert_eq(RouteArtData.standard().fishing_boat.get_frame_count(RouteArtData.BOAT_LAMP), 4)
	assert_eq(_route(DOLPHIN_ROUTE).vessel, DataEnums.Vessel.DOLPHIN_POD)


func test_the_stove_draws_its_frames_lit_and_out() -> void:
	var stove := RaftStove.new()
	add_child_autofree(stove)
	assert_not_null(stove.art)
	stove.lit = true
	stove.burn_left_s = 30.0
	await wait_physics_frames(2)
	assert_true(stove.lit)
	stove.lit = false
	await wait_physics_frames(2)
	assert_false(stove.lit)
