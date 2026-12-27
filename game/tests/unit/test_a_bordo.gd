extends GutTest
## a-bordo, with exactly 1 player, offline: the cutter's sheet and how its frames are picked, the
## companions drawn aboard a crossing (seated on an intact deck, swimming on a swimmers' route or a
## broken deck, and nothing once it has ended), and the launch prompt's stay line.

const K := CrossingBeat.Kind
const AT_S: float = 20.0
const P := CrossingCutter.Phase


## Stands in for the run's companion keeper: the look finds it by its group and asks `aboard_with`.
class FakeKeeper extends Node:
	var ids: Array[StringName] = []
	var asked: Array[int] = []

	func _init() -> void:
		add_to_group(&"companion_keepers")

	func aboard_with(peers: Array[int]) -> Array[StringName]:
		asked = peers.duplicate()
		return ids.duplicate()


func after_each() -> void:
	WeatherManager.stop()


func _child_of(crossing: Crossing, kind: Variant) -> Node:
	for child: Node in crossing.get_children():
		if is_instance_of(child, kind):
			return child
	return null


func _keeper(crossing: Crossing, ids: Array[StringName]) -> FakeKeeper:
	var keeper := FakeKeeper.new()
	keeper.ids = ids
	crossing.session().add_child(keeper)
	return keeper


# --- the cutter's sheet ----------------------------------------------------------------------------

func test_the_cutter_sheet_loads_within_budget() -> void:
	var art := GuardacostasArt.standard()
	assert_not_null(art.cutter_frames, "guardacostas_art.tres holds the cutter")
	if art.cutter_frames == null:
		return
	var tuning := ArtTuning.standard()
	for name: StringName in [CrossingCutterLook.CALL, CrossingCutterLook.SWEEP, CrossingCutterLook.CHASE, CrossingCutterLook.LEAVE]:
		assert_true(art.cutter_frames.has_animation(name), "the %s frames" % name)
		assert_lte(art.cutter_frames.get_frame_count(name), tuning.max_creature_frames, "%s within the frame budget" % name)
		assert_lte(art.cutter_frames.get_animation_speed(name), tuning.max_fps, "%s within the frame rate" % name)
		for index: int in art.cutter_frames.get_frame_count(name):
			var texture: Texture2D = art.cutter_frames.get_frame_texture(name, index)
			assert_eq(Vector2i(texture.get_size()), art.cutter_cell, "%s %d is one cell" % [name, index])
	assert_eq(art.cutter_cell, Vector2i(160, 96))
	# The lens: lit yellow in the sweep, dark in the second half of the call's blink.
	var lit: Image = art.cutter_frames.get_frame_texture(CrossingCutterLook.SWEEP, 0).get_image()
	var dark: Image = art.cutter_frames.get_frame_texture(CrossingCutterLook.CALL, 1).get_image()
	var lamp: Vector2i = art.cutter_lamp_px
	var lens_lit: bool = false
	var lens_dark: bool = true
	for dy: int in [0, 1]:
		var at := lamp + Vector2i(0, dy)
		lens_lit = lens_lit or lit.get_pixelv(at).is_equal_approx(Color("fbf236"))
		lens_dark = lens_dark and not dark.get_pixelv(at).is_equal_approx(Color("fbf236"))
	assert_true(lens_lit, "the lens pixel is lit in the sweep")
	assert_true(lens_dark, "and dark while the call's lamp blinks off")
	assert_eq(art.cutter_lamp(false), Vector2(lamp))
	assert_eq(art.cutter_lamp(true), Vector2(art.cutter_cell.x - 1 - lamp.x, lamp.y), "mirrored with the hull")


func test_its_frames_are_picked_from_the_phase_and_the_clock() -> void:
	assert_eq(CrossingCutterLook.animation_for(P.CALLED), CrossingCutterLook.CALL)
	assert_eq(CrossingCutterLook.animation_for(P.SWEEP), CrossingCutterLook.SWEEP)
	assert_eq(CrossingCutterLook.animation_for(P.CHASE), CrossingCutterLook.CHASE)
	assert_eq(CrossingCutterLook.animation_for(P.PASSED), CrossingCutterLook.LEAVE)
	assert_eq(CrossingCutterLook.animation_for(P.LOST), CrossingCutterLook.LEAVE)
	assert_eq(CrossingCutterLook.frame_index(P.CALLED, 0.1), 0, "lit the first half of the blink")
	assert_eq(CrossingCutterLook.frame_index(P.CALLED, 0.4), 1, "dark the second")
	assert_eq(CrossingCutterLook.frame_index(P.CALLED, 0.7), 0)
	assert_eq(CrossingCutterLook.frame_index(P.CHASE, 0.45), 1, "the siren flashes on the same clock")
	assert_eq(CrossingCutterLook.frame_index(P.SWEEP, 0.45), 0, "steady in the sweep")


func test_the_hull_is_its_sprite_mirrored_on_the_east_side_with_the_beam_from_its_lens() -> void:
	for side: int in [CrossingBeat.Side.WEST, CrossingBeat.Side.EAST]:
		var beats: Array[RefCounted] = [CrossingBeat.create(AT_S, K.CUTTER, 0, side)]
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
		var look := _child_of(crossing, CrossingCutterLook) as CrossingCutterLook
		crossing.tie(1)
		look.step()
		assert_false(look.hull.visible, "no hull before its call")
		CrossingRig.run(crossing, AT_S - crossing.cutter.tuning.lead_s + 0.05)
		look.step()
		assert_eq(crossing.cutter.phase(crossing), P.CALLED)
		assert_true(look.hull.visible, "called, the hull comes in")
		assert_eq(look.animation, CrossingCutterLook.CALL)
		assert_eq(look.hull.flip_h, side == CrossingBeat.Side.EAST, "its bow toward the vessel")
		CrossingRig.run(crossing, crossing.cutter.tuning.lead_s)
		look.step()
		assert_eq(crossing.cutter.phase(crossing), P.SWEEP)
		assert_eq(look.animation, CrossingCutterLook.SWEEP)
		assert_eq(look.hull.texture, GuardacostasArt.standard().cutter_frames.get_frame_texture(CrossingCutterLook.SWEEP, 0))
		assert_true(look.hull_rect().has_point(look.lamp_point()), "the beam starts on the hull, at its lens")
		var on_side: bool = look.hull_rect().get_center().x > crossing.deck_center().x
		assert_eq(on_side, side == CrossingBeat.Side.EAST, "on its own side of the sea")


# --- companions aboard -----------------------------------------------------------------------------

func test_a_companion_aboard_sits_on_the_deck_then_swims_once_it_breaks() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var look := _child_of(crossing, CrossingCompanionsLook) as CrossingCompanionsLook
	assert_not_null(look, "every crossing has the companions' look")
	look.step()
	assert_eq(look.shown(), [] as Array[StringName], "nobody without a keeper")
	var keeper := _keeper(crossing, [&"papo"] as Array[StringName])
	look.step()
	assert_eq(keeper.asked, [1] as Array[int], "it asks for this crossing's riders")
	assert_eq(look.shown(), [&"papo"] as Array[StringName])
	assert_true(look.seated(&"papo"), "seated on the intact deck")
	var sprite: Sprite2D = look.sprites[&"papo"]
	assert_eq(sprite.texture, NpcLookData.pose_frame_of(&"papo", CrossingCompanionsLook.SEATED), "in his own look, crouched")
	assert_true(crossing.deck_rect().has_point(sprite.global_position), "his feet on the deck")
	var rider: Vector2 = crossing.body_of(1).global_position
	assert_gt(absf(sprite.global_position.x - rider.x), 8.0, "clear of the rider's spot")
	# Two more: each in a seat of its own.
	keeper.ids = [&"papo", &"dayana", &"el_chino"] as Array[StringName]
	look.step()
	assert_eq(look.shown().size(), 3)
	var spots: Array[Vector2] = []
	for id: StringName in look.shown():
		assert_false(spots.has(look.sprites[id].global_position), "%s has a seat of its own" % id)
		spots.append(look.sprites[id].global_position)
	# The deck breaks: they are in the water beside it, cut at the water line.
	crossing.hit_vessel(1000.0)
	keeper.ids = [&"papo"] as Array[StringName]
	watch_signals(look)
	look.step(0.1)
	assert_signal_emitted_with_parameters(look, "fell_in", [&"papo"])
	assert_false(look.seated(&"papo"), "swimming once the deck is gone")
	assert_true(sprite.visible)
	assert_not_null(sprite.material, "cut at the water line")
	assert_true(crossing.deck_rect().grow(8.0).has_point(sprite.global_position), "la-gente-tambien: from where he sat")
	for i: int in 40:
		look.step(0.1)
	assert_eq(sprite.texture, NpcLookData.frames_of(&"papo").get_frame_texture(CrossingCompanionsLook.SWIMMING, look.lives[&"papo"].life.frame), "swimming to keep up")
	assert_gt(sprite.global_position.x, crossing.deck_rect().end.x, "beside where the deck was")
	var strokes: Array[Texture2D] = []
	for tick: int in CrossingCompanionsLook.STROKES * 2:
		crossing.elapsed_s = tick / CrossingCompanionsLook.STROKE_FPS + 0.01
		look.step()
		if not strokes.has(sprite.texture):
			strokes.append(sprite.texture)
	assert_eq(strokes.size(), CrossingCompanionsLook.STROKES, "his arms go, on the crossing's clock")
	assert_false(look.sprites[&"dayana"].visible, "one no longer aboard is not drawn")
	# The crossing ends: nobody is drawn.
	crossing.finished = true
	look.step()
	assert_eq(look.shown(), [] as Array[StringName])


func test_on_a_swimmers_route_they_swim_beside() -> void:
	for route_id: StringName in [&"binoculars_swim", &"dolphins"]:
		var route := GameState.content.get_entry(&"routes", route_id) as RouteData
		assert_true(route != null and route.riders_swim, "%s is a swimmers' route" % route_id)
		var crossing := CrossingRig.make(self, route_id, 1, 100.0, 60.0)
		var look := _child_of(crossing, CrossingCompanionsLook) as CrossingCompanionsLook
		_keeper(crossing, [&"papo"] as Array[StringName])
		look.step()
		assert_eq(look.shown(), [&"papo"] as Array[StringName], route_id)
		assert_false(look.seated(&"papo"), "%s: in the water" % route_id)
		var sprite: Sprite2D = look.sprites[&"papo"]
		assert_gt(sprite.global_position.x, crossing.deck_center().x, "%s: beside the riders" % route_id)
		assert_not_null(sprite.material, "%s: cut at the water line" % route_id)


func test_a_seated_frame_for_every_companion() -> void:
	for id: StringName in [&"papo", &"dayana", &"el_chino"]:
		for animation: StringName in [CrossingCompanionsLook.SEATED, CrossingCompanionsLook.SWIMMING]:
			var frame := NpcLookData.pose_frame_of(id, animation)
			assert_not_null(frame, "%s %s" % [id, animation])
			if frame != null:
				assert_eq(Vector2i(frame.get_size()), Vector2i(32, 32))
	assert_null(NpcLookData.pose_frame_of(&"papo", &"no_such_animation"))


# --- the launch prompt's stay line -----------------------------------------------------------------

func test_the_stay_line_names_one_or_two_and_counts_more() -> void:
	var words := HudText.load_default()
	assert_eq(InteractPrompt.stay_line(PackedStringArray(), words, "es"), "")
	assert_eq(InteractPrompt.stay_line(PackedStringArray(["Papo"]), words, "es"), "Papo se queda")
	assert_eq(InteractPrompt.stay_line(PackedStringArray(["Papo"]), words, "en"), "Papo stays behind")
	assert_eq(InteractPrompt.stay_line(PackedStringArray(["Papo", "Dayana"]), words, "es"), "Papo y Dayana se quedan")
	assert_eq(InteractPrompt.stay_line(PackedStringArray(["Dayana", "El Chino"]), words, "es"), "Dayana y El Chino se quedan")
	assert_eq(InteractPrompt.stay_line(PackedStringArray(["Dayana", "El Chino"]), words, "en"), "Dayana and El Chino stay behind", "room for both names")
	assert_eq(InteractPrompt.stay_line(PackedStringArray(["Papo", "Dayana", "El Chino"]), words, "es"), "Se quedan 3 compañeros")
	for names: PackedStringArray in [PackedStringArray(["Papo"]), PackedStringArray(["Papo", "Dayana"]), PackedStringArray(["Dayana", "El Chino"]), PackedStringArray(["Papo", "Dayana", "El Chino"])]:
		for locale: String in ["es", "en"]:
			assert_lte(Letra.width_px(InteractPrompt.stay_line(names, words, locale)), InteractPrompt.STAY_LINE_PX, "fits the prompt line")
