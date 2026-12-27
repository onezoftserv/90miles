extends GutTest
## el-norte: on the reefs the sea builds the longer the party waits with a raft on the beach, and the
## crossing out of the island is rolled rougher for it. With exactly 1 player, offline (the game shell
## on the real sandbar, NetManager.start_solo; the spawner's stage is set to a reef's where a test
## needs the norte):
## - the data: levels rising, a line and a hint per level in both languages, stages never falling;
## - no norte before the first reef, whatever the stay; on a reef a level at each threshold;
## - the host writes the level on the sky, which carries it in its state to a client;
## - the crossing out adds the level's stages, and a plan rolled with them is longer and meaner;
## - from the cloud level the grey sky gives a solar still and a drying rack no sun and greys the
##   screen; a calm new island gives the sun back;
## - the HUD: the player says the level's line once, the weather window reads its hint, a far rumble.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const TUNING: NorteTuning = preload("res://resources/norte_tuning.tres")
const STILL_SCENE: PackedScene = preload("res://scenes/structures/destilador.tscn")
const COAST := DataEnums.DistanceBand.COAST
var settings_path: String = UserTmp.path("test_el_norte_solo_settings.cfg")


class FakeAudio:
	extends Node
	var played: Array = []

	func play_sfx(id: StringName, db_offset: float = 0.0) -> void:
		played.append([id, db_offset])


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.set_norte(0)


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.set_norte(0)
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	var profile: String = Perfil.path_beside(settings_path)
	if FileAccess.file_exists(profile):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))


func test_the_data_has_a_line_a_hint_and_stages_for_every_level() -> void:
	var levels: int = TUNING.levels()
	assert_gt(levels, 0)
	assert_eq(TUNING.from_stage, 1, "the first reef (island 3) is the first whose sea builds")
	for i: int in levels:
		assert_gt(TUNING.after_s[i], 0.0)
		if i > 0:
			assert_gt(TUNING.after_s[i], TUNING.after_s[i - 1], "thresholds rise")
			assert_true(TUNING.crossing_stages[i] >= TUNING.crossing_stages[i - 1], "stages never fall")
	assert_eq(TUNING.crossing_stages.size(), levels)
	assert_gt(TUNING.crossing_stages[0], 0, "level 1 already bites")
	for list: PackedStringArray in [TUNING.lines_es, TUNING.lines_en, TUNING.hints_es, TUNING.hints_en]:
		assert_eq(list.size(), levels, "one entry per level")
		for text: String in list:
			assert_false(text.is_empty())
	assert_eq(TUNING.hints_es[0], "Mar picado")
	assert_true(TUNING.hints_en[1].contains("norte"), "the English keeps 'norte'")
	assert_true(TUNING.lines_en[2].contains("norte"))
	assert_between(TUNING.cloud_from_level, 1, levels, "the sky greys at one of the levels")
	assert_lt(TUNING.cloud_tint.get_luminance(), 1.0, "the grey sky darkens the screen")


func test_no_norte_before_the_first_reef_and_a_level_at_each_threshold() -> void:
	assert_eq(TUNING.level_for(5000.0, 0), 0, "the coast cay and the sandbar never build")
	assert_eq(TUNING.level_for(0.0, 1), 0)
	assert_eq(TUNING.level_for(TUNING.after_s[0] - 1.0, 1), 0)
	for i: int in TUNING.levels():
		assert_eq(TUNING.level_for(TUNING.after_s[i], 1), i + 1, "level %d at %.0f s" % [i + 1, TUNING.after_s[i]])
		assert_eq(TUNING.level_for(TUNING.after_s[i], 4), i + 1, "the same on the last reef")
	assert_eq(TUNING.level_for(100000.0, 2), TUNING.levels(), "it stops at the top level")
	# A bigger party's thresholds come later by the stretch per player past the first; solo's never.
	var four: float = 1.0 + TUNING.party_stretch * 3.0
	assert_eq(TUNING.level_for(TUNING.after_s[0], 1, 1), 1, "solo is the plain clock")
	assert_eq(TUNING.level_for(TUNING.after_s[0] * four, 1, 4), 1, "four players at the stretched threshold")
	if TUNING.party_stretch > 0.0:
		assert_eq(TUNING.level_for(TUNING.after_s[0], 1, 4), 0, "not yet for four at solo's")
	var stretched := NorteTuning.new()
	stretched.from_stage = 1
	stretched.after_s = [100.0, 200.0]
	stretched.party_stretch = 0.5
	assert_eq(stretched.level_for(149.0, 1, 2), 0, "two players: 150 s for level 1")
	assert_eq(stretched.level_for(150.0, 1, 2), 1)
	assert_eq(stretched.level_for(250.0, 1, 4), 1, "four players: 250 s for level 1, 500 s for level 2")
	assert_eq(stretched.level_for(500.0, 1, 4), 2)
	assert_eq(TUNING.stages_at(0), 0)
	for level: int in range(1, TUNING.levels() + 1):
		assert_eq(TUNING.stages_at(level), TUNING.crossing_stages[level - 1])
	assert_eq(TUNING.stages_at(TUNING.levels() + 3), TUNING.crossing_stages[TUNING.levels() - 1])


func test_the_sky_carries_the_level_to_a_client() -> void:
	var host := WorldSky.from_catalog(GameState.content)
	host.start_at(100.0, 7)
	var heard: Array[int] = [0]
	host.changed.connect(func() -> void: heard[0] += 1)
	assert_true(host.set_norte(2))
	assert_false(host.set_norte(2), "the same level is no change")
	assert_eq(heard[0], 1, "a change is heard once")
	var state: Dictionary = CoopSession.checked_world_state(host.to_state())
	assert_eq(state.get(WorldSky.NORTE_KEY), 2, "the world state keeps the key")
	var client := WorldSky.from_catalog(GameState.content)
	client.start_at(0.0, 7)
	assert_true(client.apply_state(state))
	assert_eq(client.norte, 2)
	var old: Dictionary = state.duplicate()
	old.erase(WorldSky.NORTE_KEY)
	assert_true(client.apply_state(old), "an older host's state without the key still applies")
	assert_eq(client.norte, 0)
	var bad: Dictionary = state.duplicate()
	bad[WorldSky.NORTE_KEY] = "dos"
	assert_false(client.apply_state(bad), "a level that is not a number is refused")


func test_a_solo_reef_stay_raises_the_level_and_the_sandbar_never_does() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var session: CoopSession = shell.session
	assert_true(session.multiplayer.get_peers().is_empty(), "no second peer")
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	await wait_physics_frames(3)
	var spawner := session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	assert_eq(spawner.stage, 0, "the sandbar is stage 0")
	assert_eq(spawner.norte_party, 1, "the island began with one player")
	spawner.world.stay_s = 5000.0
	spawner._physics_process(0.0)
	assert_eq(session.sky.norte, 0, "the sandbar's sea never builds")
	# The same island read as the first reef (stage 1): the level follows the stay.
	spawner.stage = 1
	spawner.world.stay_s = 0.0
	spawner._physics_process(0.0)
	assert_eq(session.sky.norte, 0)
	for i: int in TUNING.levels():
		spawner.world.stay_s = TUNING.after_s[i]
		spawner._physics_process(0.0)
		assert_eq(session.sky.norte, i + 1)
		assert_eq(Crossing.norte_stages(session), TUNING.crossing_stages[i], "the crossing out adds the level's stages")
	if TUNING.party_stretch > 0.0:
		spawner.world.stay_s = 0.0
		spawner._physics_process(0.0)
		spawner.norte_party = 4
		spawner.world.stay_s = TUNING.after_s[0]
		spawner._physics_process(0.0)
		assert_eq(session.sky.norte, 0, "a party of four's norte comes later")


func test_a_rougher_sea_rolls_a_longer_meaner_crossing() -> void:
	var route := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var tuning := CrossingTuning.standard()
	var top: int = TUNING.stages_at(TUNING.levels())
	var hazards: Array[int] = [0, 0]
	var flotsam: Array[int] = [0, 0]
	for seed_value: int in range(1, 101):
		var plans: Array[CrossingPlan] = []
		for extra: int in [0, top]:
			var rng := RandomNumberGenerator.new()
			rng.seed = seed_value
			plans.append(CrossingPlan.roll(route, COAST, WeatherManager.sky, rng, tuning, 1, 1 + extra))
		assert_true(plans[1].length_s >= plans[0].length_s, "never shorter (seed %d)" % seed_value)
		for i: int in 2:
			for item: RefCounted in plans[i].events:
				var kind: CrossingBeat.Kind = (item as CrossingBeat).kind
				if kind == CrossingBeat.Kind.ROCK or kind == CrossingBeat.Kind.DEBRIS:
					hazards[i] += 1
				elif kind == CrossingBeat.Kind.FLOTSAM:
					flotsam[i] += 1
	assert_gt(hazards[1], hazards[0], "more rocks and debris at the top level (%d, %d)" % [hazards[0], hazards[1]])
	assert_lt(flotsam[1], flotsam[0], "less flotsam (%d, %d)" % [flotsam[0], flotsam[1]])


func test_from_its_cloud_level_the_grey_sky_gives_the_still_and_the_rack_no_sun() -> void:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(100.0, 31)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	var still := STILL_SCENE.instantiate() as SolarStill
	still.climate = ClimateState.new()
	still.climate.phase = DataEnums.DayPhase.DAY
	still.terrain = GridTerrain.new()
	still.position = IslandLayout.cell_center(Vector2i.ZERO)
	session.add_child(still)
	still.set_physics_process(false)
	var rack := Tendedero.new()
	session.add_child(rack)
	rack.set_physics_process(false)
	rack.climate = ClimateState.new()
	rack.climate.phase = DataEnums.DayPhase.DAY
	var clear: Color = sky.tint()
	for level: int in range(0, TUNING.levels() + 1):
		sky.set_norte(level)
		var grey: bool = level >= TUNING.cloud_from_level
		assert_eq(still.sunny(), not grey, "the still's sun at level %d" % level)
		assert_eq(rack.sunny(), not grey, "the rack's sun at level %d" % level)
		assert_eq(sky.tint(), clear * TUNING.cloud_tint if grey else clear, "the screen at level %d" % level)
	sky.set_norte(TUNING.cloud_from_level)
	var every: float = still.tuning.still_sun_s
	for i: int in roundi(every * 2.0):
		still.advance(1.0)
	assert_eq(still.cups, 0, "no cup under the grey sky")
	assert_false(still.dripping)
	sky.set_norte(0)
	for i: int in roundi(every):
		still.advance(1.0)
	assert_eq(still.cups, 1, "a calm new island's sun fills it again")
	var fish := GameState.content.get_entry(&"items", &"fish_raw") as ItemData
	rack.item_id = fish.id
	rack.count = 2
	rack.dry_left_s = fish.dry_time_s
	rack.spoil_left_s = fish.dry_time_s * 10.0
	sky.set_norte(TUNING.cloud_from_level)
	rack.advance(fish.dry_time_s * 2.0)
	assert_false(rack.dried, "the grey sky dries nothing")
	sky.set_norte(0)
	rack.advance(fish.dry_time_s)
	assert_true(rack.dried, "the sun dries it")


func test_the_one_player_says_each_level_once_and_the_window_reads_it() -> void:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(100.0, 31)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	var audio := FakeAudio.new()
	add_child_autofree(audio)
	var watch := NorteWatch.new()
	watch.audio = audio
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(session, session.multiplayer.get_unique_id(), null)
	var body: PlayerBody = session.body(session.multiplayer.get_unique_id())
	var health: float = body.meters.health
	watch.step()
	assert_eq(watch.hint("es"), "", "a calm sea says nothing")
	assert_null(body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)))
	sky.set_norte(1)
	watch.step()
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the player says it")
	if bubble != null:
		assert_eq(bubble.text, TUNING.lines_es[0])
		assert_eq(bubble.show_s, TUNING.line_s)
	assert_eq(audio.played, [[TUNING.sound_id, TUNING.sound_db]])
	assert_eq(watch.hint("es"), TUNING.hints_es[0])
	assert_eq(watch.hint("en"), TUNING.hints_en[0])
	for i: int in 10:
		watch.step()
	assert_eq(audio.played.size(), 1, "said once, not every frame")
	sky.set_norte(2)
	watch.step()
	assert_eq(watch.last_line, TUNING.lines_es[0], "the first line is still being read")
	AlbumRig.free_bubble_in(session)
	watch.step()
	assert_eq(watch.last_line, TUNING.lines_es[1])
	assert_eq(audio.played.size(), 2)
	sky.set_norte(0)
	watch.step()
	assert_eq(audio.played.size(), 2, "a calm new island is quiet")
	assert_eq(watch.hint("es"), "")
	assert_eq(body.meters.health, health, "telling it costs nothing")


func test_a_player_who_cannot_speak_reads_the_hint_on_the_notice_row() -> void:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(100.0, 31)
	var session := SESSION_SCENE.instantiate() as CoopSession
	session.sky = sky
	session.climate = sky.climate
	session.world_state = {"run_seed": 31}
	session.locale = "en"
	add_child_autofree(session)
	session.start()
	var audio := FakeAudio.new()
	add_child_autofree(audio)
	var watch := NorteWatch.new()
	watch.audio = audio
	watch.set_process(false)
	add_child_autofree(watch)
	watch.bind(session, session.multiplayer.get_unique_id(), null)
	var body: PlayerBody = session.body(session.multiplayer.get_unique_id())
	body.meters.downed = true
	sky.set_norte(1)
	watch.step()
	assert_null(body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)), "no bubble while downed")
	assert_eq(audio.played.size(), 1, "the rumble still plays")
	assert_eq(watch.hint("en"), TUNING.hints_en[0])
