extends GutTest
## lo-nunca-leido: texts that no run had shown yet, held against the moment they come at. What wakes a player whose
## raft is gone; no line in the water under a red tide; the map's card with its hint; whose grave it is; the men on
## the water bikes who hear a racket; the last island's landing words. With exactly 1 player, offline, no port.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const JET_SKI: CreatureData = preload("res://resources/creatures/jet_ski.tres")
const MAP: StringName = &"mapa_sin_norte"
const DAY_S: float = 60.0

var settings_path: String = UserTmp.path("test_lo_nunca_leido_settings.cfg")
var shell: GameShell
var session: CoopSession
var me: PlayerBody
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	session = shell.session
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	await wait_physics_frames(3)
	me.set_physics_process(false)


# --- the rest ----------------------------------------------------------------------------------------------

func test_solo_whoever_waited_beside_a_raft_that_is_gone_is_told_so() -> void:
	await _run()
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var keeper := session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	keeper.rate_sink = func(_rate: float) -> void: pass
	keeper.set_physics_process(false)
	var site := session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	site.built = true
	assert_true(Objective.leaving_waits(session), "a boat on watch sees the launch by day")
	me.global_position = session.to_global(IslandLayout.cell_center(shell.travel.island.built.shelter_cells[0]))
	assert_eq(keeper.rest_for(1), RestKeeper.Note.NONE)
	keeper.step(0.1)
	assert_eq(keeper.state_of(1), RestKeeper.State.WAIT)
	site.built = false
	keeper.step(0.1)
	assert_eq(keeper.state_of(1), RestKeeper.State.AWAKE)
	assert_eq(keeper.last_note, RestKeeper.Note.WOKE_LEFT, "not 'the coast is clear, to the raft'")
	var said: String = words.line(RestKeeper.NOTE_KEYS[RestKeeper.Note.WOKE_LEFT], "es")
	assert_string_contains(said, "no queda en qué salir")
	assert_false(said.contains("balsa"))


# --- the jobs ----------------------------------------------------------------------------------------------

func test_solo_nobody_is_told_to_fish_under_a_red_tide() -> void:
	await _run()
	var jobs: ShoreJobs = shell.hud.shore_jobs
	jobs.set_process(false)
	jobs.busy = Callable()
	var site := session.get_node(^"RaftSite") as BuildSite
	site.put_in(site.recipe.inputs)
	site.work(1.0)
	await wait_process_frames(2)
	assert_gte(me.inventory.capability_slot(DataEnums.Capability.LINE_FISH), 0, "the fisherman holds his line")
	session.run_record.set_flag(MareaRoja.FLAG)
	for i: int in ceili(300.0 / ShoreJobs.MAX_FRAME_S) + 1:
		jobs.notice.clear()
		jobs.step(ShoreJobs.MAX_FRAME_S)
	assert_true(jobs.told.has(ShoreJobs.Job.DRINK), "there is still work to tell")
	assert_false(jobs.told.has(ShoreJobs.Job.FISH), "but what bites today is poison")


# --- the card and the grave --------------------------------------------------------------------------------

func test_the_maps_card_gives_the_hint_its_note_gave() -> void:
	var item := GameState.content.get_entry(&"items", MAP) as ItemData
	assert_string_contains(item.description_es, SecretHunt.SLOT, "the data keeps the slot")
	var secret := SecretTuning.standard()
	for locale: String in ["es", "en"]:
		var card: String = ItemCardText.build(item, null, null, load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning, words, locale).text()
		assert_false(card.contains("{") or card.contains("}"), card)
		assert_string_contains(card.replace("\n", " "), secret.hint_for(secret.compass_spot_kind, locale), "the hint is in it: %s" % card)


func test_solo_the_graves_prompt_says_whose_it_is() -> void:
	await _run()
	var keeper := Entierro.of(session)
	var grave := keeper.place(&"tomas", me.position + Vector2(16.0, 0.0), true)
	assert_not_null(grave)
	if grave == null:
		return
	assert_eq(grave.prompt_target(me, "es"), "la tumba del Viejo Tomás")
	assert_eq(" ".join(InteractPrompt.head_parts(grave, me, "E", words, "es")), "[E] Cavar la tumba del Viejo Tomás", "with his name on it")


# --- the shout and the landing ----------------------------------------------------------------------------

func test_the_men_on_the_water_bikes_say_what_they_heard() -> void:
	var noise: int = PatrolData.ALERT_CAUSES.find(&"noise")
	for locale: String in ["es", "en"]:
		var ways: PackedStringArray = PatrolLook.ways_for(JET_SKI.patrol, locale, true, noise)
		assert_gte(ways.size(), 3, "in several ways")
		for way: String in ways:
			assert_string_contains(way, "bulla" if locale == "es" else "racket")
			assert_false(PatrolLook.ways_for(JET_SKI.patrol, locale, true, 0).has(way), "said of a noise only")


func test_the_last_islands_landing_words_name_no_raft() -> void:
	var chain := GameState.content.get_entry(&"chains", &"final_sandbar") as ChainData
	var said: PackedStringArray = [chain.landing_line_es, chain.landing_line_en]
	for variant: ChainVariantData in chain.variants:
		said.append_array([variant.landing_line_es, variant.landing_line_en])
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"voz_propia") as DialogueData).states:
		if String(state.state).begins_with("llegada_final_sandbar"):
			for way: DialogueLineData in state.lines:
				said.append_array([way.text_es, way.text_en])
	assert_gt(said.size(), 8, "the chain's, its variant's and the other ways of both")
	for line: String in said:
		assert_false(line.to_lower().contains("balsa") or line.to_lower().contains("raft"), "a run can land with nothing to build one of: %s" % line)
