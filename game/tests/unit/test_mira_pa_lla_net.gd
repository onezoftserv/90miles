extends GutTest
## mira-pa-lla: pointing for the party and a far friend's words, over ENet on localhost (NetHarness),
## and what happens alone (nothing).

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SPAWNS: Array[Vector2] = [Vector2(320.0, 180.0), Vector2(336.0, 180.0), Vector2(352.0, 180.0), Vector2(368.0, 180.0)]
const SPOT: Vector2 = Vector2(400.0, 180.0)
const FAR: Vector2 = Vector2(2000.0, 180.0)
const HELP: int = 5

var net: NetHarness
var huds: Array[Node] = []


func before_each() -> void:
	net = NetHarness.new(self)


func after_each() -> void:
	for hud: Node in huds:
		if is_instance_valid(hud):
			hud.free()
	huds.clear()
	net.teardown()


func _named(player_name: String) -> Callable:
	return func(session: CoopSession) -> void:
		session.spawn_points = SPAWNS.duplicate()
		session.local_identity = PlayerIdentity.create()
		session.local_name = player_name


func _hud(session: CoopSession) -> RunHud:
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, net.peer_id(session), false)
	return hud


## Host Yuni with their HUD and client Papo.
func _pair() -> Array:
	var host := net.add_host(_named("Yuni"))
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	assert_true(await net.settle())
	net.silence_input()
	return [host, client, _hud(host)]


func test_a_pointed_coconut_is_named_on_the_other_screen() -> void:
	var pair: Array = await _pair()
	var host: CoopSession = pair[0]
	var client: CoopSession = pair[1]
	var hud: RunHud = pair[2]
	host.spawn_pickup(&"coco", 1, SPOT)
	client.point_at(SPOT + Vector2(6.0, 0.0))
	var papo: int = net.peer_id(client)
	assert_true(await wait_until(func() -> bool: return hud.party_marks.shout_of(papo) != null, 3.0))
	hud.refresh()
	var mark := hud.party_marks.shout_of(papo)
	assert_eq(mark.text, "Papo: ¡Mira! Coco")
	assert_true(mark.plate.has_area(), "in view, the plate is over the spot")
	assert_eq(mark.octant, -1)
	hud.party_marks.tick(PartyMarks.MARK_S)
	assert_null(hud.party_marks.shout_of(papo), "gone after its time")


func test_a_spot_out_of_view_is_at_the_edge() -> void:
	var pair: Array = await _pair()
	var hud: RunHud = pair[2]
	var papo: int = net.peer_id(pair[1])
	(pair[0] as CoopSession).body(papo).position = FAR
	hud.party_marks._on_pointed(papo, FAR)
	hud.refresh()
	var mark := hud.party_marks.shout_of(papo)
	assert_eq(mark.text, "Papo: ¡Mira!", "nothing there to name")
	assert_eq(mark.octant, 0, "to the east")
	assert_true(SiteArrow.FRAME.encloses(mark.plate))
	for arrow: TeammatePointers.Mark in hud.teammate_pointers.pointers():
		assert_false(mark.plate.intersects(arrow.rect), "clear of Papo's own arrow")


func test_a_far_friends_words_show_at_the_edge() -> void:
	var pair: Array = await _pair()
	var host: CoopSession = pair[0]
	var hud: RunHud = pair[2]
	var papo: int = net.peer_id(pair[1])
	(pair[1] as CoopSession).say(HELP)
	assert_true(await wait_until(func() -> bool: return hud.party_marks.shout_of(papo, false) != null, 3.0))
	hud.refresh()
	var shout := hud.party_marks.shout_of(papo, false)
	assert_false(shout.plate.has_area(), "in view, the bubble over Papo is enough")
	host.body(papo).position = FAR
	# The bubble finds in its next picture that it has left the view, and the plate goes by that.
	(host.body(papo).get_node(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble).refresh()
	hud.refresh()
	assert_true(shout.plate.has_area())
	assert_eq(shout.text, "Papo: ¡Ayuda!")


func test_the_host_refuses_what_is_too_far_or_too_often() -> void:
	var pair: Array = await _pair()
	var host: CoopSession = pair[0]
	watch_signals(host)
	host.point_at(FAR)
	host.point_at(Vector2(INF, 0.0))
	assert_signal_not_emitted(host, "party_pointed")
	for nth: int in 5:
		host.point_at(SPOT)
	assert_signal_emit_count(host, "party_pointed", int(PeerLimits.QUICK_CHAT_BURST))
	host.body(CoopSession.HOST_ID).meters.dead = true
	assert_false(PartyMark.may_point(host, CoopSession.HOST_ID, SPOT), "the dead have their own three keys")


func test_a_downed_friend_still_points() -> void:
	var pair: Array = await _pair()
	var host: CoopSession = pair[0]
	host.body(CoopSession.HOST_ID).meters.downed = true
	assert_true(PartyMark.may_point(host, CoopSession.HOST_ID, SPOT))


func test_what_is_hidden_is_not_named() -> void:
	var pair: Array = await _pair()
	var host: CoopSession = pair[0]
	var item: WorldItem = host.spawn_pickup(&"coco", 1, SPOT)
	assert_eq(PartyMark.thing_near(host, SPOT), item)
	item.concealed = true
	item.revealed = false
	item.shimmer_phase_s = 0.0
	item._clock_s = item.tuning.shimmer_length_s + 0.1
	assert_null(PartyMark.thing_near(host, SPOT))


func test_solo_points_at_nothing() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(1).player_input.enabled = false
	watch_signals(session)
	session.point_at(session.body(1).position)
	assert_signal_not_emitted(session, "party_pointed")
	var hud := HUD_SCENE.instantiate() as RunHud
	add_child(hud)
	huds.append(hud)
	hud.bind(session, CoopSession.HOST_ID, true)
	assert_null(hud.party_marks, "one player offline has no marks")
