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


# el-cuerpo-no-se-repite: a player who joins late takes the counts with the rest of the state, so what comes back is
# said in the same words on their screen too.
func test_a_late_joiner_goes_on_from_the_same_count() -> void:
	var host := net.add_host(_named("Yuni"))
	assert_true(await net.settle())
	net.silence_input()
	var host_hud := _hud(host)
	await wait_process_frames(2)
	host_hud.meter_voices.tick(host_hud.meter_voices.tuning.settle_s + 0.1)
	var yuni := host.body(CoopSession.HOST_ID)
	var texts: Array[String] = []
	for time: int in 2:
		yuni.meters.set_status(DataEnums.Status.SUNBURN, true)
		texts.append(await _text_over(host))
		yuni.meters.set_status(DataEnums.Status.SUNBURN, false)
		await wait_process_frames(2)
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	assert_eq(client.world_state.get(VoiceTurns.COUNTS_KEY), host.world_state[VoiceTurns.COUNTS_KEY], "the counts so far")
	var client_hud := _hud(client)
	await wait_process_frames(2)
	client_hud.meter_voices.tick(client_hud.meter_voices.tuning.settle_s + 0.1)
	yuni.meters.set_status(DataEnums.Status.SUNBURN, true)
	for session: CoopSession in [host, client]:
		texts.append(await _text_over(session))
	var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
	var expected: Array[String] = []
	for nth: int in [0, 1, 2, 2]:
		expected.append(lines.line_for(StringName("burnt" + MeterVoices.NO_SHADE_SUFFIX), 0, nth).text_es)
	assert_eq(texts, expected, "two burns before Papo came, and the third on both screens")
	# A line one screen said and the other did not: the next word of the sky puts them level.
	for session: CoopSession in [host, client]:
		session.sky = WorldSky.from_catalog(GameState.content)
	client.world_state[VoiceTurns.COUNTS_KEY] = PackedByteArray()
	host.send_sky()
	assert_true(await wait_until(func() -> bool: return client.world_state[VoiceTurns.COUNTS_KEY] == host.world_state[VoiceTurns.COUNTS_KEY], TIMEOUT_S), "the host's count comes with its sky")


# What the host's player says next on `session`'s screen; the bubble goes, so the next one is another.
func _text_over(session: CoopSession) -> String:
	var speaker := session.body(CoopSession.HOST_ID)
	await wait_until(func() -> bool: return speaker.has_node(^"SpeechBubble"), TIMEOUT_S)
	var bubble := speaker.get_node_or_null(^"SpeechBubble") as SpeechBubble
	if bubble == null:
		return ""
	var text: String = bubble.text
	bubble.free()
	return text


# el-cuerpo-no-se-repite: where the set starts is the host's word, so both screens show the same line though
# neither profile knows the other's.
func test_the_hosts_turns_choose_the_line_on_both_screens() -> void:
	var state := func(session: CoopSession) -> void:
		var turns := PackedByteArray()
		turns.resize(64)
		turns.fill(2)
		session.world_state = {"run_seed": 40, VoiceTurns.STATE_KEY: turns}
	var host := net.add_host(func(session: CoopSession) -> void:
		_named("Yuni").call(session)
		state.call(session))
	var client := await net.join(_named("Papo"))
	assert_not_null(client)
	if client == null:
		return
	assert_true(await net.settle())
	net.silence_input()
	var papo_id: int = net.peer_id(client)
	var huds_of: Array[RunHud] = [_hud(host), _hud(client)]
	await wait_process_frames(2)
	for hud: RunHud in huds_of:
		hud.meter_voices.tick(hud.meter_voices.tuning.settle_s + 0.1)
	host.body(papo_id).meters.thirst = 45.0
	for session: CoopSession in [host, client]:
		assert_true(await wait_until(func() -> bool: return session.body(papo_id).has_node(^"SpeechBubble"), TIMEOUT_S))
		var bubble := session.body(papo_id).get_node_or_null(^"SpeechBubble") as SpeechBubble
		if bubble == null:
			continue
		var lines := DeathLines.from_catalog(GameState.content, MeterVoices.CONTENT_ID)
		assert_eq(bubble.text, lines.line_for(&"thirst_50", 2, VoiceTurns.apart(session.body(papo_id).look_slot, lines.count(&"thirst_50"))).text_es)
	assert_ne(host.body(papo_id).look_slot, host.body(CoopSession.HOST_ID).look_slot, "and two players do not start on the same one")
