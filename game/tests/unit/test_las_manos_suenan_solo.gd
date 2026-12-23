extends GutTest
## las-manos-suenan (audio "Holds are heard", "A player's own hands are heard", "Bodies are heard", "Heavy finds are
## heard", "The dominoes lock is heard") with exactly 1 player, offline, on a flat test ground: each thing once and
## from its place, nothing for what was so already, and nothing changed by listening. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PROMPT_SCENE: PackedScene = preload("res://scenes/ui/interact_prompt.tscn")
const TUNING: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const T := DataEnums.Terrain
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []
const LOCK_ISLAND: int = 4

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func has_loop(_id: StringName) -> bool:
		return false

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan, pitch])

	func ids() -> Array[StringName]:
		var list: Array[StringName] = []
		for shot: Array in shots:
			list.append(shot[0])
		return list


var ground: GridTerrain
var session: CoopSession
var body: PlayerBody
var ear: Ear
var sounds: HandSounds


func before_each() -> void:
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _start() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	sounds = HandSounds.new()
	sounds.out.audio = ear
	add_child_autofree(sounds)
	sounds.set_process(false)


func _listen(prompt: InteractPrompt = null, strip: InventoryStrip = null) -> void:
	sounds.bind(session, CoopSession.HOST_ID, prompt, strip)


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		sounds.step(STEP_S)


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = ear.ids()
	ear.shots.clear()
	return list


func _thing(prompt_id: StringName, hold_s: float) -> Interactable:
	var thing := Interactable.new()
	thing.prompt_id = prompt_id
	thing.hold_time_s = hold_s
	session.add_child(thing)
	thing.global_position = body.global_position + Vector2(TILE, 0.0)
	return thing


# The player holds interact on `thing` for `seconds` as the host counts it, the listener reading every frame.
func _hold(thing: Interactable, seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		body.interaction_hold.update(true, STEP_S, body, thing)
		sounds.step(STEP_S)


func _let_go() -> void:
	body.interaction_hold.update(false, STEP_S, body, null)
	sounds.step(STEP_S)


# --- the data -----------------------------------------------------------------------------------

func test_every_sound_and_prompt_it_names_exists() -> void:
	assert_eq(TUNING.problems(), PackedStringArray())
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	var words := HudText.load_default()
	var ids: Array[StringName] = []
	for property: Dictionary in TUNING.get_property_list():
		if int(property["type"]) == TYPE_STRING_NAME and String(property["name"]).ends_with("_id"):
			ids.append(TUNING.get(property["name"]))
	for id: StringName in TUNING.use_ids.values():
		ids.append(id)
	for row: HoldSound in TUNING.holds:
		for id: StringName in [row.start_id, row.tick_id, row.done_id]:
			if not id.is_empty():
				ids.append(id)
		for prompt_id: StringName in row.prompt_ids:
			assert_false(words.prompt_verb(prompt_id, "es").is_empty(), "%s is a prompt" % prompt_id)
	assert_gt(ids.size(), 30)
	for id: StringName in ids:
		assert_not_null(bank.entry(id), "%s" % id)
		assert_false(bank.entry(id) != null and bank.entry(id).loop, "%s is a one-shot" % id)
	for prompt_id: StringName in TUNING.fishing_prompts:
		assert_false(words.prompt_verb(prompt_id, "es").is_empty(), "%s is a prompt" % prompt_id)


func test_repairs_have_their_own_tools() -> void:
	var work := load(WorkFxTuning.STANDARD_PATH) as WorkFxTuning
	for pair: Array in [[&"nail_esquife", &"work_hammer"], [&"raft_work", &"work_hammer"], [&"oar_esquife", &"work_saw"], [&"caulk_esquife", &"work_rag"], [&"dig_pit", &"work_sand"], [&"dig_grave", &"work_sand"], [&"build", &"work_wood"]]:
		assert_eq(work.row_for(pair[0]).sound_id, pair[1], "%s" % pair[0])


# --- holds --------------------------------------------------------------------------------------

func test_a_hold_is_heard_while_it_lasts_and_as_it_is_done() -> void:
	_start()
	_listen()
	var bilge := _thing(&"free_esquife", 4.0)
	_hold(bilge, 3.0)
	assert_eq(_heard(), [&"sea_scoop", &"sea_scoop"] as Array[StringName], "bailing, a scoop at a time")
	_let_go()
	assert_eq(_heard(), NONE, "let go: no more")
	var cache := _thing(&"dig_cache", 2.0)
	_hold(cache, 1.0)
	_let_go()
	assert_eq(_heard(), NONE, "half dug, nothing found")
	_hold(cache, 2.0)
	_let_go()
	assert_eq(_heard(), [&"find_box"] as Array[StringName], "a knock on wood")
	var net := _thing(&"net_cast", 3.0)
	_hold(net, 3.0)
	_let_go()
	assert_eq(_heard(), [&"net_cast"] as Array[StringName], "as it is thrown, once")
	_hold(_thing(&"pick_up", 1.0), 1.0)
	_let_go()
	assert_eq(_heard(), NONE, "work that throws chips is WorkFx's")


func test_a_tap_is_heard_and_so_is_a_bag_with_no_room() -> void:
	_start()
	var prompt := PROMPT_SCENE.instantiate() as InteractPrompt
	add_child_autofree(prompt)
	prompt.set_process(false)
	_listen(prompt)
	prompt.target = _thing(&"nevera_open", 0.0)
	# 2026-12-23, change lo-callado: a press is judged by what the prompt offered before it, so there is a before.
	_run(0.1)
	body.intent.interact_held = true
	_run(0.5)
	assert_eq(_heard(), [&"chest_open"] as Array[StringName], "once a press")
	body.intent.interact_held = false
	_run(0.1)
	var loose := FullPick.new()
	loose.prompt_id = &"pick_up"
	session.add_child(loose)
	prompt.target = loose
	while body.inventory.room_for(&"driftwood") == Inventory.Room.ROOM_OK:
		body.inventory.add(&"driftwood", 1)
	_run(0.1)
	_heard()
	body.intent.interact_held = true
	_run(0.5)
	assert_eq(_heard(), [&"bag_full"] as Array[StringName])
	prompt.target = null


# A loose log no full bag takes.
class FullPick extends Interactable:
	func bag_item(_by: Node) -> StringName:
		return &"driftwood"


# --- the bag ------------------------------------------------------------------------------------

func test_a_fish_from_the_shore_and_a_try_with_none() -> void:
	_start()
	_listen()
	var fish: StringName = Spoilage.tuning().cast_item_id
	body.inventory.add(fish, 1)
	_run(0.1)
	assert_eq(_heard(), NONE, "a fish somebody handed over")
	var spear := _thing(&"spear_fish", 1.0)
	_hold(spear, 1.0)
	body.inventory.add(fish, 1)
	_let_go()
	_run(0.2)
	assert_eq(_heard(), [&"spear_jab", &"fish_landed"] as Array[StringName])
	_hold(spear, 1.0)
	body.fished.emit(HandWork.MISSED)
	_let_go()
	assert_eq(_heard(), [&"spear_jab", &"empty_try"] as Array[StringName])


func test_a_worn_out_tool_breaks_and_one_set_down_does_not() -> void:
	_start()
	var strip := load("res://scenes/ui/inventory_strip.tscn").instantiate() as InventoryStrip
	add_child_autofree(strip)
	strip.set_process(false)
	_listen(null, strip)
	var tool: ItemData = _tool()
	assert_not_null(tool, "the content has a tool that wears")
	body.inventory.add(tool.id, 1, 2)
	_run(0.1)
	var slot: int = _slot_of(tool.id)
	body.inventory.spend_use(slot)
	_run(0.1)
	assert_eq(_heard(), NONE, "worn, not broken")
	body.inventory.spend_use(slot)
	assert_eq(body.inventory.count_id(tool.id), 0)
	_run(0.1)
	assert_eq(_heard(), [&"tool_break"] as Array[StringName])
	body.inventory.add(tool.id, 1, 1)
	_run(0.1)
	strip.set_down_sent.emit(_slot_of(tool.id))
	body.inventory.remove_id(tool.id)
	_run(0.5)
	assert_eq(_heard(), [&"put_down"] as Array[StringName], "set down on its last use")
	# bota-algo: thrown over the side at sea it does not land on sand.
	var routes := IslandRoutes.new()
	routes.name = "Routes"
	routes.departed[1] = &"raft"
	session.add_child(routes)
	strip.bind(body, session)
	strip.set_down_sent.emit(0)
	assert_eq(_heard(), NONE)
	routes.free()
	strip.set_down_sent.emit(0)
	assert_eq(_heard(), [&"put_down"] as Array[StringName], "ashore it does")
	_run(1.5)
	body.inventory.add(tool.id, 1, 1)
	_run(0.1)
	strip.toss_sent.emit(_slot_of(tool.id), 9)
	body.inventory.remove_id(tool.id)
	_run(0.5)
	assert_eq(_heard(), NONE, "thrown to a friend on its last use")


func _tool() -> ItemData:
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item != null and item.durability > 2 and not item.capabilities.is_empty():
			return item
	return null


func _slot_of(id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


func test_a_tool_put_away_or_taken_on_its_last_use_is_not_broken() -> void:
	_start()
	_listen()
	_run(2.0)
	var window := HudHoldPanel.new()
	add_child_autofree(window)
	window.set_process(false)
	var tool: ItemData = _tool()
	body.inventory.add(tool.id, 1, 1)
	_run(0.1)
	window._start(body, 100.0)
	_run(0.5)
	body.inventory.remove_id(tool.id)
	_run(0.5)
	window.close()
	_run(1.5)
	assert_eq(_heard(), NONE, "it lies whole in the raft's locker")
	body.inventory.add(tool.id, 1, 1)
	_run(0.1)
	body.set_captive(true)
	_run(0.1)
	body.inventory.remove_id(tool.id)
	_run(0.1)
	assert_eq(_heard(), NONE, "the guards have it")
	body.set_captive(false)
	_run(1.5)
	body.inventory.add(tool.id, 1, 1)
	_run(0.1)
	body.inventory.spend_use(_slot_of(tool.id))
	_run(0.1)
	assert_eq(_heard(), [&"tool_break"] as Array[StringName])


func test_what_is_used_is_heard_by_what_it_is() -> void:
	_start()
	var strip := load("res://scenes/ui/inventory_strip.tscn").instantiate() as InventoryStrip
	add_child_autofree(strip)
	strip.set_process(false)
	_listen(null, strip)
	for pair: Array in [[ItemUseData.UseAction.EAT, &"munch"], [ItemUseData.UseAction.DRINK, &"drink_gulp"]]:
		var found: Array = _item_with(pair[0])
		body.inventory.add(found[0], 1)
		_run(0.1)
		var slot: int = _slot_of(found[0])
		strip.use_sent.emit(slot, found[1], CoopSession.HOST_ID)
		body.inventory.remove_id(found[0])
		_run(0.1)
		assert_eq(_heard(), [pair[1]] as Array[StringName], "%s" % found[0])


func _item_with(action: ItemUseData.UseAction) -> Array:
	for id: StringName in GameState.content.list_ids(&"items"):
		var item := GameState.content.get_entry(&"items", id) as ItemData
		if item == null or HeavyLoads.is_heavy(item.id):
			continue
		for i: int in item.uses.size():
			if item.uses[i].action == action:
				return [item.id, i]
	return []


func test_a_thing_handed_over_and_a_hat_gone() -> void:
	_start()
	_listen()
	session.item_handed.emit(CoopSession.HOST_ID, CoopSession.HOST_ID, &"driftwood")
	sounds.hat_gone(&"yarey_hat")
	assert_eq(_heard(), [&"hand_over", &"hat_off"] as Array[StringName])


# --- bodies -------------------------------------------------------------------------------------

func test_who_is_asleep_as_you_join_does_not_lie_down_again() -> void:
	_start()
	_listen()
	# The host tells a joiner a moment after the players are on the screen.
	_run(0.5)
	body.rest_state = RestKeeper.State.SIESTA
	body.movement_state = MovementStep.Move.DIVE
	_run(TUNING.settle_s)
	assert_eq(_heard(), NONE)
	body.rest_state = RestKeeper.State.AWAKE
	body.movement_state = MovementStep.Move.SWIM
	_run(0.3)
	# 2026-12-23, change al-lado: getting up is heard too (get_up_after_s later), for by now they have been here a while.
	assert_eq(_heard(), [&"come_up", &"get_up"] as Array[StringName])
	body.rest_state = RestKeeper.State.SIESTA
	_run(0.1)
	assert_eq(_heard(), [&"lie_down"] as Array[StringName])


func test_a_dive_a_breath_and_lying_down() -> void:
	_start()
	_listen()
	_run(TUNING.settle_s)
	body.movement_state = MovementStep.Move.SWIM
	_run(0.3)
	assert_eq(_heard(), NONE)
	body.movement_state = MovementStep.Move.DIVE
	_run(0.5)
	assert_eq(_heard(), [&"dive_under"] as Array[StringName], "once")
	body.movement_state = MovementStep.Move.SWIM
	_run(0.5)
	assert_eq(_heard(), [&"come_up"] as Array[StringName])
	body.rest_state = RestKeeper.State.SIESTA
	_run(0.5)
	assert_eq(_heard(), [&"lie_down"] as Array[StringName])
	body.rest_state = RestKeeper.State.AWAKE
	_run(0.3)
	# 2026-12-23, change al-lado: getting up from sleep has a sound now, and is heard before they sit at the table.
	assert_eq(_heard(), [&"get_up"] as Array[StringName])
	body.rest_state = RestKeeper.State.DOMINO
	_run(0.5)
	assert_eq(_heard(), NONE, "nobody lies down at the dominoes table")


# --- around -------------------------------------------------------------------------------------

func test_a_heavy_find_is_lifted_dragged_and_dropped() -> void:
	_start()
	var keeper := HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	keeper._session = session
	var row: HeavyRow = keeper.table.rows[0]
	var find := keeper.lay(row.item_id, body.position + Vector2(TILE, 0.0))
	keeper.set_physics_process(false)
	_listen()
	_run(0.3)
	assert_eq(_heard(), NONE, "it lies there")
	find.carriers = [CoopSession.HOST_ID] as Array[int]
	_run(0.3)
	assert_eq(_heard(), [&"heavy_lift"] as Array[StringName])
	for i: int in 15:
		find.position.x += 2.0
		_run(0.1)
	assert_eq(_heard(), [&"heavy_drag", &"heavy_drag"] as Array[StringName], "30 px: twice")
	find.position.x += 100.0
	_run(0.1)
	assert_eq(_heard(), NONE, "a jump is no drag")
	find.carriers.clear()
	_run(0.3)
	assert_eq(_heard(), [&"heavy_drop"] as Array[StringName])


func test_a_branch_a_flare_and_a_net() -> void:
	_start()
	var trail := TrochaKeeper.new()
	trail.name = TrochaKeeper.NAME
	session.add_child(trail)
	trail.setup(session, ground)
	trail.set_physics_process(false)
	_listen()
	_run(0.3)
	trail._add(Vector2i(1, 0))
	_run(0.3)
	assert_eq(_heard(), [&"machete_cut"] as Array[StringName], "a branch at a time")
	for x: int in range(2, 12):
		trail._add(Vector2i(x, 0))
	_run(0.3)
	assert_eq(_heard(), NONE, "told of a whole trail at once")
	var lights := LightKeeper.of(session)
	assert_ne(lights.throw_flare(body, 2.0, 5.0), FlareThrow.NO_SPOT)
	_run(0.3)
	assert_eq(_heard(), [&"flare_throw"] as Array[StringName], "once, however long it burns")


func test_listening_changes_nothing() -> void:
	_start()
	var before: Array = [body.global_position, body.inventory.slots.size(), body.meters.hunger, session.get_child_count()]
	_listen()
	_run(5.0)
	assert_eq([body.global_position, body.inventory.slots.size(), body.meters.hunger, session.get_child_count()], before)
	assert_eq(_heard(), NONE, "a player standing still makes no sound")


# --- the lock, in the whole shell ---------------------------------------------------------------

func test_solo_the_lock_ticks_refuses_and_gives() -> void:
	var rig := PeopleRig.new(self, "test_las_manos_suenan")
	rig.before()
	var shell := rig.shell()
	await rig.go_to(shell, LOCK_ISLAND)
	var hands := shell.hud.get_node_or_null(^"HandSounds") as HandSounds
	assert_not_null(hands, "the run's HUD has one")
	hands.set_process(false)
	hands.out.audio = ear
	var locks := NpcKeeper.of(shell.session).locks
	var body_here := shell.session.body(CoopSession.HOST_ID)
	body_here.global_position = locks.box().global_position
	locks.box().interactable.use(body_here)
	hands.step(STEP_S)
	_heard()
	locks.panel.turn(1)
	hands.step(STEP_S)
	assert_eq(_heard(), [&"dial_tick"] as Array[StringName])
	locks.panel.close()
	hands.step(STEP_S)
	locks.box().interactable.use(body_here)
	hands.step(STEP_S)
	assert_eq(_heard(), NONE, "opened again it starts from nought, and nobody turned it back")
	var code: PackedInt32Array = locks.code_of(LOCK_ISLAND)
	var wrong: PackedInt32Array = code.duplicate()
	wrong[0] = posmod(wrong[0] + 1, DominoCode.FACES)
	locks.send_try(wrong)
	hands.step(STEP_S)
	assert_true(_heard().has(&"lock_wrong"))
	locks.advance(60.0)
	locks.send_try(code)
	hands.step(STEP_S)
	assert_true(_heard().has(&"lock_give"))
	assert_true(locks.box().opened)
	rig.after()
