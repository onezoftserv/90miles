extends GutTest
## en-un-hilo (ui-shell "Low in the water"), with exactly 1 player, offline: whoever runs out of strength or
## health while swimming says what helps there, and never that they will sit down or want an aloe. The red
## edges are in test_hurt_screen.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const KEYS: Array[StringName] = [&"energy_50", &"energy_25", &"health_50", &"health_25"]
const ON_LAND: Array[String] = ["sient", "descansar", "sábila", "sit down", "sitting", "rest", "aloe"]

var spoken: Array[StringName] = []


func after_each() -> void:
	NetManager.leave()


func test_solo_adrift_and_spent_asks_for_what_floats() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.terrain = GridTerrain.new()
	add_child_autofree(session)
	session.start()
	await wait_process_frames(2)
	assert_eq(session.peer_ids().size(), 1, "one offline player")
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	var voices := MeterVoices.new()
	add_child_autofree(voices)
	voices.set_process(false)
	voices.bind(session)
	voices.line_spoken.connect(func(_peer: int, key: StringName, _line: StringName) -> void: spoken.append(key))
	body.movement_state = MovementStep.Move.SWIM
	for energy: float in [100.0, 45.0, 20.0]:
		body.meters.energy = energy
		for i: int in 200:
			voices.tick(0.1)
			var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
			if bubble != null:
				bubble.free()
	assert_true(spoken.has(&"energy_50_in_water"), "half spent: %s" % [spoken])
	assert_true(spoken.has(&"energy_25_in_water"), "nearly spent: %s" % [spoken])


func test_the_lines_in_the_water_are_for_the_water() -> void:
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	for key: StringName in KEYS:
		var wet := StringName(key + MeterVoices.IN_WATER_SUFFIX)
		assert_gte(lines.count(wet), 3, String(wet))
		for nth: int in lines.count(wet):
			var line: DialogueLineData = lines.line_for(wet, 0, nth)
			for word: String in ON_LAND:
				assert_false(line.text_es.to_lower().contains(word) or line.text_en.to_lower().contains(word), "%s: %s" % [wet, word])
