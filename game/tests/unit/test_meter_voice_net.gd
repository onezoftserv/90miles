extends GutTest
## meter-voices, ui-shell "Spoken meter lines" over ENet on localhost (NetHarness): the host and a
## client each put the same line over the teammate whose meter fell, from the meters the host
## replicates, with no message of its own.

const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0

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


func test_both_peers_show_the_same_line_over_the_thirsty_client() -> void:
	var host := net.add_host(_named("Yuni"))
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var papo_id: int = net.peer_id(client)
	var host_hud := _hud(host)
	var client_hud := _hud(client)
	await wait_process_frames(2)
	for hud: RunHud in [host_hud, client_hud]:
		hud.meter_voices.tick(hud.meter_voices.tuning.settle_s + 0.1)
	host.body(papo_id).meters.heat = 60.0
	var on_host := func() -> bool: return host.body(papo_id).has_node(^"SpeechBubble")
	var on_client := func() -> bool: return client.body(papo_id).has_node(^"SpeechBubble")
	assert_true(await wait_until(on_host, TIMEOUT_S), "the host sees Papo's line")
	assert_true(await wait_until(on_client, TIMEOUT_S), "Papo sees his own line")
	if not on_host.call() or not on_client.call():
		return
	var host_text: String = (host.body(papo_id).get_node(^"SpeechBubble") as SpeechBubble).text
	var client_text: String = (client.body(papo_id).get_node(^"SpeechBubble") as SpeechBubble).text
	assert_eq(host_text, client_text, "the same variant on both peers")
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	var texts: Array[String] = []
	# al-agua: the open sand of this session has no shade, so its lines are the ones that name the water.
	var key := StringName("heat_50" + MeterVoices.NO_SHADE_SUFFIX)
	assert_false(host.terrain.has_shade())
	for nth: int in lines.count(key):
		texts.append(lines.line_for(key, 0, nth).text_es)
	assert_true(texts.has(host_text), "a Calor line: %s" % host_text)
	assert_false(host.body(CoopSession.HOST_ID).has_node(^"SpeechBubble"), "Yuni, who is fine, says nothing")
	assert_false(client.body(CoopSession.HOST_ID).has_node(^"SpeechBubble"))
