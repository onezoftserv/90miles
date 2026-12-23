extends GutTest
## a-la-pelota over ENet on localhost, a host and a guest: a pitch, a catch, a hit, an out and a ball on the sand are each
## heard once by both, whoever pitches; the launch that brings a friend back and the one that brings everybody; and a
## guest's deal, which the host decides. The gain itself reaches the guest a moment apart from the word of it, and is
## not told twice. Sound only.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const GUARDS: GuardSoundTuning = preload("res://resources/guard_sounds.tres")
const R := AlBate.Result
const SPAWNS: Array[Vector2] = [Vector2(200.0, 200.0), Vector2(280.0, 200.0), Vector2(240.0, 200.0), Vector2(260.0, 200.0)]
const TIMEOUT_S: float = 6.0
const HOST: int = CoopSession.HOST_ID
const COCO: StringName = &"coco"
const RAMON: StringName = &"ramon"
const REEF: StringName = &"reef_traps"
const COAST: StringName = &"coast_cay"


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var ids: Array[StringName] = []

	func play_sfx(id: StringName, _db: float = 0.0) -> void:
		ids.append(id)

	func play_ui(id: StringName, _pitch: float = 1.0) -> void:
		ids.append(id)

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		ids.append(id)

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func loop_pan(_id: StringName) -> float:
		return 0.0

	func stop_loops() -> void:
		pass

	# Those of `wanted`, in the order they came.
	func of(wanted: Array[StringName]) -> Array[StringName]:
		return ids.filter(func(id: StringName) -> bool: return wanted.has(id))


var net: NetHarness = null
var shells: ShellHarness = null
var listeners: Array[Node] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	listeners.clear()


func after_each() -> void:
	for node: Node in listeners:
		if is_instance_valid(node):
			node.free()
	if net != null:
		net.teardown()
		net = null
	if shells != null:
		shells.teardown()
		shells = null
	WeatherManager.stop()
	NetManager.leave()


func _soon(what: Callable, why: String) -> bool:
	var ok: bool = await wait_until(what, TIMEOUT_S)
	assert_true(ok, why)
	return ok


func _on_sand(session: CoopSession) -> void:
	session.spawn_points = SPAWNS.duplicate()
	var ground := GridTerrain.new()
	ground.default_terrain = DataEnums.Terrain.BEACH
	session.terrain = ground


func _on_island(session: CoopSession) -> void:
	var island := ISLAND_SCENE.instantiate() as SandbarIsland
	island.with_creatures = false
	session.get_parent().add_child(island)
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(false)
	island.furnish(session)
	var travel := IslandTravel.new()
	travel.name = "Travel"
	session.add_child(travel)
	travel.setup(session, island)


func _travel(session: CoopSession) -> IslandTravel:
	return session.get_node("Travel") as IslandTravel


# The host's session and the guest's.
func _pair(setup: Callable) -> Array[CoopSession]:
	net = NetHarness.new(self)
	var host := net.add_host(setup)
	var guest := await net.join(setup)
	assert_not_null(guest)
	assert_true(await net.settle())
	net.silence_input()
	return [host, guest] as Array[CoopSession]


# `reader` listens in `session` for its own peer, in the engine's own frames.
func _listen(reader: Node, session: CoopSession) -> Ear:
	var ear := Ear.new()
	add_child(ear)
	listeners.append(ear)
	if reader is RunSounds:
		(reader as RunSounds).audio = ear
	else:
		(reader.get(&"out") as CueOut).audio = ear
	add_child(reader)
	listeners.push_front(reader)
	reader.call(&"bind", session, session.multiplayer.get_unique_id())
	return ear


# A stick in `peer`'s hand on both screens, and `count` coconuts with the other.
func _at_bat(pair: Array[CoopSession], peer: int, pitcher: int, count: int) -> void:
	var host := pair[0]
	host.body(peer).inventory.add(&"driftwood", 1)
	host.body(pitcher).inventory.add(COCO, count)
	await _soon(func() -> bool: return pair.all(func(session: CoopSession) -> bool: return session.body(peer).inventory.count_id(&"driftwood") == 1), "the stick")
	for session: CoopSession in pair:
		if session.multiplayer.get_unique_id() == peer:
			session.body(peer).held_slot = 0
			session.hold_slot(0)
	await _soon(func() -> bool: return pair.all(func(session: CoopSession) -> bool: return AlBate.of(session).would_pitch(COCO, session.body(peer))), "in hand on both screens")


# --- a game of ball ---------------------------------------------------------------------------------

func test_a_pitch_let_by_is_heard_once_by_both_whoever_throws_it() -> void:
	for guest_bats: bool in [true, false]:
		var pair: Array[CoopSession] = await _pair(_on_sand)
		var host := pair[0]
		var id: int = net.peer_id(pair[1])
		var batter: int = id if guest_bats else HOST
		var pitcher: int = HOST if guest_bats else id
		await _at_bat(pair, batter, pitcher, 2)
		var ears: Array[Ear] = [_listen(CompanySounds.new(), host), _listen(CompanySounds.new(), pair[1])]
		var bag := _listen(RunSounds.new(), pair[1] if guest_bats else host)
		await wait_seconds(RunSounds.CLIENT_SETTLE_S + 0.3)
		assert_eq(host.toss_for(pitcher, 0, batter), HandOver.Reason.OK)
		await _soon(func() -> bool: return ears.all(func(ear: Ear) -> bool: return ear.ids.has(COMPANY.caught_id)), "both hear it caught")
		await wait_seconds(1.0)
		for ear: Ear in ears:
			assert_eq(ear.ids, [COMPANY.throw_id, COMPANY.caught_id] as Array[StringName], "guest bats: %s" % guest_bats)
		assert_eq(bag.ids.count(&"pickup"), 0, "the batter's own bag says nothing more")
		after_each()
		before_each()


func test_a_strike_a_hit_and_an_out_are_heard_once_by_both() -> void:
	var pair: Array[CoopSession] = await _pair(_on_sand)
	var host := pair[0]
	var id: int = net.peer_id(pair[1])
	await _at_bat(pair, id, HOST, 3)
	var ears: Array[Ear] = [_listen(CompanySounds.new(), host), _listen(CompanySounds.new(), pair[1])]
	var bag := _listen(RunSounds.new(), host)
	await wait_seconds(RunSounds.CLIENT_SETTLE_S + 0.3)
	var bate := AlBate.of(host)
	var results: Array[AlBate.Result] = []
	bate.settled.connect(func(_batter: int, result: AlBate.Result) -> void: results.append(result))
	# Too soon: the strike is on the sand behind them.
	host.toss_for(HOST, 0, id)
	host.attack_for(id)
	await _soon(func() -> bool: return results.size() == 1, "settled")
	assert_eq(results, [R.STRIKE] as Array[AlBate.Result])
	await wait_seconds(1.5)
	for ear: Ear in ears:
		assert_eq(ear.ids, [COMPANY.throw_id, COMPANY.ball_falls_id] as Array[StringName])
		ear.ids.clear()
	# On time, and nobody under it.
	var game: Array[StringName] = [COMPANY.throw_id, COMPANY.caught_id, COMPANY.hit_id, COMPANY.foul_id, COMPANY.homer_id, COMPANY.ball_falls_id, COMPANY.ball_out_id, COMPANY.struck_out_id]
	var spots: Array[Vector2] = []
	bate.batted.connect(func(_batter: int, _item: StringName, spot: Vector2, _fly_s: float, _result: AlBate.Result) -> void: spots.append(spot))
	for nth: int in 2:
		host.toss_for(HOST, 0, id)
		await _soon(func() -> bool: return bate._balls[0].age_s >= bate.tuning.pitch_s + bate.lag_s(id), "it is there")
		host.attack_for(id)
		await _soon(func() -> bool: return spots.size() == nth + 1, "batted")
		assert_has([R.HIT, R.HOMER], results[-1], "about on time")
		if nth == 1:
			# The pitcher runs under it.
			host.body(HOST).position = spots[nth]
		await wait_seconds(3.0)
		var bat: StringName = COMPANY.homer_id if results[-1] == R.HOMER else COMPANY.hit_id
		var end: StringName = COMPANY.ball_falls_id if nth == 0 else COMPANY.ball_out_id
		for ear: Ear in ears:
			assert_eq(ear.of(game), [COMPANY.throw_id, bat, end] as Array[StringName], "ball %d" % nth)
			ear.ids.clear()
	assert_eq(host.body(HOST).inventory.count_id(COCO), 1, "in the pitcher's hands")
	assert_eq(bag.ids.count(&"pickup"), 0, "and told once")


# --- the launch with no gas --------------------------------------------------------------------------

func test_a_friend_set_ashore_is_one_launch_on_both_screens() -> void:
	var pair: Array[CoopSession] = await _pair(_on_island)
	var host := pair[0]
	var guest := pair[1]
	var id: int = net.peer_id(guest)
	var station := SinGasolina.of(host)
	station.tuning = station.tuning.duplicate() as SinGasolinaTuning
	station.tuning.wait_s = 0.6
	var landing: Vector2 = IslandLayout.cell_center(_travel(host).island.built.landing_cells()[0])
	host.body(HOST).position = landing
	host.body(id).position = landing + Vector2(24.0, 0.0)
	host.body(id).meters.thirst = 5.0
	var ears: Array[Ear] = [_listen(GuardSounds.new(), host), _listen(GuardSounds.new(), guest)]
	var bag := _listen(RunSounds.new(), guest)
	await wait_seconds(maxf(GUARDS.settle_s, RunSounds.CLIENT_SETTLE_S) + 0.3)
	var captive := host.body(id)
	CaptureRules.capture(captive, host.body(HOST), (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	await _soon(func() -> bool: return guest.body(id).captive, "led to the dinghy on both screens")
	captive.seat_captive(landing)
	CaptureScene.of(host).on_rowed_out([captive] as Array[PlayerBody], landing)
	await _soon(func() -> bool: return guest.body(id).taken, "rowed away")
	await _soon(func() -> bool: return ears[1].ids.has(GUARDS.launch_id), "the launch")
	await _soon(func() -> bool: return ears[1].ids.has(GUARDS.jabita_id), "and their jabita")
	await wait_seconds(0.5)
	var ours: Array[StringName] = [GUARDS.grab_id, GUARDS.free_id, GUARDS.launch_id, GUARDS.jabita_id]
	assert_eq(ears[0].of(ours), [GUARDS.grab_id, GUARDS.launch_id] as Array[StringName], "the friend on the beach")
	assert_eq(ears[1].of(ours), [GUARDS.grab_id, GUARDS.launch_id, GUARDS.jabita_id] as Array[StringName], "the one who comes back")
	assert_eq(bag.ids.count(&"pickup"), 0, "the food is not told again by the bag")


func test_whoever_comes_back_hears_the_launch_and_no_drink_over_it() -> void:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 21)
	var guest := await shells.join_lobby("Papo")
	assert_not_null(guest)
	if guest == null or not await shells.begin_run():
		return
	shells.silence_input()
	var id: int = shells.peer_id(guest)
	var body := host.session.body(id)
	var station := SinGasolina.of(host.session)
	station.tuning = station.tuning.duplicate() as SinGasolinaTuning
	station.tuning.wait_s = 1.5
	body.meters.thirst = 25.0
	body.meters.hunger = 25.0
	var ear := Ear.new()
	add_child(ear)
	listeners.append(ear)
	(guest.hud.find_children("*", "RunSounds", true, false)[0] as RunSounds).audio = ear
	(guest.hud.find_children("*", "GuardSounds", true, false)[0] as GuardSounds).out.audio = ear
	await wait_seconds(maxf(GUARDS.settle_s, RunSounds.CLIENT_SETTLE_S) + 0.3)
	CaptureRules.capture(body, body, (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	var own := guest.session.body(id)
	assert_true(await shells.wait(func() -> bool: return own.captive), "caught on both screens")
	CaptureScene.of(host.session).on_rowed_out([body] as Array[PlayerBody], body.position)
	# Away, their screen shows the friend's meters, and still does as the word comes that they are ashore.
	assert_true(await shells.wait(func() -> bool: return guest.hud.meters.shown() == guest.session.body(HOST).meters), "Papo watches Yuni")
	guest.hud.meters.hurt_cued.connect(func(cue: StringName) -> void: ear.ids.append(cue))
	assert_true(await shells.wait(func() -> bool: return ear.ids.has(GUARDS.launch_id)), "the launch")
	assert_true(await shells.wait(func() -> bool: return own.meters.thirst > 60.0), "they have drunk")
	assert_true(await shells.wait(func() -> bool: return ear.ids.has(GUARDS.jabita_id)), "the bag of food")
	await wait_seconds(0.3)
	assert_eq(guest.hud.meters.shown(), own.meters, "their own meters again")
	var ours: Array[StringName] = [GUARDS.free_id, GUARDS.launch_id, GUARDS.jabita_id, &"pickup", &"use_done", &"morale_up"]
	assert_eq(ear.of(ours), [GUARDS.launch_id, GUARDS.jabita_id] as Array[StringName], "what the station gave them is told once")


func test_the_whole_party_sent_back_hears_one_launch_each() -> void:
	var pair: Array[CoopSession] = await _pair(_on_island)
	var host := pair[0]
	var guest := pair[1]
	var ears: Array[Ear] = [_listen(GuardSounds.new(), host), _listen(GuardSounds.new(), guest)]
	var bags: Array[Ear] = [_listen(RunSounds.new(), host), _listen(RunSounds.new(), guest)]
	await wait_seconds(maxf(GUARDS.settle_s, RunSounds.CLIENT_SETTLE_S) + 0.3)
	var keeper := CaptureScene.of(host)
	for peer: int in host.peer_ids():
		CaptureRules.capture(host.body(peer), host.body(peer), (GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData).patrol)
	keeper.on_captured(host.body(HOST), null)
	await _soon(func() -> bool: return keeper.playing, "the scene")
	await _soon(func() -> bool: return ears[1].ids.has(GUARDS.grab_id), "the guest hears them caught")
	while keeper.playing:
		keeper.skip()
		await wait_process_frames(1)
	await _soon(func() -> bool: return ears.all(func(ear: Ear) -> bool: return ear.ids.has(GUARDS.jabita_id)), "back on the beach")
	await wait_seconds(0.5)
	for ear: Ear in ears:
		assert_eq(ear.ids.count(GUARDS.launch_id), 1)
		assert_eq(ear.ids.count(GUARDS.jabita_id), 1)
		assert_eq(ear.ids.count(GUARDS.free_id), 0, "nobody broke them free")
	for ear: Ear in bags:
		assert_eq(ear.ids.count(&"pickup"), 0)


# --- a deal ------------------------------------------------------------------------------------------

func test_a_guests_deal_is_one_sound_on_their_side_and_none_on_the_hosts() -> void:
	shells = ShellHarness.new(self)
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var guest := await shells.join_lobby("Papo")
	assert_not_null(guest)
	if guest == null or not await shells.begin_run():
		return
	host.island.with_creatures = false
	while host.travel.history.current_index() < 3:
		var next: int = host.travel.history.current_index() + 1
		host.travel.travel(COAST if next == 2 else REEF)
		if not await shells.wait(func() -> bool: return guest.travel != null and guest.travel.history.current_index() == next):
			fail_test("both on island %d" % next)
			return
	var id: int = shells.peer_id(guest)
	var keeper := NpcKeeper.of(guest.session)
	assert_true(await shells.wait(func() -> bool: return keeper.body_of(RAMON) != null), "the guest sees him")
	var theirs := host.session.body(id)
	var ramon := NpcKeeper.of(host.session).body_of(RAMON)
	theirs.global_position = ramon.global_position + Vector2(8.0, 0.0)
	# The first slot, which is the one in their hand from the start.
	for slot: InventorySlot in theirs.inventory.slots:
		slot.clear()
	PeopleRig.hold(theirs, COCO, 6)
	ramon.interactable.use(theirs)
	assert_true(await shells.wait(func() -> bool: return keeper.met(RAMON)), "met")
	keeper.panel.close()
	NpcKeeper.of(host.session).trade.advance(1.0)
	var own := guest.session.body(id)
	assert_true(await shells.wait(func() -> bool: return own.inventory.count_id(COCO) == 6), "the coconuts")
	own.held_slot = 0
	guest.session.hold_slot(0)
	var in_hand := func() -> bool: return NpcRole.held_item(theirs) != null and NpcRole.held_item(theirs).id == COCO
	assert_true(await shells.wait(in_hand), "in hand on the host's side too")
	assert_true(keeper.trade.panel.show_for(keeper.talk_of(RAMON).npc, TraderData.of(RAMON), keeper.body_of(RAMON)))
	await wait_seconds(1.0)
	var heard: Array[Array] = [[], []]
	var both: Array[GameShell] = [host, guest]
	for index: int in 2:
		var ear := Ear.new()
		add_child(ear)
		listeners.append(ear)
		heard[index] = ear.ids
		(both[index].hud.find_children("*", "RunSounds", true, false)[0] as RunSounds).audio = ear
		(both[index].hud.find_children("*", "WorldSounds", true, false)[0] as WorldSounds).audio = ear
		both[index].menu_sounds.audio = ear
		both[index].hud.meters.hurt_cued.connect(func(cue: StringName) -> void: ear.ids.append(cue))
	theirs.global_position = ramon.global_position + Vector2(8.0, 0.0)
	keeper.trade.panel.choose_lit()
	assert_true(await shells.wait(func() -> bool: return own.inventory.count_id(TraderData.of(RAMON).offers[0].item_id) > 0), "the goods")
	await wait_seconds(0.8)
	var ours: Array[StringName] = [&"trade_done", &"refuse", &"ui_press", &"pickup", &"use_done", &"morale_up"]
	var told := func(ids: Array) -> Array: return ids.filter(func(cue: StringName) -> bool: return ours.has(cue))
	assert_eq(told.call(heard[1]), [&"trade_done"], "the guest's coins clink once")
	assert_eq(told.call(heard[0]), [], "and it is not the host's deal")
