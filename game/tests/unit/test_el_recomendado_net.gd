extends GutTest
## el-recomendado with a host and a client over ENet on localhost (real shells, ShellHarness): the
## peer that is neither the host nor the owner is told which dialogue a player speaks from, so his
## slogans read the same on every screen, while his background stays between the host and him.

const VOICE: StringName = &"recomendado_lemas"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_every_peer_reads_his_slogans() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"el_recomendado"
	papo.settings.background_id = &"medico"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var yuni_on_client: PlayerBody = papo.session.body(1)
	assert_true(await shells.wait(func() -> bool: return Oficio.voice_of(yuni_on_client) == VOICE), "the client is told the host's player speaks in slogans")
	assert_eq(yuni_on_client.background_id, &"", "but not what he is")
	assert_eq(Oficio.voice_of(host.session.body(1)), VOICE)
	assert_eq(Oficio.voice_of(host.session.body(papo_id)), &"", "the Médico keeps the common lines")
	assert_eq(Oficio.voice_of(papo.session.body(papo_id)), &"")
	var voices: MeterVoices = papo.hud.meter_voices
	assert_true(String(voices.lines_of(yuni_on_client).line_for(&"hunger_50", 0, 0).id).begins_with("lema_"), "the client's screen picks his slogans")
	# Quick chat from the host's player shows the slogan on the client.
	host.session.say(4)
	assert_true(await shells.wait(func() -> bool: return yuni_on_client.has_node(NodePath(CoopSession.BUBBLE_NAME))), "the bubble shows on the client")
	var bubble := yuni_on_client.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	if bubble != null:
		assert_eq(bubble.text, "¡Atención: presencia de la autoridad competente!")
	# A voice id that is no dialogue file is dropped.
	Oficio.of(yuni_on_client).take_voice("no_such_dialogue")
	assert_eq(Oficio.voice_of(yuni_on_client), VOICE)
