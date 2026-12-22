extends GutTest
## la-jama (npcs-dialogue "A companion's hunger", "Feeding a companion", "What a companion will not
## eat", "A hungry companion says so"; ui-shell "Companion badges") with exactly 1 player, offline
## (no hosting, no port, no second peer), through the real shell on the real coast cay: El Chino
## joins full; his hunger falls through the line and he says so once, and the badge reads "Tiene
## hambre" with the hunger bar low; the lone player holds out a cooked fish, the prompt says so, the
## fish goes and he eats; a raw fish and a rotten one he turns down; full, he keeps nothing; a
## coconut still goes in his flask, never his belly; starving, he loses health.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHINO: StringName = &"el_chino"
const RAMON: StringName = &"ramon"
const COAST: StringName = &"coast_cay"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var settings_path: String = UserTmp.path("test_la_jama_solo_settings.cfg")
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


# The first run seed whose lot stands El Chino on the coast cay.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(CHINO):
			return run_seed
	return 0


# A solo run on the coast cay, island 2, with El Chino talked into the party; returns his body.
func _run_with_him() -> CompanionBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = _seed()
	shell.session.travel_to(String(COAST), 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var standing := NpcKeeper.of(shell.session).body_of(CHINO)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	assert_true(PeopleRig.say_yes(body, standing), "he asks, and the lone player says yes")
	await wait_process_frames(2)
	return _keeper().body_of(CHINO)


func _keeper() -> CompanionKeeper:
	return CompanionKeeper.of(shell.session)


func _player() -> PlayerBody:
	return shell.session.body(1)


# Puts `count` of `id` in the player's hand (the bag is emptied first).
func _hold(id: StringName, count: int = 1) -> InventorySlot:
	var body := _player()
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(id, count)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			body.held_slot = index
			return body.inventory.slots[index]
	return null


func _heard() -> StringName:
	var heard: Array[StringName] = NpcKeeper.of(shell.session).last_heard
	return heard[0] if not heard.is_empty() else &""


func test_solo_he_gets_hungry_says_so_and_eats_from_the_lone_players_hand() -> void:
	assert_gt(_seed(), 0, "a seed stands El Chino on the coast cay")
	var chino := await _run_with_him()
	assert_not_null(chino, "one talk and he joins")
	if chino == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "one offline player")
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	var block: CompanionData = member.npc.companion
	var tuning := load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning
	assert_almost_eq(member.state.hunger, CompanionState.FULL, 0.1, "he joins full (a few frames have passed)")
	# The hunger falls through the line: he says so once.
	member.state.hunger = tuning.hunger_need_at + 0.02
	var calls: int = member.calls
	keeper._physics_process(1.0)
	assert_lte(member.state.hunger, tuning.hunger_need_at)
	assert_eq(member.calls, calls + 1, "one call as it crosses the line")
	assert_true(String(keeper.last_call).begins_with("el_chino_hungry"), "his hungry line over his head")
	keeper._physics_process(1.0)
	assert_eq(member.calls, calls + 1, "and no more while it stays under")
	# The badge says it and the hunger bar shows it.
	var badges: CompanionBadges = shell.hud.companion_badges
	badges.refresh()
	assert_eq(badges.badge_count(), 1)
	assert_eq(badges.badge(0).need, "Tiene hambre")
	assert_eq(badges.badge(0).need_kind, CompanionNeed.Kind.FOOD)
	assert_almost_eq(badges.badge(0).hunger_share, member.state.hunger / CompanionState.FULL, 0.01)
	# Talking to him while hungry plays the same lines.
	var body := _player()
	body.held_slot = -1
	body.global_position = chino.global_position + Vector2(8.0, 0.0)
	chino.interactable.use(body)
	assert_true(String(_heard()).begins_with("el_chino_hungry"), "a talk while hungry")
	# A cooked fish held out: the prompt, the fish goes, he eats.
	_hold(&"fish_cooked")
	assert_eq(keeper.prompt_for(chino, body, "es"), "Darle de comer a El Chino")
	assert_eq(keeper.prompt_for(chino, body, "en"), "Feed El Chino")
	var before: float = member.state.hunger
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_cooked"), 0, "the fish is handed over")
	assert_almost_eq(member.state.hunger, before + CompanionVitals.food_gain(GameState.content.get_entry(&"items", &"fish_cooked") as ItemData), 0.001)
	assert_true(String(_heard()).begins_with("el_chino_fed"), "he thanks the lone balsero")
	assert_almost_eq(CompanionState.of_node(chino).hunger, member.state.hunger, 0.001, "his body shows it")
	badges.refresh()
	assert_eq(badges.badge(0).need, "", "no longer hungry")


## con-otras-palabras: Ramón joins over his son's photo, and had not a word to say about food.
func test_solo_ramon_says_he_is_hungry_turns_raw_fish_down_and_thanks_for_a_cooked_one() -> void:
	assert_not_null(await _run_with_him())
	var keeper := _keeper()
	var body := _player()
	keeper._join(RAMON, body.global_position)
	var ramon := keeper.body_of(RAMON)
	var member: CompanionKeeper.Member = keeper.members[RAMON]
	member.state.hunger = (load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning).hunger_need_at + 0.02
	keeper._physics_process(1.0)
	assert_eq(keeper.last_call, &"ramon_hungry_1", "over his head")
	body.global_position = ramon.global_position + Vector2(8.0, 0.0)
	_hold(&"fish_raw")
	ramon.interactable.use(body)
	assert_eq(_heard(), &"ramon_food_refused_1")
	_hold(&"fish_cooked")
	ramon.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_cooked"), 0, "he eats it")
	assert_eq(_heard(), &"ramon_fed_1")


func test_solo_raw_rotten_and_too_much_are_turned_down_and_a_coconut_is_drink() -> void:
	var chino := await _run_with_him()
	assert_not_null(chino, "one talk and he joins")
	if chino == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	var block: CompanionData = member.npc.companion
	var body := _player()
	body.global_position = chino.global_position + Vector2(8.0, 0.0)
	member.state.hunger = 20.0
	# Raw fish: the prompt offers it, he turns it down, it stays in the bag.
	_hold(&"fish_raw")
	assert_eq(keeper.prompt_for(chino, body, "es"), "Darle de comer a El Chino", "the prompt shows for any food")
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_raw"), 1, "the raw fish stays")
	assert_eq(member.state.hunger, 20.0)
	assert_eq(_heard(), &"el_chino_food_refused")
	# A rotten cooked fish: the same.
	var slot := _hold(&"fish_cooked")
	slot.spoil_left_s = 0.0
	assert_eq(Spoilage.state_at(body, body.held_slot), Spoilage.State.PODRIDO)
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_cooked"), 1, "the rotten fish stays")
	assert_eq(member.state.hunger, 20.0)
	assert_eq(_heard(), &"el_chino_food_refused_2", "in other words")
	# Full: a fresh fish stays in the bag.
	member.state.hunger = block.fed_full_at
	_hold(&"fish_cooked")
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"fish_cooked"), 1, "full, he keeps nothing")
	assert_eq(member.state.hunger, block.fed_full_at)
	assert_eq(_heard(), &"el_chino_food_full")
	# A coconut is drink: his flask full, it stays in the bag and his hunger with it.
	member.state.hunger = 20.0
	member.flask = block.flask_max
	member.state.flask = 1.0
	chino.show_state(member.state)
	_hold(&"coco")
	assert_ne(keeper.prompt_for(chino, body, "es"), "Darle de comer a El Chino", "no feed prompt for a drink")
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_eq(member.state.hunger, 20.0)
	assert_eq(_heard(), &"el_chino_flask_full", "his flask is full")
	# With room in the flask it pours, as before.
	member.flask = 0.0
	member.state.flask = 0.0
	chino.show_state(member.state)
	chino.interactable.use(body)
	assert_eq(body.inventory.count_id(&"coco"), 0, "poured into the flask")
	assert_eq(member.state.hunger, 20.0, "not eaten")


func test_solo_starving_he_loses_health() -> void:
	var chino := await _run_with_him()
	assert_not_null(chino, "one talk and he joins")
	if chino == null:
		return
	var keeper := _keeper()
	var member: CompanionKeeper.Member = keeper.members[CHINO]
	var block: CompanionData = member.npc.companion
	member.state.hunger = 0.0
	member.state.thirst = CompanionState.FULL
	member.state.health = 50.0
	keeper._physics_process(1.0)
	assert_almost_eq(member.state.health, 50.0 - block.starved_health_per_s, 0.001, "0.1 a second, nothing heals")
	assert_true(member.state.alive)
