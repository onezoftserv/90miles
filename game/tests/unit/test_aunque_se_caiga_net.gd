extends GutTest
## aunque-se-caiga with real shells over ENet (ShellHarness): what the run was worth to a guest whose host is gone
## counts at once, they see it on their way to the title, and it counts once if the run goes on. The 1-player
## cases are in test_aunque_se_caiga.gd.

const SYNC_S: float = 10.0
const RAFT: String = "route_raft"
const DID_IT: StringName = &"feat_drive_off_el_tigre"
const S := DataEnums.Skill

var shells: ShellHarness
var host: GameShell
var papo: GameShell
# The island lines Papo is shown once he is back.
var shown: Array[StringName] = []


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()
	papo = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")


func after_each() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _perfil() -> Perfil:
	return Perfil.load_from(Perfil.path_beside(papo.settings_path))


func _per_island(islands: int) -> int:
	return mini(islands * Puntos.tuning().points_per_island, Puntos.tuning().max_banked)


func _to_island(number: int) -> void:
	while host.travel.history.current_index() < number:
		var next: int = host.travel.history.current_index() + 1
		host.travel.travel(host.travel.next_id())
		assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == next, SYNC_S), "on island %d" % next)
	await wait_seconds(0.5)


# The host's game is gone, as when it crashes: nobody is told anything.
func _lose_the_host() -> void:
	# As the join screen leaves it: the way back needs to know where to.
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	shells.go_home(host)
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null, SYNC_S), "Papo sees the host go")
	await wait_physics_frames(2)


func test_what_the_run_was_worth_is_counted_and_shown() -> void:
	await _to_island(2)
	RecuerdosKeeper.of(papo.session).count(RAFT, 2)
	await _lose_the_host()
	assert_string_contains(papo.host_lost_screen.next_step.text, HostLostScreen.RUN_WAITS)
	assert_eq(_perfil().runs, 1, "it counts at once")
	papo._leave_host_lost()
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	assert_true(papo._backdrop.visible, "no run is left to show behind it")
	var summary := papo.screen as SummaryScreen
	assert_eq(summary.heading.text, SummaryScreen.CUT_HEADING)
	assert_eq(summary.note.text, SummaryScreen.CUT_NOTE)
	assert_false(summary.restart_button.visible, "there is nothing to start again")
	var kept := _perfil()
	assert_eq(kept.runs, 1)
	assert_eq(kept.puntos, _per_island(2))
	assert_eq(kept.count_of(RAFT), 2)
	assert_eq(kept.run_log[0]["end"], RecuerdosKeeper.CUT_CAUSE)
	assert_eq(kept.guest_run.get("run"), kept.run_log[0].get("run"), "their part of the run still waits")
	summary.home_requested.emit()
	assert_eq(papo.flow, GameShell.Flow.TITLE)


# Papo comes back into the host's lobby, and the run begins.
func _back_in() -> void:
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S), "in the lobby again")
	shown.clear()
	LibretaKeeper.of(papo.session).line_written.connect(func(entry: Dictionary) -> void: shown.append(entry["id"]))
	assert_true(await shells.begin_run(), "and in the run")


func test_a_run_that_goes_on_is_one_run() -> void:
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	await _to_island(2)
	RecuerdosKeeper.of(papo.session).count(RAFT, 2)
	RecuerdosKeeper.of(papo.session).met(&"ramon")
	Practica.award(host.session.body(shells.peer_id(papo)), S.BUILDING, PracticaTuning.VESSEL_BUILT)
	assert_true(await shells.wait(func() -> bool: return Practica.of(papo.session.body(shells.peer_id(papo))).xp(S.BUILDING) > 0), "he learns to build")
	await _lose_the_host()
	papo._leave_host_lost()
	var learned: int = _perfil().carried_xp.get(int(S.BUILDING), 0)
	assert_gt(learned, 0)
	shells.go_home(papo)
	shells.go_on_group()
	await _back_in()
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == 2, SYNC_S))
	await wait_seconds(0.5)
	RecuerdosKeeper.of(papo.session).count(RAFT, 1)
	RecuerdosKeeper.of(papo.session).met(&"ramon")
	await _to_island(3)
	assert_true(await shells.end_run(), "it ends")
	var kept := _perfil()
	assert_eq(kept.runs, 1, "one run")
	assert_eq(kept.run_log.size(), 1)
	assert_false(kept.run_log[0].has(Perfil.LOG_CUT), "that ended")
	assert_eq(kept.run_log[0]["islands"], 3)
	assert_eq(kept.puntos, _per_island(3), "every island is paid once")
	assert_eq(kept.count_of(RAFT), 3, "every raft is counted once")
	assert_eq(kept.count_of(Conocidos.COUNT_KEY % "ramon"), 1, "whoever was met too")
	assert_eq(kept.carried_xp.get(int(S.BUILDING), 0), learned, "and what was learned is carried once")
	assert_true(kept.guest_run.is_empty())


# "Volver a entrar": NetManager would open a new connection; the branch's own is opened by hand.
func _try_the_way_back() -> void:
	shells.apis[1].multiplayer_peer = NetPeers.create_client("127.0.0.1", 1)
	papo.host_lost_screen.return_requested.emit()
	assert_true(papo.screen is JoinScreen)


# Gone straight back in, nobody has read what was counted: the end of the run tells all of it.
func test_the_way_back_costs_nothing_and_hides_nothing() -> void:
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	await _to_island(2)
	await _learn(40)
	host.session.run_record.set_flag(DID_IT)
	await _to_island(3)
	RecuerdosKeeper.of(papo.session).met(&"ramon")
	var line: StringName = LibretaKeeper.of(papo.session).book().last_entry()["id"]
	await _lose_the_host()
	assert_eq(_perfil().count_of(DID_IT), 1, "lo-vivido-cuenta: what the party did counts with the rest")
	await _try_the_way_back()
	assert_eq(_perfil().guest_run.get("run"), _perfil().run_log[0].get("run"))
	var learned: int = _perfil().carried_xp.get(int(S.BUILDING), 0)
	assert_gt(learned, 0)
	# The host's game opens the run again, and they are in it.
	shells.go_on_group()
	await _back_in()
	assert_true(await shells.wait(func() -> bool: return LibretaKeeper.of(papo.session).unread != null, SYNC_S), "it goes on")
	assert_null(papo._cut, "and no summary waits")
	assert_eq(LibretaKeeper.of(papo.session).book().last_entry()["id"], line, "the island has its line")
	assert_eq(shown.filter(func(id: StringName) -> bool: return id != line), [], "and the screen says no other")
	assert_true(await shells.end_run())
	assert_eq(_perfil().count_of(DID_IT), 1, "and once")
	assert_eq(_perfil().runs, 1)
	assert_eq(_perfil().puntos, _per_island(3))
	assert_eq(_perfil().carried_xp.get(int(S.BUILDING), 0), learned)
	var told: RunSummary = (papo.screen as SummaryScreen).summary
	assert_eq(told.points_earned, _per_island(3))
	assert_false(told.prize_names(RunPrize.Kind.PEOPLE).is_empty(), "Ramón is told as met")
	assert_eq(told.best_mile_before, 0, "and the mile is weighed against the runs before this one")


# The host never came back: the evening is not lost for having tried.
func test_a_way_back_that_fails_costs_nothing() -> void:
	await _to_island(2)
	await _lose_the_host()
	await _try_the_way_back()
	papo._on_join_failed()
	assert_true(papo.screen is JoinScreen, "they may try again")
	(papo.screen as JoinScreen).back_requested.emit()
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	assert_eq((papo.screen as SummaryScreen).note.text, SummaryScreen.CUT_NOTE)
	assert_eq(_perfil().runs, 1)
	assert_eq(_perfil().puntos, _per_island(2))
	(papo.screen as SummaryScreen).home_requested.emit()
	assert_eq(papo.flow, GameShell.Flow.TITLE, "once")
	assert_eq(_perfil().runs, 1)


# The host is back with another run instead: the one that was lost stays as they left it, and what they learned
# in it sets out with them.
func test_another_run_with_the_same_host_counts_the_one_that_was_lost() -> void:
	await _to_island(2)
	await _learn(40)
	var first: int = RunKind.run_id(papo.session)
	await _lose_the_host()
	await _try_the_way_back()
	var learned: int = _perfil().carried_xp.get(int(S.BUILDING), 0)
	assert_gt(learned, 0)
	host.seed_source = func() -> int: return 8
	shells.host_again()
	await _back_in()
	assert_true(await shells.wait(func() -> bool: return papo._cut == null, SYNC_S))
	assert_true(await shells.wait(func() -> bool: return _xp() == learned, SYNC_S), "with what he had learned")
	assert_eq(_perfil().runs, 1)
	assert_eq(_perfil().run_log[0].get("run"), first)
	assert_true(await shells.end_run())
	assert_eq(_perfil().runs, 2)
	assert_eq(_perfil().puntos, _per_island(3), "two islands and one")
	assert_eq((papo.screen as SummaryScreen).summary.points_earned, _per_island(1))
	assert_eq((papo.screen as SummaryScreen).summary.points_banked, _per_island(3))


# Only the guest's line fell, and it took longer than the 90 s to come back: another body, in the same run.
func _out_and_back() -> void:
	papo._request = NetRequest.new(NetRequest.Kind.JOIN, 0, NetJoinTarget.at_address("127.0.0.1", 1))
	var old_peer: int = shells.peer_id(papo)
	papo.session._give_host_up.call_deferred(shells.peer_of(papo))
	assert_true(await shells.wait(func() -> bool: return papo.host_lost_screen != null and host.session.is_dropped(old_peer), SYNC_S), "Papo is out")
	host.session.shorten_drop(old_peer, 0.1)
	assert_true(await shells.wait(func() -> bool: return host.session.body(old_peer) == null, SYNC_S), "and his body is gone")
	await _try_the_way_back()


func _in_the_run_again() -> void:
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.RUN and papo.session.body(shells.peer_id(papo)) != null, SYNC_S), "in the run again")


func _learn_amarre() -> void:
	Oficio.of(host.session.body(shells.peer_id(papo))).learn(&"raft_amarre")
	assert_true(await shells.wait(func() -> bool: return Oficio.of(papo.session.body(shells.peer_id(papo))).learned_ids().has("raft_amarre")), "and a recipe")


# el-que-se-va-primero: on his feet and free, he goes on with all of it, and the run counts once.
func test_a_new_body_in_the_same_run_goes_on_with_what_the_first_one_learned() -> void:
	await _to_island(2)
	await _learn(40)
	await _learn_amarre()
	await _out_and_back()
	assert_gt(_perfil().carried_xp.get(int(S.BUILDING), 0), 0, "it counted when he fell out")
	await _in_the_run_again()
	assert_true(await shells.wait(func() -> bool: return _xp() == 40, SYNC_S), "all he had learned")
	await _learn(60)
	assert_true(await shells.end_run(), "it ends")
	assert_eq(_perfil().runs, 1)
	assert_eq(_perfil().carried_xp.get(int(S.BUILDING), 0), int(60 * Experiencia.tuning().carry_share_loss), "once")
	assert_true(_perfil().taught_recipes.has("raft_amarre"))


# The guard had him: his part does not wait, and he starts from what he takes from run to run.
func test_a_new_body_whose_part_did_not_wait_starts_from_what_the_first_one_learned() -> void:
	await _to_island(2)
	await _learn(40)
	await _learn_amarre()
	host.session.body(shells.peer_id(papo)).set_captive(true)
	await _out_and_back()
	var learned: int = _perfil().carried_xp.get(int(S.BUILDING), 0)
	await _in_the_run_again()
	assert_true(await shells.wait(func() -> bool: return _xp() == learned, SYNC_S), "with what he had learned")
	await _learn(learned + 20)
	assert_true(await shells.end_run(), "it ends")
	assert_eq(_perfil().runs, 1)
	assert_eq(_perfil().carried_xp.get(int(S.BUILDING), 0), learned + int(20 * Experiencia.tuning().carry_share_loss))
	assert_true(_perfil().taught_recipes.has("raft_amarre"))


# Someone else's run in between took the place where their part of this one waited.
func test_each_count_is_paid_once_without_their_part_of_the_run() -> void:
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	await _to_island(2)
	RecuerdosKeeper.of(papo.session).met(&"ramon")
	await _lose_the_host()
	papo._leave_host_lost()
	shells.go_home(papo)
	var counted: Dictionary = _perfil().counts.duplicate()
	var other := _perfil()
	other.guest_run = {}
	other.save()
	shells.go_on_group()
	await _back_in()
	await wait_seconds(0.5)
	RecuerdosKeeper.of(papo.session).met(&"ramon")
	assert_true(await shells.end_run())
	assert_eq(_perfil().counts, counted)


# They bought something in the lobby before leaving it.
func test_the_summary_that_waited_says_the_points_that_are_left() -> void:
	await _to_island(2)
	await _lose_the_host()
	await _try_the_way_back()
	var lobby := _perfil()
	lobby.puntos -= 1
	lobby.save()
	papo.back_to_title()
	var told: RunSummary = (papo.screen as SummaryScreen).summary
	assert_eq(told.points_banked, _per_island(2) - 1)
	assert_true(told.points_spent)


# The best run before was shorter than this one, which its own first count is not compared with.
func test_the_mile_is_weighed_against_the_runs_before() -> void:
	await _to_island(2)
	var mile: int = Journey.mile_at(2)
	await _lose_the_host()
	assert_eq(papo._cut.mile, mile)
	assert_eq(papo._cut.best_mile_before, 0)
	assert_eq(_perfil().best_mile, mile)
	assert_eq(_perfil().run_log[0][Perfil.LOG_PAID][Perfil.PAID_BEST], 0)


func test_a_run_hardly_begun_goes_to_the_title() -> void:
	await _lose_the_host()
	papo._leave_host_lost()
	assert_eq(papo.flow, GameShell.Flow.TITLE)
	assert_eq(_perfil().runs, 0)


# Papo's Construcción, on his own screen.
func _xp() -> int:
	return Practica.of(papo.session.body(shells.peer_id(papo))).xp(S.BUILDING)


# Papo works until he has at least `most` XP of Construcción, and knows it.
func _learn(most: int) -> void:
	var practica := Practica.of(host.session.body(shells.peer_id(papo)))
	var gain: int = most - practica.xp(S.BUILDING)
	practica._xp[S.BUILDING] = most
	practica._tell(false)
	assert_gt(gain, 0)
	assert_true(await shells.wait(func() -> bool: return _xp() == most, SYNC_S), "he learns to build")


func _papo_dies() -> void:
	host.session.body(shells.peer_id(papo)).meters.death_cause = DeathCause.THIRST
	host.session.body(shells.peer_id(papo)).meters.dead = true
	assert_true(await shells.wait(func() -> bool: return papo.session.body(shells.peer_id(papo)).meters.dead), "Papo knows")


func test_a_dead_guest_who_closes_the_window_keeps_it_too() -> void:
	await _to_island(2)
	await _papo_dies()
	papo.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_eq(_perfil().runs, 1)
	assert_eq(_perfil().puntos, _per_island(2))
	assert_ne(_perfil().run_log[0]["end"], RecuerdosKeeper.CUT_CAUSE, "their own end")


func test_a_living_guest_who_closes_the_window_may_come_back() -> void:
	await _to_island(2)
	papo.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	assert_eq(_perfil().runs, 1, "irse-tambien-cuenta: and they are paid by now")


func test_a_dead_guest_leaves_with_what_they_won() -> void:
	await _to_island(2)
	await _papo_dies()
	papo.hud.pause_menu.open()
	papo.hud.pause_menu.ask_abandon()
	assert_eq((papo.hud.pause_menu.view as ConfirmBox).line.text, PauseMenu.ABANDON_LINE_DEAD)
	papo._abandon()
	assert_eq(papo.flow, GameShell.Flow.SUMMARY)
	assert_eq((papo.screen as SummaryScreen).note.text, SummaryScreen.LEFT_NOTE)
	assert_eq(_tips_read().size(), 1, "the tip he is reading")
	assert_eq(_perfil().runs, 1)
	assert_ne(_perfil().run_log[0]["end"], RecuerdosKeeper.CUT_CAUSE, "their own end")


# la-misma-piedra: the tips his profile holds as read.
func _tips_read() -> Array[String]:
	var found: Array[String] = []
	found.assign(Array(_perfil().read_lines).filter(func(id: String) -> bool: return id.begins_with("tip_")))
	return found


# A summary nobody saw taught nothing: gone straight back in, the end of the run says the first tip.
func test_a_dead_guest_who_goes_back_in_reads_the_first_tip() -> void:
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	await _to_island(2)
	await _papo_dies()
	await _lose_the_host()
	assert_eq(_perfil().runs, 1)
	assert_eq(_tips_read(), [])
	await _try_the_way_back()
	shells.go_on_group()
	await _back_in()
	assert_true(await shells.end_run())
	assert_eq(_tips_read(), [String(DeathLines.tips_of(DeathCause.THIRST, GameState.content)[0].id)])
