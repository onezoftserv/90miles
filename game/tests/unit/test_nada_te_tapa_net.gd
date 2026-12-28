extends GutTest
## nada-te-tapa (art-pass "You are seen through a friend's words") over ENet on localhost: what the host says over a guest
## who stands above them thins out on the guest's screen, and stays whole on the host's own.

const SPAWNS: Array[Vector2] = [Vector2(300.0, 260.0), Vector2(300.0, 212.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 6.0
const FRAME: float = 1.0 / 60.0
const LINE: String = "Tengo un hambre que no veo, y lo que veo me lo comería también."
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")

var net: NetHarness
var huds: Array[RunHud] = []


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	# Before the sessions they read.
	for hud: RunHud in huds:
		hud.free()
	huds.clear()
	net.teardown()


func test_a_guest_is_seen_through_what_the_host_says_over_them() -> void:
	var flat := func(session: CoopSession) -> void: session.spawn_points = SPAWNS.duplicate()
	var host := net.add_host(flat)
	var client := await net.join(flat)
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	for session: CoopSession in [host, client] as Array[CoopSession]:
		var hud := HUD_SCENE.instantiate() as RunHud
		add_child(hud)
		huds.append(hud)
		hud.bind(session, net.peer_id(session), false)
	await wait_process_frames(3)
	for session: CoopSession in [host, client] as Array[CoopSession]:
		var guests: bool = session == client
		var speaker: PlayerBody = session.body(CoopSession.HOST_ID)
		var bubble: SpeechBubble = session.show_bubble(speaker, LINE)
		bubble.set_process(false)
		await wait_process_frames(1)
		bubble._process(FRAME)
		var reader: PlayerBody = session.body(net.peer_id(client))
		# On both screens alike: right where the words are.
		reader.set_physics_process(false)
		var plate: Rect2 = bubble.plate_rect()
		var middle: Vector2 = reader.get_canvas_transform().affine_inverse() * plate.get_center()
		var there := func() -> void: reader.global_position = middle + Vector2(0.0, 14.0)
		for _step: int in 20:
			there.call()
			bubble._process(FRAME)
		assert_eq(bubble.covers_you(), guests, "the guest's screen: %s" % guests)
		assert_almost_eq(bubble.thinness(), SpeechBubble.THIN if guests else 1.0, 0.001, "the guest's screen: %s" % guests)
		if guests:
			for _step: int in 20:
				reader.global_position = middle + Vector2(200.0, 0.0)
				bubble._process(FRAME)
			assert_eq(bubble.thinness(), 1.0, "whole again once they are out of it")
