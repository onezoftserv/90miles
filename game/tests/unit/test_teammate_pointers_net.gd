extends GutTest
## teammate-pointers, ui-shell "Off-screen teammate pointers" over ENet on localhost (NetHarness):
## a teammate out of view gets an arrow at the frame on both peers, a downed one a red arrow with
## their name, never on a HUD window or on the raft-site arrow; none for a teammate in view, a dead
## one, or under a list or a screen.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SPAWNS: Array[Vector2] = [Vector2(320.0, 180.0), Vector2(336.0, 180.0), Vector2(352.0, 180.0), Vector2(368.0, 180.0)]
const FRAME: Rect2 = Rect2(8.0, 96.0, 624.0, 204.0)
const TIMEOUT_S: float = 5.0
const FAR: Vector2 = Vector2(2000.0, 180.0)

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


func _pointers(hud: RunHud) -> TeammatePointers:
	hud.refresh()
	return hud.teammate_pointers


func _clear_of_windows(hud: RunHud, rect: Rect2, what: String) -> void:
	assert_true(FRAME.encloses(rect), "%s is inside the frame" % what)
	for window: Rect2 in hud.panel_rects():
		assert_false(rect.intersects(window), "%s is off the window %s" % [what, window])


func test_a_teammate_out_of_view_gets_an_arrow_and_a_downed_one_a_name() -> void:
	var host := net.add_host(_named("Yuni"))
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var papo_id: int = net.peer_id(client)
	var hud := _hud(host)
	await wait_process_frames(2)
	assert_eq(_pointers(hud).pointers().size(), 0, "Papo is in view")
	host.body(papo_id).global_position = FAR
	var mark := _pointers(hud).pointer_of(papo_id)
	assert_not_null(mark, "Papo is out of view to the east")
	if mark == null:
		return
	assert_eq(mark.direction(), Vector2i(1, 0))
	assert_false(mark.downed)
	assert_false(mark.name_rect.has_area(), "no name while he stands")
	_clear_of_windows(hud, mark.rect, "the arrow")
	assert_null(_pointers(hud).pointer_of(CoopSession.HOST_ID), "none for the local player")
	# Downed: emphasised, with his name.
	host.body(papo_id).meters.downed_time_left_s = 60.0
	host.body(papo_id).meters.downed = true
	mark = _pointers(hud).pointer_of(papo_id)
	assert_true(mark.downed)
	assert_eq(mark.player_name, "Papo")
	assert_true(mark.name_rect.has_area(), "the name shows")
	assert_false(mark.name_rect.intersects(mark.rect))
	_clear_of_windows(hud, mark.name_rect, "the name")
	# The raft-site arrow at the same place: the two never overlap.
	var site := Node2D.new()
	site.name = &"RaftSite"
	host.add_child(site)
	site.global_position = FAR
	mark = _pointers(hud).pointer_of(papo_id)
	assert_true(hud.site_arrow.shown(), "the raft-site arrow shows")
	assert_not_null(mark, "and so does Papo's")
	if mark != null:
		assert_false(mark.rect.intersects(hud.site_arrow.arrow_rect()), "the pointer is off the raft-site arrow")
		assert_false(mark.name_rect.intersects(hud.site_arrow.arrow_rect()), "and so is the name")
		_clear_of_windows(hud, mark.rect, "the moved arrow")
	# Under a list and under a screen.
	hud.list_open = true
	assert_eq(_pointers(hud).pointers().size(), 0, "hidden under a list or a note")
	hud.list_open = false
	hud.set_screen_shown(true)
	assert_eq(_pointers(hud).pointers().size(), 0, "hidden under a screen")
	hud.set_screen_shown(false)
	assert_eq(_pointers(hud).pointers().size(), 1)
	# Dead: nothing to go to.
	host.body(papo_id).meters.dead = true
	assert_eq(_pointers(hud).pointers().size(), 0, "none for the dead")


func test_the_client_points_at_the_host() -> void:
	var host := net.add_host(_named("Yuni"))
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var hud := _hud(client)
	# Both sessions draw into the test's one viewport, where the host's camera would follow the body
	# this test moves: with the cameras off, the client's HUD reads plain world positions.
	for session: CoopSession in [host, client]:
		for peer_id: int in session.peer_ids():
			session.body(peer_id).camera.enabled = false
	await wait_process_frames(2)
	host.body(CoopSession.HOST_ID).global_position = Vector2(-2000.0, 180.0)
	var seen := func() -> bool: return _pointers(hud).pointer_of(CoopSession.HOST_ID) != null
	assert_true(await wait_until(seen, TIMEOUT_S), "Yuni's position reaches the client")
	var mark := _pointers(hud).pointer_of(CoopSession.HOST_ID)
	if mark == null:
		return
	assert_eq(mark.direction(), Vector2i(-1, 0), "the arrow points west")
	_clear_of_windows(hud, mark.rect, "the arrow")
	host.body(CoopSession.HOST_ID).meters.downed_time_left_s = 60.0
	host.body(CoopSession.HOST_ID).meters.downed = true
	var downed := func() -> bool:
		var now := _pointers(hud).pointer_of(CoopSession.HOST_ID)
		return now != null and now.downed
	assert_true(await wait_until(downed, TIMEOUT_S), "downed reaches the client")
	assert_eq(_pointers(hud).pointer_of(CoopSession.HOST_ID).player_name, "Yuni")


# por-donde-anda: with two friends or more out there, each arrow says whose it is.
func test_with_three_teammates_every_arrow_says_whose_it_is() -> void:
	var host := net.add_host(_named("Yuni"))
	var papo := await net.join(_named("Papo"))
	var chela := await net.join(_named("Chelita la de la esquina"))
	var tito := await net.join(_named("Tito"))
	assert_true(await net.settle())
	net.silence_input()
	var hud := _hud(host)
	# All three to the east, one above another: the arrows stack up the side and each keeps its name.
	host.body(net.peer_id(papo)).global_position = FAR
	host.body(net.peer_id(chela)).global_position = FAR
	host.body(net.peer_id(tito)).global_position = FAR
	var shown: Array[TeammatePointers.Mark] = _pointers(hud).pointers()
	assert_eq(shown.size(), 3)
	var names: Array[String] = []
	var taken: Array[Rect2] = []
	for mark: TeammatePointers.Mark in shown:
		names.append(mark.player_name)
		assert_true(mark.name_rect.has_area(), "%s has its place" % mark.player_name)
		_clear_of_windows(hud, mark.name_rect, "the name")
		for other: Rect2 in taken:
			assert_false(mark.name_rect.intersects(other), "names and arrows keep off each other")
		taken.append(mark.name_rect)
		taken.append(mark.rect)
		var ink: Color = TeammateBlock.chip_color(host.body(mark.peer_id).look_slot)
		assert_eq(mark.ink, ink.lerp(Color.WHITE, hud.teammate_pointers.tuning.name_lighten), "in the colour of their square in the list")
	names.sort()
	assert_eq(names, ["Chelita", "Papo", "Tito"] as Array[String], "the start of a long name is enough")
	# All to the south, side by side: con-nombre-y-apellido: one's whole name read as the name of all, so each has
	# its first letter, never a pile.
	for peer_id: int in host.peer_ids():
		if peer_id != CoopSession.HOST_ID:
			host.body(peer_id).global_position = Vector2(320.0, 2000.0)
	taken.clear()
	names.clear()
	for mark: TeammatePointers.Mark in _pointers(hud).pointers():
		if mark.name_rect.has_area():
			names.append(mark.player_name)
			for other: Rect2 in taken:
				assert_false(mark.name_rect.intersects(other), "no pile of names")
			taken.append(mark.name_rect)
	names.sort()
	assert_eq(names, ["C", "P", "T"] as Array[String], "every arrow says whose it is")
	# One left to find: the plain arrow says enough.
	host.body(net.peer_id(papo)).meters.dead = true
	host.body(net.peer_id(tito)).meters.dead = true
	shown = _pointers(hud).pointers()
	assert_eq(shown.size(), 1)
	assert_false(shown[0].name_rect.has_area(), "no name with one teammate")
