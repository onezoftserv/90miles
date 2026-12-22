extends GutTest
## pa-donde-queda with exactly 1 player, offline (ui-shell "The way to the place"): what the player says
## on landing speaks of a place that is out of the picture on nearly every seed, so it says which way it
## lies, between two ways where it lies as far to one side as to the other, and walking that way brings
## the place into the picture. At the storm cay the lone player reads the hurricane's warning first and
## then where there is a house to ride it out in.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON_SOLO: GDScript = preload("res://tests/unit/test_el_ciclon_solo.gd")
const STORM: StringName = &"storm_family"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 11]
## The chains and variants whose line names a way (&"" the standard).
const PLACES: Dictionary[StringName, Array] = {
	&"lighthouse_caridad": [&"", &"apagado"],
	&"storm_family": [&"", &"hotel"],
	&"rock_colony": [&"cantera"],
	&"reef_traps": [&"hoyo"],
}
## What the picture shows round the player: half of 640 x 360, in tiles.
const VIEW: Vector2i = Vector2i(19, 11)
const STEPS: Dictionary[StringName, Vector2i] = {
	&"heading_north": Vector2i(0, -1), &"heading_south": Vector2i(0, 1), &"heading_east": Vector2i(1, 0), &"heading_west": Vector2i(-1, 0),
	&"heading_northeast": Vector2i(1, -1), &"heading_northwest": Vector2i(-1, -1), &"heading_southeast": Vector2i(1, 1), &"heading_southwest": Vector2i(-1, 1),
}

var settings_path: String = UserTmp.path("test_pa_donde_queda_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_the_lone_player_hears_of_the_storm_and_then_of_the_house() -> void:
	Journey.use(CICLON_SOLO.storm_journey())
	ChainVariants.pin(STORM, &"")
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return CICLON_SOLO.on_the_key(shell), LAND_S)
	assert_true(CICLON_SOLO.on_the_key(shell), "the lone player lands on the storm cay")
	if not CICLON_SOLO.on_the_key(shell):
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	WeatherManager.stop()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var hud := shell.hud
	await wait_until(func() -> bool: return not hud.hurricane_watch.told.is_empty(), LAND_S)
	assert_eq(hud.hurricane_watch.told, [HurricaneWatch.WARNED] as Array[StringName], "the warning first")
	var watch: VariantWatch = hud.variant_watch
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_true(watch.told.is_empty(), "not over it")
	var warning: Node = body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME))
	assert_not_null(warning, "the warning is over the player")
	if warning != null:
		warning.free()
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [STORM] as Array[StringName], "then the house")
	assert_true(watch.last_line.begins_with("Allá pa'l "), watch.last_line)
	assert_string_contains(watch.last_line, "hay una casa de tablas, con gente")
	assert_false(watch.last_line.contains(VariantWatch.HEADING), "the way is filled in")


func test_walking_the_way_it_names_brings_the_place_into_the_picture() -> void:
	var out: int = 0
	var held: int = 0
	for id: StringName in PLACES:
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		for face: StringName in PLACES[id]:
			ChainVariants.pin(id, face)
			for run_seed: int in SEEDS:
				var island := IslandSource.reef_island(chain, 4, run_seed, GameState.content)
				assert_string_contains(ChainVariants.landing_line(island.layout, "es"), VariantWatch.HEADING, "%s/%s names a way" % [id, face])
				var way: Vector2i = island.built.poi_cells[ChainVariants.signature_poi(island.layout)] - island.built.landing_cells()[0]
				held += 1
				if not _in_view(way):
					out += 1
				# A blue hole can lie the whole length of a long reef away: the way is still the way there.
				if face != &"hoyo":
					assert_true(_comes_into_view(way), "%s/%s seed %d: %s" % [id, face, run_seed, way])
	assert_gt(out * 10, held * 9, "out of the picture at the landing on nearly every seed: %d of %d" % [out, held])


func test_the_ways_have_words_in_both_languages() -> void:
	var words := HudText.load_default()
	for key: StringName in STEPS:
		assert_eq(VariantWatch.heading_key(STEPS[key] * 20), key)
		assert_false(words.line(key, "es").is_empty() or words.line(key, "en").is_empty(), "%s" % key)
	assert_eq(VariantWatch.heading_key(Vector2i(8, 17)), &"heading_south", "a little to one side is still south")
	assert_eq(VariantWatch.heading_key(Vector2i(22, 13)), &"heading_southeast", "and this is between the two")
	assert_eq(words.line(&"heading_southeast", "es"), "sureste")
	assert_eq(words.line(&"heading_southeast", "en"), "southeast")


static func _in_view(way: Vector2i) -> bool:
	return absi(way.x) <= VIEW.x and absi(way.y) <= VIEW.y


static func _comes_into_view(way: Vector2i) -> bool:
	for tiles: int in 90:
		if _in_view(way - STEPS[VariantWatch.heading_key(way)] * tiles):
			return true
	return false
