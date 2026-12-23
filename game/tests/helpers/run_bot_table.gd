class_name RunBotTable
extends RefCounted
## run-bot: the lines the manual table and the GUT test print from RunBot reports, and the figures
## the targets are read from.

## A stay counts for the "over 3 minutes" target from this many seconds ashore.
const LONG_STAY_S: float = 180.0
## An island counts for the "thirst under 40" target when the lowest thirst there went under this.
const THIRSTY_BELOW: float = 40.0


static func median(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var sorted: Array[float] = values.duplicate()
	sorted.sort()
	var mid: int = sorted.size() / 2
	return sorted[mid] if sorted.size() % 2 == 1 else (sorted[mid - 1] + sorted[mid]) / 2.0


## Islands of `report` with a stay of LONG_STAY_S or more.
static func long_stays(report: Dictionary) -> int:
	var count: int = 0
	for stop: Dictionary in report["stops"]:
		if float(stop["ashore_s"]) >= LONG_STAY_S:
			count += 1
	return count


## Islands of `report` on which someone's thirst went under THIRSTY_BELOW (ashore or on the crossing
## that left it).
static func thirsty_islands(report: Dictionary) -> int:
	var count: int = 0
	for stop: Dictionary in report["stops"]:
		if float(stop["min_thirst"]) < THIRSTY_BELOW:
			count += 1
	return count


static func run_line(report: Dictionary) -> String:
	var stays: PackedStringArray = []
	var thirst: PackedStringArray = []
	var rafts: PackedStringArray = []
	var nortes: PackedStringArray = []
	# el-faro: the islands the run went through (a fork shows which way it went).
	var path: PackedStringArray = []
	for stop: Dictionary in report["stops"]:
		stays.append("%.0f" % float(stop["ashore_s"]))
		thirst.append("%.0f" % float(stop["min_thirst"]))
		rafts.append("%.0f" % float(stop["raft_in"]))
		nortes.append("%d" % int(stop.get("norte", 0)))
		path.append(String(stop["id"]))
	var left: PackedStringArray = []
	for id: Variant in report["left"]:
		left.append("%s×%d" % [id, int(report["left"][id])])
	return "RUNBOT run seed=%d policy=%s players=%d %s cause=%s game_s=%.0f islands=%d stays=[%s] min_thirst=[%s] raft_in=[%s] mends=%d builds=%d captures=%d alive=%d left=[%s] norte=[%s] path=[%s] wall_ms=%d" % [
		report["seed"], report["policy"], report["players"], "WIN" if report["won"] else "LOSS", report["cause"],
		report["game_s"], report["islands"], ",".join(stays), ",".join(thirst), ",".join(rafts), report["mends"],
		report["builds"], report["captures"], report["alive"], " ".join(left), ",".join(nortes), ",".join(path), int(report.get("wall_ms", 0))]


static func stop_line(stop: Dictionary) -> String:
	return "RUNBOT stop %d %s ashore=%.0f sea=%.0f thirst=%.0f (ashore %.0f) hunger=%.0f health=%.0f raft %.0f→%.0f mends=%d built=%d raids=%d seen=%d captures=%d clock_in=%.0f health_in=%.0f health_low=%.0f health_out=%.0f" % [
		stop["index"], stop["id"], stop["ashore_s"], stop["sea_s"], stop["min_thirst"], stop["land_thirst"], stop["min_hunger"],
		stop["min_health"], stop["raft_in"], stop["raft_out"], stop["mends"], stop["built"], stop["raids"], stop["seen"], stop["captures"], stop["clock_in"],
		stop["health_in"], stop["land_health"], stop["health_out"]]


## The figures of a batch: {runs, wins, win_rate, length (median s of wins), length_all, stay (median
## s ashore per island), long_stays (median islands), thirsty (median islands), min_thirst (median of
## each run's lowest), islands (median reached), causes: {cause: runs}, mends (median mends of a won
## run), thirsty_wins (median thirsty islands of a won run)}.
static func figures(runs: Array[Dictionary]) -> Dictionary:
	var wins: int = 0
	var lengths: Array[float] = []
	var all_lengths: Array[float] = []
	var stays: Array[float] = []
	var long: Array[float] = []
	var thirsty: Array[float] = []
	var lows: Array[float] = []
	var islands: Array[float] = []
	var mends: Array[float] = []
	var thirsty_wins: Array[float] = []
	var causes: Dictionary = {}
	for report: Dictionary in runs:
		all_lengths.append(float(report["game_s"]))
		if report["won"]:
			wins += 1
			lengths.append(float(report["game_s"]))
			mends.append(float(report["mends"]))
			thirsty_wins.append(float(thirsty_islands(report)))
		causes[report["cause"]] = int(causes.get(report["cause"], 0)) + 1
		var low: float = 100.0
		for stop: Dictionary in report["stops"]:
			stays.append(float(stop["ashore_s"]))
			low = minf(low, float(stop["min_thirst"]))
		lows.append(low)
		long.append(float(long_stays(report)))
		thirsty.append(float(thirsty_islands(report)))
		islands.append(float(report["islands"]))
	return {
		"runs": runs.size(), "wins": wins, "win_rate": float(wins) / maxf(runs.size(), 1.0),
		"length": median(lengths), "length_min": lengths.min() if not lengths.is_empty() else 0.0,
		"length_max": lengths.max() if not lengths.is_empty() else 0.0, "length_all": median(all_lengths),
		"stay": median(stays), "stay_min": stays.min() if not stays.is_empty() else 0.0,
		"stay_max": stays.max() if not stays.is_empty() else 0.0, "long_stays": median(long),
		"thirsty": median(thirsty), "min_thirst": median(lows), "islands": median(islands), "causes": causes,
		"mends": median(mends), "thirsty_wins": median(thirsty_wins),
	}


static func row_line(policy_name: String, party: int, runs: Array[Dictionary]) -> String:
	var f: Dictionary = figures(runs)
	var causes: PackedStringArray = []
	for cause: Variant in f["causes"]:
		causes.append("%s×%d" % [cause, int(f["causes"][cause])])
	return "RUNBOT row policy=%s players=%d runs=%d wins=%d (%.0f%%) win_length_min=%.1f (%.1f–%.1f) all_length_min=%.1f islands=%.0f stay_s=%.0f (%.0f–%.0f) long_stays=%.1f thirsty_islands=%.1f (wins %.1f) lowest_thirst=%.0f mends_per_win=%.1f causes=[%s]" % [
		policy_name, party, f["runs"], f["wins"], 100.0 * float(f["win_rate"]), float(f["length"]) / 60.0, float(f["length_min"]) / 60.0,
		float(f["length_max"]) / 60.0, float(f["length_all"]) / 60.0, f["islands"], f["stay"], f["stay_min"], f["stay_max"], f["long_stays"],
		f["thirsty"], f["thirsty_wins"], f["min_thirst"], f["mends"], " ".join(causes)]
