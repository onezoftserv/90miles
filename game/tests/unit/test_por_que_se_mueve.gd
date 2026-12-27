extends GutTest
## por-que-se-mueve (ui-shell "Why a meter moves"): the word a row says for each arrow, from one look at a
## body; the words exist in both languages and fit beside the window; a sudden change, a body with nothing
## odd about it and a dead one say nothing; the plates stand on their rows' lines. Pure logic and the HUD
## alone: the same on a solo player's screen and on a client's.

const M := DataEnums.Meter
const MARK := MeterTrend.Mark
const HUD_SCENE: PackedScene = preload("res://scenes/ui/meters_hud.tscn")
const FRAME_S: float = 1.0 / 30.0
## Room between the meters window and the tide's mark, on the lines of Salud, Sed and Hambre, and between it
## and the objective row on the lines under them.
const NARROW_PX: float = 35.0
const WIDE_PX: float = 80.0
const TOP_WORDS: Array[StringName] = [MeterWhy.SUN, MeterWhy.SEA, MeterWhy.WORK, MeterWhy.STING, MeterWhy.HOT_DAY, MeterWhy.SIESTA, MeterWhy.HEAL, MeterWhy.STORM, MeterWhy.DRY, MeterWhy.STARVED, MeterWhy.EAT, MeterWhy.DRINK, MeterWhy.ASHORE, MeterWhy.SALT, MeterWhy.POISON]

var meters: SurvivalMeters = null
var look: MeterWhy = null


func before_each() -> void:
	meters = SurvivalMeters.new()
	add_child_autofree(meters)
	look = MeterWhy.new()
	look.meters = meters
	look.context = MeterContext.new()
	look.auras = AnimoAuras.Sum.new()


func test_every_word_is_there_in_both_languages_and_fits() -> void:
	for key: StringName in MeterWhy.WORDS:
		for locale: String in ["es", "en"]:
			var word: String = MeterWhy.word(key, locale)
			assert_false(word.is_empty(), "%s %s" % [key, locale])
			var room: float = NARROW_PX if TOP_WORDS.has(key) else WIDE_PX
			assert_lte(HudStyle.text_px(word), room, "%s %s: %s" % [key, locale, word])
		assert_ne(MeterWhy.word(key, "es"), "")
	for aura: AnimoAura in AnimoAuraTable.standard().auras:
		for locale: String in ["es", "en"]:
			var word: String = MeterWhy.word(StringName(MeterWhy.AURA + aura.id), locale)
			assert_false(word.is_empty(), "%s %s" % [aura.id, locale])
			assert_lte(HudStyle.text_px(word), WIDE_PX, word)
	assert_eq(MeterWhy.word(&""), "")


func test_thirst_names_the_sea_the_sun_and_the_job() -> void:
	var tuning := meters.tuning
	assert_eq(look.reason(M.THIRST, MARK.DOWN, -tuning.thirst_per_s), &"", "its own pace needs no reason")
	look.context.phase = DataEnums.DayPhase.DAY
	assert_true(look.context.in_direct_sun())
	var sun: float = SurvivalRules.thirst_drain(look.context, tuning)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -sun), MeterWhy.SUN)
	look.working = true
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -sun), MeterWhy.SUN, "a job that costs no thirst is not why")
	look.job_thirst_per_s = 0.25
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -sun - 0.25), MeterWhy.WORK, "the raft's is")
	look.job_thirst_per_s = 0.0
	look.working = false
	meters.set_status(DataEnums.Status.STUNG, true)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -sun * tuning.stung_thirst_factor), MeterWhy.SUN, "the sun doubles it, the sting adds half")
	look.context.shaded = true
	var shade: float = SurvivalRules.thirst_drain(look.context, tuning)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -shade * tuning.stung_thirst_factor), MeterWhy.STING)
	look.working = true
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -shade * tuning.stung_thirst_factor), MeterWhy.STING, "a job that costs no thirst is not why, stung either")
	look.working = false
	look.in_a_siesta = true
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -shade - RestTuning.standard().siesta_thirst_per_s), MeterWhy.SIESTA, "a siesta takes its own")
	look.in_a_siesta = false
	# The hot day outdoes the sting, by day alone.
	look.context.thirst_factor = 2.0
	var hot: float = SurvivalRules.thirst_drain(look.context, tuning)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -hot * tuning.stung_thirst_factor), MeterWhy.HOT_DAY)
	look.context.phase = DataEnums.DayPhase.NIGHT
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -SurvivalRules.thirst_drain(look.context, tuning)), MeterWhy.STING, "there is no hot day at night")
	look.context.phase = DataEnums.DayPhase.DAY
	look.context.thirst_factor = 1.0
	look.context.shaded = false
	meters.set_status(DataEnums.Status.STUNG, false)
	look.context.in_water = true
	look.context.swimming = true
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -0.3), MeterWhy.SEA)


func test_sea_water_and_a_poison_are_why_and_no_job_is_blamed_for_them() -> void:
	var tuning := meters.tuning
	for shaded: bool in [true, false]:
		look.context.phase = DataEnums.DayPhase.DAY
		look.context.shaded = shaded
		var place: float = SurvivalRules.thirst_drain(look.context, tuning)
		assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -place - 0.25), MeterWhy.SALT, "a glass of the sea takes 0.25 a second")
		look.working = true
		assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -place - 0.25), MeterWhy.SALT, "a job at the bench costs no thirst")
		meters.set_status(DataEnums.Status.POISON, true)
		assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -place * 2.0), MeterWhy.POISON)
		look.poison_dries = false
		assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -place * 2.0), MeterWhy.SALT, "the host knows that bad food dries nobody")
		look.poison_dries = true
		assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -place - 0.25), MeterWhy.SALT, "the strongest poison doubles it, no more")
		look.job_thirst_per_s = 0.25
		assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -place - 0.25), MeterWhy.WORK, "the raft's does")
		look.job_thirst_per_s = 0.0
		look.working = false
		meters.set_status(DataEnums.Status.POISON, false)
	# In the water too: the swim takes 0.2 over the resting pace, and the salt 0.25.
	look.context.in_water = true
	look.context.swimming = true
	var swims: float = SurvivalRules.thirst_drain(look.context, tuning)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -swims), MeterWhy.SEA)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -swims - 0.25), MeterWhy.SALT)
	# A lionfish makes all of it half as much again: 0.15 on top of the swim's 0.2. The manchineel doubles it.
	meters.set_status(DataEnums.Status.POISON, true)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -swims * 1.5), MeterWhy.SEA)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -swims * 2.0), MeterWhy.POISON)
	look.context.in_water = false
	look.context.swimming = false
	var sun: float = SurvivalRules.thirst_drain(look.context, tuning)
	assert_true(look.context.in_direct_sun())
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -sun * 1.5), MeterWhy.POISON, "as much as the sun, and the news")


func test_a_rate_with_no_known_pace_proves_nothing() -> void:
	# While all rest the host's world runs 6 or 20 times as fast, and only the host knows.
	look.context.phase = DataEnums.DayPhase.NIGHT
	look.pace_known = false
	var night: float = SurvivalRules.thirst_drain(look.context, meters.tuning)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -night * 6.0), &"")
	look.in_a_siesta = true
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -night * 20.0), MeterWhy.SIESTA)
	# What this peer does know it goes on saying: waiting for the dark in the shade of a hot day.
	look.in_a_siesta = false
	look.context.phase = DataEnums.DayPhase.DAY
	look.context.shaded = true
	look.context.thirst_factor = 2.0
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -0.2), MeterWhy.HOT_DAY)


func test_hunger_names_the_work_and_the_mending() -> void:
	assert_eq(look.reason(M.HUNGER, MARK.DOWN), &"")
	assert_eq(look.reason(M.HUNGER, MARK.DOWN_FAST), &"", "nothing here explains it")
	meters.health = 60.0
	assert_eq(look.reason(M.HUNGER, MARK.DOWN_FAST), MeterWhy.HEAL)
	# Lying down heals on less than the body needs to mend by itself, and out of the stomach too.
	meters.hunger = 40.0
	assert_eq(look.reason(M.HUNGER, MARK.DOWN_FAST), &"")
	look.heals_lying = true
	assert_eq(look.reason(M.HUNGER, MARK.DOWN_FAST), MeterWhy.HEAL)
	look.heals_lying = false
	look.working = true
	assert_eq(look.reason(M.HUNGER, MARK.DOWN_FAST), MeterWhy.WORK)


func test_energy_names_what_spends_it_and_what_would_give_it_back() -> void:
	meters.energy = 60.0
	for row: Array in [[MovementStep.Move.RUN, MeterWhy.RUN], [MovementStep.Move.SWIM, MeterWhy.SWIM], [MovementStep.Move.DIVE, MeterWhy.SWIM], [MovementStep.Move.WALK, &""]]:
		look.move = row[0]
		assert_eq(look.reason(M.ENERGY, MARK.DOWN), row[1])
	look.bites = {M.ENERGY: 0.5, M.MORALE: 0.5}
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -0.5), MeterWhy.BUGS)
	look.working = true
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -0.5), MeterWhy.BUGS, "a job that costs no energy is not why")
	look.bites = {}
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -0.4), &"", "nor for the run that brought them to it")
	look.bites = {M.ENERGY: 0.5, M.MORALE: 0.5}
	look.tiring_work = true
	assert_eq(look.reason(M.ENERGY, MARK.DOWN_FAST, -1.5), MeterWhy.WORK, "the raft's is")
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -0.8), MeterWhy.BUGS, "a snare's 0.3 is less than their 0.5")
	assert_eq(look.reason(M.ENERGY, MARK.DOWN_FAST, -1.0), MeterWhy.WORK, "a rope's is as much")
	look.bites = {}
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -0.3), MeterWhy.WORK, "and the lightest paid one")
	# Hundío wears it too: with sand flies about, which take Ánimo alone, it is still Hundío.
	look.bites = {M.MORALE: 0.3}
	meters.morale = 10.0
	meters._update_states()
	var sad: float = meters.animo_tier_data().energy_per_s
	assert_gt(sad, 0.0)
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -sad), MeterWhy.SAD)
	assert_eq(look.reason(M.MORALE, MARK.DOWN, -0.3), MeterWhy.BUGS)
	# Blows cost a point each, over a point a second: neither Hundío nor a cloud takes that.
	assert_eq(look.reason(M.ENERGY, MARK.DOWN_FAST, -1.2), MeterWhy.WORK, "with a paid job in hand, it is the job")
	look.tiring_work = false
	assert_eq(look.reason(M.ENERGY, MARK.DOWN_FAST, -1.2), &"")
	look.bites = {M.ENERGY: 0.5, M.MORALE: 0.5}
	assert_eq(look.reason(M.ENERGY, MARK.DOWN_FAST, -1.8), &"")
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -0.6), MeterWhy.BUGS)
	look.bites = {M.MORALE: 0.3}
	look.working = false
	# Floating still in an island's water costs nothing: it is Hundío there too. On a crossing it does cost.
	look.move = MovementStep.Move.SWIM
	look.context.still = true
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -sad), MeterWhy.SAD)
	look.context.still = false
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -1.0), MeterWhy.SWIM)
	look.context.still = true
	look.context.at_sea = true
	assert_eq(look.reason(M.ENERGY, MARK.DOWN, -1.0), MeterWhy.SWIM)
	look.context.at_sea = false
	look.context.still = false
	look.move = MovementStep.Move.WALK
	look.bites = {}
	meters.morale = 100.0
	meters._update_states()
	# Standing still: the breath comes back up to a quarter, and there the row says what does the rest.
	look.context.still = true
	meters.energy = 10.0
	assert_eq(look.reason(M.ENERGY, MARK.UP, 0.5, 6.0), MeterWhy.BREATH)
	assert_eq(look.reason(M.ENERGY, MARK.NONE, 0.0, 1.0), &"", "the wait before the breath comes")
	meters.energy = meters.tuning.breather_energy_cap
	assert_eq(look.reason(M.ENERGY, MARK.NONE, 0.0, 6.0), MeterWhy.EAT_OR_SLEEP)
	look.may_sleep = false
	assert_eq(look.reason(M.ENERGY, MARK.NONE, 0.0, 6.0), MeterWhy.EAT, "at an hour when nobody may lie down, a meal alone")
	look.may_sleep = true
	assert_eq(look.reason(M.ENERGY, MARK.NONE, 0.0, 1.0), &"", "not at every pause")
	meters.energy = 70.0
	assert_eq(look.reason(M.ENERGY, MARK.NONE, 0.0, 60.0), &"", "nor with strength to spare")
	meters.hunger = 0.0
	meters.energy = meters.energy_cap()
	assert_eq(look.reason(M.ENERGY, MARK.NONE), MeterWhy.EMPTY, "half is all an empty belly holds")
	look.context.at_sea = true
	assert_eq(look.reason(M.ENERGY, MARK.NONE), &"", "nothing to be done about it aboard")


func test_health_names_what_takes_it_and_what_keeps_it_down() -> void:
	meters.health = 60.0
	assert_eq(look.reason(M.HEALTH, MARK.UP), MeterWhy.HEAL)
	assert_eq(look.reason(M.HEALTH, MARK.NONE), &"", "fed and watered: it mends")
	meters.hunger = 49.0
	assert_eq(look.reason(M.HEALTH, MARK.NONE), MeterWhy.EAT)
	meters.thirst = 30.0
	assert_eq(look.reason(M.HEALTH, MARK.NONE), MeterWhy.DRINK, "the lower of the two first")
	look.context.cared_for = true
	assert_eq(look.reason(M.HEALTH, MARK.NONE), &"", "the family's bed asks for neither")
	assert_false(look.mends())
	look.context.cared_for = false
	look.context.in_water = true
	assert_eq(look.reason(M.HEALTH, MARK.NONE), &"", "nothing eaten or drunk there would mend it")
	meters.hunger = 80.0
	meters.thirst = 80.0
	assert_eq(look.reason(M.HEALTH, MARK.NONE), MeterWhy.ASHORE, "fed, watered and in the water: it mends on land alone")
	look.context.at_sea = true
	assert_eq(look.reason(M.HEALTH, MARK.NONE), &"", "there is no land to go to on a crossing")
	look.context.at_sea = false
	look.context.in_water = false
	meters.hunger = 49.0
	meters.thirst = 30.0
	meters.set_status(DataEnums.Status.BLEEDING, true)
	assert_eq(look.reason(M.HEALTH, MARK.NONE), &"", "the wound's own row says why")
	meters.set_status(DataEnums.Status.BLEEDING, false)
	meters.health = 95.0
	assert_eq(look.reason(M.HEALTH, MARK.NONE), &"", "a scratch is not worth a word")
	meters.health = 60.0
	meters.hunger = 0.0
	assert_eq(look.reason(M.HEALTH, MARK.DOWN), MeterWhy.STARVED)
	assert_eq(look.reason(M.HEALTH, MARK.DOWN, -0.2), MeterWhy.STARVED)
	assert_eq(look.reason(M.HEALTH, MARK.DOWN, -0.3), MeterWhy.STARVED, "with a wound that bleeds as well")
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST, -0.87), &"", "bad water takes three times what hunger does, and has its own row")
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST, -3.2), &"", "and the jellyfish fifteen")
	look.pace_known = false
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST, -4.0), MeterWhy.STARVED, "a night that runs twenty times as fast proves nothing")
	look.pace_known = true
	meters.thirst = 0.0
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST), MeterWhy.DRY)
	look.context.storm_harm_per_s = 0.5
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST), MeterWhy.DRY, "thirst takes four times what the wind does")
	meters.thirst = 5.0
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST), MeterWhy.STORM, "and the wind more than hunger")
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST, -0.7), MeterWhy.STORM)
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST, -1.2), &"", "a bad fish out in it takes more")
	meters.thirst = 0.0
	look.context.storm_harm_per_s = 0.0
	look.context.at_sea = true
	look.context.in_water = true
	meters.energy = 0.0
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST), MeterWhy.DROWN)
	look.floats = true
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST), MeterWhy.DRY, "nobody drowns in a life vest")


func test_animo_names_who_keeps_the_player_company() -> void:
	look.context.phase = DataEnums.DayPhase.NIGHT
	assert_eq(look.reason(M.MORALE, MARK.DOWN), MeterWhy.ALONE)
	look.auras.ids.assign([&"miedo"])
	assert_eq(MeterWhy.word(look.reason(M.MORALE, MARK.DOWN), "es"), "miedo")
	look.auras.ids.assign([&"company", &"virgen"])
	look.context.aura_keeps_company = true
	assert_eq(MeterWhy.word(look.reason(M.MORALE, MARK.UP), "es"), "la Virgen", "the one that lifts it most")
	assert_eq(look.reason(M.MORALE, MARK.DOWN), &"", "not alone: something this look does not know")
	look.context.downed_morale_drain_per_s = PartyTuning.standard().downed_teammate_morale_per_s
	assert_eq(look.reason(M.MORALE, MARK.DOWN), MeterWhy.FALLEN)
	look.bites = {M.MORALE: 0.5}
	assert_eq(look.reason(M.MORALE, MARK.DOWN), MeterWhy.BUGS, "the insects take seven times what a friend down does")
	look.bites = {}
	look.auras.ids.assign([])
	look.context.aura_keeps_company = false
	assert_eq(look.reason(M.MORALE, MARK.DOWN), MeterWhy.ALONE, "a night alone takes a little more than one friend down")
	look.context.downed_morale_drain_per_s *= 2.0
	assert_eq(look.reason(M.MORALE, MARK.DOWN), MeterWhy.FALLEN, "and less than two")


func test_a_friend_down_is_worth_an_arrow_by_day() -> void:
	var trend := MeterTrend.for_meter(M.MORALE, meters.tuning)
	var animo: float = 80.0
	for i: int in 150:
		trend.observe(animo, FRAME_S)
		animo -= PartyTuning.standard().downed_teammate_morale_per_s * FRAME_S
	assert_eq(trend.mark(), MARK.DOWN)
	look.context.phase = DataEnums.DayPhase.DAY
	look.context.downed_morale_drain_per_s = PartyTuning.standard().downed_teammate_morale_per_s
	assert_eq(look.reason(M.MORALE, trend.mark()), MeterWhy.FALLEN)


func test_a_song_is_why_when_it_gives_the_most() -> void:
	var songs: SaborTuning = SaborTuning.standard()
	look.song = songs.song(&"son")
	assert_eq(look.reason(M.MORALE, MARK.UP), MeterWhy.MUSIC, "with nothing else about")
	look.auras.ids.assign([AnimoAuraTable.standard().fire_id, &"company"])
	assert_eq(look.reason(M.MORALE, MARK.UP), MeterWhy.MUSIC, "more than the fire and a friend")
	look.song = null
	assert_eq(MeterWhy.word(look.reason(M.MORALE, MARK.UP), "es"), "candela")
	meters.energy = 60.0
	look.song = songs.song(&"son")
	assert_eq(look.reason(M.ENERGY, MARK.UP, 0.3), &"", "the son gives no energy")
	look.song = songs.song(&"bolero")
	assert_eq(look.reason(M.ENERGY, MARK.UP, 0.3), MeterWhy.MUSIC)
	look.context.at_sea = true
	assert_eq(look.reason(M.ENERGY, MARK.UP, 0.3), MeterWhy.MUSIC, "on a crossing too")
	look.context.at_sea = false
	look.lies_down = true
	assert_eq(look.reason(M.ENERGY, MARK.UP, 1.0), &"", "asleep it is the sleep that gives the most")
	look.lies_down = false
	look.context.still = true
	meters.energy = 10.0
	assert_eq(look.reason(M.ENERGY, MARK.UP, 0.8, 6.0), MeterWhy.BREATH, "and the breath gives more than the song")


func test_heat_names_the_sun_or_the_fire() -> void:
	look.context.phase = DataEnums.DayPhase.DAY
	look.context.midday = true
	assert_eq(look.reason(M.HEAT, MARK.UP), MeterWhy.SUN)
	look.context.shaded = true
	look.by_the_fire = true
	assert_eq(look.reason(M.HEAT, MARK.UP), MeterWhy.FIRE)
	assert_eq(look.reason(M.HEAT, MARK.DOWN), &"", "cooling needs no reason")


func test_the_dead_and_the_downed_say_nothing() -> void:
	meters.thirst = 0.0
	meters.downed = true
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST), &"")
	meters.downed = false
	meters.dead = true
	assert_eq(look.reason(M.HEALTH, MARK.DOWN_FAST), &"")


func _hud() -> MetersHud:
	var hud := HUD_SCENE.instantiate() as MetersHud
	add_child_autofree(hud)
	hud.set_process(false)
	hud.bind(meters)
	return hud


func _run(hud: MetersHud, seconds: float, meter: DataEnums.Meter = M.NONE, per_s: float = 0.0) -> void:
	for i: int in ceili(seconds / FRAME_S):
		if meter != M.NONE:
			meters.set_value(meter, meters.value(meter) + per_s * FRAME_S)
		hud.step(FRAME_S)


func test_a_word_stands_on_its_rows_line_out_of_the_window() -> void:
	var hud := _hud()
	assert_false(hud.why_tags().visible, "nothing odd, nothing said")
	meters.thirst = 0.0
	_run(hud, 4.0)
	_run(hud, 2.0, M.HEALTH, -2.0)
	await wait_process_frames(2)
	hud.step(FRAME_S)
	assert_eq(hud.why_key(M.HEALTH), MeterWhy.DRY)
	assert_eq(hud.why_tags().word_of(M.HEALTH), MeterWhy.word(MeterWhy.DRY))
	var plates: Array[Rect2] = hud.why_tags().plates_shown()
	assert_eq(plates.size(), 1)
	var plate := Rect2(plates[0].position + hud.why_tags().position, plates[0].size)
	assert_almost_eq(plate.position.x, hud.panel_rect().end.x, 0.01, "against the window's right edge")
	var row := hud.bar_for(M.HEALTH).get_global_rect()
	assert_almost_eq(plate.get_center().y, row.get_center().y, 0.6, "on the row's own line")
	assert_eq(hud.why_tags().color_of(M.HEALTH), HudStyle.ORANGE, "its arrow's colour")
	_run(hud, WhyTags.FRESH_S, M.HEALTH, -2.0)
	assert_eq(hud.why_tags().color_of(M.HEALTH), HudStyle.QUIET, "read once, then quiet")
	assert_eq(hud.why_tags().size, plates[0].size, "as big as what it says")


func test_the_words_of_the_top_rows_end_where_the_tide_mark_begins() -> void:
	var hud := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(hud)
	await wait_process_frames(2)
	var clock := hud.clock.get_parent() as Control
	var room: float = clock.global_position.x - TideMark.GAP_PX - TideMark.MARK_SIZE.x - hud.meters.panel_rect().end.x
	assert_gt(room, 20.0)
	for key: StringName in [MeterWhy.HEAL, MeterWhy.DROWN, MeterWhy.STORM, MeterWhy.DRY, MeterWhy.STARVED, MeterWhy.EAT, MeterWhy.DRINK, MeterWhy.SUN, MeterWhy.SEA, MeterWhy.WORK, MeterWhy.STING, MeterWhy.HOT_DAY, MeterWhy.SIESTA]:
		for locale: String in ["es", "en"]:
			var word: String = MeterWhy.word(key, locale)
			# The last pixel is the plate's dark edge, which the mark's own may share.
			assert_lte(ceilf(HudStyle.text_px(word)) + WhyTags.PAD_PX.x * 2.0, room + 1.0, word)


# The raft's work takes 0.25 a second, what a glass of the sea takes: it is no reason to keep quiet about the salt.
func test_the_rafts_work_does_not_hide_the_salt() -> void:
	var tuning := meters.tuning
	look.context.phase = DataEnums.DayPhase.DAY
	look.working = true
	look.job_thirst_per_s = (load("res://resources/recipes/raft.tres") as RecipeData).work_thirst_per_s
	assert_gt(look.job_thirst_per_s, 0.0)
	for lone: bool in [true, false]:
		look.context.lone = lone
		for shaded: bool in [true, false]:
			look.context.shaded = shaded
			var known: float = SurvivalRules.thirst_drain(look.context, tuning) + look.job_thirst_per_s
			for cups: int in 3:
				var why: String = "%d cups, %s, %s" % [cups, "alone" if lone else "in a party", "shade" if shaded else "sun"]
				assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -known - 0.25 * cups), MeterWhy.SALT if cups > 0 else MeterWhy.WORK, why)
	# Nor a poison that takes more than the job: the sun of a scorching day, doubled.
	look.context.shaded = false
	look.context.thirst_factor = 1.5
	meters.set_status(DataEnums.Status.POISON, true)
	var hot: float = SurvivalRules.thirst_drain(look.context, tuning)
	assert_eq(look.reason(M.THIRST, MARK.DOWN_FAST, -hot * 2.0 - look.job_thirst_per_s), MeterWhy.POISON)
	# One that takes clearly less than the job is not why: in plain sun, doubled, 0.24 alone and 0.2 with company to the
	# raft's 0.25.
	look.context.thirst_factor = 1.0
	assert_eq(_poisoned_at_the_raft(true), MeterWhy.POISON, "alone it takes as much as the job")
	assert_eq(_poisoned_at_the_raft(false), MeterWhy.WORK)


# What Sed's row says by day in plain sun with a poison that doubles the thirst, at the raft's work.
func _poisoned_at_the_raft(alone: bool) -> StringName:
	look.context.lone = alone
	var plain: float = SurvivalRules.thirst_drain(look.context, meters.tuning)
	return look.reason(M.THIRST, MARK.DOWN_FAST, -plain * 2.0 - look.job_thirst_per_s)


# The note under the clock can be as wide as the words begin: a word it would cut in half waits until it has gone, and
# comes back as fresh as it was. One that it only comes near stays.
func test_a_note_never_cuts_a_word_in_half() -> void:
	const WIDE: String = "Esas cámaras tienen aire del 94, y el que lo echó ya ni se acuerda de la goma ni del camión que se quedó sin ella."
	var run := (load("res://scenes/ui/run_hud.tscn") as PackedScene).instantiate() as RunHud
	add_child_autofree(run)
	run.set_process(false)
	run.meters.set_process(false)
	await wait_process_frames(2)
	var tags := run.meters.why_tags()
	tags.say(M.MORALE, "soledad", HudStyle.ORANGE)
	tags.say(M.ENERGY, "come o duerme", HudStyle.CREAM, true)
	tags.say(M.THIRST, "sed", HudStyle.ORANGE)
	run.meters._place_why(0.0)
	assert_eq(tags.word_of(M.MORALE), "soledad", "no note, no harm")
	run.note_label.show_text(WIDE)
	run.meters._place_why(0.0)
	assert_eq(tags.word_of(M.MORALE), "")
	assert_true(tags.is_waiting(M.MORALE))
	assert_eq(tags.word_of(M.ENERGY), "come o duerme", "the note begins under its letters")
	assert_eq(tags.word_of(M.THIRST), "sed", "the one it does not touch stays")
	assert_eq(tags.plates_shown().size(), 2)
	run.meters._place_why(WhyTags.FRESH_S + 1.0)
	assert_eq(tags.color_of(M.THIRST), HudStyle.QUIET)
	run.note_label.cover(true)
	run.meters._place_why(0.0)
	assert_eq(tags.word_of(M.MORALE), "soledad", "a note that another window covers hides nothing")
	assert_eq(tags.color_of(M.MORALE), HudStyle.ORANGE, "nobody had read it yet")
	# A sign's card, which is as wide as this only with large letters, does as the note does.
	run.sign_note._open = true
	run.sign_note.card.position = Vector2(152.0, 22.0)
	run.sign_note.card.size = Vector2(336.0, 60.0)
	run.meters._place_why(0.0)
	assert_eq(tags.word_of(M.MORALE), "")
	assert_eq(tags.word_of(M.ENERGY), "", "and it stands higher")
	run.sign_note._open = false
	run.meters._place_why(0.0)
	assert_eq(tags.word_of(M.MORALE), "soledad")


func test_a_word_goes_when_its_reason_does() -> void:
	var hud := _hud()
	meters.hunger = 0.0
	_run(hud, 6.0, M.HEALTH, -0.3)
	assert_eq(hud.why_key(M.HEALTH), MeterWhy.STARVED)
	# They eat, and a wound still takes as much: the arrow is the same and hunger is not why.
	meters.hunger = 40.0
	_run(hud, 1.0, M.HEALTH, -0.3)
	assert_eq(hud.why_key(M.HEALTH), MeterWhy.STARVED, "as long as the arrow remembers it")
	_run(hud, MeterTrend.WINDOW_S, M.HEALTH, -0.3)
	assert_ne(hud.trend_for(M.HEALTH).mark(), MARK.NONE)
	assert_eq(hud.why_key(M.HEALTH), &"")


func test_a_sudden_change_has_no_word() -> void:
	var hud := _hud()
	meters.health = 50.0
	_run(hud, 4.0)
	assert_eq(hud.why_key(M.HEALTH), &"")
	meters.hunger = 40.0
	_run(hud, 0.5)
	assert_eq(hud.why_key(M.HEALTH), &"", "without a body there is no place to mend in")
	meters.hunger = 0.0
	_run(hud, 0.2)
	meters.add(M.HEALTH, -20.0)
	_run(hud, 1.0)
	assert_eq(hud.trend_for(M.HEALTH).mark(), MARK.DOWN_FAST, "the arrow remembers the blow")
	assert_eq(hud.why_key(M.HEALTH), &"", "its float told it: hunger is not why")


func test_a_rebind_takes_the_words_away() -> void:
	var hud := _hud()
	meters.thirst = 0.0
	_run(hud, 4.0)
	_run(hud, 2.0, M.HEALTH, -2.0)
	assert_true(hud.why_tags().visible)
	var other := SurvivalMeters.new()
	add_child_autofree(other)
	hud.bind(other)
	assert_false(hud.why_tags().visible)
	assert_eq(hud.why_tags().word_of(M.HEALTH), "")
