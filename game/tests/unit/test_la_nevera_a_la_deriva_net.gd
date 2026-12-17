extends GutTest
## la-nevera-a-la-deriva over the network (coop-networking "The floating cooler on every peer";
## island-generation "The floating cooler"): real shells for a host and clients over ENet on localhost
## (ShellHarness), on a line of the sandbar, the rocky key and a reef, the rocky key drawn as its bird
## colony and the floating cooler's set piece pinned to stand. The cooler's keeper stands at the same
## path on both peers, on the same cell, read from the island with nothing sent. Papo's grab, held at
## the host's cooler, gives Papo the closed cooler: it reaches his own bag, the run flag reaches him and
## the cooler leaves the water on both peers. With his strip full, the host refuses him and only Papo
## reads why. Tito, joining once the host has taken it, finds it gone and reads no line. The 1-player
## cases are in test_la_nevera_a_la_deriva_solo.gd.

const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const DERIVA_SOLO: GDScript = preload("res://tests/unit/test_la_nevera_a_la_deriva_solo.gd")
const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const CHAIN: StringName = &"rock_colony"
const PIECE: StringName = &"floating_cooler"
const FLAG: StringName = &"set_piece:floating_cooler:agarrar"
const COOLER: StringName = &"nevera_cerrada"
const TILE: float = 16.0

var shells: ShellHarness
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())
	ChainVariants.pin(CHAIN, &"")
	SetPieceSites.pin(PIECE, true)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _keeper(shell: GameShell) -> NeveraDeriva:
	return NeveraDeriva.of(shell.session) if is_instance_valid(shell.session) else null


func _on_the_rock(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and DERIVA_SOLO._on_island_now(shell, CHAIN, 2)


# Yuni hosting and Papo, both on the rocky key without creatures, the cooler's keeper standing on both.
# [] on a timeout.
func _pair_on_the_rock() -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_rock(host) and _on_the_rock(papo) and _keeper(host) != null and _keeper(papo) != null and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the rocky key, the cooler's keeper on both")
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


# `body` (the host's copy of a player) swimming half a tile east of `keeper`'s cooler, rested.
static func _swim_beside(body: PlayerBody, keeper: NeveraDeriva) -> void:
	body.meters.set_value(DataEnums.Meter.ENERGY, 100.0)
	body.global_position = keeper.spot() + Vector2(TILE * 0.5, 0.0)
	body.movement_state = MovementStep.Move.SWIM


func test_a_client_grabs_the_cooler_and_it_is_gone_on_both_peers() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	assert_eq(papo.session.get_path_to(papos), host.session.get_path_to(hosts), "at the same path in both sessions")
	assert_eq(papos.cell, hosts.cell, "on the same cell, with nothing sent")
	assert_eq(hosts.sent_count, 0)
	var mine := papo.session.body(papo_peer)
	var papo_on_host := host.session.body(papo_peer)
	# Papo's hold completes at the host's cooler, by his body there.
	_swim_beside(papo_on_host, hosts)
	assert_true(hosts.can_grab(papo_on_host), "the host lets him grab it")
	hosts.point.use(papo_on_host)
	assert_eq(hosts.grabs, 1, "the host hands it over")
	assert_eq(papo_on_host.inventory.count_id(COOLER), 1, "into Papo's bag on the host")
	assert_true(host.session.run_record.has_flag(FLAG), "the run flag on the host")
	assert_false(hosts.afloat, "gone from the host's water")
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(COOLER) == 1, SYNC_S), "the closed cooler in his own bag")
	var at: int = -1
	for i: int in mine.inventory.slots.size():
		if mine.inventory.slots[i].item_id == COOLER:
			at = i
	if at >= 0:
		assert_eq(mine.inventory.slots[at].bundle.size(), 4, "with what it holds")
	assert_true(await shells.wait(func() -> bool: return papo.session.run_record.has_flag(FLAG), SYNC_S), "the flag reaches Papo")
	assert_true(await shells.wait(func() -> bool: return not papos.afloat, SYNC_S), "gone from Papo's water")
	assert_false(papos.view.visible, "not drawn on his screen")
	assert_false(papos.point.enabled, "nor offered there")
	assert_false(papos.said.has(NeveraDeriva.REFUSED), "nothing refused")
	hosts.point.use(host.session.body(CoopSession.HOST_ID))
	assert_eq(hosts.grabs, 1, "nothing more to take")


func test_a_refusal_is_read_by_the_client_who_held() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var papo_peer: int = shells.peer_id(papo)
	var hosts := _keeper(host)
	var papos := _keeper(papo)
	var papo_on_host := host.session.body(papo_peer)
	for slot: InventorySlot in papo_on_host.inventory.slots:
		if slot.is_empty():
			slot.item_id = &"cloth"
			slot.count = 1
	_swim_beside(papo_on_host, hosts)
	# Swimming out, he comes within sight of it first, on his own screen.
	assert_true(await shells.wait(func() -> bool: return papos.said.has(NeveraDeriva.SEEN_LINE), SYNC_S), "Papo reads the first-sight line on the way")
	assert_false(hosts.said.has(NeveraDeriva.SEEN_LINE), "Yuni, on the beach far off, does not")
	_swim_beside(papo_on_host, hosts)
	hosts.point.use(papo_on_host)
	assert_eq(hosts.refusals, 1, "no room in his strip")
	assert_eq(hosts.sent_count, 1, "the host tells Papo")
	assert_true(hosts.afloat, "it keeps floating")
	var refusal: String = "No tienes dónde cargar la nevera."
	assert_true(await shells.wait(func() -> bool: return papos.said.has(NeveraDeriva.REFUSED), SYNC_S), "Papo hears why")
	assert_true(await shells.wait(func() -> bool: return papo.hud.note_label.shown_text() == refusal, SYNC_S), "on his own screen")
	assert_false(hosts.said.has(NeveraDeriva.REFUSED), "the host's player reads nothing")
	assert_ne(host.hud.note_label.shown_text(), refusal)
	assert_true(papos.afloat, "still floating on his screen")
	assert_false(host.session.run_record.has_flag(FLAG), "no flag")


func test_a_joiner_after_the_grab_finds_it_gone_and_reads_no_line() -> void:
	var pair := await _pair_on_the_rock()
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var hosts := _keeper(host)
	var yuni := host.session.body(CoopSession.HOST_ID)
	_swim_beside(yuni, hosts)
	hosts.point.use(yuni)
	assert_eq(hosts.grabs, 1, "Yuni took it")
	assert_true(host.session.run_record.has_flag(FLAG))
	var tito := shells.add_client("Tito")
	var joined := func() -> bool: return _on_the_rock(tito) and tito.session.body(shells.peer_id(tito)) != null and tito.session.run_record.has_flag(FLAG)
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the rocky key with the run's flags")
	if not joined.call():
		return
	var gone := func() -> bool:
		var titos := _keeper(tito)
		return titos == null or not titos.afloat
	assert_true(await shells.wait(gone, SYNC_S), "no cooler floats for him")
	var titos := _keeper(tito)
	if titos != null:
		assert_true(titos.said.is_empty(), "and he reads no line for it")
		assert_false(titos.view.visible)
	assert_ne(tito.hud.note_label.shown_text(), words.line(NeveraDeriva.SEEN_LINE, "es"), "no first-sight line")
