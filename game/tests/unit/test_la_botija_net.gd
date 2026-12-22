extends GutTest
## la-botija over the network (crafting-inventory "The botija", "A meter effect for the players nearby";
## audio "A noise with a sound is heard on every screen"): real shells for a host and clients over ENet
## on localhost (ShellHarness). The host blows the botija at a fire: the players within 5 tiles gain 5
## (the host deciding, every peer seeing its own), one 7 tiles off gains none, and every peer within
## hearing plays the note once, placed from its own player; a client beyond hearing plays nothing, and a
## noise the cues do not map (the guamo's) reaches no client. A client blows it beside a host who is the
## Músico: both gain 10, and nothing more that day. The 1-player cases are in test_la_botija_solo.gd.

const BOTIJA: StringName = &"botija"
const NOTE: StringName = &"botija_note"
const TILE: float = 16.0
const SYNC_S: float = 6.0
const T := DataEnums.Terrain
const LAND: Array[DataEnums.Terrain] = [T.BEACH, T.DUNE, T.SCRUB, T.ROCK]
const DIRECTIONS: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP, Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


static func _notes(shell: GameShell) -> int:
	var sounds := shell.hud.get_node_or_null(^"CreatureSounds") as CreatureSounds
	return sounds.played.count(NOTE) if sounds != null else -1


# A direction from `from` along which every cell out to `tiles` is walkable land on `shell`'s island.
static func _landward(shell: GameShell, from: Vector2, tiles: int) -> Vector2:
	for direction: Vector2 in DIRECTIONS:
		var ok: bool = true
		for step: int in range(1, tiles + 1):
			var at: Vector2 = from + direction * float(step) * TILE
			if not LAND.has(shell.island.built.terrain.terrain_at(CreatureNav.cell_of(at))):
				ok = false
				break
		if ok:
			return direction
	return Vector2.ZERO


# Stands `peer`'s player at `at` on the host and on its own peer (the owner predicts it).
func _stand(host: GameShell, own: GameShell, peer: int, at: Vector2) -> void:
	host.session.body(peer).global_position = at
	if own != host:
		own.session.body(peer).global_position = at


func _fire_at(host: GameShell, at: Vector2) -> void:
	var fire := Node2D.new()
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	host.session.add_child(fire)
	fire.global_position = at


func test_the_fires_circle_lifts_who_is_near_and_every_peer_in_hearing_hears_it() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	var mari := await shells.join_lobby("Mari")
	assert_not_null(papo, "Papo reached the lobby")
	assert_not_null(mari, "Mari reached the lobby")
	if papo == null or mari == null:
		return
	assert_true(await shells.begin_run(), "all three in the run")
	host.island.with_creatures = false
	shells.silence_input()
	var papo_id: int = shells.peer_id(papo)
	var mari_id: int = shells.peer_id(mari)
	var yuni: PlayerBody = host.session.body(CoopSession.HOST_ID)
	var start: Vector2 = yuni.global_position
	var way: Vector2 = _landward(host, start, 7)
	assert_ne(way, Vector2.ZERO, "land 7 tiles out from the host's player")
	if way == Vector2.ZERO:
		return
	_stand(host, papo, papo_id, start + way * 4.0 * TILE)
	_stand(host, mari, mari_id, start + way * 7.0 * TILE)
	_fire_at(host, start - way * TILE)
	for peer: int in [CoopSession.HOST_ID, papo_id, mari_id]:
		host.session.body(peer).meters.morale = 50.0
	yuni.inventory.add(BOTIJA, 1)
	await wait_process_frames(3)
	assert_true(host.session.use_for(CoopSession.HOST_ID, _slot_of(yuni, BOTIJA), 0, 0), "the host blows the botija")
	assert_almost_eq(yuni.meters.morale, 55.0, 0.5, "the host (meters drift a hair a frame)")
	assert_almost_eq(host.session.body(papo_id).meters.morale, 55.0, 0.5, "Papo, 4 tiles off")
	assert_almost_eq(host.session.body(mari_id).meters.morale, 50.0, 0.5, "Mari, 7 tiles off: nothing")
	var papo_sees := func() -> bool: return absf(papo.session.body(papo_id).meters.morale - host.session.body(papo_id).meters.morale) < 0.5
	assert_true(await shells.wait(papo_sees, SYNC_S), "Papo's own peer shows his 5")
	var heard := func() -> bool: return _notes(papo) == 1 and _notes(mari) == 1
	assert_true(await shells.wait(heard, SYNC_S), "both clients play the note once (Papo %d, Mari %d)" % [_notes(papo), _notes(mari)])
	assert_eq(_notes(host), 1, "and the host")
	# The next day Mari stands beyond hearing: Papo hears the second note, Mari nothing.
	var gone: Vector2 = start + Vector2(40.0 * TILE, 40.0 * TILE)
	_stand(host, mari, mari_id, gone)
	await wait_process_frames(3)
	WeatherManager.sky.clock.day += 1
	assert_true(host.session.use_for(CoopSession.HOST_ID, _slot_of(yuni, BOTIJA), 0, 0), "the next day")
	assert_almost_eq(host.session.body(papo_id).meters.morale, 60.0, 0.5, "Papo again")
	assert_true(await shells.wait(func() -> bool: return _notes(papo) == 2, SYNC_S), "Papo hears the second note")
	await wait_seconds(0.5)
	assert_eq(_notes(mari), 1, "Mari, beyond hearing, plays nothing")
	# A noise with no sound of its own is told to nobody.
	var told: Array[int] = [0, 0]
	papo.session.noise_heard.connect(func(_at: Vector2, _source: StringName) -> void: told[0] += 1)
	mari.session.noise_heard.connect(func(_at: Vector2, _source: StringName) -> void: told[1] += 1)
	host.session.events.make_noise(yuni.global_position, 15.0, &"rama_seca")
	await wait_seconds(0.5)
	assert_eq(told, [0, 0] as Array[int], "an unnamed noise reaches no client")
	assert_eq(_notes(papo), 2)


func test_a_client_plays_beside_the_musico_and_both_gain_ten_once() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"musico"
	papo.settings.background_id = &"pescador"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	shells.silence_input()
	var papo_id: int = shells.peer_id(papo)
	var yuni: PlayerBody = host.session.body(CoopSession.HOST_ID)
	assert_eq(yuni.background_id, &"musico")
	var start: Vector2 = yuni.global_position
	var way: Vector2 = _landward(host, start, 3)
	assert_ne(way, Vector2.ZERO, "land 3 tiles out")
	if way == Vector2.ZERO:
		return
	var papo_at: Vector2 = start + way * 3.0 * TILE
	_stand(host, papo, papo_id, papo_at)
	_fire_at(host, papo_at - way * TILE)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	papo_on_host.inventory.add(BOTIJA, 1)
	yuni.meters.morale = 50.0
	papo_on_host.meters.morale = 50.0
	var own := papo.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return _slot_of(own, BOTIJA) >= 0, SYNC_S), "Papo's peer shows the botija in his bag")
	papo.session.use_item(_slot_of(own, BOTIJA), 0)
	var lifted := func() -> bool: return papo_on_host.meters.morale > 59.5
	assert_true(await shells.wait(lifted, SYNC_S), "the host plays Papo's note")
	assert_almost_eq(papo_on_host.meters.morale, 60.0, 0.5, "Papo: 5, and 5 for the Músico beside him")
	assert_almost_eq(yuni.meters.morale, 60.0, 0.5, "the Músico too")
	var before: float = yuni.meters.morale
	var noises: int = host.session.events.noise_count
	papo.session.use_item(_slot_of(own, BOTIJA), 0)
	assert_true(await shells.wait(func() -> bool: return host.session.events.noise_count > noises, SYNC_S), "the second note sounds")
	assert_almost_eq(yuni.meters.morale, before, 0.5, "and gives nobody more that day")
	assert_almost_eq(papo_on_host.meters.morale, before, 0.5)
	assert_true(await shells.wait(func() -> bool: return _notes(host) == 2, SYNC_S), "the host hears both of Papo's notes")
