extends GutTest
## los-rincones (audio "What works by itself is heard", "What comes apart sounds like a thing", "A long job is not one
## knock", "A place has its own air", "A wound that goes on is not an alarm clock") with exactly 1 player, offline, in
## a run started from the shell: each thing once and from its place, nothing for what was so already, and nothing
## changed by listening. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CORNERS: CornerSoundTuning = preload("res://resources/corner_sounds.tres")
const WORK: WorkFxTuning = preload("res://resources/work_fx_tuning.tres")
const T := DataEnums.Terrain
const TILE: float = 16.0
const STEP_S: float = 0.1
const NONE: Array[StringName] = []

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []
	var loops: Dictionary[StringName, float] = {}

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan, pitch])

	func has_loop(id: StringName) -> bool:
		return bank.entry(id) != null and bank.entry(id).loop

	func set_loop_level(id: StringName, level: float) -> void:
		loops[id] = level


var settings_path: String = UserTmp.path("test_los_rincones_solo.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ear: Ear
var corners: CornerSounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	ear = Ear.new()
	add_child_autofree(ear)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	corners = shell.hud.get_node("CornerSounds") as CornerSounds
	corners.set_process(false)
	corners.out.audio = ear
	corners.step(STEP_S)
	corners.step(corners.tuning.settle_s)
	ear.shots.clear()


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


func _near(tiles: float) -> Vector2:
	return session.to_local(body.global_position) + Vector2(tiles * TILE, 0.0)


func _structure(recipe_id: StringName) -> Node2D:
	var made := session.spawn_structure(GameState.content.get_entry(&"recipes", recipe_id) as RecipeData, _near(2.0))
	assert_not_null(made, "%s stands" % recipe_id)
	corners.step(STEP_S)
	_heard()
	return made


# --- the data -----------------------------------------------------------------------------------

func test_the_island_is_whole() -> void:
	assert_not_null(session.get_node_or_null(NodePath(SandbarIsland.RAFT_SITE_NAME)), "the raft's site opened")


func test_every_sound_they_name_exists() -> void:
	assert_eq(CORNERS.problems(), PackedStringArray())
	assert_eq(WORK.problems(), PackedStringArray())
	assert_eq((load(MonteTuning.STANDARD_PATH) as MonteTuning).problems(), PackedStringArray())
	var creatures := CreatureSoundTuning.standard()
	for id: StringName in [CORNERS.cup_id, CORNERS.trap_id, CORNERS.box_id, CORNERS.look_id, CORNERS.wear_id, CORNERS.swim_id, CORNERS.act_id, creatures.take_apart_id, creatures.washed_off_id]:
		assert_not_null(ear.bank.entry(id), "%s is in the sound bank" % id)
	for row: WorkFxRow in WORK.rows:
		for id: StringName in row.phrase:
			assert_not_null(ear.bank.entry(id), "%s is in the sound bank" % id)
	for poi: StringName in [&"lighthouse_tower", &"casa_de_la_familia", &"cantera", &"hotel_a_medio_hacer", &"old_garden"]:
		var voice: PlaceVoice = (GameState.content.get_entry(&"pois", poi) as PoiData).voice
		assert_not_null(voice, "%s has a voice" % poi)
		assert_eq(voice.problems(), PackedStringArray(), poi)
		assert_not_null(ear.bank.entry(voice.sound_id), "%s is in the sound bank" % voice.sound_id)


# --- what works by itself -------------------------------------------------------------------------

func test_a_cup_of_water_more_is_heard_and_one_taken_is_not() -> void:
	var catcher := _structure(&"rain_catcher") as RainCatcher
	catcher.set_physics_process(false)
	catcher.cups = 1
	corners.step(STEP_S)
	assert_eq(_heard(), [&"cup_ready"] as Array[StringName])
	corners.step(STEP_S)
	catcher.cups = 0
	corners.step(STEP_S)
	assert_eq(_heard(), NONE)


func test_a_trap_that_filled_is_heard_once() -> void:
	var trap := Nasa.new()
	session.entities.add_child(trap)
	trap.position = _near(2.0)
	trap.state = Nasa.State.BAITED
	corners.step(STEP_S)
	assert_eq(_heard(), NONE)
	trap.state = Nasa.State.FULL
	corners.step(STEP_S)
	corners.step(STEP_S)
	assert_eq(_heard(), [&"trap_full"] as Array[StringName])
	var full := Nasa.new()
	session.entities.add_child(full)
	full.position = _near(3.0)
	full.state = Nasa.State.FULL
	corners.step(STEP_S)
	assert_eq(_heard(), NONE, "one that was full already is no news")


# --- people ---------------------------------------------------------------------------------------

func test_whoever_looks_out_from_the_top_is_heard() -> void:
	var lookout := Lookout.new()
	session.add_child(lookout)
	corners.step(STEP_S)
	corners.step(STEP_S)
	lookout.looked_out.emit(CoopSession.HOST_ID, PackedStringArray())
	assert_eq(_heard(), [&"look_out"] as Array[StringName])


func test_what_you_put_on_and_take_off() -> void:
	var gear: StringName = &""
	for id: StringName in GameState.content.list_ids(&"items"):
		if (GameState.content.get_entry(&"items", id) as ItemData).equip_slot != ItemData.EquipSlot.NONE:
			gear = id
			break
	body.inventory.add(gear, 1)
	corners.step(STEP_S)
	assert_eq(_heard(), NONE, "%s in the bag is not on" % gear)
	var slot: InventorySlot = null
	for each: InventorySlot in body.inventory.slots:
		if each.item_id == gear:
			slot = each
	slot.worn = true
	corners.step(STEP_S)
	corners.step(STEP_S)
	assert_eq(ear.shots.size(), 1)
	assert_eq(ear.shots[0][0], &"wear_on")
	assert_eq(float(ear.shots[0][3]), 1.0)
	_heard()
	slot.worn = false
	corners.step(STEP_S)
	assert_eq(ear.shots[0][0], &"wear_on")
	assert_lt(float(ear.shots[0][3]), 1.0, "off again, lower")
	slot.worn = true
	corners.step(STEP_S)
	_heard()
	slot.clear()
	corners.step(STEP_S)
	assert_eq(_heard(), NONE, "gone is not taken off")


func test_the_hat_of_a_kept_run_is_not_put_on_again() -> void:
	var gear: StringName = &""
	for id: StringName in GameState.content.list_ids(&"items"):
		if (GameState.content.get_entry(&"items", id) as ItemData).equip_slot != ItemData.EquipSlot.NONE:
			gear = id
			break
	var late := CornerSounds.new()
	late.out.audio = ear
	add_child_autofree(late)
	late.set_process(false)
	late.bind(session, CoopSession.HOST_ID)
	# RunSaveKeeper fills the bag once the run is on the screen.
	body.inventory.add(gear, 1)
	for slot: InventorySlot in body.inventory.slots:
		slot.worn = slot.item_id == gear
	for i: int in 30:
		late.step(STEP_S)
	assert_eq(_heard(), NONE)


# --- the journey ----------------------------------------------------------------------------------

func test_the_next_acts_name_is_heard_as_it_shows() -> void:
	var miles := JourneyRow.new()
	add_child_autofree(miles)
	miles.set_process(false)
	corners.miles = miles
	var text := HudText.load_default()
	miles.show_journey(1, -1.0, text, "es")
	corners.step(STEP_S)
	assert_eq(_heard(), NONE)
	var next: int = 2
	while Journey.act(next) == Journey.act(1):
		next += 1
	miles.show_journey(next, -1.0, text, "es")
	assert_true(miles.announcing())
	corners.step(STEP_S)
	corners.step(STEP_S)
	assert_eq(_heard(), [&"act_change"] as Array[StringName])
	miles.visible = false
	corners.step(STEP_S)
	miles.visible = true
	corners.step(STEP_S)
	assert_true(miles.announcing())
	assert_eq(_heard(), NONE, "a note that covers it for a moment makes it no news")


# --- what comes apart -----------------------------------------------------------------------------

func test_a_thing_taken_down_does_not_die_like_an_animal() -> void:
	var beasts := shell.hud.get_node("CreatureSounds") as CreatureSounds
	beasts.set_process(false)
	beasts.audio = ear
	beasts.step(STEP_S)
	ear.shots.clear()
	session.show_kill(body.global_position)
	await wait_process_frames(2)
	assert_eq(_heard(), [&"take_apart"] as Array[StringName])
	session.sky.weather.current = GameState.content.get_entry(&"weather", &"huracan") as WeatherData
	session.show_kill(body.global_position)
	await wait_process_frames(2)
	assert_eq(_heard(), [&"washed_off"] as Array[StringName], "the storm took it")
	session.show_kill(body.global_position, &"land_crab")
	await wait_process_frames(2)
	assert_eq(_heard(), [&"creature_death"] as Array[StringName], "an animal still does")


# --- a long job -----------------------------------------------------------------------------------

func test_a_build_is_sawn_knocked_and_nailed_by_turns() -> void:
	var build: WorkFxRow = WORK.row_for(&"build")
	assert_eq(build.id, &"wood", "wood as ever")
	assert_eq(build, WORK.row_for(&"raft_job"))
	var heard: Dictionary[StringName, int] = {}
	var run: int = 0
	var longest: int = 0
	for tick: int in 30:
		var id: StringName = build.sound_at(tick)
		run = run + 1 if tick > 0 and id == build.sound_at(tick - 1) else 1
		longest = maxi(longest, run)
		heard[id] = heard.get(id, 0) + 1
	assert_gte(heard.size(), 3, "three tools")
	assert_lte(longest, 4, "none of them for long")
	assert_eq(WORK.row_for(&"dismantle").sound_at(12), WORK.row_for(&"dismantle").sound_id, "a short job keeps its one")


func test_a_job_shown_in_pieces_still_goes_through_its_phrase() -> void:
	# A client hears of a build's progress in steps, and a hand may rest a moment.
	var fx := WorkFx.new()
	fx.audio = ear
	add_child_autofree(fx)
	fx.set_process(false)
	fx.bind(session, CoopSession.HOST_ID)
	body.inventory.add(&"driftwood", 3)
	body.inventory.add(&"dry_grass", 1)
	var site := body.crafter.place_site(GameState.content.get_entry(&"recipes", &"fire") as RecipeData, _near(1.0), session)
	site.deposit(body)
	fx.step(STEP_S)
	_heard()
	var knocks := func() -> Array[StringName]:
		var heard: Array[StringName] = _heard()
		return heard.filter(func(id: StringName) -> bool: return WORK.row_for(&"build").phrase.has(id))
	var job: Array[StringName] = []
	for i: int in 9:
		site.work(0.01)
		for k: int in 8:
			fx.step(STEP_S)
		job.append_array(knocks.call())
	assert_gte(job.size(), 6)
	for beat: int in job.size():
		assert_eq(job[beat], WORK.row_for(&"build").sound_at(beat), "beat %d of %s" % [beat, job])
	for k: int in 80:
		fx.step(STEP_S)
	_heard()
	site.work(0.01)
	fx.step(STEP_S)
	fx.step(STEP_S)
	assert_eq(knocks.call(), [WORK.row_for(&"build").sound_at(0)] as Array[StringName], "left for a while, it starts over")


# --- the air of a place ---------------------------------------------------------------------------

func test_a_reef_crackles_a_hull_groans_and_the_surf_stays_outside() -> void:
	var ground := GridTerrain.new()
	ground.default_terrain = T.BEACH
	ground.fill_rect(Rect2i(4, -20, 30, 40), T.SHALLOWS)
	body.terrain = ground
	body.global_position = Vector2(0.5, 0.5) * TILE
	var air := MonteAmbience.new()
	air.audio = ear
	air.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	var names: Array[StringName] = [&"reef_traps", &""]
	air.island_source = func() -> Array[StringName]: return names
	add_child_autofree(air)
	air.set_process(false)
	air.bind(session, CoopSession.HOST_ID)
	var surf: float = ear.loops[&"surf"]
	assert_gt(surf, 0.0)
	assert_eq(ear.loops[&"reef_crackle"], 0.0)
	assert_eq(ear.loops[&"no_north"], 0.0)
	ground.fill_rect(Rect2i(-3, -3, 7, 7), T.REEF_FLAT)
	air.bind(session, CoopSession.HOST_ID)
	assert_eq(ear.loops[&"reef_crackle"], 1.0)
	ground.fill_rect(Rect2i(-3, -3, 7, 7), T.WRECK_INTERIOR)
	air.bind(session, CoopSession.HOST_ID)
	assert_eq(ear.loops[&"hull_groan"], 1.0)
	assert_between(ear.loops[&"surf"], 0.01, surf * 0.5, "the surf comes through the plates")
	names[0] = SecretTuning.standard().cay_layout_id
	air.step()
	assert_eq(ear.loops[&"no_north"], 1.0, "only where no compass settles")
	ground.fill_rect(Rect2i(-3, -3, 7, 7), T.BRACKISH)
	names[0] = &"mangrove_maze"
	air.bind(session, CoopSession.HOST_ID)
	assert_eq(ear.loops[&"river_run"], 0.0, "a pond is no river")
	names[1] = &"rio"
	air.step()
	assert_eq(ear.loops[&"river_run"], 1.0)


func test_the_variant_that_has_the_river_is_there() -> void:
	var chain := GameState.content.get_entry(&"chains", &"mangrove_maze") as ChainData
	assert_true(chain.variants.any(func(variant: ChainVariantData) -> bool: return variant.id == &"rio"))


# --- a wound --------------------------------------------------------------------------------------

func test_blood_lost_by_the_second_is_not_an_alarm_clock() -> void:
	var meters: MetersHud = shell.hud.meters
	meters.set_process(false)
	var cued: Array[StringName] = []
	meters.hurt_cued.connect(func(id: StringName) -> void: cued.append(id))
	var rest: float = 0.0
	for i: int in 1200:
		rest += 1.0 / 60.0
		if rest >= 1.05:
			rest = 0.0
			body.meters.health -= 0.3
		meters.step(1.0 / 60.0)
	assert_between(cued.count(&"hurt_drain"), 1, 2, "in twenty seconds: %s" % [cued])


## en-cualquier-bocina: a heartbeat of 60 Hz alone is not there on a laptop. How much of the beat moves fast:
## the mean step between two samples against their mean size (0.017 for a 60 Hz tone at 22 kHz).
func test_the_wound_is_heard_on_a_small_speaker_too() -> void:
	var path: String = AudioManager.bank.entry(&"hurt_drain").stream.resource_path
	var stream: AudioStreamWAV = AudioStreamWAV.load_from_file(path, {"compress/mode": 0})
	assert_eq(stream.format, AudioStreamWAV.FORMAT_16_BITS)
	var beat: int = mini(int(stream.mix_rate * 0.1), stream.data.size() / 2)
	var steps: float = 0.0
	var sizes: float = 0.0
	for i: int in range(1, beat):
		steps += absf(stream.data.decode_s16(i * 2) - stream.data.decode_s16(i * 2 - 2))
		sizes += absf(stream.data.decode_s16(i * 2))
	assert_gt(steps / maxf(sizes, 1.0), 0.04, "the first beat has more than its lows")


# --- nothing changed ----------------------------------------------------------------------------

func test_listening_changes_nothing() -> void:
	var catcher := _structure(&"rain_catcher") as RainCatcher
	var before: Array = [body.global_position, catcher.cups, session.get_child_count(), session.entities.get_child_count(), body.inventory.slots.size()]
	for i: int in 50:
		corners.step(STEP_S)
	assert_eq([body.global_position, catcher.cups, session.get_child_count(), session.entities.get_child_count(), body.inventory.slots.size()], before)
