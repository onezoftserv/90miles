extends GutTest
## la-mar-dibujada (art-pass "The waterspout and the sargassum", "A speech bubble as tall as its words"):
## the two drawn from rectangles have pictures of their own, standing where the crossing's rules hit, the
## spout before the vessel once it is past its middle; and a long spoken line opens with no empty rows and
## grows off its speaker. Exactly 1 player, offline.

const K := CrossingBeat.Kind
const BUBBLE_SCENE: PackedScene = preload("res://scenes/ui/speech_bubble.tscn")
const LINES: Array[String] = [
	"¡Ayuda!",
	"¿Dónde está el agua, compay?",
	"Oye, no te metas ahí que eso 'tá lleno de erizos y no hay quien te cure después.",
	"En mi casa a esta hora 'tán viendo la novela, si no se fue la luz. Aquí la luz no se va: se pone. Y to' el mundo mirando el cielo.",
]


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _crossing(beats: Array[RefCounted]) -> Crossing:
	return CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)


static func _hazards(crossing: Crossing) -> CrossingHazards:
	return crossing.get_node(^"Hazards") as CrossingHazards


# --- the sea -------------------------------------------------------------------------------------

func test_solo_the_spout_stands_on_its_beat_and_turns() -> void:
	var beat := CrossingBeat.create(20.0, K.ROCK, 4, CrossingBeat.WATERSPOUT)
	var crossing := _crossing([beat])
	beat = crossing.plan.events[0] as CrossingBeat
	CrossingRig.run(crossing, 17.0)
	var look: Dictionary = CrossingArt.drift_look(crossing, beat)
	var region: Rect2 = look["region"]
	assert_eq(region.size, Vector2(56.0, 88.0))
	assert_gte(region.size.x, crossing.beat_width_tiles(beat) * Crossing.TILE_PX, "its ring is as wide as the lane it hits")
	var foot: Vector2 = look["at"] + CrossingArt.SPOUT_FOOT + _hazards(crossing).global_position
	assert_lt(foot.distance_to(crossing.beat_center(beat)), 1.5, "its foot is where it hits")
	assert_false(look["near"], "north of the deck it stands behind the vessel")
	var frames: Dictionary[float, bool] = {}
	for step: int in 30:
		CrossingRig.run(crossing, 0.05)
		frames[(CrossingArt.drift_look(crossing, beat)["region"] as Rect2).position.x] = true
	assert_eq(frames.size(), CrossingArt.SPOUT_FRAMES, "a whole turn")
	CrossingRig.run(crossing, 3.0)
	assert_true(CrossingArt.drift_look(crossing, beat)["near"], "past the deck's middle it stands before it")
	var near := _hazards(crossing).get_node(^"Near") as Node2D
	assert_false(near.z_as_relative)
	assert_gt(near.z_index, 0, "over the vessel and its riders")


func test_solo_the_mat_lies_across_its_lane() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(20.0, K.DEBRIS, -6, CrossingBeat.SARGASSUM), CrossingBeat.create(21.0, K.DEBRIS, 6, CrossingBeat.SARGASSUM)]
	var crossing := _crossing(beats)
	CrossingRig.run(crossing, 17.0)
	var shapes: Dictionary[int, bool] = {}
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		var look: Dictionary = CrossingArt.drift_look(crossing, beat)
		var region: Rect2 = look["region"]
		assert_eq(region.size.x, crossing.beat_width_tiles(beat) * Crossing.TILE_PX, "exactly as wide as the lane it covers")
		var middle: Vector2 = look["at"] + CrossingArt.MAT_MIDDLE + _hazards(crossing).global_position
		assert_lt(middle.distance_to(crossing.beat_center(beat)), 1.5)
		assert_false(look["near"], "it lies on the sea, under the vessel, wherever it is")
		shapes[floori(region.position.x / region.size.x / CrossingArt.MAT_FRAMES)] = true
	assert_eq(shapes.size(), CrossingArt.MAT_KINDS, "two in a row are not the same mat")


func test_a_rock_and_a_board_keep_their_own_pictures() -> void:
	var crossing := _crossing([CrossingBeat.create(20.0, K.ROCK, 4), CrossingBeat.create(21.0, K.DEBRIS, -4)])
	for item: RefCounted in crossing.plan.events:
		assert_eq(CrossingArt.drift_look(crossing, item as CrossingBeat), {})
		assert_false(CrossingArt.hazard_look(crossing, item as CrossingBeat).is_empty())


# --- the bubble ----------------------------------------------------------------------------------

func test_a_bubble_is_as_tall_as_its_words() -> void:
	for line: String in LINES:
		var bubble := BUBBLE_SCENE.instantiate() as SpeechBubble
		bubble.text = line
		add_child_autofree(bubble)
		var first: Vector2 = bubble.label.size
		await wait_process_frames(2)
		var rows: int = bubble.label.get_line_count()
		var words: float = rows * bubble.label.get_line_height() + (rows - 1) * bubble.label.get_theme_constant(&"line_spacing")
		assert_almost_eq(bubble.label.size.y, words + SpeechBubble.TOP_ROOM_PX, 0.5, "%d rows, none of them empty" % rows)
		assert_eq(bubble.label.size, first, "from its first frame")
		assert_almost_eq(bubble.label.position.y + bubble.label.size.y, 0.0, 0.01, "it grows upwards, off its speaker")
		assert_lte(bubble.label.size.x, SpeechBubble.WRAP_PX)
