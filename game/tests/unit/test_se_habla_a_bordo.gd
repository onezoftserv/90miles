extends GutTest
## se-habla-a-bordo (npcs-dialogue "The companions talk at sea"): every companion has something short to say at
## each moment of a crossing, and the words never sit where the danger comes from.

const MATES: Array[StringName] = [&"papo", &"dayana", &"el_chino", &"alfredo", &"marisol", &"tania", &"tomas", &"yusnavy", &"yunior", &"ramon"]
## How many ways each moment has, at least: a run has five or six crossings.
const WAYS: Dictionary[StringName, int] = {&"salida": 4, &"calma": 5, &"tiburon": 2, &"golpe": 2, &"turbonada": 2, &"tierra": 3, &"yuma": 1, &"borda": 2, &"agua": 2, &"estrecho": 1, &"lancha": 3, &"naufrago": 1}
const ROWS: int = 2


func _lines(id: StringName) -> Array[DialogueLineData]:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", id) as NpcData, GameState.content)
	for state: DialogueStateData in talk.dialogue.states:
		if state.state == SeaTalkKeeper.SEA:
			return state.lines
	return [] as Array[DialogueLineData]


func test_every_companion_has_words_for_every_moment() -> void:
	assert_eq(WAYS.keys(), SeaTalkKeeper.MOMENTS)
	for id: StringName in MATES:
		var ways: Dictionary[StringName, int] = {}
		for line: DialogueLineData in _lines(id):
			assert_eq(line.speaker_id, id, String(line.id))
			assert_true(WAYS.has(line.slot), "%s names a moment" % line.id)
			ways[line.slot] = ways.get(line.slot, 0) + 1
		for moment: StringName in WAYS:
			assert_gte(ways.get(moment, 0), WAYS[moment], "%s: %s" % [id, moment])


func test_the_words_are_short_enough_to_read_with_an_oar_in_hand() -> void:
	for id: StringName in MATES:
		for line: DialogueLineData in _lines(id):
			for text: String in [line.text_es, line.text_en]:
				assert_ne(text, "", String(line.id))
				for her: bool in [false, true]:
					var rows := CallWindows.rows(Habla.said(text, her))
					assert_lte(rows.size(), ROWS, "%s: %s" % [line.id, " / ".join(rows)])


func test_the_window_goes_under_the_vessel_out_to_the_side_and_clear_of_the_prompt() -> void:
	var size := Vector2(150.0, 20.0)
	var anchor := Vector2(300.0, 200.0)
	var west: Rect2 = CallWindows.place_under(anchor, size, [], true)
	assert_eq(west.end.x, 300.0 + CallWindows.SEA_REACH_PX, "out to the west from a seat at that end")
	assert_eq(west.position.y, 200.0 + CallWindows.TAIL_PX, "under it")
	var east: Rect2 = CallWindows.place_under(anchor, size, [], false)
	assert_eq(east.position.x, 300.0 - CallWindows.SEA_REACH_PX)
	var prompt := Rect2(250.0, 205.0, 120.0, 14.0)
	west = CallWindows.place_under(anchor, size, [prompt], true)
	assert_eq(west.end.x, 249.0, "beside the prompt, at the same height")
	assert_eq(west.position.y, 200.0 + CallWindows.TAIL_PX)
	assert_eq(CallWindows.place_under(anchor, size, [prompt], false).position.x, 371.0)
	var wide := Rect2(40.0, 205.0, 560.0, 14.0)
	var under: Rect2 = CallWindows.place_under(anchor, size, [wide], true)
	assert_false(under.intersects(wide), "no room beside it: over or under")
	assert_true(Rect2(Vector2.ZERO, CallWindows.VIEW).encloses(CallWindows.place_under(Vector2(4.0, 350.0), size, [], true)), "inside the view")
