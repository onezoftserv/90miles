extends GutTest
## la-travesia tasks 1.6 and 2.5, coop-hands 7.2, libreta-page: the journey row, the raft chip and the
## libreta over the network. Real shells for a host and clients over ENet on localhost
## (ShellHarness): both peers read the same mile, pips and raft chip ashore, after travel and
## mid-crossing; a player who joins a run under way gets the same rows, the raft chip and their own
## promise card with no stale page; each peer's Libreta page reads its own libreta and the same
## route while the run goes on. The 1-player cases are in test_journey_row.gd, test_raft_chip.gd,
## test_libreta_run.gd and test_libreta_page.gd.

const COAST: StringName = &"coast_cay"
const NIGHT_S: float = 450.0
const SYNC_S: float = 6.0

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NIGHT_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


# Yuni hosting and Papo, both in the run. [] on a timeout.
func _pair_in_run() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	return [host, papo]


func _on_island(shell: GameShell, index: int) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == index


# What a peer's HUD says of the journey and the raft, for comparing two peers.
func _reads(shell: GameShell) -> Dictionary:
	shell.hud.refresh()
	var chip: RaftChip = shell.hud.raft_chip
	return {
		"miles": shell.hud.journey_row.words() if not shell.hud.journey_row.announcing() else "Milla %d de %d" % [shell.hud.journey_row.mile(), Journey.total_miles()],
		"stops": shell.hud.journey_row.stops(),
		"at_sea": shell.hud.journey_row.at_sea(),
		"chip_shown": chip.visible,
		"chip": chip.words() if chip.visible else "",
		"pips": chip.pips() if chip.visible else [] as Array[bool],
	}


# The host builds the raft with the materials for two.
func _build_raft(host: GameShell) -> Raft:
	var site := host.session.get_node("RaftSite") as BuildSite
	var builder := host.session.body(1)
	for id: int in host.session.peer_ids():
		host.session.body(id).global_position = site.global_position
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id] + 4
	for tag: int in site.recipe.input_tags:
		site.tags_deposited[tag] = site.recipe.input_tags[tag]
	site.work(1.0)
	assert_not_null(builder)
	return host.session.get_node_or_null("Raft") as Raft


func test_both_peers_read_the_same_mile_pips_and_raft_chip_ashore() -> void:
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	assert_eq(_reads(host)["miles"], "Milla 0 de 90")
	assert_eq(_reads(papo), _reads(host), "island 1, no raft yet")
	assert_false(_reads(papo)["chip_shown"])
	var raft := _build_raft(host)
	assert_not_null(raft, "the raft is built on the host")
	var chip_on_client := func() -> bool: return _reads(papo)["chip_shown"]
	assert_true(await shells.wait(chip_on_client, SYNC_S), "the client's chip shows the raft")
	assert_eq(_reads(host)["chip"], "Balsa %d/%d" % [ceili(raft.integrity), roundi(raft.max_integrity)])
	assert_eq(_reads(papo), _reads(host), "the same chip on both peers")
	# The next island by the keeper alone (no crossing, so nothing is beached): the miles and pips.
	host.travel.travel(COAST)
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 2), SYNC_S), "both on the coast cay")
	assert_eq(_reads(papo), _reads(host))
	assert_eq(_reads(papo)["miles"], "Milla 6 de 90")
	assert_eq(_reads(papo)["stops"], JourneyRow.stop_states(2, false))


# Builds the raft and launches it by night with both aboard, on a quiet 40 s plan on both peers.
# [the host's crossing, the client's], or [] when it did not start.
func _launch(host: GameShell, papo: GameShell) -> Array[Crossing]:
	var none: Array[Crossing] = []
	assert_not_null(_build_raft(host))
	if not await shells.wait(func() -> bool: return papo.session.get_node_or_null("Raft") != null, SYNC_S):
		return none
	WeatherManager.sky.start_at(NIGHT_S)
	await wait_process_frames(2)
	if not host.session.start_route_for(1, &"raft"):
		return none
	var both_at_sea := func() -> bool: return not host.crossings.is_empty() and not papo.crossings.is_empty() and (papo.crossings[0] as Crossing).plan != null
	if not await shells.wait(both_at_sea, SYNC_S):
		return none
	var found: Array[Crossing] = [host.crossings[0] as Crossing, papo.crossings[0] as Crossing]
	for crossing: Crossing in found:
		crossing.plan = CrossingPlan.create(40.0, [])
	return found


func test_both_peers_read_the_same_mile_and_vessel_mid_crossing() -> void:
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var crossings := await _launch(host, papo)
	assert_eq(crossings.size(), 2, "the crossing runs on both peers")
	if crossings.is_empty():
		return
	var on_host: Crossing = crossings[0]
	var on_client: Crossing = crossings[1]
	assert_eq(on_client.peers().size(), 2, "both ride it")
	# The host's clock moved to the middle: the client follows the host's state (within 1 s).
	on_host.elapsed_s = 18.0
	var followed := func() -> bool: return absf(on_client.elapsed_s - on_host.elapsed_s) < 0.5 and on_client.elapsed_s >= 18.0
	assert_true(await shells.wait(followed, SYNC_S), "the client's crossing follows the host's: %.1f and %.1f" % [on_host.elapsed_s, on_client.elapsed_s])
	var here: Dictionary = _reads(host)
	var there: Dictionary = _reads(papo)
	assert_true(here["at_sea"] and there["at_sea"], "both rows are at sea")
	assert_almost_eq(float(papo.hud.journey_row.mile()), float(host.hud.journey_row.mile()), 1.0, "the same mile")
	assert_between(host.hud.journey_row.mile(), 2, 5, "part of the 6 miles to the coast cay")
	assert_almost_eq(papo.hud.journey_progress(), host.hud.journey_progress(), 0.05)
	assert_eq(there["stops"], here["stops"], "the island left is reached on both")
	assert_eq(there["stops"], JourneyRow.stop_states(1, true))
	assert_true(there["chip_shown"], "the client's chip reads the vessel")
	assert_eq(there["chip"], here["chip"], "the same integrity")
	assert_eq(there["pips"], here["pips"])
	assert_same(papo.hud.raft_chip.sea_source, on_client.get_node("Hud"), "from the client's own crossing HUD")
	# Landed: the next island's mile and the worn raft beached there, on both.
	on_host.elapsed_s = 39.5
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 2) and _on_island(host, 2), SYNC_S), "both land on the coast cay")
	var same := func() -> bool: return _reads(papo)["chip_shown"] and not _reads(papo)["at_sea"] and _reads(papo) == _reads(host)
	assert_true(await shells.wait(same, SYNC_S), "host %s, client %s" % [_reads(host), _reads(papo)])
	assert_eq(_reads(papo)["miles"], "Milla 6 de 90")
	var worn := host.session.get_node("Raft") as Raft
	assert_lt(worn.integrity, worn.max_integrity, "the lashings wore on the way")
	assert_eq(_reads(papo)["chip"], "Balsa %d/%d" % [ceili(worn.integrity), roundi(worn.max_integrity)], "the client reads the worn raft")


func test_a_late_joiner_gets_the_rows_the_chip_and_their_own_promise() -> void:
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var crossings := await _launch(host, pair[1])
	assert_eq(crossings.size(), 2, "the crossing runs on both peers")
	if crossings.is_empty():
		return
	crossings[0].elapsed_s = 39.5
	assert_true(await shells.wait(func() -> bool: return _on_island(pair[1], 2) and _on_island(host, 2), SYNC_S), "the party is on the coast cay")
	assert_true(await shells.wait(func() -> bool: return _reads(host)["chip_shown"], SYNC_S), "with its raft beached")
	var host_card: LibretaCard = LibretaKeeper.of(host.session).card
	var host_page: Array = [host_card.header_shown(), host_card.text_shown(), host_card.waiting()]
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return tito.flow == GameShell.Flow.RUN and tito.hud != null and tito.session.body(shells.peer_id(tito)) != null and _on_island(tito, 2)
	assert_true(await shells.wait(joined, SYNC_S), "Tito is in the run on the coast cay")
	shells.silence_input()
	var same := func() -> bool: return _reads(tito)["chip_shown"] and _reads(tito) == _reads(host)
	assert_true(await shells.wait(same, 1.0), "within 1 s: host %s, joiner %s" % [_reads(host), _reads(tito)])
	assert_eq(_reads(tito)["miles"], "Milla 6 de 90")
	assert_true(tito.hud.journey_row.is_visible_in_tree(), "the miles are in view")
	assert_false(tito.hud.journey_row.announcing(), "no act is announced to a player who just came in")
	assert_eq(tito.hud.teammate_rows().size(), 2, "both teammates listed")
	# The libreta: the joiner's own promise, once, and nothing left over from anybody else.
	var keeper := LibretaKeeper.of(tito.session)
	assert_not_null(keeper)
	var slot: int = tito.session.body(shells.peer_id(tito)).look_slot
	assert_eq(keeper.book().slot, slot, "their own slot's libreta")
	assert_true(keeper.card.is_showing(), "the promise card on join")
	assert_eq(keeper.card.text_shown(), keeper.book().promise().text_es)
	assert_eq(keeper.card.header_shown(), "Día 1 · Milla 0")
	_under_the_rows(tito, keeper.card)
	assert_false(tito.hud.paper_over_rows())
	gut.p("joiner's waiting pages: %d, entries: %s" % [keeper.card.waiting(), keeper.book().entries])
	# primera-vez: a joiner on their first runs has only their own how-to-play page behind it.
	assert_eq(keeper.card.waiting(), 1 if keeper.perfil.runs < LibretaKeeper.HOW_TO_PLAY_RUNS else 0, "nothing else queued behind it")
	assert_lte(keeper.book().entries.size(), 1, "at most the line of the island they joined on")
	for entry: Dictionary in keeper.book().entries:
		assert_eq(entry["index"], 2, "no line for an island they never stood on")
	assert_false(tito.hud.sign_note.is_open())
	assert_eq([host_card.header_shown(), host_card.text_shown(), host_card.waiting()], host_page, "the join puts no page on the host's card")


# dicho-a-tiempo: the card ashore is under the rows, or at the foot when `shell`'s player, who may have
# just seen their first gull, was saying something there.
func _under_the_rows(shell: GameShell, card: LibretaCard) -> void:
	if card._low:
		assert_false(card.card_rect().intersects(shell.hud.local_bubble_rect()), "at the foot, clear of what they say")
	else:
		assert_eq(card.card_rect().position.y, LibretaCard.UNDER_ROWS.y, "under the rows")


func test_a_joiner_during_a_crossing_reads_a_sane_hud() -> void:
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var crossings := await _launch(host, pair[1])
	assert_eq(crossings.size(), 2, "the crossing runs on both peers")
	if crossings.is_empty():
		return
	crossings[0].elapsed_s = 10.0
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return tito.flow == GameShell.Flow.RUN and tito.hud != null and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, SYNC_S), "Tito is in the run")
	shells.silence_input()
	await wait_process_frames(30)
	var reads: Dictionary = _reads(tito)
	# el-polizon: nobody is left on the island, so they are aboard: the riders' mile and raft, their promise.
	assert_true(tito.session.has_left(shells.peer_id(tito)), "the joiner is aboard")
	assert_true(reads["at_sea"], "so their row is at sea")
	assert_eq(reads["miles"], _reads(host)["miles"])
	assert_eq(reads["stops"], JourneyRow.stop_states(1, true))
	assert_true(reads["chip_shown"], "the raft under them")
	assert_true(tito.hud.journey_row.is_visible_in_tree())
	var card: LibretaCard = LibretaKeeper.of(tito.session).card
	assert_true(card.is_showing(), "the promise card")
	assert_not_null(tito.hud.viewer_crossing_hud(), "this viewer rides the crossing")
	assert_gt(card.card_rect().position.y, LibretaCard.UNDER_ROWS.y, "at the foot, clear of the crossing's rows")
	assert_true(_reads(host)["at_sea"], "the riders' rows stay at sea")


func test_each_peers_libreta_page_reads_its_own_lines_and_the_same_route() -> void:
	var pair := await _pair_in_run()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	host.travel.travel(COAST)
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 2), SYNC_S))
	var pages: Array[LibretaPage] = []
	for shell: GameShell in pair:
		LibretaKeeper.of(shell.session).card.clear()
		var menu: PauseMenu = shell.hud.pause_menu
		assert_true(menu.open())
		assert_eq(menu.title.text, "Menú", "co-op: nothing pauses")
		menu.open_libreta()
	await wait_process_frames(3)
	assert_false(get_tree().paused, "the game runs under the page")
	for shell: GameShell in pair:
		var page := shell.hud.pause_menu.view as LibretaPage
		assert_not_null(page)
		pages.append(page)
		var keeper := LibretaKeeper.of(shell.session)
		assert_eq(page.texts()[0], keeper.book().promise().text_es, "this peer's own promise")
		assert_eq(page.headers().size(), 1 + keeper.book().entries.size())
		assert_eq(page.where_label.text, "Milla 6 de 90")
	assert_ne(pages[0].texts()[0], pages[1].texts()[0], "two slots, two promises")
	var states: Array = []
	for page: LibretaPage in pages:
		var of_page: Array = []
		for mark: Dictionary in page.stop_marks():
			of_page.append(mark["state"])
		states.append(of_page)
	assert_eq(states[0], states[1], "the same route on both")
	# The party moves on while the client reads: the page follows.
	host.hud.pause_menu.resume()
	host.travel.travel(&"reef_traps")
	assert_true(await shells.wait(func() -> bool: return _on_island(papo, 3), SYNC_S))
	await wait_process_frames(3)
	assert_eq(pages[1].where_label.text, "Milla 20 de 90", "the open page follows the run")
	assert_eq(pages[1].headers().size(), 1 + LibretaKeeper.of(papo.session).book().entries.size())
	papo.hud.pause_menu.resume()
