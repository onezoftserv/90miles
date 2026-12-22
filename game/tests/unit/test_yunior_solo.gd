extends GutTest
## yunior (npcs-dialogue "Yunior hides on a cay", "Yunior joins when fed", "Yunior follows his first
## feeder", "Sharks scare Yunior") with exactly 1 player, offline (no hosting, no port, no second
## peer), through the real shell on the real coast cay: in a run whose own roll picks island 2 he
## stands there on scrub or dune, and in a run whose roll does not he is nowhere on it; a talk with
## empty hands gets his greeting and his ask for food; a raw fish he turns down and it stays in the
## bag; a cooked fish is taken and he joins at hunger 15 + 35; he walks after the lone player; a reef
## shark near him costs the player 10 morale once, a second shark another 10, and a new landing
## starts clean.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const YUNIOR: StringName = &"yunior"
const COAST: StringName = &"coast_cay"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_yunior_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose own roll for him gives `island` (-1: none) or, with `other`, any island
# but `island`.
func _seed(island: int, other: bool = false) -> int:
	var npc := GameState.content.get_entry(&"npcs", YUNIOR) as NpcData
	for run_seed: int in range(1, 400):
		var picked: int = CompanionLot.own_island(run_seed, npc)
		if (picked == island) != other:
			return run_seed
	return 0


# A solo run of `run_seed` landed on the coast cay, island 2, the bag empty; returns his standing
# figure there, or null.
func _land(run_seed: int) -> NpcBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = run_seed
	shell.session.travel_to(String(COAST), 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.held_slot = -1
	return NpcKeeper.of(shell.session).body_of(YUNIOR)


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _player() -> PlayerBody:
	return shell.session.body(1)


# Puts one `id` in the player's hand (the bag is emptied first).
func _hold(id: StringName) -> InventorySlot:
	var body := _player()
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(id, 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return body.inventory.slots[index]
	return null


func _heard() -> Array[StringName]:
	return NpcKeeper.of(shell.session).last_heard


# Talks him into the party with a cooked fish; returns his body.
func _join(standing: NpcBody) -> CompanionBody:
	var body := _player()
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	_hold(&"fish_cooked")
	standing.interactable.use(body)
	await wait_process_frames(2)
	return _keeper().body_of(YUNIOR)


func test_solo_he_hides_on_the_island_his_roll_picks_and_nowhere_else() -> void:
	var run_seed: int = _seed(2)
	assert_gt(run_seed, 0, "a seed whose roll picks island 2")
	var standing := await _land(run_seed)
	assert_not_null(standing, "he stands on the coast cay")
	if standing == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var ground: DataEnums.Terrain = shell.island.built.terrain.terrain_at(CreatureNav.cell_of(standing.global_position))
	assert_true(ground in [DataEnums.Terrain.DUNE, DataEnums.Terrain.SCRUB], "on scrub or dune, hiding")
	shell.queue_free()
	await wait_process_frames(2)
	var elsewhere: int = _seed(2, true)
	assert_gt(elsewhere, 0)
	assert_null(await _land(elsewhere), "a run whose roll picks another island, or none, has him nowhere here")


func test_solo_he_asks_turns_raw_fish_down_and_joins_on_a_cooked_one() -> void:
	var standing := await _land(_seed(2))
	assert_not_null(standing)
	if standing == null:
		return
	var body := _player()
	var npc_keeper := NpcKeeper.of(shell.session)
	var keeper := _keeper()
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	assert_eq(npc_keeper.prompt_for(YUNIOR, body, "es"), "Hablar con Yunior", "nothing in hand: talk")
	# Nothing to eat: his greeting, his ask, and he stays.
	standing.interactable.use(body)
	var heard: Array[StringName] = _heard()
	assert_eq(heard.slice(0, 3), [&"yunior_greet_1", &"yunior_greet_2", &"yunior_greet_3"] as Array[StringName], "his greeting")
	assert_eq(heard[-1], &"yunior_ask_food_1", "then he asks for food")
	await wait_process_frames(2)
	assert_false(keeper.has_joined(YUNIOR), "no food, no Yunior")
	# A raw fish: the prompt offers it, he turns it down, it stays.
	_hold(&"fish_raw")
	assert_eq(npc_keeper.prompt_for(YUNIOR, body, "es"), "Darle de comer a Yunior")
	assert_eq(npc_keeper.prompt_for(YUNIOR, body, "en"), "Feed Yunior")
	standing.interactable.use(body)
	assert_eq(_heard(), [&"yunior_food_refused"] as Array[StringName], "met: no greeting, his refusal")
	assert_eq(body.inventory.count_id(&"fish_raw"), 1, "the raw fish stays in the bag")
	await wait_process_frames(2)
	assert_false(keeper.has_joined(YUNIOR))
	# A rotten cooked fish: the same.
	var slot := _hold(&"fish_cooked")
	slot.spoil_left_s = 0.0
	standing.interactable.use(body)
	assert_eq(_heard(), [&"yunior_food_refused_2"] as Array[StringName], "in other words")
	assert_eq(body.inventory.count_id(&"fish_cooked"), 1, "the rotten fish stays")
	await wait_process_frames(2)
	assert_false(keeper.has_joined(YUNIOR))
	# A good cooked fish: taken, eaten, and he joins.
	var yunior := await _join(standing)
	assert_not_null(yunior, "fed, he joins")
	if yunior == null:
		return
	assert_eq(_heard(), [&"yunior_join_1"] as Array[StringName], "his joining line")
	assert_eq(body.inventory.count_id(&"fish_cooked"), 0, "the fish is gone")
	var member: CompanionKeeper.Member = keeper.members[YUNIOR]
	assert_almost_eq(member.state.hunger, 15.0 + 35.0, 0.1, "15 and the fish's 35")
	assert_eq(member.feeder, body, "the lone player fed him")
	assert_null(npc_keeper.body_of(YUNIOR), "his standing figure is gone")
	assert_true(shell.session.run_record.has_flag(&"companion_yunior_alive"))


func test_solo_he_walks_after_the_lone_player() -> void:
	var standing := await _land(_seed(2))
	assert_not_null(standing)
	if standing == null:
		return
	var yunior := await _join(standing)
	assert_not_null(yunior)
	if yunior == null:
		return
	var keeper := _keeper()
	var body := _player()
	var member: CompanionKeeper.Member = keeper.members[YUNIOR]
	assert_eq(keeper._feeder_of(member), body)
	# The lone player walks off to a dry cell some tiles away; he follows.
	var start: Vector2i = CreatureNav.cell_of(yunior.global_position)
	var goal: Vector2i = NpcPlacement.NO_CELL
	for cell: Vector2i in NpcPlacement.free_cells(shell.island.built):
		var gap: float = Vector2(cell - start).length()
		if gap >= 6.0 and gap <= 9.0:
			goal = cell
			break
	assert_ne(goal, NpcPlacement.NO_CELL, "a dry cell 6 to 9 tiles off")
	body.global_position = IslandLayout.cell_center(goal)
	var before: float = yunior.global_position.distance_to(body.global_position)
	for step: int in 40:
		keeper._physics_process(0.1)
	assert_lt(yunior.global_position.distance_to(body.global_position), before - TILE, "he walks after the one who fed him")


func test_solo_a_reef_shark_costs_the_lone_player_ten_morale_once() -> void:
	var standing := await _land(_seed(2))
	assert_not_null(standing)
	if standing == null:
		return
	var yunior := await _join(standing)
	assert_not_null(yunior)
	if yunior == null:
		return
	var keeper := _keeper()
	var body := _player()
	var member: CompanionKeeper.Member = keeper.members[YUNIOR]
	body.global_position = yunior.global_position + Vector2(8.0, 0.0)
	body.meters.morale = 80.0
	var shark := _shark(yunior.global_position + Vector2(5.0 * TILE, 0.0))
	assert_not_null(shark)
	var calls: int = member.calls
	keeper._physics_process(0.01)
	assert_almost_eq(body.meters.morale, 70.0, 0.05, "the lone player loses 10")
	assert_eq(member.calls, calls + 1, "and he shouts")
	assert_true(String(keeper.last_call).begins_with("yunior_shark_panic"), "his shark line")
	# It stays near, or goes and comes back: once a landing.
	keeper._physics_process(0.01)
	shark.global_position = yunior.global_position + Vector2(20.0 * TILE, 0.0)
	keeper._physics_process(0.01)
	shark.global_position = yunior.global_position + Vector2(4.0 * TILE, 0.0)
	keeper._physics_process(0.01)
	assert_almost_eq(body.meters.morale, 70.0, 0.05, "the same shark counts once")
	# A second shark is another fright.
	_shark(yunior.global_position + Vector2(0.0, -3.0 * TILE))
	keeper._physics_process(0.01)
	assert_almost_eq(body.meters.morale, 60.0, 0.05, "another shark, another 10")
	assert_eq(member.calls, calls + 2)
	# A new landing starts clean.
	keeper._free_body(member)
	keeper._spawn(member, body.global_position)
	assert_true(member.panicked.is_empty(), "a new landing forgets the sharks")


# A reef shark at `at`, held still.
func _shark(at: Vector2) -> Creature:
	var shark := shell.session.spawn_creature(GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData, at)
	if shark != null:
		shark.process_mode = Node.PROCESS_MODE_DISABLED
		shark.global_position = at
	return shark
