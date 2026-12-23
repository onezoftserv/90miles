extends Node
## run-bot: the measured table. Plays whole runs with RunBot (tests/helpers/run_bot.gd) over a range
## of seeds, policies and party sizes and prints one line per run and one row per (policy, party):
##   godot --headless --path game res://tests/manual/run_bot_table.tscn -- --seeds=20 --from=1 \
##       --policies=attentive,rusher,idle,novice --party=1,4 [--meta[=<level>]] [--meta-parts=keepsakes,carry,boosts] [--sight=<tiles>] [--water=0|1] [--lightning=0|1] [--posts-off=<creature id>,...] [--heading=first|main|random|<chain id>[+<another>...]] [--norte-hurry=0|1] [--norte-read=0|1] [--fish=0|1] [--sea=<number>] [--verbose] [--events] [--trace]
##       [--set=<res path>:<property path>=<value> ...] [--variant=<chain or island id>:<variant id> ...]
##       [--set-piece=<set piece id>:0|1 ...] [--flags=<run flag>,<run flag>...] [--oficio=<background id>]
##       [--companions=<npc id>[:<island>],...]
## `--set` tries a number without editing a file (tuning-pass-1): it loads the resource, keeps it
## for the whole batch and writes the value (GDScript literal syntax, read by `str_to_var`) to the
## property; a path steps through arrays, dictionaries and sub-resources with "/":
##   --set=res://resources/party_tuning.tres:thin_per_stage=0.3
##   --set=res://resources/islands/coast_cay.tres:drink_effects/1/amount=-8.0
## A scene, not a `-s` script, because the bot names the project's classes and autoloads.
## "RUNBOT run ..." lines are one run each; "RUNBOT row ..." lines are medians with ranges.
## agua-dulce: --water=0|1 turns the water techniques off or on for every policy (RunBot.water); each
## run also prints a "RUNBOT water ..." line: stills set, still cups taken, cups distilled, fires lit and
## the thirst each kind of item gave (`drank=coco:120,rain_cup:50,...`).
## la-pesca-del-bot: --fish=0|1 turns fishing and roasting off or on for every policy (RunBot.fish; by
## default the careful player and the rusher do it); each run also prints a "RUNBOT food ..." line:
## spears made, fish caught on the line and with the spear, seconds fished, pieces roasted, fires lit
## to roast, and raw and roasted pieces eaten.
## la-misma-mar: --sea=<number> above 0 plays the same islands with other seas (RunBot.another_sea); without it
## the run's seed deals them, as in the game.
## el-faro-apagado: --variant=<chain id>:<variant id> pins that chain to one of its variants for the
## whole batch (ChainVariants.pin; an empty id pins the standard), so a band can measure the dark
## lighthouse against the lit one; the water line also counts the broken wells fixed (wells_fixed).
## el-caserio: a hand-drawn island's id pins it the same way (--variant=coast_cay:caserio, the fishing
## village; --variant=coast_cay: the bunker).
## bien-comio-y-dormio: --rest=0|1 turns resting a hurt off on or off for every policy (RunBot.rest; by
## default the careful player does it); each run also prints a "RUNBOT rest ..." line: siestas and nights
## lain down for, seconds of it, health that came back lying down, hot food eaten for a hurt, fires lit to
## sleep by.
## la-que-no-salio: --inland=0|1 turns the walk to what somebody left far inland off or on for every policy
## (RunBot.inland; by default the careful player goes); each run also prints a "RUNBOT inland ..." line:
## things taken there and fittings made of them.
## el-hotel: and the fires lit to boil water (boil_fires), the cups that came off the sticks boiled
## (boiled), the raw cups drunk (raw_cups) and the drinks that made the drinker sick (sick).
## --seed-list=3,6,8 plays those seeds instead of --seeds/--from (the seeds whose fork offers an island).
## los-rayos: --lightning=0 keeps the storm key's lightning from striking for the whole batch
## (LightningKeeper.enabled, reset at the end), so a band compares the same seeds with and without it;
## each run also prints a "RUNBOT lightning ..." line: strikes marked, bodies struck and the bots' drops.
## la-iguana: --posts-off=<creature id>[,<another>...] rolls those kinds' creature posts as ever but
## stands none of them (CreaturePosts.left_out, reset at the end), so a band compares the rocky key
## and the storm key with and without their iguanas and every other post stays put.
## la-jauria: each run also prints a "RUNBOT dogs ..." line: the feral dogs that stood, their darts,
## bites and meals, the hunts on a bot and the bots' waits in the shallows for them.
## la-desembocadura: each run also prints a "RUNBOT bull ..." line: the bull sharks that stood, the
## circles they began on a bot, their strikes and the bots' runs for land from them.
## la-balsa-en-la-sala: --set-piece=<set piece id>:1 stands that set piece wherever a drawn island
## names it, :0 never (SetPieceSites.pin, reset at the end), so a band compares the village with and
## without the living-room raft (--variant=coast_cay:caserio --set-piece=balsa_en_la_sala:1); each
## run also prints a "RUNBOT set_pieces ..." line: the sites that stood, those closed and the set-piece
## panels the host's HUD opened (no bot rule uses one).
## el-apagon: each run also prints a "RUNBOT generators ..." line: the generators that stood (the
## resort's) and their starts, cuts and fixes (no bot rule starts one). A --set value of null clears
## an object field, so a band compares the resort without its generator:
## --set=res://resources/pois/planta_electrica.tres:generator=null.
## la-avioneta: each run also prints a "RUNBOT plane ..." line: the stays the patrol plane stood over, its
## passes and the parties it saw (the bot does not hide). --set-piece=patrol_plane:1 (or :0) pins it.
## el-dron: each run also prints a "RUNBOT drone ..." line: the far stays the drone stood over, its
## passes and the waves it saw (no bot rule waves). --set-piece=the_drone:1 stands it over every far and
## final island, :0 never, so a band compares the far islands with and without it.
## el-concurso: each run also prints a "RUNBOT concurso ..." line: the rocky key stays the radio contest
## stood on, the shows that aired and the calls that won (no bot rule calls). --set-piece=radio_contest:1
## stands it on every rocky key, :0 never.
## la-cama: each run also prints a "RUNBOT cama ..." line: the storm key stays whose family's bed a
## careful bot looked at after the hurricane, the times a bot lay down in it and the whole days slept
## (each a restore). Only the careful policy lies down (design D9). --set=res://resources/pois/
## casa_de_la_familia.tres:bed=null takes the bed away, so a band compares the key with and without it.
## la-lancha-de-las-seis: each run also prints a "RUNBOT lancha ..." line: the lighthouse stays with the
## six o'clock launch, the laps it came into sight for, its reports, the crossings launched on a report
## (radioed: they meet the cutter) and those the cutter ended caught (no bot rule is new: the bot takes
## cover from its lit beam as from any patrol's).
## cada-cosa-sirve: each run also prints a "RUNBOT items ..." line, `id:laid/taken/spent/lying` per item:
## units on the islands' ground as the party landed, taken into a bag (picked up, made or given), spent
## out of one (used, built with, dropped or lost) and still lying as the party left.
## el-aire-de-todos: --oficio=<background id> gives every player of the batch that oficio (--oficio=
## ex_militar); without it the first is a Pescador, as a fresh install is, and the others have none.
## el-canal-68: --flags=<flag>,<flag> sets those run flags on the host as each run starts
## (--flags=pescador_radio: the Miami fisherman takes the last patrol's place on the Strait); each run
## also prints a "RUNBOT fisherman ..." line: the flags set and the crossings that met him.
## vale-la-pena: --companions=papo,dayana:3 has those companions travel with the bot from the run's start,
## or from the island after the colon on; the bot cures, waters and feeds them as their badges ask, and each run
## also prints a "RUNBOT mate ..." line for each: the island it joined on, the drinks, meals and cures it
## was handed, what it brought and how it ended (along, dead, left, stayed).

var seeds: int = 5
var from: int = 1
## el-faro-apagado: the seeds to play when given (--seed-list), instead of `seeds` from `from`.
var seed_list: PackedInt32Array = []
var policies: PackedStringArray = ["attentive", "rusher", "idle"]
## el-canal-68: run flags set on the host at each run's start (--flags).
var run_flags: PackedStringArray = []
## el-aire-de-todos: the oficio every player has (--oficio); empty for the game's own.
var oficio: StringName = &""
## vale-la-pena: the companions along (RunBot.companions).
var companions: PackedStringArray = []
var parties: PackedInt32Array = [1, 4]
var verbose: bool = false
var events: bool = false
var trace: bool = false
## la-medida: --meta plays every run at the top of the between-runs layer (RunBot.meta).
var meta: bool = false
## la-medida: --meta=<level> sets the Experiencia level of a --meta run (default the top), and
## --sight=<tiles> plays every policy knowing only what it has seen (RunBot.sight_tiles).
var meta_level: int = -1
var sight: float = -1.0
## --meta-parts=keepsakes,carry,boosts: the parts a --meta run carries (RunBot.meta_parts).
var meta_parts: PackedStringArray = ["keepsakes", "carry", "boosts"]
## agua-dulce: -1 the policy's own knowledge of the water techniques, 0 none, 1 all (RunBot.water).
var water: int = -1
## el-faro: the heading policy at a fork for every run (RunBot.heading): first, main, a chain id or random;
## el-manglar: several joined by "+", tried in order at each fork.
var heading: String = "first"
## el-norte: --norte-hurry=1 has the careful bot stop waiting for its still's cup at the norte's first
## level (RunBot.norte_hurry; off by default: the grey sky ends the wait).
var norte_hurry: bool = false
## el-recado: the careful bot sets and waits for a still only for cups due before the grey sky
## (RunBot.norte_read, on by default); --norte-read=0 is el-norte's old bot.
var norte_read: bool = true
## jalen-parejo: --ropes=0 is a bot that leaves the raft's ropes alone (RunBot.pull_ropes).
var pull_ropes: bool = true
## la-pesca-del-bot: -1 the policy's own fishing and roasting, 0 none, 1 always (RunBot.fish).
var fish: int = -1
## bien-comio-y-dormio: -1 the policy's own resting of a hurt, 0 none, 1 always (RunBot.rest).
var rest: int = -1
## la-que-no-salio: -1 the policy's own, 0 nobody goes, 1 everybody does (RunBot.inland).
var inland: int = -1
## la-misma-mar: the seas (RunBot.another_sea).
var sea: int = 0
# The resources `--set` wrote to: held so every run of the batch reads the same objects.
var _kept: Array[Resource] = []


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--seeds="):
			seeds = int(arg.trim_prefix("--seeds="))
		elif arg.begins_with("--from="):
			from = int(arg.trim_prefix("--from="))
		elif arg.begins_with("--seed-list="):
			for part: String in arg.trim_prefix("--seed-list=").split(",", false):
				seed_list.append(int(part))
		elif arg.begins_with("--ropes="):
			pull_ropes = arg.trim_prefix("--ropes=") != "0"
		elif arg.begins_with("--policies="):
			policies = arg.trim_prefix("--policies=").split(",")
		elif arg.begins_with("--party="):
			parties = PackedInt32Array()
			for part: String in arg.trim_prefix("--party=").split(","):
				parties.append(int(part))
		elif arg.begins_with("--set="):
			_override(arg.trim_prefix("--set="))
		elif arg.begins_with("--variant="):
			var pinned: PackedStringArray = arg.trim_prefix("--variant=").split(":")
			if pinned.size() != 2 or pinned[0].is_empty():
				push_error("--variant wants <chain id>:<variant id>: %s" % arg)
			else:
				ChainVariants.pin(StringName(pinned[0]), StringName(pinned[1]))
		elif arg.begins_with("--set-piece="):
			var piece: PackedStringArray = arg.trim_prefix("--set-piece=").split(":")
			if piece.size() != 2 or piece[0].is_empty() or not (piece[1] == "0" or piece[1] == "1"):
				push_error("--set-piece wants <set piece id>:0|1: %s" % arg)
			else:
				SetPieceSites.pin(StringName(piece[0]), piece[1] == "1")
		elif arg.begins_with("--flags="):
			run_flags = arg.trim_prefix("--flags=").split(",", false)
		elif arg.begins_with("--oficio="):
			oficio = StringName(arg.trim_prefix("--oficio="))
			if not GameState.content.has_entry(Oficio.CONTENT_TYPE, oficio):
				push_error("--oficio wants a background id: %s" % arg)
		elif arg.begins_with("--companions="):
			companions = arg.trim_prefix("--companions=").split(",", false)
		elif arg == "--meta":
			meta = true
		elif arg.begins_with("--meta="):
			meta = true
			meta_level = int(arg.trim_prefix("--meta="))
		elif arg.begins_with("--meta-parts="):
			meta_parts = arg.trim_prefix("--meta-parts=").split(",", false)
		elif arg.begins_with("--sight="):
			sight = float(arg.trim_prefix("--sight="))
		elif arg.begins_with("--water="):
			water = int(arg.trim_prefix("--water="))
		elif arg.begins_with("--lightning="):
			LightningKeeper.enabled = int(arg.trim_prefix("--lightning=")) != 0
		elif arg.begins_with("--posts-off="):
			for part: String in arg.trim_prefix("--posts-off=").split(",", false):
				CreaturePosts.left_out.append(StringName(part))
		elif arg.begins_with("--heading="):
			heading = arg.trim_prefix("--heading=")
		elif arg.begins_with("--norte-read="):
			norte_read = int(arg.trim_prefix("--norte-read=")) != 0
		elif arg.begins_with("--sea="):
			sea = int(arg.trim_prefix("--sea="))
		elif arg.begins_with("--fish="):
			fish = int(arg.trim_prefix("--fish="))
		elif arg.begins_with("--inland="):
			inland = int(arg.trim_prefix("--inland="))
		elif arg.begins_with("--rest="):
			rest = int(arg.trim_prefix("--rest="))
		elif arg.begins_with("--norte-hurry="):
			norte_hurry = int(arg.trim_prefix("--norte-hurry=")) != 0
		elif arg == "--verbose":
			verbose = true
		elif arg == "--events":
			events = true
		elif arg == "--trace":
			events = true
			trace = true
	_main.call_deferred()


# One `--set`: "<res path>:<property path>=<value>".
func _override(spec: String) -> void:
	var eq: int = spec.find("=")
	var colon: int = spec.find(":", 6)
	if eq < 0 or colon < 0 or colon > eq:
		push_error("--set wants <res path>:<property path>=<value>: %s" % spec)
		return
	var resource: Resource = load(spec.substr(0, colon))
	var steps: PackedStringArray = spec.substr(colon + 1, eq - colon - 1).split("/")
	# el-apagon: the word null clears an object field (str_to_var reads anything it cannot as null).
	var text: String = spec.substr(eq + 1)
	var value: Variant = null if text == "null" else str_to_var(text)
	if resource == null or (value == null and text != "null"):
		push_error("--set: no such resource, or a value str_to_var cannot read: %s" % spec)
		return
	_kept.append(resource)
	var at: Variant = resource
	for i: int in steps.size() - 1:
		at = _step(at, steps[i])
	var last: String = steps[steps.size() - 1]
	if at is Array:
		at[int(last)] = value
	elif at is Dictionary:
		at[_key(at, last)] = value
	elif at is Object and last in at:
		at.set(last, value)
	else:
		push_error("--set: nothing called %s in %s" % [last, spec])
		return
	print("RUNBOT set %s" % spec)


func _step(at: Variant, step: String) -> Variant:
	if at is Array:
		return at[int(step)]
	if at is Dictionary:
		return at[_key(at, step)]
	return (at as Object).get(step)


# A dictionary's key as the dictionary spells it (a StringName, an int or a String).
func _key(at: Dictionary, step: String) -> Variant:
	for key: Variant in at:
		if str(key) == step:
			return key
	return step


func _main() -> void:
	for party: int in parties:
		for policy_name: String in policies:
			var runs: Array[Dictionary] = []
			var played: Array = Array(seed_list) if not seed_list.is_empty() else range(from, from + seeds)
			for run_seed: int in played:
				var bot := RunBot.new()
				bot.log_events = events
				bot.trace = trace
				bot.meta = meta
				bot.meta_level = meta_level
				bot.sight = sight
				bot.meta_parts = meta_parts
				bot.water = water
				bot.heading = heading
				bot.norte_hurry = norte_hurry
				bot.norte_read = norte_read
				bot.pull_ropes = pull_ropes
				bot.fish = fish
				bot.rest = rest
				bot.inland = inland
				bot.another_sea = sea
				bot.run_flags = run_flags
				bot.oficio = oficio
				bot.companions = companions
				var started: int = Time.get_ticks_msec()
				var report: Dictionary = await bot.play(self, run_seed, RunBot.policy_of(policy_name), party)
				report["wall_ms"] = Time.get_ticks_msec() - started
				runs.append(report)
				print(RunBotTable.run_line(report))
				var made: Dictionary = report.get("water", {})
				var drank: Dictionary = report.get("drank", {})
				var sips: PackedStringArray = []
				var drank_ids: Array = drank.keys()
				drank_ids.sort_custom(func(a: Variant, b: Variant) -> bool: return String(a) < String(b))
				for id: Variant in drank_ids:
					sips.append("%s:%d" % [id, roundi(float(drank[id]))])
				print("RUNBOT water seed=%d players=%d stills=%d still_cups=%d distilled=%d fires=%d well_cups=%d wells_fixed=%d boil_fires=%d boiled=%d raw_cups=%d sick=%d drank=%s" % [run_seed, party, int(made.get("stills", 0)), int(made.get("still_cups", 0)), int(made.get("distilled", 0)), int(made.get("fires", 0)), int(made.get("well_cups", 0)), int(made.get("wells_fixed", 0)), int(made.get("boil_fires", 0)), int(made.get("boiled", 0)), int(made.get("raw_cups", 0)), int(made.get("sick", 0)), ",".join(sips)])
				var bolts: Dictionary = report.get("lightning", {})
				print("RUNBOT lightning seed=%d players=%d strikes=%d hits=%d ducks=%d" % [run_seed, party, int(bolts.get("strikes", 0)), int(bolts.get("hits", 0)), int(bolts.get("ducks", 0))])
				var dogs: Dictionary = report.get("dogs", {})
				print("RUNBOT dogs seed=%d players=%d dogs=%d hunts=%d darts=%d bites=%d meals=%d waits=%d" % [run_seed, party, int(dogs.get("dogs", 0)), int(dogs.get("hunts", 0)), int(dogs.get("darts", 0)), int(dogs.get("bites", 0)), int(dogs.get("meals", 0)), int(dogs.get("waits", 0))])
				var bull: Dictionary = report.get("bull", {})
				print("RUNBOT bull seed=%d players=%d sharks=%d circles=%d strikes=%d escapes=%d" % [run_seed, party, int(bull.get("sharks", 0)), int(bull.get("circles", 0)), int(bull.get("strikes", 0)), int(bull.get("escapes", 0))])
				var pieces: Dictionary = report.get("set_pieces", {})
				print("RUNBOT set_pieces seed=%d players=%d stood=%d closed=%d panels=%d" % [run_seed, party, int(pieces.get("stood", 0)), int(pieces.get("closed", 0)), int(pieces.get("panels", 0))])
				var plants: Dictionary = report.get("generators", {})
				print("RUNBOT generators seed=%d players=%d stood=%d starts=%d cuts=%d fixes=%d" % [run_seed, party, int(plants.get("stood", 0)), int(plants.get("starts", 0)), int(plants.get("cuts", 0)), int(plants.get("fixes", 0))])
				var planes: Dictionary = report.get("planes", {})
				print("RUNBOT plane seed=%d players=%d stood=%d passes=%d seen=%d" % [run_seed, party, int(planes.get("stood", 0)), int(planes.get("passes", 0)), int(planes.get("seen", 0))])
				var drones: Dictionary = report.get("drones", {})
				print("RUNBOT drone seed=%d players=%d stood=%d passes=%d seen=%d" % [run_seed, party, int(drones.get("stood", 0)), int(drones.get("passes", 0)), int(drones.get("seen", 0))])
				var contests: Dictionary = report.get("contests", {})
				print("RUNBOT concurso seed=%d players=%d stood=%d aired=%d won=%d" % [run_seed, party, int(contests.get("stood", 0)), int(contests.get("aired", 0)), int(contests.get("won", 0))])
				var cama: Dictionary = report.get("cama", {})
				print("RUNBOT cama seed=%d players=%d stood=%d slept=%d restored=%d" % [run_seed, party, int(cama.get("stood", 0)), int(cama.get("slept", 0)), int(cama.get("restored", 0))])
				var lancha: Dictionary = report.get("lancha", {})
				print("RUNBOT lancha seed=%d players=%d stood=%d passes=%d reports=%d radioed=%d caught=%d" % [run_seed, party, int(lancha.get("stood", 0)), int(lancha.get("passes", 0)), int(lancha.get("reports", 0)), int(lancha.get("radioed", 0)), int(lancha.get("caught", 0))])
				var fisherman: Dictionary = report.get("fisherman", {})
				print("RUNBOT fisherman seed=%d players=%d flags=%s crossings=%d" % [run_seed, party, String(fisherman.get("flags", "")), int(fisherman.get("crossings", 0))])
				var mates: Dictionary = report.get("mates", {})
				for id: StringName in mates:
					var mate: Dictionary = mates[id]
					print("RUNBOT mate seed=%d players=%d id=%s joined=%d drinks=%d meals=%d cures=%d gifts=%d end=%s" % [run_seed, party, id, int(mate["joined"]), int(mate["drinks"]), int(mate["meals"]), int(mate["cures"]), int(mate["gifts"]), mate["end"]])
				var food: Dictionary = report.get("food", {})
				print("RUNBOT food seed=%d players=%d spears=%d fish_line=%d fish_spear=%d fish_s=%d roasted=%d roast_fires=%d ate_raw=%d ate_roasted=%d" % [run_seed, party, int(food.get("spears", 0)), int(food.get("fish_line", 0)), int(food.get("fish_spear", 0)), int(food.get("fish_s", 0)), int(food.get("roasted", 0)), int(food.get("roast_fires", 0)), int(food.get("ate_raw", 0)), int(food.get("ate_roasted", 0))])
				var rested: Dictionary = report.get("rest", {})
				print("RUNBOT rest seed=%d players=%d siestas=%d nights=%d rest_s=%d healed=%d meals=%d fires=%d" % [run_seed, party, int(rested.get("siestas", 0)), int(rested.get("nights", 0)), int(rested.get("rest_s", 0)), int(rested.get("healed", 0)), int(rested.get("meals", 0)), int(rested.get("fires", 0))])
				var inland_got: Dictionary = report.get("inland", {})
				print("RUNBOT inland seed=%d players=%d taken=%d fitted=%d" % [run_seed, party, int(inland_got.get(&"taken", 0)), int(inland_got.get(&"fitted", 0))])
				var items: Dictionary = report.get("items", {})
				var tallies: PackedStringArray = []
				for id: StringName in items:
					var row: Dictionary = items[id]
					tallies.append("%s:%d/%d/%d/%d" % [id, int(row.get(&"laid", 0)), int(row.get(&"taken", 0)), int(row.get(&"spent", 0)), int(row.get(&"lying", 0))])
				tallies.sort()
				print("RUNBOT items seed=%d players=%d laid/taken/spent/lying=%s" % [run_seed, party, ",".join(tallies)])
				if verbose:
					for stop: Dictionary in report["stops"]:
						print(RunBotTable.stop_line(stop))
				for line: String in report["events"]:
					print("RUNBOT event ", line)
			print(RunBotTable.row_line(policy_name, party, runs))
	# The sea loop is still playing after the last run: stop it and give its player two frames to
	# go, or the engine reports the stream "still in use at exit".
	ChainVariants.unpin_all()
	SetPieceSites.unpin_all()
	LightningKeeper.enabled = true
	CreaturePosts.left_out.clear()
	AudioManager.stop_loops()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0)
