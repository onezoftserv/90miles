extends GutTest
## run-bot: the whole-run bot (tests/helpers/run_bot.gd) plays the real rules and its figures stay in
## bands. Bands, not exact values: a tuning change that keeps the game inside the design targets must
## not break this file, and one that leaves them must. Every case but the last is exactly 1 player,
## offline (no hosting, no port, no second peer); the last walks 4 bodies on the offline host through
## the first island and its crossing. The measured table over 20 seeds is the manual scene
## tests/manual/run_bot_table.tscn (openspec/changes/run-bot/design.md "Measured").

const SEED: int = 1


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _play(policy: RunBot.Policy, players: int = 1, islands_limit: int = 0) -> Dictionary:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.islands_limit = islands_limit
	var report: Dictionary = await bot.play(host, SEED, policy, players)
	gut.p(RunBotTable.run_line(report))
	return report


func test_an_attentive_solo_player_wins_a_run_of_the_designed_length() -> void:
	var report: Dictionary = await _play(RunBot.Policy.ATTENTIVE)
	assert_false(report["stalled"], "the bot never ran out of things to do: %s" % report["cause"])
	assert_true(report["won"], "seed %d is a winning seed for an attentive solo player (%s)" % [SEED, report["cause"]])
	assert_eq(report["islands"], 6, "the run crosses all six islands")
	assert_eq(report["alive"], 1)
	# The design target is 40 to 60 minutes; the band leaves a seed room on both sides.
	assert_between(float(report["game_s"]), 30.0 * 60.0, 70.0 * 60.0, "a won run lasts about 40 to 60 game minutes")
	assert_gte(RunBotTable.long_stays(report), 4, "at least 4 islands hold the player over 3 minutes")
	assert_gt(int(report["mends"]) + int(report["builds"]), 1, "the raft is mended or built again on the way")
	for stop: Dictionary in report["stops"]:
		assert_between(float(stop["min_thirst"]), 0.0, 100.0)
		assert_gt(float(stop["min_health"]), 0.0, "island %d: alive" % stop["index"])


func test_a_rusher_solo_does_worse_than_the_attentive_player() -> void:
	var report: Dictionary = await _play(RunBot.Policy.RUSHER)
	assert_false(report["stalled"], "the bot never ran out of things to do: %s" % report["cause"])
	var low: float = 100.0
	for stop: Dictionary in report["stops"]:
		low = minf(low, float(stop["min_thirst"]))
	assert_lt(low, RunBotTable.THIRSTY_BELOW, "a player who stocks nothing goes thirsty")
	assert_eq(int(report["mends"]), 0, "the rusher never mends")


func test_an_idle_solo_player_dies() -> void:
	var report: Dictionary = await _play(RunBot.Policy.IDLE)
	assert_false(report["won"], "standing around loses the run")
	assert_eq(report["alive"], 0, "the idle player dies")
	assert_false(report["stalled"], "the run ends in a death, not at the bot's deadline: %s" % report["cause"])
	assert_lt(float(report["game_s"]), 40.0 * 60.0, "and well before a run's length")


func test_the_same_seed_plays_the_same_run() -> void:
	var first: Dictionary = await _play(RunBot.Policy.IDLE)
	var second: Dictionary = await _play(RunBot.Policy.IDLE)
	assert_eq(RunBotTable.run_line(_no_wall(first)), RunBotTable.run_line(_no_wall(second)), "the bot is deterministic")


func test_four_bodies_build_and_cross_together() -> void:
	var report: Dictionary = await _play(RunBot.Policy.ATTENTIVE, 4, 1)
	assert_eq(report["players"], 4)
	assert_eq(report["cause"], "stopped", "all four left the first island and reached the second")
	assert_eq(report["alive"], 4, "nobody died on the first island or its crossing")
	var stop: Dictionary = report["stops"][0]
	assert_eq(int(stop["built"]), 1, "one raft, built together")
	assert_gt(float(stop["min_thirst"]), 0.0, "the thirstiest drinks first: nobody ran dry")
	# The patrol launch rule: the sandbar's boat sees every launch by day, so they leave at night.
	assert_gte(float(stop["ashore_s"]), 400.0, "they waited for the night to launch")


func _no_wall(report: Dictionary) -> Dictionary:
	var copy: Dictionary = report.duplicate()
	copy.erase("wall_ms")
	return copy
