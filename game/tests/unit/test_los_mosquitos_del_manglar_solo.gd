extends GutTest
## los-mosquitos-del-manglar with exactly 1 player, offline (no hosting, no port, no second peer),
## through the game shell (creatures-ai "Mosquitoes over the mangrove's hammock"). On a line of the
## sandbar, the mangrove key (its standard look) and a reef, the island's creatures on and the sky's
## clock stopped, the phases are applied by hand: at dusk one mosquito cloud rises over the hammock's
## anchor; ten seconds in it cost the lone player 5 energy and 5 Ánimo and no health, a step out of it
## costs nothing, and night sends it away. A fire burning when dusk comes means no cloud that dusk, and
## the next dusk without a fire brings it back. On the sandbar the dusk clouds stand over the brush
## only, and the hammock's rule raises nothing.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const FIRE_SCENE: PackedScene = preload("res://scenes/structures/fire.tscn")
const MANGLAR_SOLO: GDScript = preload("res://tests/unit/test_el_manglar_solo.gd")
const P := DataEnums.DayPhase
const CHAIN: StringName = &"mangrove_maze"
const HAMMOCK: StringName = &"hamaca_dura"
const MOSQUITOES: StringName = &"mosquitos"
## The spawner's key for the mosquitoes' second rule (the hammock's).
const HAMMOCK_RULE_KEY: String = "mosquitos:1"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
var settings_path: String = UserTmp.path("test_los_mosquitos_del_manglar_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(MANGLAR_SOLO._manglar_journey())
	ChainVariants.pin(CHAIN, &"")


func after_each() -> void:
	ChainVariants.unpin(CHAIN)
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the sandbar with the island's creatures on and the lone player's input off.
func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = true
	return shell


# The solo shell travelled on to the mangrove key, or null when it did not land there.
func _on_the_mangrove() -> GameShell:
	var shell := _shell()
	assert_eq(shell.travel.next_id(), CHAIN)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	return shell


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


static func _hammock_anchor(spawner: CreatureSpawner) -> Vector2i:
	for poi: Dictionary in spawner.island_pois():
		if poi.get("id", &"") == HAMMOCK:
			return poi["anchor"]
	return Vector2i(-1, -1)


func test_solo_dusk_raises_one_cloud_over_the_hammock_that_bites_till_night() -> void:
	var shell: GameShell = await _on_the_mangrove()
	assert_not_null(shell, "the lone player lands on the mangrove key")
	if shell == null:
		return
	var spawner := _spawner(shell)
	assert_eq(spawner.creatures(MOSQUITOES).size(), 0, "no cloud by day")
	spawner.apply_phase(P.DUSK)
	var clouds := spawner.creatures(MOSQUITOES)
	assert_eq(clouds.size(), 1, "one cloud at dusk")
	if clouds.is_empty():
		return
	var cloud: Creature = clouds[0]
	var anchor: Vector2i = _hammock_anchor(spawner)
	assert_eq(cloud.cell(), anchor, "over the hammock's anchor")
	assert_eq(shell.island.built.terrain.terrain_at(cloud.cell()), DataEnums.Terrain.HAMMOCK, "on the hardwood ground")
	var body := shell.session.body(1)
	body.global_position = cloud.position
	var energy: float = body.meters.energy
	var morale: float = body.meters.morale
	var health: float = body.meters.health
	for i: int in 10:
		cloud.advance(1.0)
	assert_eq((cloud.brain as GasCloud).state_name(), &"BITE")
	assert_almost_eq(body.meters.energy, energy - 5.0, 0.2, "0.5 energy a second")
	assert_almost_eq(body.meters.morale, morale - 5.0, 0.2, "0.5 Ánimo a second")
	assert_eq(body.meters.health, health, "and no health")
	body.global_position = cloud.position + Vector2(4.0 * CreatureNav.TILE, 0.0)
	energy = body.meters.energy
	cloud.advance(1.0)
	assert_eq((cloud.brain as GasCloud).state_name(), &"HOVER", "four tiles off, left alone")
	assert_eq(body.meters.energy, energy)
	spawner.apply_phase(P.NIGHT)
	await wait_process_frames(1)
	assert_eq(spawner.creatures(MOSQUITOES).size(), 0, "night sends it away")


func test_solo_a_fire_burning_at_dusk_keeps_the_cloud_down_that_dusk() -> void:
	var shell: GameShell = await _on_the_mangrove()
	assert_not_null(shell, "the lone player lands on the mangrove key")
	if shell == null:
		return
	var spawner := _spawner(shell)
	var anchor: Vector2i = _hammock_anchor(spawner)
	var fire := FIRE_SCENE.instantiate() as Node2D
	fire.position = IslandLayout.cell_center(anchor + Vector2i(1, 0))
	shell.session.add_child(fire)
	fire.call(&"light")
	fire.set_physics_process(false)
	spawner.apply_phase(P.DUSK)
	assert_eq(spawner.creatures(MOSQUITOES).size(), 0, "a fire at the camp: no cloud")
	spawner.apply_phase(P.NIGHT)
	fire.free()
	spawner.apply_phase(P.DAWN)
	# The night's creatures sent away at dawn are freed at the frame's end.
	await wait_process_frames(2)
	spawner.apply_phase(P.DUSK)
	assert_eq(spawner.creatures(MOSQUITOES).size(), 1, "the next dusk with no fire: the cloud again")


func test_solo_the_sandbar_keeps_its_brush_clouds() -> void:
	var shell := _shell()
	var spawner := _spawner(shell)
	spawner.apply_phase(P.DUSK)
	assert_false(spawner._live.has(HAMMOCK_RULE_KEY), "the hammock's rule raises nothing on the sandbar")
	var clouds := spawner.creatures(MOSQUITOES)
	assert_between(clouds.size(), 1, 2, "the brush's one or two clouds")
	for cloud: Creature in clouds:
		assert_eq(shell.island.built.terrain.terrain_at(cloud.cell()), DataEnums.Terrain.SCRUB, "over the brush")
