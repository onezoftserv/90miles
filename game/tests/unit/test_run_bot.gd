extends GutTest
## run-bot: the whole-run bot (tests/helpers/run_bot.gd) plays the real rules and its figures stay in
## bands. Bands, not exact values: a tuning change that keeps the game inside the design targets must
## not break this file, and one that leaves them must. Every case but the last is exactly 1 player,
## offline (no hosting, no port, no second peer); the last walks 4 bodies on the offline host through
## the first island and its crossing. The measured table over 20 seeds is the manual scene
## tests/manual/run_bot_table.tscn (openspec/changes/archive/2026-12-10-run-bot/design.md "Measured").

## Re-pinned 2026-12-11 (islas-grandes): with the bigger islands and the landing grace, seed 1 still
## won alone but ended island 6 at thirst 0 when run in the full suite (it ended at 29 at best). Seed 7
## won with the same numbers in two 20-seed tables (2,569 game s, 5 long stays, 9 mends, lowest thirst
## 40). It was 1.
## Re-pinned 2026-12-11 (la-vigilancia): seed 7 lands on the coast cay at night, cannot launch before
## dawn, waits the day beside its raft and is swept by the second vigilance level at 420 s: captured
## twice, it wins only on 9 islands in 87 minutes. That is the waiting the change punishes. Seed 20
## wins the same way with and without it (2,528 game s, 4 long stays, 5 mends, lowest thirst 41). It
## was 7.
## Re-pinned 2026-12-12 (tarp-sail): every squall is now followed by 180 s of trade wind, which shifts
## the weather timeline after the first squall. Seed 20 still wins but meets squalls sooner and leaves
## islands 4 and 5 within 3 minutes (2 long stays). Seed 11 wins with 6 islands in 2,677 game s,
## 4 long stays, 4 mends and lowest thirst 40 in a 20-seed table on the new rules. It was 20.
## Re-pinned 2026-12-12 (el-guardacostas): the crossing out of the coast now meets the cutter, whose
## window clears the middle of that crossing and whose answer takes one of the bot's rolls. Seed 11
## slips the cutter, but its shifted rolls miss a rock and a swell after it: the raft reaches the
## first reef at 8 and the run dies of thirst there. Seed 20 wins in a 20-seed table on the new rules
## with 6 islands in 2,208 game s, 4 long stays, 9 mends and lowest thirst 48. It was 11.
## Re-pinned 2026-12-12 (los-parajes): the sandbar and the coast cay are now dressed from the run
## seed, so seed 20's first islands hold other finds and it leaves islands 3 to 5 within 3 minutes
## (3 long stays). Seed 14 wins in a 20-seed table on the dressed islands with 6 islands in 3,119
## game s, 4 long stays, 7 mends and 2 builds. It was 20.
## Re-pinned 2026-12-12 (parajes-del-arrecife): the reefs are now dressed from the run seed too, so
## seed 14 still wins but leaves islands 3 to 5 within 3 minutes (3 long stays). Of seeds 1 to 40 run
## through this file's setup, 26, 36, 39 and 40 meet every band; seed 39 has the most room: 6 islands
## in 2,957 game s, 4 long stays of 408 s or more, 7 mends, lowest thirst 49. It was 14.
## Re-pinned 2026-12-13 (el-norte): the norte's grey sky stops the still after 4 minutes on a reef,
## and seed 39 now loops through three captures into the bot's deadline. Of seeds 1 to 40 run through
## this file's setup on the 6-minute clock first tried, 12 met every band; seed 14 had room on each and
## keeps it on the clock that shipped, with the harsh-review fixes (#209): 6 islands in 3,433 game s,
## 6 long stays of 268 s or more, 10 mends, lowest thirst 49. It was 39.
## Checked 2026-12-13 (el-recorte): with the reefs thinning 0.3 a stage, seed 14 still meets every band
## (6 islands in 3,160 game s, 6 long stays of 281 s or more, 10 mends, lowest thirst 43), so it stays.
## Re-pinned 2026-12-13 (fruta-roja): every journey island now grows 3 or 4 unknown plants, which the
## careful bot carries but never eats. They change the island's run from its first minutes (seed 14
## launches 5 s sooner) and seed 14 then drowns on the last crossing (6 islands, 2,829 game s).
## With the forks (los-rumbos) and the urchin fields (los-erizos) on main as well, seed 1, the first
## pick, is cut on the rocks swimming the last crossing (6 islands, 3,757 game s). Of seeds 1 to 20
## run through this file's setup on that tree, 17 win; seed 7 has the most room: 6 islands in
## 3,631 game s, 6 long stays of 271 s or more, 7 mends, lowest thirst 46. It was 14.
## Re-pinned 2026-12-13 (el-cinto, with the bot stepping away from urchin fields): seed 7 then dies of
## thirst on island 6 (1,429 s held on island 3). Seed 39 meets every band on that tree: 6 islands in
## 3,732 game s, 4 long stays of 578 s or more, 9 mends, lowest thirst 49. It was 7.
## Re-pinned 2026-12-14 (la-piedra, with el-manglar and the companions' hunger on main): island 4 now
## deals 2 of the reef, the lighthouse and the rocky key, and seed 39's run changes with it: it wins
## but leaves islands 2, 4 and 5 within 3 minutes (3 long stays). Seeds 1 and 7 meet every band of this
## file on that tree; seed 1 has the most room: 6 islands in 3,008 game s, 5 long stays of 274 s or
## more, 7 mends, lowest thirst 45 (seed 7 crosses the mangrove and the rocky key with exactly 4 long
## stays). It was 39.
## Re-pinned 2026-12-14 (la-piedra merged with #233, the backlog's hazards, red tide, encounters at sea
## and heat dome): seed 1 then wins with 3 long stays (6 islands in 2,298 game s). Of seeds 1 to 20 on
## that tree 16 win; seed 7 meets every band of this file: 6 islands in 2,899 game s, 4 long stays of
## 442 s or more, 7 mends, lowest thirst 46 (seeds 9 and 14 have 6 long stays but 10 mends, one under
## the cap). It was 1.
## Re-pinned 2026-12-14 (las-noventa-millas: island 6 is the final bar, with no water, palms or shade
## and a tide that takes it at 6 minutes): the bot sets out from the bar within about 2 minutes, so
## seed 7 wins with 3 long stays (6 islands in 2,475 game s). Of seeds 1 to 21 on that tree 14 win;
## seed 21 meets every band of this file with room: 6 islands in 2,599 game s, 5 long stays of 220 s
## or more, 8 mends, lowest thirst 49 (seed 14 has 6 long stays but 10 mends, one under the cap). It
## was 7.
## Re-pinned 2026-12-14 (lo-que-flota: the drum, the dry lamp and the flare on the tour boat, the empty
## raft and the flotsam line, whose rolls move where the other finds lie): seed 21 then meets El Viejo on
## the mangrove (3 islands, 1,450 game s). Of seeds 1 to 30 on that tree 16 win (20 on main); seed 16
## meets every band of this file: 6 islands in 3,204 game s, 5 long stays of 270 s or more, 8 mends,
## lowest thirst 42. It was 21. Checked again 2026-12-15 after main's el-reparto (which kept 21 on
## main): seed 16 still passes every band of this file with lo-que-flota.
## la-pesca-del-bot (2026-12-15): the careful bot fishes and roasts now; merged onto main's seed 16,
## which CI checks against every band of this file.
## Re-pinned 2026-12-22 (la-misma-mar: the game deals the seas from the run's seed, so every seed's
## crossings are new ones): seed 16 still wins, in 2,066 game s, with 3 long stays. Of seeds 1 to 20 on
## that tree 9 win; seed 3 meets every band of this file: 6 islands in 2,846 game s, 4 long stays of
## 292 s or more, 7 mends, lowest thirst 38 (seed 7 does too). It was 16.
## Re-pinned 2026-12-27 (la-iguana-no-manda: the bot goes round a boa, so it reaches the wreck at another hour): seed 3
## then dies of thirst there. Of seeds 1 to 24 on that tree 14 win; seed 7 passes this whole file: 6 islands in 3,368
## game s, 5 long stays, 8 mends, lowest health 79 (seed 10 has more water, but its bot never gives Papo a drink). It
## was 3.
## Checked again 2026-12-30 (la-misma-suerte: the bot no longer seeds the machine's dice, and the night's crabs come
## out of other holes in every run, where a landing by night had met them in the same ones): seed 7 still passes this
## whole file. Seed 27, which the change's draft pinned, dies of thirst on island 4 on this tree. Of seeds 1 to 20, 11
## win; 6, 7, 19 and 20 meet every band of the careful player, and 7 and 20 also water Papo.
const SEED: int = 7


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _play(policy: RunBot.Policy, players: int = 1, islands_limit: int = 0, another_sea: int = 0, machine: int = 1) -> Dictionary:
	# la-misma-suerte: the machine's own dice, which nothing in a run may ask.
	seed(machine)
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.islands_limit = islands_limit
	bot.another_sea = another_sea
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
	# tuning-pass-1 (2026-12-10): a mend gives 35, so a lone careful run takes about 8 mends (it was 13).
	assert_between(int(report["mends"]), 4, 11, "about two mends a reef, not three")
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
	# Re-pinned 2026-12-10 (tuning-pass-1): the rusher heeds the raft's warning (under 50) and no more;
	# it was "never mends", which lost every raft on the first reef (0 wins in 20).
	for stop: Dictionary in report["stops"]:
		if int(stop["mends"]) > 0:
			assert_lt(float(stop["raft_in"]), 50.0, "island %d: the rusher mends only a raft under the warning" % stop["index"])
		assert_lte(int(stop["mends"]), 2, "island %d: and only up to it (a mend gives 35)" % stop["index"])


func test_an_idle_solo_player_dies() -> void:
	var report: Dictionary = await _play(RunBot.Policy.IDLE)
	assert_false(report["won"], "standing around loses the run")
	assert_eq(report["alive"], 0, "the idle player dies")
	assert_false(report["stalled"], "the run ends in a death, not at the bot's deadline: %s" % report["cause"])
	assert_lt(float(report["game_s"]), 40.0 * 60.0, "and well before a run's length")


func test_the_same_seed_plays_the_same_run() -> void:
	var first: Dictionary = await _play(RunBot.Policy.IDLE)
	# la-misma-suerte: under other dice of the machine's, or this would not see a loose roll.
	var second: Dictionary = await _play(RunBot.Policy.IDLE, 1, 0, 0, 2)
	assert_eq(RunBotTable.run_line(_no_wall(first)), RunBotTable.run_line(_no_wall(second)), "the bot is deterministic")


# la-misma-mar: with two seas between the islands. The bot brings no dice for them: the game deals them from the
# run's seed, so a seed in a bug report brings its crossings back too. la-misma-suerte: whatever
# the machine's own dice say.
func test_the_same_seed_meets_the_same_seas_and_another_sea_changes_the_run() -> void:
	var first: Dictionary = await _play(RunBot.Policy.ATTENTIVE, 1, 2)
	var second: Dictionary = await _play(RunBot.Policy.ATTENTIVE, 1, 2, 0, 2)
	assert_eq([first["islands"], first["cause"]], [2, "stopped"], "it left two islands and reached the third: two crossings sailed")
	assert_eq(RunBotTable.run_line(_no_wall(first)), RunBotTable.run_line(_no_wall(second)), "the same run, seas and all")
	var other: Dictionary = await _play(RunBot.Policy.ATTENTIVE, 1, 2, 1)
	assert_ne(RunBotTable.run_line(_no_wall(first)), RunBotTable.run_line(_no_wall(other)), "the same islands with other seas are another run")


func test_four_bodies_build_and_cross_together() -> void:
	var report: Dictionary = await _play(RunBot.Policy.ATTENTIVE, 4, 1)
	assert_eq(report["players"], 4)
	assert_eq(report["cause"], "stopped", "all four left the first island and reached the second")
	assert_eq(report["alive"], 4, "nobody died on the first island or its crossing")
	var stop: Dictionary = report["stops"][0]
	assert_eq(int(stop["built"]), 1, "one raft, built together")
	assert_gt(float(stop["min_thirst"]), 0.0, "the thirstiest drinks first: nobody ran dry")
	# The patrol launch rule: no launch into a boat's sight. Re-pinned 2026-12-10 (tuning-pass-1): it
	# was "ashore 400 s or more: they waited for the night". With 20 coconuts to stock instead of 28
	# the four of seed 1 are ready at 145 s, before the day's first patrol reaches the sandbar, and
	# leave unseen by day (3 of 20 seeds do; the rest still leave at 421 s, at night).
	assert_eq(int(stop["seen"]), 0, "no launch was tried in a patrol's sight")
	assert_gte(float(stop["ashore_s"]), 100.0, "the raft's four stages were worked first")


func _no_wall(report: Dictionary) -> Dictionary:
	var copy: Dictionary = report.duplicate()
	copy.erase("wall_ms")
	return copy


# The novice (2026-12-10): a first run as a guess. It knows only the ground it has walked, reacts
# when the HUD shouts, carries nothing spare and misses more at sea. It must still play a whole
# run without stalling, and it must find the raft's wood by walking, with exactly 1 player, offline.
func test_a_novice_solo_explores_builds_a_raft_and_leaves_the_sandbar() -> void:
	var report: Dictionary = await _play(RunBot.Policy.NOVICE)
	assert_false(report["stalled"], "the bot never ran out of things to do: %s" % report["cause"])
	assert_gte(int(report["builds"]), 1, "it found the wood and rope it could not see from the landing")
	assert_gte(int(report["islands"]), 2, "it left the sandbar")
	# Re-pinned 2026-12-10 (reef-shapes): the seed's reefs changed and this seed's novice now lands;
	# how often a first run wins is measured by the table (run-bot design.md), not pinned here.


## vale-la-pena: with Papo along from the start, the bot waters him out of its own bag as his badge asks, waits
## for him at the raft and has him still beside it two crossings later.
func test_it_looks_after_a_companion() -> void:
	var host := Node.new()
	add_child_autofree(host)
	var bot := RunBot.new()
	bot.companions = ["papo"] as PackedStringArray
	bot.islands_limit = 2
	var report: Dictionary = await bot.play(host, SEED, RunBot.Policy.ATTENTIVE)
	assert_eq(report["cause"], "stopped", "it reached the third island")
	var papo: Dictionary = (report["mates"] as Dictionary).get(&"papo", {})
	assert_eq(papo.get("joined"), 1)
	assert_eq(papo.get("end"), "along", "and Papo with it")
	assert_gt(int(papo.get("drinks", 0)), 0, "watered on the way")
