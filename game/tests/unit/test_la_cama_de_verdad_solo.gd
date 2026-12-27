extends GutTest
## la-cama-de-verdad with exactly 1 player, offline (npcs-dialogue "A hit ends a talk"): a talk stayed open while
## crabs or lightning took the player's health. Now a hit closes it, as walking off does; what drains slowly
## does not.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")

var body: PlayerBody
var panel: NpcTalkPanel


func before_each() -> void:
	NetManager.start_solo()
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	panel = NpcTalkPanel.new()
	add_child_autofree(panel)
	panel.set_process(false)
	panel.bind(session)
	var line := DialogueLineData.new()
	line.id = &"probe"
	line.text_es = "Siéntate, que esto va pa' largo."
	line.text_en = "Sit down, this will take a while."
	panel.play(GameState.content.get_entry(&"npcs", &"ramon") as NpcData, [line, line, line] as Array[DialogueLineData])


func after_each() -> void:
	NetManager.leave()


func test_solo_a_hit_ends_the_talk() -> void:
	panel.step(0.1)
	assert_true(panel.is_open())
	watch_signals(panel)
	body.meters.add(DataEnums.Meter.HEALTH, -8.0)
	panel.step(0.1)
	assert_false(panel.is_open(), "a pinch: look up")
	assert_signal_emitted(panel, "closed")
	assert_signal_not_emitted(panel, "finished")


func test_solo_what_drains_slowly_does_not() -> void:
	body.meters.health = 60.0
	for i: int in 20:
		panel.step(0.05)
		body.meters.health -= 0.3
	assert_true(panel.is_open())
	body.meters.health += 20.0
	panel.step(0.05)
	assert_true(panel.is_open(), "nor does getting better")
