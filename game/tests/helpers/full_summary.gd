class_name FullSummary
extends RefCounted
## con-el-dedo-al-final: the fullest summary a run can end with, for tests and pictures of what it looks like.

const LIBRETA: String = "res://resources/dialogue/libreta_lines.tres"


static func make(dead: bool = true, players: int = 4) -> RunSummary:
	var made := RunSummary.new()
	made.islands_reached = 5
	made.mile = 74
	made.best_mile_before = 60
	made.days = 23
	made.length_s = 5832.0
	made.companions_saved = 2
	made.companions_lost = 1
	made.texts_found = 14
	made.album_seen = 11
	made.album_new = 3
	made.album_total = 26
	made.experiencia_before = 2
	made.experiencia_after = 3
	made.points_earned = 4
	made.points_banked = 9
	made.carried = "Pesca 1, Construcción 2"
	made.closest = "Te falta poco: Guantes de la zafra. Hazle el favor a Ramón."
	for keepsake: KeepsakeData in Recuerdos.all().slice(0, 3):
		made.prizes.append(RunPrize.keepsake(keepsake, true))
	var names: Array[String] = ["Balsero", "Yusimí", "Maikel", "Dayana"]
	for index: int in players:
		made.entries.append(_dead(names[index], index + 1) if dead or index > 1 else _ashore(names[index], index + 1))
	for page: int in made.islands_reached:
		made.libreta.append({
			"header": "Día %d · Milla %d" % [page * 5 + 1, page * 18],
			"text": "Llegamos de noche y sin remos. Nadie dijo na'; to' el mundo estaba contando los que faltaban.",
		})
	return made


## The same after a landing, with the scene it ends in and the longest libreta there can be.
static func landed() -> RunSummary:
	var made := make(false)
	made.landed = true
	made.ending = true
	made.mile = 90
	EndingScene.fill(made, false, GameState.content, "en" if Habla.english() else "es")
	made.libreta.clear()
	for index: int in range(Libreta.FIRST_STOP, Journey.island_count() + 1):
		made.libreta.append({"header": "Día 30 · Milla 66", "text": _longest(StringName(Libreta.STOP_STATE % index))})
	made.landing = [{"header": "Día 30 · Milla 90", "text": _longest(Libreta.LANDING)}, {"header": Libreta.KEPT_ES, "text": _longest(Libreta.PROMISE_KEPT)}]
	return made


static func _longest(state: StringName) -> String:
	var lines := DeathLines.from_dialogue(load(LIBRETA) as DialogueData)
	var found: String = ""
	for n: int in lines.count(state):
		var text: String = Habla.field(lines.line_for(state, n, 0), "text")
		if text.length() > found.length():
			found = text
	return found


static func _dead(player_name: String, peer: int) -> Dictionary:
	return {
		"name": player_name, "dead": true, "cause": &"thirst", "cause_label": "sed",
		"line": "Rodeado de agua por to's lados y se murió de sed. Como en la casa, pero con vista al mar.",
		"line_id": &"death_thirst_1", "peer": peer, "tip": "Hierve el agua del pozo o recoge la de los cocos.", "raised": true,
	}


static func _ashore(player_name: String, peer: int) -> Dictionary:
	return {
		"name": player_name, "dead": false, "cause": &"", "cause_label": "", "route": "Balsa", "route_id": &"raft",
		"line": "Remó con una tapa de lavadora y todavía dice que fue por deporte.", "line_id": &"raft_1", "peer": peer,
	}
