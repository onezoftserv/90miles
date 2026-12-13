extends GutTest
## el-recado: the norte tells ahead how long until each level, and the careful run bot that reads it
## (`norte_read`) waits only for a still cup due before the grey sky. With exactly 1 player, offline
## (pure tuning reads; the bot's read through its flag and policy, no session needed where it says
## INF):
## - seconds to a level from a stay, for one player and for a stretched party;
## - INF before the first reef and past the last level; 0 once a level has come;
## - the grey sky's seconds follow `cloud_from_level`, INF when the tuning has none;
## - the bot only reads the norte when asked, when careful, and once the norte's first line came.

const TUNING: NorteTuning = preload("res://resources/norte_tuning.tres")


func before_each() -> void:
	WeatherManager.sky.set_norte(0)


func after_each() -> void:
	WeatherManager.sky.set_norte(0)


func test_seconds_to_a_level_for_one_player() -> void:
	var first: float = TUNING.after_s[0]
	var second: float = TUNING.after_s[1]
	assert_almost_eq(TUNING.seconds_to(1, 0.0, 1, 1), first, 0.001)
	assert_almost_eq(TUNING.seconds_to(2, 100.0, 1, 1), second - 100.0, 0.001)
	# The seconds agree with level_for: at the threshold the level has come.
	assert_eq(TUNING.level_for(second, 1, 1), 2)
	assert_almost_eq(TUNING.seconds_to(2, second, 1, 1), 0.0, 0.001)


func test_a_bigger_party_waits_longer() -> void:
	var stretch: float = 1.0 + TUNING.party_stretch * 3.0
	var second: float = TUNING.after_s[1]
	assert_almost_eq(TUNING.seconds_to(2, 0.0, 1, 4), second * stretch, 0.001)
	assert_eq(TUNING.level_for(second * stretch - 1.0, 1, 4), 1)
	assert_eq(TUNING.level_for(second * stretch, 1, 4), 2)


func test_never_before_the_first_reef_nor_past_the_last_level() -> void:
	assert_eq(TUNING.seconds_to(1, 0.0, TUNING.from_stage - 1, 1), INF)
	assert_eq(TUNING.seconds_to(TUNING.levels() + 1, 0.0, 1, 1), INF)
	assert_eq(TUNING.seconds_to(0, 0.0, 1, 1), 0.0)
	assert_eq(TUNING.seconds_to(1, 9999.0, 1, 1), 0.0)


func test_the_grey_sky_follows_the_cloud_level() -> void:
	var at: float = TUNING.after_s[TUNING.cloud_from_level - 1]
	assert_almost_eq(TUNING.seconds_to_clouds(30.0, 1, 1), at - 30.0, 0.001)
	assert_eq(TUNING.seconds_to_clouds(30.0, 0, 1), INF)
	var none := TUNING.duplicate() as NorteTuning
	none.cloud_from_level = 0
	assert_eq(none.seconds_to_clouds(30.0, 1, 1), INF)


func test_the_bot_reads_the_norte_only_when_careful_and_asked() -> void:
	var bot := RunBot.new()
	bot.sky = WeatherManager.sky
	bot.policy = RunBot.Policy.ATTENTIVE
	WeatherManager.sky.set_norte(1)
	# Not asked: any cup due before nightfall is worth the wait, as before.
	bot.norte_read = false
	assert_eq(bot._clouds_left_s(), INF)
	# Asked, but not careful: the rusher never reads it.
	bot.norte_read = true
	bot.policy = RunBot.Policy.RUSHER
	assert_eq(bot._clouds_left_s(), INF)
	# Careful and asked, before the norte's first line: nothing heard yet.
	bot.policy = RunBot.Policy.ATTENTIVE
	WeatherManager.sky.set_norte(0)
	assert_eq(bot._clouds_left_s(), INF)
