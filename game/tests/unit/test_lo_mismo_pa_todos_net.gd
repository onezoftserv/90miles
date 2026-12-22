extends GutTest
## lo-mismo-pa-todos over ENet on localhost: real shells for a host and clients (ShellHarness). Someone
## who joins on a later island sees the lamp already lit there; a promise lights the candle on every
## screen, a later joiner's too; and a patrol boat's lap is the same on every peer, whatever the tide
## was when each of them arrived. The 1-player cases are in test_lo_mismo_pa_todos_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const COAST: StringName = &"coast_cay"
const MANGROVE: StringName = &"mangrove_maze"
const VIRGEN: StringName = &"virgen_del_cayo"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_island(shell: GameShell, island: StringName) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == island \
		and is_instance_valid(shell.island) and shell.session.body(shells.peer_id(shell)) != null


# Every shell shares the one sky: a client's session applying the host's clock would send it round
# again (ShellHarness), so a client here has none of its own.
func _join(player_name: String) -> GameShell:
	var shell := shells.add_client(player_name)
	shell.session.sky = null
	return shell


# Yuni hosting and Papo, both on `island`. [] on a timeout.
func _pair_on(island: StringName, creatures: bool = false) -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := _join("Papo")
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), LAND_S), "in the lobby")
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = creatures
	host.travel.travel(island)
	var landed := func() -> bool: return _on_island(host, island) and _on_island(papo, island)
	assert_true(await shells.wait(landed, LAND_S), "both on %s" % island)
	if not landed.call():
		return []
	WeatherManager.stop()
	shells.silence_input()
	return [host, papo]


func _lamps(shell: GameShell) -> int:
	return LightSpot.all(shell.session).filter(func(spot: LightSpot) -> bool: return spot.source == LightSpot.Source.CARRIED).size()


func test_a_joiner_on_a_later_island_sees_the_lamp_already_lit() -> void:
	var pair := await _pair_on(COAST)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 5.0)
	var yuni := host.session.body(CoopSession.HOST_ID)
	# In the first slot, the one the strip keeps in hand.
	for i: int in yuni.inventory.slots.size():
		yuni.inventory.take_stack(i)
	yuni.inventory.add(&"chismosa", 1)
	host.session.hold_slot(0)
	for shell: GameShell in pair:
		assert_true(await shells.wait(func() -> bool: return _lamps(shell) == 1, SYNC_S), "lit for those already there")
	var tito := _join("Tito")
	assert_true(await shells.wait(func() -> bool: return _on_island(tito, COAST), LAND_S), "Tito lands")
	assert_true(await shells.wait(func() -> bool: return _lamps(tito) == 1, SYNC_S), "and sees it lit")


func test_a_promise_lights_the_candle_on_every_screen() -> void:
	var pair := await _pair_on(COAST)
	if pair.is_empty():
		return
	var piece := GameState.content.get_entry(&"set_pieces", VIRGEN) as SetPieceData
	var at: Vector2 = pair[0].island.spawn_points(false)[0]
	var places := func(shell: GameShell) -> AnimoPlaces: return AnimoPlaces.of(shell.session)
	for shell: GameShell in pair:
		_stand_shrine(places.call(shell), piece, at)
		assert_false((places.call(shell) as AnimoPlaces).promise_point.lit)
	(places.call(pair[0]) as AnimoPlaces).promise_point.interacted.emit(pair[0].session.body(CoopSession.HOST_ID))
	for shell: GameShell in pair:
		assert_true(await shells.wait(func() -> bool: return (places.call(shell) as AnimoPlaces).promise_point.lit, SYNC_S), "it burns on every screen")
	# What a joiner is sent once their island stands; here Papo's candle is put out first.
	var papos: AnimoPlaces = places.call(pair[1])
	papos.promise_point.lit = false
	pair[0].session.join_state_sent.emit(shells.peer_id(pair[1]))
	assert_true(await shells.wait(func() -> bool: return papos.promise_point.lit, SYNC_S), "a joiner hears of it too")


# The island may have rolled a place of its own: this one takes over.
func _stand_shrine(places: AnimoPlaces, piece: SetPieceData, at: Vector2) -> void:
	for old: Node in [places.place, places.promise_point]:
		if is_instance_valid(old):
			places.remove_child(old)
			old.queue_free()
	places.stand(piece, at)


func test_a_patrol_boats_lap_is_the_same_on_every_peer() -> void:
	var pair := await _pair_on(MANGROVE, true)
	if pair.is_empty():
		return
	# Tito arrives with the tide the other way round.
	var tides := (pair[0].session.get_node(NodePath(TideKeeper.NAME)) as TideKeeper)
	var was_low: bool = tides.low
	for at_s: float in range(0, int(DayClock.NIGHT_START_S), 20):
		if Tide.is_low(tides.tuning, at_s) != was_low:
			WeatherManager.sky.start_at(at_s)
			break
	assert_true(await shells.wait(func() -> bool: return tides.low != was_low, SYNC_S), "the tide turned")
	var tito := _join("Tito")
	assert_true(await shells.wait(func() -> bool: return _on_island(tito, MANGROVE), LAND_S), "Tito lands")
	var boats := func(shell: GameShell) -> Array[Creature]:
		var found: Array[Creature] = []
		for node: Node in shell.session.entities.get_children():
			if node is Creature and (node as Creature).is_patrol() and (node as Creature).view().valid:
				found.append(node)
		return found
	var count: int = (boats.call(pair[0]) as Array[Creature]).size()
	assert_gt(count, 0, "a boat patrols the mangrove")
	for shell: GameShell in [pair[1], tito]:
		assert_true(await shells.wait(func() -> bool: return (boats.call(shell) as Array[Creature]).size() == count, SYNC_S))
		for boat: Creature in boats.call(shell):
			var hosts := pair[0].session.entities.get_node(NodePath(boat.name)) as Creature
			assert_eq(boat.view().loop.points, hosts.view().loop.points, "the same lap")
