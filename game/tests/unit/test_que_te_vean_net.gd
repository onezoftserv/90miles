extends GutTest
## que-te-vean with real peers in one process (audio "A noise with a sound is heard on every screen",
## crafting-inventory "One horn is enough"): the host blows the conch horn; the teammate within its
## noise plays the note once, and one beyond it plays nothing. It needs no teammate: alone it is the
## same press (test_fishing_boat_route_solo).

const HORN: StringName = &"conch_horn"
const NOTE: StringName = &"guamo"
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


func test_the_horn_is_heard_by_a_near_teammate_and_not_by_a_far_one() -> void:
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
	var way: Vector2 = _landward(host, start, 6)
	assert_ne(way, Vector2.ZERO, "land 6 tiles out from the host's player")
	_stand(host, papo, papo_id, start + way * 6.0 * TILE)
	_stand(host, mari, mari_id, start + Vector2(40.0 * TILE, 40.0 * TILE))
	yuni.inventory.add(HORN, 1)
	await wait_process_frames(3)
	assert_true(host.session.use_for(CoopSession.HOST_ID, _slot_of(yuni, HORN), 0, 0), "the host blows the horn")
	assert_true(await shells.wait(func() -> bool: return _notes(papo) == 1, SYNC_S), "Papo hears it once")
	assert_eq(_notes(host), 1, "and the host")
	await wait_seconds(0.5)
	assert_eq(_notes(mari), 0, "Mari, beyond hearing, plays nothing")
	assert_eq(_notes(papo), 1)
	assert_gt(_slot_of(yuni, HORN), -1, "the horn stays in the bag")
