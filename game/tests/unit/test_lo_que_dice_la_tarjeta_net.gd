extends GutTest
## lo-que-dice-la-tarjeta over ENet on localhost (NetHarness): the manchineel's poison is the host's, and a
## client reads it ("Envenenao" with its time) on themself and on a teammate until the host lands the
## noni; a gain had once today leaves the client's own line, and comes back with the next day; and the
## suero cools the downed teammate it is given to. The 1-player cases are in the _solo test.

const M := DataEnums.Meter
const S := DataEnums.Status
const SPAWNS: Array[Vector2] = [Vector2(32.0, 48.0), Vector2(48.0, 48.0), Vector2(64.0, 48.0), Vector2(80.0, 48.0)]
const TIMEOUT_S: float = 5.0
const METERS_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")

var net: NetHarness
var host: CoopSession
var client: CoopSession
var words: HudText


func before_each() -> void:
	net = NetHarness.new(self)
	words = HudText.load_default()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _setup(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()


func _join() -> bool:
	host = net.add_host(_setup)
	client = await net.join(_setup)
	assert_not_null(client)
	if client == null or not await net.settle():
		return false
	net.silence_input()
	return true


func _slot(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# The host puts `id` in the client's bag and the client uses it, through the host.
func _client_uses(id: StringName) -> bool:
	var own := net.own_body(client)
	var on_host := host.body(net.peer_id(client))
	on_host.inventory.add(id, 1)
	if not await wait_until(func() -> bool: return _slot(own, id) >= 0, TIMEOUT_S):
		return false
	client.use_item(_slot(own, id), 0)
	return await wait_until(func() -> bool: return _slot(on_host, id) < 0, TIMEOUT_S)


func test_the_manchineels_poison_and_its_cure_reach_every_screen() -> void:
	if not await _join():
		return
	var own := net.own_body(client)
	var on_host := host.body(net.peer_id(client))
	var hud := METERS_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.bind(own.meters)
	assert_true(await _client_uses(&"manzanillo"), "the client eats the little green apple")
	assert_almost_eq(on_host.meters.drain_boost(M.THIRST), 2.0, 0.001)
	assert_true(await wait_until(func() -> bool: return own.meters.has_status(S.POISON) and own.meters.poison_span_s > 59.0, TIMEOUT_S), "their own screen has it")
	hud.step(0.1)
	assert_true(hud.status_row(&"poisoned").visible, "Envenenao")
	assert_eq(own.meters.drain_boost(M.THIRST), 1.0, "what it does stays the host's")
	# A teammate's poison is read on the client too.
	host.body(CoopSession.HOST_ID).meters.add_over_time(M.HEALTH, -20.0, 60.0, DeathCause.POISON)
	var mate := client.body(CoopSession.HOST_ID)
	assert_true(await wait_until(func() -> bool: return mate.meters.has_status(S.POISON), TIMEOUT_S), "and so does the teammate's copy")
	assert_true(await _client_uses(&"noni"), "the client eats the noni")
	assert_eq(on_host.meters.drain_boost(M.THIRST), 1.0, "the thirst went with the poison")
	assert_eq(on_host.meters.health_owed, 0.0)
	assert_true(await wait_until(func() -> bool: return not own.meters.has_status(S.POISON) and own.meters.health_owed == 0.0, TIMEOUT_S), "cured on their screen")
	hud.step(0.1)
	assert_false(hud.status_row(&"poisoned").visible)
	assert_true(host.body(CoopSession.HOST_ID).meters.has_status(S.POISON), "one noni cures whoever eats it")


func test_a_clients_line_promises_only_what_the_host_will_still_give() -> void:
	if not await _join():
		return
	var own := net.own_body(client)
	var on_host := host.body(net.peer_id(client))
	var milordo := GameState.content.get_entry(&"items", &"milordo") as ItemData
	var line := func() -> String: return EffectLine.text(milordo.uses[0], own, null, words, "es")
	on_host.meters.thirst = 30.0
	on_host.meters.morale = 40.0
	assert_true(await wait_until(func() -> bool: return own.meters.thirst < 31.0 and own.meters.morale < 41.0, TIMEOUT_S))
	assert_string_contains(line.call(), "Ánimo +3")
	assert_true(await _client_uses(&"milordo"))
	assert_true(await wait_until(func() -> bool: return not String(line.call()).contains("Ánimo"), TIMEOUT_S), "had today: %s" % line.call())
	assert_string_contains(line.call(), "Sed +20")
	assert_string_contains(EffectLine.text(milordo.uses[0], client.body(CoopSession.HOST_ID), null, words, "es"), "Ánimo", "the host's player has not had theirs")
	WeatherManager.sky.clock.day += 1
	assert_string_contains(line.call(), "Ánimo +3", "a new day")


func test_the_suero_cools_the_teammate_it_stands_up() -> void:
	if not await _join():
		return
	var giver := host.body(CoopSession.HOST_ID)
	var down := host.body(net.peer_id(client))
	down.meters.heat = 80.0
	down.meters.thirst = 20.0
	down.meters.harm(200.0, DeathCause.OTHER)
	assert_true(down.meters.downed)
	giver.global_position = down.global_position + Vector2(8.0, 0.0)
	giver.inventory.add(&"suero_casero", 1)
	assert_true(host.use_for(CoopSession.HOST_ID, _slot(giver, &"suero_casero"), 1, net.peer_id(client)), "given to the teammate on the ground")
	assert_false(down.meters.downed)
	assert_almost_eq(down.meters.heat, 70.0, 1.0, "it says it cools you down")
	var own := net.own_body(client)
	assert_true(await wait_until(func() -> bool: return not own.meters.downed and own.meters.heat < 71.0, TIMEOUT_S), "and the client sees it")


func test_the_chargers_songs_are_no_waste_while_a_friend_beside_needs_them() -> void:
	if not await _join():
		return
	var player := host.body(CoopSession.HOST_ID)
	var mate := host.body(net.peer_id(client))
	player.global_position = mate.global_position + Vector2(16.0, 0.0)
	var charger := GameState.content.get_entry(&"items", &"cargador_solar") as ItemData
	player.meters.morale = 100.0
	mate.meters.morale = 40.0
	assert_false(UseOutcome.changes_nothing(charger.uses[0], player, null), "in great spirits, but the friend is not")
	for effect: EffectData in charger.uses[0].effects:
		EffectApplier.apply(effect, player, null)
	assert_eq(mate.meters.morale, 46.0)
	mate.meters.morale = 40.0
	assert_true(UseOutcome.changes_nothing(charger.uses[0], player, null), "one is full and the other has had today's")
	assert_eq(InventoryStrip.wasted_line(charger.uses[0], player, null, "", words, "es"), words.wasted_meter(M.MORALE, "es"), "full, and theirs is still to be had")
	# On the client's own screen as on the host's: each reads their own reason.
	var own := net.own_body(client)
	assert_true(await wait_until(func() -> bool: return own.meters.gains_taken.size() > 0 and own.meters.morale < 41.0, TIMEOUT_S))
	assert_true(UseOutcome.changes_nothing(charger.uses[0], own, null))
	assert_eq(InventoryStrip.wasted_line(charger.uses[0], own, null, "", words, "en"), words.refusal(&"wasted_today", "en"))
