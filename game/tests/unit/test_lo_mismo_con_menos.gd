extends GutTest
## lo-mismo-con-menos: what is asked in every frame is found with less looking, and the answer is the same as the long
## way round. Every case is one player's, offline.

const FADE: PackedScene = preload("res://scenes/shell/screen_fade.tscn")


# The long way to the fade over `node`: beside it, then beside each node that holds it.
func _looked_for(node: Node) -> ScreenFade:
	var at: Node = node
	while at != null:
		for child: Node in at.get_children():
			if child is ScreenFade:
				return child as ScreenFade
		at = at.get_parent()
	return null


func test_the_fade_over_a_screen_is_the_nearest_one() -> void:
	var shell := Node.new()
	add_child_autofree(shell)
	var hud := Node.new()
	shell.add_child(hud)
	var bar := Node.new()
	hud.add_child(bar)
	var stranger := Node.new()
	add_child_autofree(stranger)
	assert_null(ScreenFade.over(null))
	assert_null(ScreenFade.over(bar), "there is none yet")
	var far := FADE.instantiate() as ScreenFade
	assert_null(ScreenFade.over(bar), "one that is nowhere is over nobody")
	shell.add_child(far)
	assert_eq(ScreenFade.over(bar), far)
	assert_eq(ScreenFade.over(shell), far, "whoever holds it is under it too")
	assert_null(ScreenFade.over(stranger), "another program's is not theirs")
	var near := FADE.instantiate() as ScreenFade
	hud.add_child(near)
	var first := FADE.instantiate() as ScreenFade
	hud.add_child(first)
	hud.move_child(first, 0)
	for node: Node in [bar, hud, shell, stranger]:
		assert_eq(ScreenFade.over(node), _looked_for(node))
	assert_eq(ScreenFade.over(bar), first)
	first.free()
	assert_eq(ScreenFade.over(bar), near)
	near.free()
	assert_eq(ScreenFade.over(bar), far, "and with those gone, the shell's")


func test_a_body_at_sea_is_told_by_the_sea_it_is_on() -> void:
	var session := CoopSession.new()
	autofree(session)
	var other := CoopSession.new()
	autofree(other)
	var ashore := TerrainQuery.new()
	var crossing := Crossing.new()
	crossing.process_mode = Node.PROCESS_MODE_DISABLED
	assert_false(Crossing.sails_on(session, crossing.sea), "it is not in the run yet")
	session.add_child(crossing)
	assert_true(Crossing.sails_on(session, crossing.sea), "before it has a plan too")
	assert_false(Crossing.sails_on(session, ashore), "whoever is on the island is not at sea")
	assert_false(Crossing.sails_on(other, crossing.sea))
	crossing.finished = true
	assert_false(Crossing.sails_on(session, crossing.sea), "it is over")


func test_every_state_keeps_its_own_key() -> void:
	for turn: int in 2:
		for behavior: CreatureData.Behavior in CreatureData.Behavior.values():
			for state: StringName in [&"NONE", &"CHASE", &"MARCH"] as Array[StringName]:
				assert_eq(DangerMusicTuning.state_key(behavior, state), StringName("%s.%s" % [CreatureData.Behavior.find_key(behavior), state]))
