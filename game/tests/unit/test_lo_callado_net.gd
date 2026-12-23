extends GutTest
## lo-callado (audio "A thing put away is heard", "A light that dies is heard") over ENet on localhost (NetHarness), a
## host and a guest, each listening with its own prompt in the engine's own frames: what the guest puts in the host's pit
## is heard once, by the guest alone, though the host answers later; and the lamp the host's world burns dry on the ground
## hisses once for each of them. Sound only.

const PROMPT_SCENE: PackedScene = preload("res://scenes/ui/interact_prompt.tscn")
const NIGHT := DataEnums.DayPhase.NIGHT
const TIMEOUT_S: float = 6.0
const PIT: StringName = &"hueco"
const LAMP: StringName = &"chismosa"
const MACHETE: StringName = &"machete"
const PRESS_FRAMES: int = 8
const NONE: Array[StringName] = []


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var ids: Array[StringName] = []

	func play_sfx_at(id: StringName, _db: float = 0.0, _pan: float = 0.0, _pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		ids.append(id)


var net: NetHarness
var host: CoopSession
var guest: CoopSession
var host_ear: Ear
var guest_ear: Ear


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


func _on_sand(session: CoopSession) -> void:
	var grid := GridTerrain.new()
	grid.default_terrain = DataEnums.Terrain.BEACH
	session.terrain = grid


func _join() -> bool:
	host = net.add_host(_on_sand)
	guest = await net.join(_on_sand)
	assert_not_null(guest)
	if guest == null or not await net.settle():
		return false
	net.silence_input()
	host_ear = _listen(host, CoopSession.HOST_ID)
	guest_ear = _listen(guest, net.peer_id(guest))
	return true


# What `peer`'s own player hears of hands in `session`, by its own prompt.
func _listen(session: CoopSession, peer: int) -> Ear:
	var ear := Ear.new()
	add_child_autofree(ear)
	var prompt := PROMPT_SCENE.instantiate() as InteractPrompt
	add_child_autofree(prompt)
	prompt.bind(session.body(peer), session)
	var hands := HandSounds.new()
	hands.out.audio = ear
	add_child_autofree(hands)
	hands.bind(session, peer, prompt)
	return ear


# So many drawn frames with their physics: the engine reads the buttons between two of them, and on a slow machine one
# has several steps of the physics.
func _drawn_frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame
		await get_tree().process_frame


func _press(mine: PlayerBody) -> void:
	await _drawn_frames(PRESS_FRAMES)
	mine.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await _drawn_frames(PRESS_FRAMES)
	mine.intent = MoveIntent.create()
	await _drawn_frames(PRESS_FRAMES)


func test_a_guest_puts_a_worn_tool_in_the_pit_and_takes_it_out_again() -> void:
	if not await _join():
		return
	var pit := host.spawn_structure(GameState.content.get_entry(&"recipes", PIT) as RecipeData, Vector2(56, 56)) as Hueco
	var id: int = net.peer_id(guest)
	var on_host: PlayerBody = host.body(id)
	var mine: PlayerBody = guest.body(id)
	for slot: InventorySlot in on_host.inventory.slots:
		slot.clear()
	on_host.inventory.add(MACHETE, 1, 1)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(MACHETE) == 1 and mine.inventory.slots[0].uses_left == 1, TIMEOUT_S))
	on_host.global_position = pit.global_position
	mine.global_position = pit.global_position
	mine.held_slot = 0
	guest.hold_slot(0)
	assert_true(await wait_until(func() -> bool: return on_host.held_slot == 0, TIMEOUT_S))
	guest_ear.ids.clear()
	host_ear.ids.clear()
	await _press(mine)
	assert_true(await wait_until(func() -> bool: return pit.contents.count_id(MACHETE) == 1 and mine.inventory.count_id(MACHETE) == 0, TIMEOUT_S), "buried")
	await wait_seconds(0.3)
	assert_eq(guest_ear.ids, [&"put_down"] as Array[StringName], "in, and not in pieces")
	await _press(mine)
	assert_true(await wait_until(func() -> bool: return mine.inventory.count_id(MACHETE) == 1, TIMEOUT_S), "dug out")
	await wait_seconds(0.3)
	assert_eq(guest_ear.ids, [&"put_down"] as Array[StringName], "nothing is put down as it comes out")
	assert_eq(host_ear.ids, NONE, "the game does not show the host a friend's tap")


func test_a_lamp_that_runs_dry_on_the_ground_is_heard_by_both() -> void:
	if not await _join():
		return
	var keeper: LightKeeper = LightKeeper.of(host)
	keeper.phase_override = NIGHT
	LightKeeper.of(guest).phase_override = NIGHT
	var lamp: WorldItem = host.spawn_pickup(LAMP, 1, host.body(CoopSession.HOST_ID).position + Vector2(24.0, 0.0))
	lamp.uses_left = 1
	assert_true(await wait_until(func() -> bool: return LightSpot.all(guest).size() == 1 and LightSpot.all(host).size() == 1, TIMEOUT_S), "lit for both")
	await wait_seconds(0.2)
	guest_ear.ids.clear()
	host_ear.ids.clear()
	keeper.step(LightTuning.standard().kind_of(LAMP).fuel_unit_s)
	assert_true(await wait_until(func() -> bool: return LightSpot.all(guest).is_empty(), TIMEOUT_S), "dark for both")
	await wait_seconds(0.8)
	assert_eq(host_ear.ids, [&"stove_hiss"] as Array[StringName], "the host")
	assert_eq(guest_ear.ids, [&"stove_hiss"] as Array[StringName], "the guest")
