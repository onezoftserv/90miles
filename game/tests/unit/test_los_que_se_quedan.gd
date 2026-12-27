extends GutTest
## los-que-se-quedan (content-data "Stay data"; island-generation "The chair on the family's porch";
## endings-progression "Los que se quedan"): the family's house names a stay, the content check reports a
## broken one, the chair's cell is open ground a player can walk to on a hundred storm keys, staying is an
## ending of its own right after Devuelto, with a line for every companion who can join and one plate for
## the lost, and a run that stayed is counted without moving the Experiencia level. The runs are in
## test_los_que_se_quedan_solo.gd and test_los_que_se_quedan_net.gd.

const HOUSE: StringName = &"casa_de_la_familia"
const CHAIN: StringName = &"storm_family"
const STAYS: int = DataEnums.Ending.SE_QUEDARON
const E := EndingRoleData.NpcEndState
## Runs whose storm key is generated for the chair's cell.
const SEEDS: int = 100
const ISLAND: int = 5
const LINE_MAX: int = 180


func _house() -> PoiData:
	return GameState.content.get_entry(&"pois", HOUSE) as PoiData


func test_the_house_names_its_stay_and_nothing_else_does() -> void:
	var stay: StayData = _house().stay
	assert_not_null(stay)
	assert_eq(stay.needs_flags, [&"huracan_paso", &"cama_familia_dormida"] as Array[StringName])
	assert_eq(stay.hold_s, 4.0)
	for id: StringName in GameState.content.list_ids(&"pois"):
		if id != HOUSE:
			assert_null((GameState.content.get_entry(&"pois", id) as PoiData).stay, String(id))
	var words := HudText.load_default()
	assert_eq("%s %s" % [words.prompt_verb(StayChair.PROMPT, "es"), words.prompt_label(StayChair.PROMPT, "es")], "Quedarse a vivir aquí (se acaba el viaje)")
	for key: StringName in [StayChair.SAID, StayChair.SAID_OTHER, StayChair.TAKEN_BACK, StayChair.TAKEN_BACK_OTHER]:
		for locale: String in ["es", "en"]:
			assert_ne(words.line(key, locale), "", "%s %s" % [key, locale])


func test_the_content_check_reports_a_broken_stay() -> void:
	var poi := PoiData.new()
	poi.stay = StayData.new()
	poi.stay.hold_s = 0.0
	poi.stay.within_tiles = 0.0
	var errors: PackedStringArray = ContentValidator._check_stay("x", poi)
	assert_eq(errors.size(), 4, "the hold, the reach, the flags and the cells")
	assert_eq(ContentValidator._check_stay("x", _house()).size(), 0)


func test_the_chair_stands_on_open_ground_beside_the_house_on_every_key() -> void:
	ChainVariants.pin(CHAIN, &"")
	for run_seed: int in range(1, SEEDS + 1):
		var built: IslandLayout = _key(run_seed)
		assert_not_null(built, "seed %d" % run_seed)
		if built == null:
			break
		var house: Vector2i = built.poi_cells[HOUSE]
		var cell: Vector2i = StayChair.cell_for(_house().stay, built, house)
		if cell == house or not built.is_open_ground(cell) or not built.reachable_from(built.landing_cells()[0]).has(cell):
			fail_test("seed %d: the chair at %s, the house at %s" % [run_seed, cell, house])
	ChainVariants.unpin_all()
	assert_true(true, "looked at %d keys" % SEEDS)


func _key(run_seed: int) -> IslandLayout:
	var found: GeneratedIsland = IslandSource.reef_island(GameState.content.get_entry(&"chains", CHAIN) as ChainData, ISLAND, run_seed, GameState.content)
	return IslandLayout.build(found.layout) if found != null else null


func test_staying_is_picked_after_devuelto_and_before_everything_else() -> void:
	var none: int = EndingScene.NONE
	assert_eq(EndingScene.pick(false, false, 1, 0, 0, 0, none, true), STAYS, "a lone player")
	assert_eq(EndingScene.pick(false, false, 3, 2, 1, 1, DataEnums.Ending.EL_NINO, true), STAYS, "whoever is with them")
	assert_eq(EndingScene.pick(false, true, 1, 0, 0, 0, none, true), DataEnums.Ending.DEVUELTO)
	assert_eq(EndingScene.pick(false, false, 0, 0, 0, 2, none, true), none, "nobody alive stays")
	assert_eq(EndingScene.pick(false, false, 1), none, "and nobody stays by dying")


func test_every_companion_has_a_line_at_the_table() -> void:
	var plain: Array[Dictionary] = EndingScene.pages(STAYS, GameState.content, "es")
	assert_eq(plain[0]["text"], "Los que se quedan.")
	assert_eq(plain.size(), 5, "nobody lost, nobody along")
	var asked: int = 0
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var npc := GameState.content.get_entry(&"npcs", id) as NpcData
		if npc.companion == null:
			continue
		asked += 1
		var fates: Dictionary[StringName, int] = {id: E.ARRIVED}
		for locale: String in ["es", "en"]:
			var with: Array[Dictionary] = EndingScene.pages(STAYS, GameState.content, locale, fates)
			assert_eq(with.size(), plain.size() + 1, "%s has a line (%s)" % [id, locale])
			for page: Dictionary in with:
				assert_lt((page["text"] as String).length(), LINE_MAX, page["text"])
		fates[id] = E.DIED
		assert_eq(EndingScene.pages(STAYS, GameState.content, "es", fates).size(), plain.size() + 1, "%s lost: the plate" % id)
	assert_gt(asked, 8)
	assert_eq(EndingScene.pages(STAYS, GameState.content, "es", {}, EndingScene.NO_VESSEL, 1).size(), plain.size() + 1, "a dead teammate's plate")


func test_the_picture_has_rosita_and_no_vessel() -> void:
	var art: EndingArtData = EndingArtData.of(STAYS)
	assert_not_null(art)
	assert_eq(art.problems(), PackedStringArray())
	assert_eq(art.hosts, [&"rosita"] as Array[StringName])
	var summary := RunSummary.new()
	summary.ending_id = STAYS
	summary.entries = [{"name": "Yuni", "dead": false, "peer": 1}, {"name": "Papo", "dead": true, "peer": 2}] as Array[Dictionary]
	var picture := EndingPicture.new()
	add_child_autofree(picture)
	picture.build(art, summary, GameState.content)
	assert_eq(picture.figures().size(), 1, "the living player")
	assert_not_null(picture.find_child("Host0", true, false), "Rosita on her porch")
	assert_eq(picture.chair_places.size(), 1, "one chair nobody sits in")


func test_a_run_that_stayed_is_counted_and_moves_no_level() -> void:
	var path: String = UserTmp.path("test_los_que_se_quedan_perfil.cfg")
	var perfil := Perfil.new(path)
	perfil.experiencia_level = 3
	assert_eq(perfil.keep_run(false, 5, true), 3, "neither a loss")
	assert_eq(perfil.runs, 1)
	assert_eq(perfil.landings, 0, "nor a landing")
	assert_eq(perfil.keep_run(false, 5), 4, "a loss still eases")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
