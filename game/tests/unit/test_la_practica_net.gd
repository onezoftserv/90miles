extends GutTest
## la-practica with a host and clients over ENet on localhost (real shells, ShellHarness): the host
## alone holds the XP, every peer hears every player's levels, the owner's notice row tells a level
## gained, a client cannot grant itself XP, a revive is Medicina practice for the reviver, and a
## player who joins a run under way hears the levels already earned. The 1-player cases are in
## test_la_practica.gd.

const S := DataEnums.Skill
const BENCH: NodePath = ^"HutWorkbench"

var shells: ShellHarness
var tuning: PracticaTuning = PracticaTuning.standard()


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


# `count` bench crafts of a throwaway recipe by `worker`, on the host.
func _crafts(worker: PlayerBody, bench: Workbench, count: int) -> void:
	var recipe := RecipeData.new()
	recipe.id = &"test_practica_net_work"
	recipe.time_s = 2.0
	worker.crafter.register(recipe)
	worker.global_position = bench.global_position + Vector2(0.0, 10.0)
	for i: int in count:
		assert_true(worker.crafter.start(recipe, bench), "the craft starts")
		worker.crafter.advance(recipe.time_s + 0.1)


func test_the_host_holds_the_xp_and_every_peer_hears_the_levels() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"mecanico"
	papo.settings.background_id = &"medico"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var yuni: PlayerBody = host.session.body(1)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	var papo_own: Practica = Practica.of(papo.session.body(papo_id))
	var yuni_on_papo: Practica = Practica.of(papo.session.body(1))
	assert_true(await shells.wait(func() -> bool: return papo_own.level(S.MEDICINE) == 1), "the client hears its own starting level")
	assert_true(await shells.wait(func() -> bool: return yuni_on_papo.level(S.BUILDING) == 1), "and the host player's")
	assert_true(papo_own.is_own(S.MEDICINE), "with the cap it counts to")
	assert_eq(papo.hud.notice.shown_text(), "", "a starting level is no news")
	# The host's player works: the client's copy of it follows.
	var bench := host.session.get_node(BENCH) as Workbench
	var to_two: int = ceili(float(tuning.xp_for(2) - tuning.xp_for(1)) / tuning.event_xp[PracticaTuning.CRAFT])
	_crafts(yuni, bench, to_two)
	assert_eq(Practica.of(yuni).level(S.BUILDING), 2)
	assert_eq(host.hud.notice.shown_text(), "Le vas cogiendo la vuelta: Construcción 2. Trabajas un 14% más rápido.", "the host's own notice row")
	assert_true(await shells.wait(func() -> bool: return yuni_on_papo.level(S.BUILDING) == 2), "the client hears the host player's level")
	assert_eq(papo.hud.notice.shown_text(), "", "but reads no line for somebody else's level")
	# The client's player works on the host: the client hears its own level and reads the line.
	var to_one: int = ceili(float(tuning.xp_for(1)) / tuning.event_xp[PracticaTuning.CRAFT])
	_crafts(papo_on_host, bench, to_one)
	assert_eq(Practica.of(papo_on_host).level(S.BUILDING), 1)
	assert_true(await shells.wait(func() -> bool: return papo_own.level(S.BUILDING) == 1), "the client hears its own level")
	assert_eq(papo_own.xp(S.BUILDING), Practica.of(papo_on_host).xp(S.BUILDING), "the same XP on both")
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.shown_text() == "Le vas cogiendo la vuelta: Construcción 1. Trabajas un 7% más rápido."), "and its notice row says so")
	assert_eq(host.hud.notice.shown_text(), "Le vas cogiendo la vuelta: Construcción 2. Trabajas un 14% más rápido.", "the host reads no line for the client's level")
	assert_true(papo.hud.pause_menu.open())
	assert_eq(papo.hud.pause_menu.practica_row.text, "Pes 0 · Con 1 · Med 1 · Nav 0", "the client's run menu lists its own levels")
	papo.hud.pause_menu.resume()


func test_a_client_cannot_grant_itself_xp() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"mecanico"
	papo.settings.background_id = &"pescador"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var on_host: Practica = Practica.of(host.session.body(papo_id))
	var own_body: PlayerBody = papo.session.body(papo_id)
	var own: Practica = Practica.of(own_body)
	assert_true(await shells.wait(func() -> bool: return own.level(S.FISHING) == 1), "the client knows its levels")
	var before: PackedInt32Array = on_host.to_net()
	assert_eq(own.practise(S.FISHING, PracticaTuning.LINE_CATCH), 0, "a client's copy takes no practice")
	assert_eq(own.practise(S.BUILDING, PracticaTuning.VESSEL_BUILT), 0)
	Practica.award(own_body, S.MEDICINE, PracticaTuning.REVIVE)
	own.seed_own()
	# The client's own Crafter reporting finished work changes nothing either.
	var recipe := RecipeData.new()
	recipe.id = &"test_practica_net_forged"
	own_body.crafter.crafted.emit(recipe)
	await wait_process_frames(10)
	assert_eq(own.to_net(), before, "nothing changed on the client")
	assert_eq(on_host.to_net(), before, "and nothing reached the host")
	# There is no message a client can send: the only one is the host's.
	var config: Dictionary = host.session.get_script().get_rpc_config()
	assert_true(config.has(&"receive_practica"))
	assert_eq(config[&"receive_practica"]["rpc_mode"], MultiplayerAPI.RPC_MODE_AUTHORITY, "only the host may send the levels")
	for method: Variant in config:
		if String(method).contains("practica"):
			assert_eq(String(method), "receive_practica", "no other practice message exists")


func test_a_revive_is_practice_for_the_reviver_and_a_late_joiner_hears_the_levels() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"mecanico"
	papo.settings.background_id = &"pescador"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var yuni: PlayerBody = host.session.body(1)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	# Papo goes down; Yuni stands him up with a cup.
	for slot: InventorySlot in yuni.inventory.slots:
		slot.clear()
	yuni.inventory.add(&"rain_cup", 1)
	papo_on_host.global_position = yuni.global_position + Vector2(8.0, 0.0)
	papo_on_host.meters.solo = false
	papo_on_host.meters.add(DataEnums.Meter.HEALTH, -papo_on_host.meters.health)
	assert_true(papo_on_host.meters.downed)
	var use_index: int = UsePlan.first_reviving_use(yuni.inventory.item_for(&"rain_cup"), true)
	assert_true(host.session.use_for(1, 0, use_index, papo_id), "the host's player revives the client's")
	assert_false(papo_on_host.meters.downed)
	var healer: Practica = Practica.of(yuni)
	assert_eq(healer.xp(S.MEDICINE), tuning.event_xp[PracticaTuning.REVIVE])
	assert_eq(healer.level(S.MEDICINE), 1, "one revive is Medicina 1")
	assert_eq(Practica.of(papo_on_host).xp(S.MEDICINE), 0, "nothing for the one stood up")
	# A third player joins the run under way and hears what both have.
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return tito.flow == GameShell.Flow.RUN and tito.hud != null and tito.session.body(shells.peer_id(tito)) != null \
			and tito.session.body(1) != null and tito.session.body(papo_id) != null
	assert_true(await shells.wait(joined, 10.0), "Tito is in the run")
	var seen := func() -> bool:
		var of_yuni: Practica = Practica.of(tito.session.body(1))
		var of_papo: Practica = Practica.of(tito.session.body(papo_id))
		return of_yuni != null and of_papo != null and of_yuni.to_net() == healer.to_net() and of_papo.to_net() == Practica.of(papo_on_host).to_net()
	assert_true(await shells.wait(seen, 5.0), "the joiner holds the host's levels of both players")
	assert_eq(Practica.of(tito.session.body(1)).level(S.MEDICINE), 1)
	assert_eq(Practica.of(tito.session.body(1)).level(S.BUILDING), 1)
	assert_eq(Practica.of(tito.session.body(papo_id)).level(S.FISHING), 1)
	assert_eq(tito.hud.notice.shown_text(), "", "old levels are no news to a joiner")
