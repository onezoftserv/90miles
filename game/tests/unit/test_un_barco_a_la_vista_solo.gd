extends GutTest
## un-barco-a-la-vista with exactly 1 player, offline (ui-shell "Telling a chain variant", "A landing line
## can be read"): the shipwreck reef lands the party two or three screens west of the freighter, and
## nothing on the way said there was one. The lone player says it once on landing, by the chain's own
## line, for as long as it takes to read; the ship is east of the landing on every seed, so the line
## tells the truth; a variant with no line of its own never says the standard's; and a chain without one
## says nothing, as before.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CARGUERO_SOLO: GDScript = preload("res://tests/unit/test_el_carguero_solo.gd")
const CHAIN: StringName = &"wreck_freighter"
const HULL: StringName = &"casco_carguero"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const SEEDS: Array[int] = [1, 2, 4, 5, 10, 38]
## Half a screen (640 px): what lies farther than this from the player is out of the picture.
const HALF_SCREEN_TILES: int = 20
const LINE_ES: String = "Allá pa'l este se ve un carguero trepao en el arrecife. Ahí adentro algo bueno tiene que quedar."
const LINE_EN: String = "Way over east there's a freighter up on the reef. There's got to be something good left in there."


## A catalog that holds one chain.
class OneChain:
	extends ContentCatalog
	var chain: ChainData

	func get_entry(type: StringName, entry_id: StringName) -> ContentData:
		return chain if type == &"chains" and entry_id == chain.id else null


var settings_path: String = UserTmp.path("test_un_barco_a_la_vista_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CARGUERO_SOLO._carguero_journey())


func after_each() -> void:
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_the_lone_player_says_there_is_a_ship_once() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	assert_eq(shell.travel.history.current_id(), CHAIN, "the lone player lands on the reef")
	if shell.travel.history.current_id() != CHAIN:
		return
	var body := shell.session.body(1)
	body.player_input.enabled = false
	await wait_physics_frames(2)
	var watch: VariantWatch = shell.hud.variant_watch
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [CHAIN] as Array[StringName], "told once, by the chain's name")
	assert_eq(watch.last_line, LINE_ES)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, LINE_ES)
		assert_eq(bubble.show_s, Libreta.reading_time(LINE_ES), "for as long as it takes to read")
	watch.step(60.0)
	await wait_physics_frames(5)
	assert_eq(watch.told.size(), 1, "never again on this island")


func test_the_ship_lies_east_and_out_of_the_picture_on_every_seed() -> void:
	var chain := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	for run_seed: int in SEEDS:
		var built: IslandLayout = IslandSource.reef_island(chain, 5, run_seed, GameState.content).built
		var bow: Vector2i = chain.hull.origin_from(built.poi_cells[HULL])
		var landing: Vector2i = built.landing_cells()[0]
		assert_gt(bow.x - landing.x, HALF_SCREEN_TILES, "seed %d: out of the picture, to the east" % run_seed)
		assert_gt(bow.x - landing.x, absi(bow.y - landing.y), "seed %d: east more than north or south" % run_seed)


func test_whose_line_it_is() -> void:
	var chain := ChainData.new()
	chain.id = &"prueba"
	chain.landing_line_es = "Un barco."
	chain.landing_line_en = "A ship."
	var silent := ChainVariantData.new()
	silent.id = &"callada"
	var speaking := ChainVariantData.new()
	speaking.id = &"habladora"
	speaking.landing_line_es = "Seis yates."
	chain.variants = [silent, speaking] as Array[ChainVariantData]
	var catalog := OneChain.new()
	catalog.chain = chain
	var layout := IslandLayoutData.new()
	layout.id = chain.id
	assert_eq(ChainVariants.landing_line(layout, "es", catalog), "Un barco.", "a standard island says its chain's")
	assert_eq(ChainVariants.landing_line(layout, "en", catalog), "A ship.")
	layout.set_meta(ChainVariants.META, speaking.id)
	assert_eq(ChainVariants.landing_line(layout, "es", catalog), "Seis yates.", "a variant says its own")
	layout.set_meta(ChainVariants.META, silent.id)
	assert_eq(ChainVariants.landing_line(layout, "es", catalog), "", "and with none it says nothing: there may be no ship there")


func test_the_line_in_both_languages_and_nobody_elses() -> void:
	var spoken: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"chains"):
		var chain := GameState.content.get_entry(&"chains", id) as ChainData
		if chain != null and not chain.landing_line("es").is_empty():
			spoken.append(chain.id)
	# pa-donde-queda: the keeper's house and the family's, out of the picture on nearly every landing too.
	# la-marea-avisada: and the last bar, whose tide has a clock.
	assert_eq(spoken, [&"final_sandbar", &"lighthouse_caridad", &"storm_family", CHAIN] as Array[StringName], "every other standard island says nothing, as before")
	var wreck := GameState.content.get_entry(&"chains", CHAIN) as ChainData
	assert_eq(wreck.landing_line("es"), LINE_ES)
	assert_eq(wreck.landing_line("en"), LINE_EN)
	var digits := RegEx.create_from_string("[0-9]")
	for line: String in [LINE_ES, LINE_EN]:
		assert_null(digits.search(line), "no digits in speech")
