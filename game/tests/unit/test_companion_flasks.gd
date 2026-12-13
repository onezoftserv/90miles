extends GutTest
## The five companions of yusnavy, tania, marisol, alfredo and tomas carry a flask (2026-12-12):
## without one a companion's thirst runs down with nothing to stop it and they die about 1,200 s
## after joining (the harsh review's finding for Dayana and El Chino, agua-pa-todos).

const IDS: Array[StringName] = [&"yusnavy", &"tania", &"marisol", &"alfredo", &"tomas"]


func test_each_new_companion_carries_a_flask_that_rain_and_coconuts_fill() -> void:
	for id: StringName in IDS:
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		var data: CompanionData = npc.companion if npc != null else null
		assert_not_null(data, "%s is a companion" % id)
		if data == null:
			continue
		assert_gt(data.flask_max, 0.0, "%s has a flask" % id)
		assert_true(data.flask_fills.has(&"rain_cup"), "%s fills from a rain cup" % id)
		assert_true(data.flask_fills.has(&"coco"), "%s fills from a coconut" % id)
		for item_id: StringName in data.flask_fills:
			assert_not_null(GameState.content.get_entry(&"items", item_id), "%s's fill %s is an item" % [id, item_id])
