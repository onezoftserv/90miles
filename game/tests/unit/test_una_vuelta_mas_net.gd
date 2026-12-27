extends GutTest
## una-vuelta-mas, a host and a friend over ENet on localhost (NetHarness): half a line behind the HUD's windows is
## not drawn, a phrase said from there is read at the view's edge, and a mark's words do not jump about.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SPAWNS: Array[Vector2] = [Vector2(320.0, 180.0), Vector2(336.0, 180.0), Vector2(352.0, 180.0), Vector2(368.0, 180.0)]
const LINE: String = "Mañana suelto el pellejo como un majá. Sábila, y huirle al sol."
const HELP: int = 5
const MIDDLE: Vector2 = Vector2(420.0, 200.0)

var net: NetHarness
var hud: RunHud
var host: CoopSession
var friend: PlayerBody
var peer: int = 0


func before_each() -> void:
	net = NetHarness.new(self)
	host = net.add_host(_named("Yuni"))
	var client := await net.join(_named("Papo"))
	assert_true(await net.settle())
	net.silence_input()
	hud = HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	hud.bind(host, net.peer_id(host), false)
	peer = net.peer_id(client)
	friend = host.body(peer)
	friend.set_physics_process(false)
	await wait_process_frames(2)


func after_each() -> void:
	if is_instance_valid(hud):
		hud.free()
	net.teardown()


func _named(player_name: String) -> Callable:
	return func(session: CoopSession) -> void:
		session.spawn_points = SPAWNS.duplicate()
		session.local_identity = PlayerIdentity.create()
		session.local_name = player_name


# The friend's feet at this point of the host's picture.
func _stand_at(at: Vector2) -> void:
	friend.global_position += at - hud.world_to_hud(friend.get_global_transform_with_canvas().origin)


func _say(speaker: PlayerBody) -> SpeechBubble:
	var bubble: SpeechBubble = host.show_bubble(speaker, LINE)
	bubble.set_process(false)
	return bubble


func test_half_a_friends_line_behind_a_window_is_not_drawn() -> void:
	_stand_at(hud.meters.panel_rect().get_center())
	var bubble: SpeechBubble = _say(friend)
	bubble.refresh()
	assert_true(bubble.tucked, "no room for it beside the meters")
	assert_false(bubble.is_visible_in_tree())
	assert_eq(hud.bubble_rects(), [] as Array[Rect2], "and nobody makes room for it")
	_stand_at(MIDDLE)
	bubble.refresh()
	assert_true(bubble.is_visible_in_tree(), "it is there as soon as it can be read")
	_stand_at(Vector2(250.0, 356.0))
	bubble.refresh()
	assert_false(bubble.is_visible_in_tree(), "nor under the bag")


func test_a_players_own_words_are_always_drawn() -> void:
	var paper := Panel.new()
	paper.size = Vector2(640.0, 360.0)
	paper.add_to_group(RunHud.AVOID_GROUP)
	hud.add_child(paper)
	var bubble: SpeechBubble = _say(host.body(net.peer_id(host)))
	bubble.refresh()
	assert_true(bubble.is_visible_in_tree())
	assert_false(bubble.tucked)


func test_a_players_own_words_come_before_the_friends_that_were_up() -> void:
	var me: PlayerBody = host.body(net.peer_id(host))
	var theirs: SpeechBubble = _say(friend)
	_stand_at(hud.world_to_hud(me.get_global_transform_with_canvas().origin))
	theirs.refresh()
	assert_true(theirs.is_visible_in_tree(), "it was there first")
	# The HUD's windows all round: no place for a second plate.
	var usual: Rect2 = theirs._hud_rect(hud.prompt).grow(2.0)
	var view := Vector2(640.0, 360.0)
	for around: Rect2 in [Rect2(0.0, 0.0, view.x, usual.position.y), Rect2(0.0, usual.end.y, view.x, view.y - usual.end.y), Rect2(0.0, 0.0, usual.position.x, view.y), Rect2(usual.end.x, 0.0, view.x - usual.end.x, view.y)]:
		var paper := Panel.new()
		paper.position = around.position
		paper.size = around.size
		paper.add_to_group(RunHud.AVOID_GROUP)
		hud.add_child(paper)
	theirs.refresh()
	assert_true(theirs.is_visible_in_tree(), "it stays where it fits")
	var mine: SpeechBubble = _say(me)
	mine.refresh()
	assert_true(mine.is_visible_in_tree())
	assert_true(mine._is_whole(), "read whole")
	assert_false(theirs.is_visible_in_tree(), "and the friend's waits for room, in the same picture")


func test_half_a_friends_name_at_the_side_of_a_window_is_not_drawn() -> void:
	var tag := friend.get_node(^"NameTag") as NameTag
	friend.meters.health = 40.0
	_stand_at(MIDDLE)
	tag.refresh()
	assert_true(tag.label.is_visible_in_tree(), "in the open")
	var clock: Rect2 = hud.top_window.get_global_rect()
	var name_at: Vector2 = hud.world_to_hud(tag.get_global_transform_with_canvas() * (tag.name_rect().position - tag.global_position))
	_stand_at(MIDDLE + clock.end - Vector2(6.0, 6.0) - name_at)
	tag.refresh()
	assert_false(tag.label.visible, "its first letters would be behind the clock")
	assert_false(tag.strip.visible, "and its strip goes with it")


func test_a_phrase_from_behind_a_window_is_read_at_the_edge() -> void:
	_stand_at(hud.meters.panel_rect().get_center())
	var bubble: SpeechBubble = _say(friend)
	bubble.refresh()
	host.quick_chat_shown.emit(peer, HELP)
	var shout: PartyMarks.Shout = hud.party_marks.shout_of(peer, false)
	hud.party_marks.tick()
	assert_true(shout.plate.has_area(), "its bubble cannot be read there")
	assert_false(shout.plate.intersects(hud.meters.panel_rect()))
	_stand_at(MIDDLE)
	bubble.refresh()
	hud.party_marks.tick()
	assert_false(shout.plate.has_area(), "the bubble is enough again")


func test_a_marks_words_keep_their_side() -> void:
	var marks: PartyMarks = hud.party_marks
	marks._on_pointed(peer, host.to_local(friend.global_position))
	var shout: PartyMarks.Shout = marks.shout_of(peer)
	shout.follows = null
	marks.avoid = func() -> Array[Rect2]: return []
	marks.spare = func() -> Array[Rect2]: return []
	marks.tick()
	var over: Rect2 = shout.plate
	assert_lt(over.end.y, shout.point.y, "over the spot")
	marks.spare = func() -> Array[Rect2]: return [over]
	marks.tick()
	var under: Rect2 = shout.plate
	assert_gt(under.position.y, shout.point.y, "a name came there: under it")
	marks.spare = func() -> Array[Rect2]: return []
	marks.tick()
	assert_eq(shout.plate, under, "the name went a pixel on: the words stay where they are being read")
	marks.spare = func() -> Array[Rect2]: return [under]
	marks.tick()
	assert_eq(shout.plate, over, "and move again only when something covers them")
