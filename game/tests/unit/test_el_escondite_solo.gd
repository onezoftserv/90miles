extends GutTest
## el-escondite with exactly 1 player, offline (no hosting, no port, no second peer), through the
## real shell, the mangrove key in its standard look (npcs-dialogue "El Chino hides in the mangrove's
## roots", "El Chino's greeting in the roots", "El Chino waits crouched"; content-data "The chain
## family condition"; island-generation "The mangrove's hideout"). On a run whose companion lot leaves
## El Chino out, the lone player lands on the mangrove key as island 3 and finds him crouched on a
## root cell beside the hideout; the island reads as the mangrove family, his greeting opens with the
## roots' line, one talk and he joins and walks standing. On a run whose lot stood him on the coast
## cay he waits crouched in its scrub with his plain greeting, and when the party leaves him there,
## nobody stands at the hideout while its can and jug lie beside the tarp. On the key as island 4,
## two companions before it leave him room and three keep him away.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const T := DataEnums.Terrain
const CHAIN: StringName = &"mangrove_maze"
const COAST: StringName = &"coast_cay"
const HIDEOUT: StringName = &"escondite"
const CHINO: StringName = &"el_chino"
const STASH: Array[StringName] = [&"canned_food", &"plastic_jug"]
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}

var settings_path: String = UserTmp.path("test_el_escondite_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	shell = null
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose companion lot stands El Chino (on the coast cay), or leaves him out.
func _seed(with_him: bool) -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(CHINO) == with_him:
			return run_seed
	return 0


# A solo shell for `run_seed`, still on the sandbar, the island's creatures off.
func _shell(run_seed: int) -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = run_seed
	return body


# Lands the party on `island_id` as island number `index` (a chain by its dressed island's hash).
func _land(island_id: StringName, index: int) -> void:
	var island_hash: String = ""
	var chain := GameState.content.get_entry(&"chains", island_id) as ChainData
	if chain != null:
		island_hash = IslandSource.reef_island(chain, index, shell.travel.run_seed(), GameState.content).island_hash
	shell.session.travel_to(String(island_id), index, island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func _npcs() -> NpcKeeper:
	return NpcKeeper.of(shell.session)


# The hideout's anchor on the island the party is on, as the host's keeper reads it.
func _hideout(index: int) -> Vector2i:
	return NpcPlacement.anchor_of(_npcs()._pois(CHAIN, index), HIDEOUT)


func _cell_of(node: Node2D) -> Vector2i:
	return CreatureNav.cell_of(node.global_position)


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _family(family: DataEnums.ChainFamily) -> ConditionData:
	var condition := ConditionData.new()
	condition.kind = ConditionData.Kind.CHAIN_FAMILY_IS
	condition.chain_family = family
	return condition


# Talks El Chino into the party; returns his companion body.
func _join(body: PlayerBody) -> CompanionBody:
	var standing := _npcs().body_of(CHINO)
	if standing == null:
		return null
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(body)
	PeopleRig.say_yes(body, standing)
	await wait_process_frames(2)
	return CompanionKeeper.of(shell.session).body_of(CHINO)


# la-gente-tambien: he walks with his legs and turns to who comes near, so his frame changes from one moment
# to the next: it is one of his own look, and never a crouching one.
func _assert_on_his_feet(chino: CompanionBody) -> void:
	var life: PersonLife = chino.look.life
	assert_same(chino.sprite.texture, NpcLookData.frames_of(CHINO).get_frame_texture(life.animation, life.frame), "his own look")
	assert_eq(life.stance, PersonLife.STANDS, "he walks standing")
	assert_false(String(life.animation).begins_with(PersonLife.CROUCHES), "not crouched")


func test_solo_finds_him_crouched_in_the_roots_and_he_joins() -> void:
	var run_seed: int = _seed(false)
	assert_gt(run_seed, 0, "a run seed whose lot leaves him out")
	var body := _shell(run_seed)
	await _land(CHAIN, 3)
	assert_eq(shell.travel.history.current_id(), CHAIN, "on the mangrove key")
	assert_eq(shell.travel.history.current_index(), 3, "as island 3")
	var anchor: Vector2i = _hideout(3)
	assert_ne(anchor, NpcPlacement.NO_CELL, "the hideout stands")
	var standing := _npcs().body_of(CHINO)
	assert_not_null(standing, "he hides beside it")
	if standing == null or anchor == NpcPlacement.NO_CELL:
		return
	var built: IslandLayout = shell.island.built
	assert_eq(built.terrain.terrain_at(_cell_of(standing)), T.MANGROVE, "in the roots")
	assert_eq(_chebyshev(_cell_of(standing), anchor), 1, "one cell from the tarp")
	assert_same(standing.sprite.texture, NpcLookData.waiting_frame_of(CHINO), "crouched")
	assert_eq(ConditionCheck.chain_family_of(body), DataEnums.ChainFamily.MANGROVE)
	assert_true(ConditionCheck.holds(_family(DataEnums.ChainFamily.MANGROVE), body), "the island reads as the mangrove")
	assert_false(ConditionCheck.holds(_family(DataEnums.ChainFamily.COAST), body), "not the coast")
	var chino := await _join(body)
	assert_not_null(chino, "one talk and he joins")
	var heard: Array[StringName] = _npcs().last_heard
	assert_eq(heard.slice(0, 3), [&"el_chino_greet_roots_1", &"el_chino_greet_2", &"el_chino_greet_3"] as Array[StringName], "the roots' line, then the rest of his greeting")
	assert_true(heard.has(&"el_chino_join_1"))
	assert_true(shell.session.run_record.has_flag(&"companion_el_chino_alive"))
	assert_null(_npcs().body_of(CHINO), "nobody crouched there any more")
	if chino != null and chino.sprite != null:
		_assert_on_his_feet(chino)


func test_solo_crouched_in_the_scrub_with_his_plain_greeting() -> void:
	var run_seed: int = _seed(true)
	assert_gt(run_seed, 0, "a run seed whose lot stands him on the coast cay")
	var body := _shell(run_seed)
	await _land(COAST, 2)
	var standing := _npcs().body_of(CHINO)
	assert_not_null(standing, "the lot stood him on the coast cay")
	if standing == null:
		return
	assert_eq(shell.island.built.terrain.terrain_at(_cell_of(standing)), T.SCRUB, "in the scrub")
	assert_same(standing.sprite.texture, NpcLookData.waiting_frame_of(CHINO), "crouched")
	assert_same(NpcBody.portrait_of(standing.data), NpcLookData.frame_of(CHINO), "the talk panel shows him standing")
	assert_true(ConditionCheck.holds(_family(DataEnums.ChainFamily.COAST), body), "the island reads as the coast")
	assert_false(ConditionCheck.holds(_family(DataEnums.ChainFamily.MANGROVE), body))
	var chino := await _join(body)
	assert_not_null(chino, "one talk and he joins")
	assert_eq(_npcs().last_heard[0], &"el_chino_greet_1", "his greeting opens as before")
	assert_false(_npcs().last_heard.has(&"el_chino_greet_roots_1"))
	if chino != null and chino.sprite != null:
		_assert_on_his_feet(chino)


func test_solo_left_on_the_coast_cay_he_is_not_at_the_hideout() -> void:
	var run_seed: int = _seed(true)
	_shell(run_seed)
	await _land(COAST, 2)
	assert_not_null(_npcs().body_of(CHINO), "met on the coast cay")
	# The party sails on without talking to him.
	await _land(CHAIN, 3)
	assert_eq(shell.travel.history.current_id(), CHAIN)
	assert_null(_npcs().body_of(CHINO), "nobody stands at the hideout")
	var anchor: Vector2i = _hideout(3)
	assert_ne(anchor, NpcPlacement.NO_CELL, "the hideout stands")
	var found: Array[StringName] = []
	for pickup: Dictionary in shell.island.built.pickups:
		if pickup["group"] == HIDEOUT and _chebyshev(pickup["cell"], anchor) == 1:
			found.append(pickup["item_id"])
	found.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	assert_eq(found, STASH, "its can and jug lie beside the tarp")


func test_on_the_fourth_island_three_companions_keep_him_away() -> void:
	var run_seed: int = _seed(false)
	_shell(run_seed)
	var npcs := _npcs()
	# Two companions stood before the key: there is room for a third.
	npcs._stood_on[&"marisol"] = [1]
	npcs._stood_on[&"tania"] = [2]
	await _land(CHAIN, 4)
	assert_eq(shell.travel.history.current_index(), 4)
	assert_not_null(npcs.body_of(CHINO), "with two before him he hides here")
	# Three stood before it: the run's cap is met.
	npcs._stood_on.erase(CHINO)
	npcs._placements.erase(CHINO)
	npcs._stood_on[&"dayana"] = [3]
	await _land(CHAIN, 4)
	assert_null(npcs.body_of(CHINO), "a fourth companion never stands")
