extends GutTest
## la-cama with exactly 1 player, offline, through the game shell: no hosting, no port, no second peer
## (survival-meters "A day in the family's bed"; island-generation "A bed in a house"; npcs-dialogue
## "Rosita and the bed"; weather-daynight "The night goes faster while the party sleeps"). On a line of
## the sandbar, the storm key and the final bar, the lone player finds the family's bed on the house's
## middle cell, under its roof, and none on a storm key that drew the resort. The bed is closed while
## the hurricane is warned and while it blows, with its line, and Rosita offers it only after. Then a
## beaten player lies in it, sleeps a whole day of the island's clock at the faster pace, and gets up
## restored, with the waking line, the run's flag and Rosita's invitation to stay. The rest keeper is
## stepped by hand and its rate goes to a recorder, never the engine.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON := preload("res://tests/unit/test_el_ciclon_solo.gd")
const BOTE := preload("res://tests/unit/test_el_bote_amarrado_solo.gd")
const S := RestKeeper.State
const N := RestKeeper.Note
const CHAIN: StringName = &"storm_family"
const HOUSE: StringName = &"casa_de_la_familia"
const SLEPT_FLAG: StringName = &"cama_familia_dormida"
const OFFER: StringName = &"rosita_after_cama"
const INVITATION: StringName = &"rosita_cama_quedense"
const RUN_SEED: int = 1
const LAND_S: float = 20.0
## Seconds of the warning, then of the storm (weather/huracan.tres).
const WARNING_S: float = 150.0
const STORM_S: float = 240.0
## Talks in which Rosita says each line of one of her chats once (her longest has seven).
const TALKS: int = 7
var settings_path: String = UserTmp.path("test_la_cama_solo_settings.cfg")
var rates: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	rates.clear()
	Journey.use(CICLON.storm_journey())
	# el-hotel: the family's storm key, whatever the run seed draws.
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the storm key with the sky's clock stopped (the test turns it), an empty bag and the
# rest keeper stepped by hand. Null when the travel did not land there.
func _on_the_key() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON.on_the_key(shell), LAND_S)
	if not CICLON.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var keeper := _keeper(shell)
	if keeper != null:
		keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
		keeper.set_physics_process(false)
	return shell


static func _keeper(shell: GameShell) -> RestKeeper:
	return shell.session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


static func _bed(shell: GameShell) -> Bed:
	return shell.session.get_node_or_null(NodePath(Bed.NAME_PREFIX + String(HOUSE))) as Bed


# The sky, the lone player's meters and the rest keeper `seconds` on, a second at a time.
static func _day(shell: GameShell, keeper: RestKeeper, seconds: float) -> void:
	var sky: WorldSky = CICLON.sky_of(shell)
	var body := shell.session.body(1)
	for i: int in roundi(seconds):
		sky.advance(1.0)
		body.meters.tick(1.0, body._meter_context())
		keeper.step(1.0)


func test_the_familys_bed_stands_on_the_house_under_its_roof() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "landed on the storm key")
	if shell == null:
		return
	var bed := _bed(shell)
	assert_not_null(bed, "the session holds Bed_casa_de_la_familia")
	if bed == null:
		return
	var built: IslandLayout = shell.island.built
	var house: Vector2i = built.poi_cells.get(HOUSE, Vector2i(-1, -1))
	assert_eq(CreatureNav.cell_of(bed.position), house, "on the house's middle cell")
	assert_true(built.hut_cells.has(house), "under the island's roof")
	assert_eq(bed.prompt_id, &"lie_in_bed")
	assert_almost_eq(bed.hold_time_s, 1.0, 0.0001, "a 1 s hold")
	var words := HudText.load_default()
	assert_eq("%s %s" % [words.prompt_verb(bed.prompt_id, "es"), words.prompt_label(bed.prompt_id, "es")], "Acostarse en la cama de la familia")
	assert_eq("%s %s" % [words.prompt_verb(bed.prompt_id, "en"), words.prompt_label(bed.prompt_id, "en")], "Lie down in the family's bed")
	assert_eq(bed.look(), Bed.LOOK_MADE, "made, the net knotted up")
	var me := shell.session.body(1)
	assert_true(bed.usable_by(me), "offered to the lone player")
	me.rest_state = PlayerBody.REST_BED
	assert_false(bed.usable_by(me), "hidden while they lie in it")
	me.rest_state = 0
	var beds: int = 0
	for node: Node in shell.session.get_children():
		if node is Bed:
			beds += 1
	assert_eq(beds, 1, "one bed on the island")


func test_no_bed_on_a_storm_key_that_drew_the_resort() -> void:
	ChainVariants.pin(CHAIN, &"hotel")
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "landed on the storm key")
	if shell == null:
		return
	assert_false(shell.island.built.poi_cells.has(HOUSE), "the resort has no family's house")
	for node: Node in shell.session.get_children():
		assert_false(node is Bed, "%s: no bed at the hotel" % node.name)


func test_closed_while_the_hurricane_is_on_then_a_day_in_it_restores_the_lone_player() -> void:
	var shell: GameShell = await _on_the_key()
	assert_not_null(shell, "landed on the storm key")
	if shell == null:
		return
	var keeper := _keeper(shell)
	var bed := _bed(shell)
	assert_not_null(keeper, "the island's rest keeper")
	assert_not_null(bed, "the family's bed")
	if keeper == null or bed == null:
		return
	var me := shell.session.body(1)
	var hurricane := HurricaneKeeper.of(shell.session)
	assert_true(hurricane.is_warned(), "warned at the landing")
	assert_eq(BOTE._talk(shell).size() > 0, true, "she greets them")
	var before: Array[StringName] = BOTE._talks(shell, TALKS)
	assert_does_not_have(before, OFFER, "no bed offered while it is warned")
	me.global_position = bed.global_position
	bed.use(me)
	assert_eq(bed.asked, 1, "the hold reached the keeper")
	assert_eq(keeper.state_of(1), S.AWAKE, "the bed is closed")
	assert_eq(keeper.last_note, N.BED_STORM)
	assert_eq(keeper.overlay.line_shown(), "Con el ciclón encima no se acuesta nadie.")
	CICLON._turn(shell, WARNING_S + 1.0)
	assert_true(hurricane.is_blowing(), "it blows")
	keeper.last_note = N.NONE
	bed.use(me)
	assert_eq(keeper.state_of(1), S.AWAKE, "nor while it blows")
	assert_eq(keeper.last_note, N.BED_STORM)
	CICLON._turn(shell, STORM_S)
	assert_false(hurricane.sea_closed(), "it passed")
	var after: Array[StringName] = BOTE._talks(shell, TALKS)
	assert_has(after, OFFER, "after it, one of her lines offers the bed")
	assert_does_not_have(after, INVITATION, "no invitation before anyone slept in it")
	# A beaten player lies in it and nothing wakes them.
	me.meters.health = 40.0
	me.meters.thirst = 30.0
	me.meters.hunger = 20.0
	me.meters.energy = 10.0
	me.meters.set_status(DataEnums.Status.BLEEDING, true)
	me.meters.set_status(DataEnums.Status.SUNBURN, true)
	me.global_position = bed.global_position
	bed.use(me)
	assert_eq(keeper.state_of(1), S.BED, "after the storm the same hold lies them down")
	assert_eq(me.rest_state, PlayerBody.REST_BED)
	assert_eq(bed.look(), Bed.LOOK_SLEPT, "the net let down over the sleeper")
	var look := me.get_node_or_null(^"Look") as PlayerLook
	assert_not_null(look, "the lone player's look")
	if look != null:
		look.step(0.016)
		assert_false(look.sprite.visible, "the bed's sleeper is them: their body is not drawn beside it")
		assert_false(look.shadow.visible)
	var clock_at: float = shell.session.climate.time_of_day_s
	assert_almost_eq(keeper.bed_until_s, clock_at, 0.001, "they get up at the same hour the next day")
	keeper.step(0.1)
	assert_eq(rates.back(), keeper.tuning.sleep_rate, "the party sleeps: the faster pace")
	_day(shell, keeper, 719.0)
	assert_eq(keeper.state_of(1), S.BED, "not before the whole day")
	assert_almost_eq(me.meters.thirst, 30.0, 0.001, "cared for: thirst held")
	assert_almost_eq(me.meters.hunger, 20.0, 0.001, "and hunger")
	_day(shell, keeper, 1.0)
	assert_eq(keeper.state_of(1), S.AWAKE, "up after a whole day")
	assert_eq(keeper.last_note, N.WOKE_BED)
	assert_eq(keeper.overlay.line_shown(), "Dormiste un día entero en la cama de la familia. Te levantas de paquete.")
	assert_almost_eq(me.meters.health, me.meters.health_max, 0.0001, "health to its maximum")
	assert_almost_eq(me.meters.thirst, SurvivalMeters.MAX_VALUE, 0.0001)
	assert_almost_eq(me.meters.hunger, SurvivalMeters.MAX_VALUE, 0.0001)
	assert_almost_eq(me.meters.energy, SurvivalMeters.MAX_ENERGY, 0.0001)
	assert_false(me.meters.has_status(DataEnums.Status.BLEEDING), "no bleed")
	assert_false(me.meters.has_status(DataEnums.Status.SUNBURN), "no sunburn")
	assert_true(shell.session.run_record.has_flag(SLEPT_FLAG), "the run remembers it")
	keeper.step(0.1)
	assert_eq(rates.back(), 1.0, "up: time runs as it did")
	assert_eq(bed.look(), Bed.LOOK_MADE)
	if look != null:
		look.step(0.016)
		assert_true(look.sprite.visible, "up: drawn again")
	var talk: Array[StringName] = BOTE._talk(shell)
	assert_false(talk.is_empty(), "she talks")
	if not talk.is_empty():
		assert_has(talk, INVITATION, "she asks them to stay")
		assert_eq(talk.back(), &"rosita_silla", "and her talk ends on the chair (los-que-se-quedan)")
	assert_eq(shell.travel.history.current_id(), CHAIN, "her words change nothing in the run")
