extends GutTest
## Route sightings art pass: the dolphin pod, the fishing boat and La Vieja at their sightings
## (SightingArt, RouteSightingLook), the boat's deck and the turtle's back on the crossing
## (CrossingDeck), and the raft's cajón and fogón (StructureLook). Each new sheet loads with the
## animations its look plays and the frame sizes the looks stand on, each stage picks its frames,
## and a look reads its node without writing it. Solo, offline: one player, no peer.

const POD := DataEnums.Vessel.DOLPHIN_POD
const BOAT := DataEnums.Vessel.BOAT
const TURTLE := DataEnums.Vessel.TURTLE
const FRAMES_TO_SETTLE: int = 2

var _solo: bool = false


func after_each() -> void:
	if _solo:
		NetManager.leave()
		_solo = false


func _start_solo() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	_solo = true


func _art() -> SightingArt:
	return SightingArt.standard()


# A sighting of a copy of the shipped route `route_id`, with no clock or weather window, so it shows
# on any climate.
func _sighting(route_id: StringName) -> RouteSighting:
	var route := (GameState.content.get_entry(&"routes", route_id) as RouteData).duplicate() as RouteData
	route.requirements = [] as Array[ConditionData]
	var sighting := RouteSighting.new()
	sighting.name = RouteSighting.node_name(route.id)
	sighting.route = route
	sighting.climate = ClimateState.new()
	add_child_autofree(sighting)
	return sighting


func _look_of(node: Node) -> Node:
	return node.get_node_or_null(^"Look")


# --- the sheets -------------------------------------------------------------------------------

func test_the_sighting_art_loads_with_every_animation_its_look_plays() -> void:
	var art := _art()
	assert_not_null(art, SightingArt.STANDARD_PATH)
	if art == null:
		return
	var cases: Array = [
		[art.dolphin_pod, [SightingArt.POD_SWIM], Vector2(64, 28)],
		[art.fishing_boat, [SightingArt.BOAT_IDLE], Vector2(96, 72)],
		[art.turtle, [SightingArt.TURTLE_NETTED, SightingArt.TURTLE_FREED, SightingArt.TURTLE_SWIM], Vector2(32, 24)],
	]
	for case: Array in cases:
		var frames: SpriteFrames = case[0]
		assert_not_null(frames)
		if frames == null:
			continue
		for animation: StringName in case[1]:
			assert_true(frames.has_animation(animation), "%s" % animation)
			if not frames.has_animation(animation):
				continue
			var count: int = frames.get_frame_count(animation)
			assert_between(count, 1, ArtTuning.standard().max_creature_frames, "%s keeps the creature budget" % animation)
			for index: int in count:
				assert_eq(frames.get_frame_texture(animation, index).get_size(), case[2], "%s[%d]" % [animation, index])
	assert_eq(art.frames_for(POD), art.dolphin_pod)
	assert_eq(art.frames_for(TURTLE), art.turtle)
	assert_eq(art.frames_for(BOAT), art.fishing_boat)


func test_the_crossing_holds_the_boat_deck_and_the_turtle_back() -> void:
	var art := StructureArtData.standard()
	for frames: SpriteFrames in [art.boat, art.turtle]:
		assert_not_null(frames)
		if frames == null:
			continue
		for frame: StringName in [StructureArt.RAFT_WHOLE, StructureArt.RAFT_WORN, StructureArt.RAFT_BREAKING]:
			assert_true(frames.has_animation(frame), "%s" % frame)
			assert_eq(frames.get_frame_texture(frame, 0).get_size(), Vector2(96, 80) if frames == art.boat else Vector2(128, 112), "the 4x2 deck in its middle, and what reaches past it")


func test_the_cajon_and_the_fogon_have_their_frames() -> void:
	var art := StructureArtData.standard()
	for frame: StringName in [StructureArt.LOCKER_EMPTY, StructureArt.LOCKER_STOCKED, StructureArt.LOCKER_FULL]:
		assert_true(art.raft_locker.has_animation(frame), "cajón %s" % frame)
		assert_eq(art.raft_locker.get_frame_texture(frame, 0).get_size(), Vector2(24, 24))
	assert_eq(art.raft_stove.get_frame_count(StructureArt.FIRE_LIT), 3, "the fogón flickers in 3 frames")
	assert_eq(art.raft_stove.get_frame_count(StructureArt.FIRE_OUT), 1)
	assert_true(art.shadows.has(StructureArt.KIND_LOCKER))
	assert_true(art.shadows.has(StructureArt.KIND_STOVE))


# --- the rules --------------------------------------------------------------------------------

func test_each_vessel_and_stage_picks_its_animation() -> void:
	var S := RouteSighting.Stage
	assert_eq(SightingArt.animation_for(POD, S.RIDE), SightingArt.POD_SWIM)
	assert_eq(SightingArt.animation_for(BOAT, S.RIDE), SightingArt.BOAT_IDLE)
	assert_eq(SightingArt.animation_for(TURTLE, S.FREE), SightingArt.TURTLE_NETTED, "caught in the net")
	assert_eq(SightingArt.animation_for(TURTLE, S.FEED), SightingArt.TURTLE_FREED, "freed, waiting for fish")
	assert_eq(SightingArt.animation_for(TURTLE, S.RIDE), SightingArt.TURTLE_SWIM, "ready to carry")
	for vessel: int in [POD, BOAT, TURTLE]:
		assert_eq(SightingArt.animation_for(vessel, S.GONE), SightingArt.NO_ANIMATION, "gone: nothing")


func test_the_cajon_shows_how_full_it_is_and_the_fogon_whether_it_burns() -> void:
	assert_eq(StructureArt.locker_frame(0, 6), StructureArt.LOCKER_EMPTY)
	assert_eq(StructureArt.locker_frame(1, 6), StructureArt.LOCKER_STOCKED)
	assert_eq(StructureArt.locker_frame(5, 6), StructureArt.LOCKER_STOCKED)
	assert_eq(StructureArt.locker_frame(6, 6), StructureArt.LOCKER_FULL)
	assert_eq(StructureArt.locker_frame(0, 0), StructureArt.LOCKER_EMPTY, "no slots: shut")
	assert_eq(StructureArt.stove_frame(true), StructureArt.FIRE_LIT)
	assert_eq(StructureArt.stove_frame(false), StructureArt.FIRE_OUT)


# --- solo looks -------------------------------------------------------------------------------

func test_a_solo_turtle_sighting_goes_netted_freed_swimming_then_gone() -> void:
	_start_solo()
	var vieja := _sighting(&"turtle")
	await wait_process_frames(FRAMES_TO_SETTLE)
	var look := _look_of(vieja) as AnimatedSprite2D
	assert_not_null(look, "the sighting has its look")
	if look == null:
		return
	assert_true(look.is_in_group(&"art_view"))
	assert_true(look.visible)
	assert_eq(look.sprite_frames, _art().turtle)
	assert_eq(look.animation, SightingArt.TURTLE_NETTED)
	vieja.set_care(true, 0, false)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(look.animation, SightingArt.TURTLE_FREED)
	vieja.set_care(true, vieja.route.care_units(), false)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(vieja.stage(), RouteSighting.Stage.RIDE)
	assert_eq(look.animation, SightingArt.TURTLE_SWIM)
	vieja.set_care(true, vieja.route.care_units(), true)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_false(look.visible, "gone with her riders")


func test_a_solo_pod_and_boat_show_their_loops_only_while_showing() -> void:
	_start_solo()
	var pod := _sighting(&"dolphins")
	var boat := _sighting(&"fishing_boat")
	await wait_process_frames(FRAMES_TO_SETTLE)
	var pod_look := _look_of(pod) as RouteSightingLook
	var boat_look := _look_of(boat) as AnimatedSprite2D
	# la-tierra-viva: the pod's dolphins are drawn one by one from the same sheet.
	assert_true(pod_look.visible)
	assert_eq(pod_look.pod.frames, _art().dolphin_pod)
	var up: int = 0
	for index: int in SightingPod.LANES.size():
		up += 1 if pod_look.pod.dolphin(index).z != 0.0 else 0
	assert_gt(up, 0, "in place already for whoever lands in its hour")
	assert_eq(boat_look.sprite_frames, _art().fishing_boat)
	assert_eq(boat_look.animation, SightingArt.BOAT_IDLE)
	assert_eq(boat_look.offset, _art().offset_for_route(boat.route))
	pod.climate = null
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_false(pod.shown())
	pod_look.step(SightingPod.UP_S + SightingPod.RING_S + 0.1)
	assert_false(pod_look.visible, "the last of them is under a moment after its window")


func test_the_look_never_changes_what_the_sighting_does() -> void:
	_start_solo()
	var vieja := _sighting(&"turtle")
	_look_of(vieja).free()
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_true(vieja.shown())
	assert_true(vieja.enabled)
	assert_eq(vieja.stage(), RouteSighting.Stage.FREE)
	assert_eq(vieja.hold_time_s, vieja.route.free_hold_s)


func test_a_solo_cajon_look_follows_its_stacks() -> void:
	_start_solo()
	var locker := RaftLocker.new()
	add_child_autofree(locker)
	locker.set_slots(2)
	await wait_process_frames(FRAMES_TO_SETTLE)
	var look := _look_of(locker) as StructureLook
	assert_not_null(look)
	if look == null:
		return
	assert_eq(look.frame(), StructureArt.LOCKER_EMPTY)
	locker.contents.add(&"driftwood", 1)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(look.frame(), StructureArt.LOCKER_STOCKED)
	locker.contents.add(&"rope", 1)
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(locker.used(), 2)
	assert_eq(look.frame(), StructureArt.LOCKER_FULL)


func test_a_solo_fogon_look_burns_while_lit() -> void:
	_start_solo()
	var stove := RaftStove.new()
	add_child_autofree(stove)
	await wait_process_frames(FRAMES_TO_SETTLE)
	var look := _look_of(stove) as StructureLook
	assert_not_null(look)
	if look == null:
		return
	assert_eq(look.frame(), StructureArt.FIRE_OUT)
	stove.lit = true
	stove.burn_left_s = 60.0
	await wait_process_frames(FRAMES_TO_SETTLE)
	assert_eq(look.frame(), StructureArt.FIRE_LIT)
	assert_true(look.sprite.is_playing())
	assert_true(DrawOrder.drawn_after(stove.pot, look), "the pot stands over the tin")


func test_a_solo_boat_and_turtle_crossing_draw_their_own_decks() -> void:
	_start_solo()
	for case: Array in [[&"fishing_boat", StructureArtData.standard().boat], [&"turtle", StructureArtData.standard().turtle]]:
		var crossing := CrossingRig.make(self, case[0], 1, 0.0, 90.0)
		await wait_process_frames(FRAMES_TO_SETTLE)
		var deck := crossing.get_node_or_null(^"Deck") as Sprite2D
		assert_not_null(deck)
		if deck == null:
			continue
		var frames: SpriteFrames = case[1]
		assert_true(deck.visible, "%s: drawn" % case[0])
		assert_eq(deck.texture, frames.get_frame_texture(StructureArt.RAFT_WHOLE, 0), "%s: whole at the start, not the raft" % case[0])
		crossing.integrity.value = crossing.integrity.maximum * 0.5
		await wait_process_frames(FRAMES_TO_SETTLE)
		assert_eq(deck.texture, frames.get_frame_texture(StructureArt.RAFT_WORN, 0), "%s: worn at half" % case[0])
