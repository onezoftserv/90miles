extends GutTest
## los-que-se-quedan over the network (coop-networking "Staying is everyone's word"): real shells for a
## host and a client over ENet on localhost (ShellHarness), on the storm key after the hurricane and a day
## in the bed. The client's word alone ends nothing; both peers hear it; walking away takes it back on
## both; once both have said it the run ends on both with the same ending. The 1-player cases are in
## test_los_que_se_quedan_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const SOLO := preload("res://tests/unit/test_el_ciclon_solo.gd")
const HOUSE: StringName = &"casa_de_la_familia"
const SLEPT_FLAG: StringName = &"cama_familia_dormida"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(SOLO.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws.
	ChainVariants.pin(&"storm_family", &"")
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	Engine.time_scale = 1.0
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _keeper(shell: GameShell) -> RestKeeper:
	return shell.session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


static func _chair(shell: GameShell) -> StayChair:
	return shell.session.get_node_or_null(NodePath(StayChair.NAME_PREFIX + String(HOUSE))) as StayChair


static func _bed(shell: GameShell) -> Bed:
	return shell.session.get_node_or_null(NodePath(Bed.NAME_PREFIX + String(HOUSE))) as Bed


func _on_the_key(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and SOLO.on_the_key(shell) and HurricaneKeeper.of(shell.session) != null and _bed(shell) != null and _keeper(shell) != null


# The sky `seconds` on; the host sends it and the client's island reads it.
func _turn(host: GameShell, papo: GameShell, seconds: float) -> void:
	SOLO._turn(host, seconds)
	host.session.send_sky()
	var own := TideKeeper.of(papo.session)
	if own != null:
		own.step()


# Yuni hosting and Papo, both on the storm key after the hurricane, the sky's clock stopped and the
# host's rest keeper stepped by hand. [] on a timeout.
func _pair_after_the_storm() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return SOLO.RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_key(host) and _on_the_key(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the storm key")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	_turn(host, papo, SOLO.WARNING_S + SOLO.STORM_S + 1.0)
	assert_false(HurricaneKeeper.of(host.session).sea_closed(), "the hurricane passed")
	var keeper := _keeper(host)
	keeper.set_physics_process(false)
	return [host, papo]


func test_it_takes_everyones_word_and_ends_on_both_peers() -> void:
	var pair := await _pair_after_the_storm()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var peer: int = shells.peer_id(papo)
	host.session.run_record.set_flag(SLEPT_FLAG)
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(SLEPT_FLAG), SYNC_S), "Papo holds the flag")
	var hosts := _chair(host)
	var papos := _chair(papo)
	assert_eq(papos.position, hosts.position, "the same chair on both screens")
	assert_true(papos.usable_by(papo.session.body(peer)), "offered on the client")
	papos.receive_word(peer, true, 0)
	assert_eq(papos.said.size(), 0, "a word that is not the host's changes nothing")
	var papo_body := host.session.body(peer)
	papo_body.global_position = hosts.global_position
	hosts.use(papo_body)
	assert_eq(hosts.missing(), 1, "Yuni has not said it")
	assert_false(hosts.ended, "one word of two ends nothing")
	assert_true(await shells.wait(func() -> bool: return papos.said.has(peer), SYNC_S), "Papo hears his word")
	assert_false(papos.usable_by(papo.session.body(peer)), "and is not asked again")
	assert_eq(papos.line_for(peer, true, 1)[0], "Te sentaste. Por sentarse: 1. Si te alejas, no te quedas.")
	assert_true(hosts.line_for(peer, true, 1)[0].begins_with("Papo "), "Yuni reads who")
	assert_string_contains(hosts.line_for(peer, true, 1)[0], "na' más faltas tú", "and that it is up to Yuni")
	assert_string_contains(hosts.line_for(peer, true, 2)[0], "se sienten to's", "with two left, up to all")
	# He walks away: the word is taken back.
	papo_body.global_position = hosts.global_position + Vector2((hosts.stay.within_tiles + 2.0) * IslandLayout.TILE, 0.0)
	hosts.step()
	assert_false(hosts.said.has(peer), "taken back")
	assert_true(await shells.wait(func() -> bool: return not papos.said.has(peer), SYNC_S), "on his screen too")
	# quien-fue: Yuni had read that only their own word was missing.
	assert_true(NoteLabel.shows(host.session, "Papo ya no se queda a vivir aquí. El viaje sigue."), "and Yuni reads that he is not staying")
	assert_true(NoteLabel.shows(papo.session, "Ya no te quedas a vivir aquí. El viaje sigue."), "and he that he is not: it holds for whoever fell or was taken as well")
	assert_eq(papos.line_for(peer, false, 2, true), ["", ""] as Array[String], "a death is told as a death, to him too")
	var me := host.session.body(1)
	me.global_position = hosts.global_position
	hosts.use(me)
	assert_false(hosts.ended, "the host alone cannot end it either")
	papo_body.global_position = hosts.global_position
	hosts.use(papo_body)
	assert_true(hosts.ended, "both said it")
	var over := func() -> bool: return host.flow == GameShell.Flow.SUMMARY and papo.flow == GameShell.Flow.SUMMARY
	assert_true(await shells.wait(over, LAND_S), "both read the summary")
	if not over.call():
		return
	for shell: GameShell in pair:
		var shown: RunSummary = (shell.screen as SummaryScreen).summary
		assert_eq(shown.ending_id, DataEnums.Ending.SE_QUEDARON)
		assert_eq(shown.entries.size(), 2)
		assert_false(shown.landed)
		assert_eq((shell.screen as SummaryScreen).heading.text, SummaryScreen.STAYED_HEADING)


# quien-fue: a death takes the word back too, and it is told as a death: the host works that out and says so.
func test_a_death_in_the_chair_says_nothing_of_the_chair() -> void:
	var pair := await _pair_after_the_storm()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	host.session.run_record.set_flag(SLEPT_FLAG)
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(SLEPT_FLAG), SYNC_S), "Papo holds the flag")
	var hosts := _chair(host)
	var papos := _chair(papo)
	var me := host.session.body(1)
	me.global_position = hosts.global_position
	hosts.use(me)
	var wants: String = papos.line_for(1, true, 1)[0]
	assert_string_starts_with(wants, "Yuni se quiere quedar a vivir aquí")
	assert_true(await shells.wait(func() -> bool: return NoteLabel.shows(papo.session, wants), SYNC_S), "Papo reads what Yuni wants")
	me.meters._die(&"thirst")
	hosts.step()
	assert_false(hosts.said.has(1), "taken back")
	assert_true(await shells.wait(func() -> bool: return not papos.said.has(1), SYNC_S), "on Papo's screen too")
	assert_false(NoteLabel.shows(papo.session, papos.line_for(1, false, 1)[0]), "and nobody says that Yuni is not staying after all")


# el-que-vuelve: a dead friend does not hold the chair back, so the others may stay while his game is away.
func test_a_dead_friend_who_was_away_reads_that_they_stayed() -> void:
	var pair := await _pair_after_the_storm()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var peer: int = shells.peer_id(papo)
	host.session.run_record.set_flag(SLEPT_FLAG)
	host.session.body(peer).meters._die(&"thirst")
	assert_true(await shells.wait(func() -> bool: return papo.session.body(peer).meters.dead, SYNC_S), "Papo is dead")
	shells.drop(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer)))
	var chair := _chair(host)
	host.session.body(1).global_position = chair.global_position
	chair.use(host.session.body(1))
	assert_true(await shells.wait(func() -> bool: return host.flow == GameShell.Flow.SUMMARY), "Yuni stays")
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.SUMMARY, 10.0), "Papo reads the summary")
	if papo.flow != GameShell.Flow.SUMMARY:
		return
	assert_eq((papo.screen as SummaryScreen).summary.ending_id, DataEnums.Ending.SE_QUEDARON)
	assert_false(papo.travel.landed)
