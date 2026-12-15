extends GutTest
## el-apagon with exactly 1 player, offline, through the game shell (island-generation "The resort's
## generator", "El apagón"; crafting-inventory "A fixed light"). On a line of the sandbar, the storm key
## and the final bar, pinned to the resort: the generator stands at the shed with a jug or two lying by
## it; the lone player pours a jug in at nightfall and reads that it started; the hotel's floor is lit
## and, standing in that light for a minute of the night, no feral dog comes within 5 tiles or hunts
## them; when the fuel runs out they read so and the light goes. With the apagón standing, a dog setting
## out after them away from the hotel cuts it; with no hunt, midnight does; they read "¡Se fue la luz!",
## and with Papo beside them the fix takes 5 s instead of 10, and they read "¡Llegó la luz!". Nothing
## needs a teammate.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at
# exit (the two name each other), as test_a_la_brasa.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const JAURIA_SOLO: GDScript = preload("res://tests/unit/test_la_jauria_solo.gd")
const CHAIN: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHELL: StringName = &"hotel_a_medio_hacer"
const SHED: StringName = &"planta_electrica"
const PIECE: StringName = &"el_apagon"
const FUEL: StringName = &"bidon"
const PAPO: StringName = &"papo"
const GENERATOR_NODE: String = "Generator_planta_electrica"
const RUN_SEED: int = 1
const LAND_S: float = 20.0
const STEP_S: float = 0.1
const TILE: float = 16.0
## Seconds after dawn: midnight, 120 s into the night.
const MIDNIGHT_S: float = 540.0
var settings_path: String = UserTmp.path("test_el_apagon_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(CHAIN, HOTEL)


func after_each() -> void:
	SetPieceSites.hold_off()
	CreaturePosts.left_out.clear()
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the resort at dawn, creatures standing, the sky's clock stopped, the lone player's
# input, frames and meters off and every creature's frames off (the test steps the dogs as the host's
# frames would). Null when the travel did not land there.
func _at_the_resort() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	if not CICLON_SOLO.on_the_key(shell):
		return null
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	JAURIA_SOLO._freeze_creatures(shell)
	return shell


static func _generator(shell: GameShell) -> Generator:
	return shell.session.get_node_or_null(GENERATOR_NODE) as Generator


static func _anchor(shell: GameShell) -> Vector2:
	return IslandLayout.cell_center(shell.island.built.poi_cells[SHELL])


static func _fixed(shell: GameShell) -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(shell.session):
		if spot.source == LightSpot.Source.FIXED:
			found.append(spot)
	return found


# Pick-ups of `item_id` lying within `tiles` of `at`.
static func _lying(shell: GameShell, item_id: StringName, at: Vector2, tiles: float) -> int:
	var count: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == item_id and item.global_position.distance_to(at) <= tiles * TILE:
			count += 1
	return count


# The lone player beside the generator with a full jug pours it in at nightfall.
func _start_at_nightfall(shell: GameShell, generator: Generator) -> void:
	var body := shell.session.body(1)
	body.global_position = generator.global_position + Vector2(0.0, TILE)
	body.inventory.add(FUEL, 1)
	JAURIA_SOLO._to_phase(shell, DayClock.NIGHT_START_S)
	generator.use(body)


# One step of 0.1 s for the dogs, the lone player and the generator, as the host's frames would.
static func _step(shell: GameShell, generator: Generator) -> void:
	for dog: Creature in JAURIA_SOLO._dogs(shell):
		dog.advance(STEP_S)
	shell.session.body(1).advance(STEP_S)
	generator.advance(STEP_S)


func test_solo_poured_at_nightfall_the_hotel_is_lit_the_dogs_keep_off_and_the_fuel_runs_out() -> void:
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	var generator := _generator(shell)
	assert_not_null(generator, "the shed stands its generator")
	if generator == null:
		return
	assert_gte(_lying(shell, FUEL, generator.global_position, 3.0), 1, "a jug or two lies at the shed")
	var body := shell.session.body(1)
	body.global_position = generator.global_position + Vector2(0.0, TILE)
	assert_eq(generator.prompt_id_for(body), &"generator_no_fuel")
	_start_at_nightfall(shell, generator)
	assert_true(LightKeeper.of(shell.session).lit_now(), "nightfall")
	assert_eq(generator.state, Generator.State.RUNNING)
	assert_eq(body.inventory.count_id(FUEL), 0, "the jug went in")
	assert_string_contains(shell.hud.note_label.shown_text(), "¡Arrancó! El hotel tiene luz")
	await wait_physics_frames(2)
	var spots: Array[LightSpot] = _fixed(shell)
	assert_eq(spots.size(), 1, "the hotel is lit")
	if spots.size() == 1:
		assert_eq(spots[0].global_position, _anchor(shell), "on the middle of its floor")
	body.global_position = _anchor(shell)
	var world: CreatureWorld = JAURIA_SOLO._world(shell)
	assert_true(world.is_sheltered(body), "in its light the lone player is sheltered")
	var dogs: Array[Creature] = JAURIA_SOLO._dogs(shell)
	assert_gte(dogs.size(), 3, "the pack is at the shed")
	var lit: int = 0
	var hunted: int = 0
	for i: int in 600:
		_step(shell, generator)
		hunted += JAURIA_SOLO._hunting(shell, body)
		for dog: Creature in dogs:
			if dog.position.distance_to(_anchor(shell)) < 5.0 * TILE:
				lit += 1
	assert_eq(lit, 0, "a minute of the night: no dog within 5 tiles of the lit hotel")
	assert_eq(hunted, 0, "and none hunts the player in its light")
	assert_eq(generator.state, Generator.State.RUNNING, "no apagón this stay")
	generator.fuel_s = 1.0
	generator.advance(1.5)
	assert_eq(generator.state, Generator.State.OFF, "out of fuel")
	assert_string_contains(shell.hud.note_label.shown_text(), "Se acabó el combustible")
	await wait_physics_frames(2)
	assert_eq(_fixed(shell).size(), 0, "the light went with it")


func test_solo_a_dog_setting_out_after_the_player_cuts_the_light() -> void:
	SetPieceSites.pin(PIECE, true)
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	var generator := _generator(shell)
	assert_not_null(generator)
	if generator == null:
		return
	assert_not_null(generator.outage, "the apagón stands this stay")
	_start_at_nightfall(shell, generator)
	assert_eq(generator.state, Generator.State.RUNNING)
	var body := shell.session.body(1)
	var spot: Vector2i = JAURIA_SOLO._hunt_spot(shell)
	assert_ne(spot, Vector2i(-1, -1), "a roomy spot 4 to 7 tiles from the dens, out of every light")
	if spot.x < 0:
		return
	body.global_position = IslandLayout.cell_center(spot)
	var cut_at_hunt: bool = false
	for i: int in 300:
		var hunting: bool = JAURIA_SOLO._hunting(shell, body) > 0
		_step(shell, generator)
		if generator.state == Generator.State.CUT:
			cut_at_hunt = hunting or JAURIA_SOLO._hunting(shell, body) > 0
			break
	assert_eq(generator.state, Generator.State.CUT, "the pack set out and the light went")
	assert_true(cut_at_hunt, "while a dog hunts the player")
	assert_lt(shell.session.climate.time_of_day_s, MIDNIGHT_S, "before midnight")
	assert_string_contains(shell.hud.note_label.shown_text(), "¡Se fue la luz!")
	await wait_physics_frames(2)
	assert_eq(_fixed(shell).size(), 0, "the hotel is dark")


func test_solo_with_no_hunt_midnight_cuts_it_and_papo_halves_the_fix() -> void:
	SetPieceSites.pin(PIECE, true)
	var shell: GameShell = await _at_the_resort()
	assert_not_null(shell)
	if shell == null:
		return
	var generator := _generator(shell)
	assert_not_null(generator)
	if generator == null:
		return
	_start_at_nightfall(shell, generator)
	var body := shell.session.body(1)
	generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.RUNNING, "nightfall, nobody hunted")
	# The sky is stopped: its clock turns to midnight and its climate is written as its frame would.
	var clock: DayClock = WeatherManager.sky.clock
	clock.set_time(MIDNIGHT_S, clock.day)
	shell.session.climate.time_of_day_s = clock.time_of_day_s
	assert_eq(shell.session.climate.phase, DataEnums.DayPhase.NIGHT)
	generator.advance(STEP_S)
	assert_eq(generator.state, Generator.State.CUT, "the apagón at midnight")
	assert_string_contains(shell.hud.note_label.shown_text(), "Ni en un cayo perdío se escapa uno del apagón.")
	assert_eq(generator.prompt_id_for(body), &"fix_generator")
	assert_almost_eq(generator.hold_time_for(body), 10.0, 0.0001, "alone, 10 s")
	var keeper := CompanionKeeper.of(shell.session)
	keeper.join_later(PAPO, generator.global_position + Vector2(8.0, 0.0))
	await wait_physics_frames(3)
	var papo := keeper.body_of(PAPO)
	assert_not_null(papo, "Papo stands beside the generator")
	if papo == null:
		return
	papo.global_position = generator.global_position + Vector2(8.0, 0.0)
	assert_almost_eq(generator.hold_time_for(body), 5.0, 0.0001, "with Papo, 5 s")
	generator.use(body)
	assert_eq(generator.state, Generator.State.RUNNING, "fixed")
	assert_string_contains(shell.hud.note_label.shown_text(), "¡Llegó la luz!")
	await wait_physics_frames(2)
	assert_eq(_fixed(shell).size(), 1, "the hotel is lit again")
