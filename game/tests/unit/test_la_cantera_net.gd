extends GutTest
## la-cantera over the network (island-generation "Every peer reads the same variant", "The quarry's
## flooded pit"; creatures-ai "The scorpion under the stone"): real shells for a host and clients over
## ENet on localhost (ShellHarness), on a journey whose second stop is the rocky key, pinned to the
## quarry. Both peers land on the same quarry (the same variant and island hash, the pit full); the
## client's player draws through the host, who keeps the cups, and both see the cups left and, after
## the last, the dry pit; a scorpion that stings the client's player is out on both screens; a player
## who joins after the pit ran dry finds it dry. The 1-player cases are in test_la_cantera_solo.gd.

const SYNC_S: float = 6.0
const LAND_S: float = 30.0
const RUN_SEED: int = 1
const CHAIN: StringName = &"rock_colony"
const QUARRY: StringName = &"cantera"
const SCORPION: StringName = &"alacran"
const RAIN: StringName = &"rain_cup"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	Journey.use(preload("res://tests/unit/test_la_piedra_solo.gd")._piedra_journey())
	ChainVariants.pin(CHAIN, QUARRY)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _on_the_quarry(shell: GameShell) -> bool:
	return shell.flow == GameShell.Flow.RUN and shell.travel != null and shell.travel.history.current_id() == CHAIN \
		and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN) \
		and shell.session.get_node_or_null("Well_cantera") != null


# Yuni hosting and Papo, both on the quarry, creatures standing when `creatures`. [] on a timeout.
func _pair_on_the_quarry(creatures: bool) -> Array[GameShell]:
	var host := shells.add_host("Yuni", func() -> int: return RUN_SEED)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return []
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = creatures
	host.travel.travel(host.travel.next_id())
	var landed := func() -> bool: return _on_the_quarry(host) and _on_the_quarry(papo) and papo.session.body(shells.peer_id(papo)) != null
	assert_true(await shells.wait(landed, LAND_S), "both on the quarry")
	if not landed.call():
		return []
	shells.silence_input()
	return [host, papo]


func _pit(shell: GameShell) -> Well:
	return shell.session.get_node_or_null("Well_cantera") as Well


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


func test_both_peers_land_on_the_same_quarry_and_the_clients_draws_go_through_the_host() -> void:
	var pair := await _pair_on_the_quarry(false)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	for shell: GameShell in pair:
		var layout: IslandLayoutData = shell.island.layout
		assert_eq(ChainVariants.variant_id(layout), QUARRY, "the quarry")
		assert_eq(layout.get_display_name("es"), "La cantera")
		assert_false(shell.island.built.poi_cells.has(&"colonia_de_aves"), "no colony")
		assert_eq(_pit(shell).cups_left, 20, "the pit full")
	assert_eq(IslandSource.hash_of(papo.island.layout), IslandSource.hash_of(host.island.layout), "the same island on both")
	var papo_peer: int = shells.peer_id(papo)
	var papo_body := host.session.body(papo_peer)
	_clear(papo_body)
	# Papo holds interact at the pit: the host's pit is used by Papo's body there.
	_pit(host).use(papo_body)
	assert_eq(papo_body.inventory.count_id(RAIN), 1, "a cup into Papo's inventory, on the host")
	assert_eq(_pit(host).cups_left, 19, "the host keeps the cups")
	var mine := papo.session.body(papo_peer)
	assert_true(await shells.wait(func() -> bool: return mine.inventory.count_id(RAIN) == 1, SYNC_S), "the cup in Papo's own inventory")
	assert_true(await shells.wait(func() -> bool: return _pit(papo).cups_left == 19, SYNC_S), "Papo sees 19 left")
	for draw: int in 19:
		_clear(papo_body)
		_pit(host).use(papo_body)
	assert_true(_pit(host).is_dry(), "dry on the host after the 20th")
	var dry := func() -> bool: return _pit(papo).is_dry() and _pit(papo).look() == Well.LOOK_DRY
	assert_true(await shells.wait(dry, SYNC_S), "and on Papo's screen")
	assert_eq(_pit(papo).prompt_id_for(mine), Well.PROMPT_DRY, "his prompt says no water is left")


func test_a_scorpion_that_stings_the_client_is_out_on_both() -> void:
	var pair := await _pair_on_the_quarry(true)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var papo: GameShell = pair[1]
	var spawner := host.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	var stones: Array[Creature] = spawner.creatures(SCORPION)
	assert_between(stones.size(), 4, 6, "the scorpions stand on the host")
	if stones.is_empty():
		return
	var scorpion: Creature = stones[0]
	var theirs := func() -> Creature: return papo.session.entities.get_node_or_null(NodePath(String(scorpion.name))) as Creature
	assert_true(await shells.wait(func() -> bool: return theirs.call() != null, SYNC_S), "and on Papo's screen")
	var copy: Creature = theirs.call()
	if copy == null:
		return
	assert_false(copy.brain.shows(copy), "a stone on Papo's screen")
	var papo_body := host.session.body(shells.peer_id(papo))
	var health: float = papo_body.meters.health
	papo_body.global_position = scorpion.global_position
	assert_true(await shells.wait(func() -> bool: return scorpion.brain.shows(scorpion), SYNC_S), "it stings Papo and comes out on the host")
	assert_almost_eq(papo_body.meters.health, health - 15.0, 0.5, "15 off Papo's health")
	assert_true(await shells.wait(func() -> bool: return copy.brain.shows(copy), SYNC_S), "out on Papo's screen too")


func test_a_joiner_finds_the_pit_dry() -> void:
	var pair := await _pair_on_the_quarry(false)
	if pair.is_empty():
		return
	var host: GameShell = pair[0]
	var yuni := host.session.body(1)
	for draw: int in 20:
		_clear(yuni)
		_pit(host).use(yuni)
	assert_true(_pit(host).is_dry(), "the host drew it dry")
	var tito := shells.add_client("Tito")
	var joined := func() -> bool:
		return _on_the_quarry(tito) and tito.session.body(shells.peer_id(tito)) != null
	assert_true(await shells.wait(joined, LAND_S), "Tito is on the quarry")
	assert_true(await shells.wait(func() -> bool: return _pit(tito).is_dry(), SYNC_S), "Tito finds it dry")
	assert_eq(_pit(tito).look(), Well.LOOK_DRY)
