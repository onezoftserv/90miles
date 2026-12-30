class_name PartySave
extends RunSave
## seguir-juntos: the one co-op run its host keeps, in a file of its own beside the solo run's. What the
## party shares is kept once and each player's own part in a row under their player id
## (coop-reconnect), so whoever comes back takes theirs and nobody else can.
##   arrival: a solo run's (`state` holding no player's part), and
##     players: {id: {name, proof, key, pinta, look, dead, cause, state, bag}}, host: the host's id
##   now: a solo run's shared part, and
##     players: {id: {what it cost them, own, captive, dead, cause}} of those aboard, removed, causes, and
##     company: whether anybody but the host was ever in it (el-que-quedo; missing in an older file)

const GROUP_FILE_NAME: String = "viaje-grupo.cfg"


func _file_name() -> String:
	return GROUP_FILE_NAME


## The names of those who can still come back to `run` with their part, the host's left out.
static func companions_of(run: Dictionary) -> Dictionary[String, String]:
	var names: Dictionary[String, String] = {}
	for id: String in run["players"]:
		if id != run["host"] and not run["players"][id]["dead"]:
			names[id] = run["players"][id]["name"]
	return names


## The key a player's body has in the file: a body's own never comes out below zero.
static func key_of(id: String) -> int:
	return -1 - id.left(15).hex_to_int()


## The party's run to go on with. Things are the party's: what one gave another is not lost, and each
## gets back what they brought as long as somebody still has as much. Whoever was not aboard keeps
## their part as it was.
func worst(kept: Dictionary) -> Dictionary:
	var run: Dictionary = (kept["arrival"] as Dictionary).duplicate(true)
	var now: Dictionary = kept["now"]
	run["about"] = (kept.get("about", {}) as Dictionary).duplicate()
	var left: Dictionary = (now["items"] as Dictionary).duplicate(true)
	var aboard: Array = now["players"].keys().filter(func(id: String) -> bool: return run["players"].has(id))
	_share_out(run["players"], now["players"], aboard, left)
	for id: String in aboard:
		var row: Dictionary = run["players"][id]
		var later: Dictionary = now["players"][id]
		_own_worst(row["state"], later)
		row["captive"] = later["captive"]
		if later["dead"]:
			row["dead"] = true
			row["cause"] = later["cause"]
	_shared_worst(run, now, left)
	run["company"] = now.get("company", false)
	run["removed"] = now["removed"]
	run["causes"] = now["causes"]
	var host: Dictionary = run["players"][run["host"]]
	run["state"].merge(host["state"])
	run["pinta"] = host["pinta"]
	return run


# Fills each one's bag with what they brought of what `left` still holds, taking it out of `left`: first
# what they carry themselves, then what is about, in the order they joined.
static func _share_out(rows: Dictionary, later: Dictionary, aboard: Array, left: Dictionary) -> void:
	var shares: Dictionary = {}
	for own_first: bool in [true, false]:
		for id: String in aboard:
			var brought: Dictionary = {}
			_brought(rows[id]["bag"], brought)
			var share: Dictionary = shares.get_or_add(id, {})
			for item: StringName in brought:
				var about: Dictionary = left.get(item, {"count": 0, "uses": 0.0, "spoil": 0.0})
				var own: Dictionary = later[id]["own"].get(item, {"count": 0})
				var part: Dictionary = share.get_or_add(item, {"count": 0, "uses": about["uses"], "spoil": about["spoil"]})
				if own_first and own["count"] > 0:
					part["uses"] = own["uses"]
					part["spoil"] = own["spoil"]
				var wanted: int = brought[item] - part["count"]
				var given: int = clampi(mini(wanted, own["count"]) if own_first else wanted, 0, about["count"])
				part["count"] += given
				about["count"] -= given
	for id: String in aboard:
		rows[id]["bag"] = _still_there(rows[id]["bag"], shares[id], left)


static func _brought(stacks: Array, into: Dictionary) -> void:
	for stack: Dictionary in stacks:
		if stack[&"count"] > 0:
			into[stack[&"item_id"]] = into.get(stack[&"item_id"], 0) + stack[&"count"]
			_brought(stack[&"bundle"], into)
