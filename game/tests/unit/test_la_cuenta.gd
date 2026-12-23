extends GutTest
## la-cuenta (endings-progression "Ending selection", "The ending scene"): the ending counts the
## dead and names the vessel. A dead player is a loss, so Todos follows only a crossing nobody was
## lost on; each landing ending says the vessel the party landed in (raft, boat, turtle, swimmers,
## the dolphins) and falls back to a line that names none; the lost chair and the lone survivor's
## count show only when someone was lost. Exactly 1 player, offline, unless entries are built by hand.

const DOLPHINS: StringName = &"dolphins"
const PAPO: StringName = &"papo"
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VESSEL_KINDS: Array[int] = [DataEnums.Vessel.RAFT, DataEnums.Vessel.BOAT, DataEnums.Vessel.TURTLE, DataEnums.Vessel.SWIMMERS, DataEnums.Vessel.DOLPHIN_POD]
const LANDINGS: Array[int] = [DataEnums.Ending.TODOS, DataEnums.Ending.LOS_QUE_LLEGAMOS, DataEnums.Ending.SOLO]

var settings_path: String = UserTmp.path("test_la_cuenta.cfg")


func after_each() -> void:
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _texts(pages: Array[Dictionary]) -> Array[String]:
	var texts: Array[String] = []
	for page: Dictionary in pages:
		texts.append(page["text"])
	return texts


func _scene(ending: int) -> DialogueData:
	return GameState.content.get_entry(&"dialogue", EndingScene.IDS[ending]) as DialogueData


func _entry(player_name: String, dead: bool, route_id: StringName = &"") -> Dictionary:
	var entry: Dictionary = {"name": player_name, "dead": dead, "cause": &"drowned" if dead else &"", "line": "", "line_id": &"", "peer": 0}
	if not route_id.is_empty():
		entry["route_id"] = route_id
		entry["route"] = String(route_id)
	return entry


func test_every_landing_ending_names_each_vessel_in_both_languages() -> void:
	for ending: int in LANDINGS:
		var scene := _scene(ending)
		assert_not_null(scene)
		var lines: Array[String] = []
		for vessel: int in VESSEL_KINDS:
			var own: Array[DialogueLineData] = EndingScene.own_lines(scene, EndingScene.vessel_state(vessel))
			assert_eq(own.size(), 1, "%s says %s" % [EndingScene.IDS[ending], EndingScene.vessel_state(vessel)])
			for line: DialogueLineData in own:
				assert_false(line.text_es.is_empty() or line.text_en.is_empty(), "%s in both languages" % line.id)
				lines.append(line.text_es)
		var any: Array[DialogueLineData] = EndingScene.own_lines(scene, EndingScene.ANY_VESSEL_STATE)
		assert_eq(any.size(), 1, "and a line that names no vessel")
		lines.append(any[0].text_es)
		var unique: Dictionary[String, bool] = {}
		for text: String in lines:
			unique[text] = true
		assert_eq(unique.size(), lines.size(), "a different line for each")
		# Only the raft's line says "balsa".
		for vessel: int in VESSEL_KINDS:
			var said: String = EndingScene.own_lines(scene, EndingScene.vessel_state(vessel))[0].text_es.to_lower()
			assert_eq(said.contains("balsa"), vessel == DataEnums.Vessel.RAFT, "%s: the raft only where there was one" % EndingScene.vessel_state(vessel))
		assert_false(any[0].text_es.to_lower().contains("balsa"))


func test_the_vessel_line_follows_the_vessel() -> void:
	var raft := _texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", {}, DataEnums.Vessel.RAFT))
	assert_eq(raft[1], "La balsa se queda en la orilla, con la panza pa'rriba. Tú no te quedas.", "the raft's line as written")
	var pod := _texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", {}, DataEnums.Vessel.DOLPHIN_POD))
	assert_true(pod[1].begins_with("Los delfines"), "the dolphins' line")
	assert_eq(pod.size(), raft.size(), "one line in its place")
	var unknown := _texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es"))
	assert_eq(unknown[1], EndingScene.own_lines(_scene(DataEnums.Ending.SOLO), EndingScene.ANY_VESSEL_STATE)[0].text_es, "no vessel known: the line that names none")
	var unwritten := _texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", {}, DataEnums.Vessel.CAR))
	assert_eq(unwritten[1], unknown[1], "a vessel with no line of its own: the same")
	var english := _texts(EndingScene.pages(DataEnums.Ending.TODOS, GameState.content, "en", {}, DataEnums.Vessel.TURTLE))
	assert_true(english[1].begins_with("La Vieja touches bottom"), "in English too")


func test_a_dead_player_is_a_loss() -> void:
	assert_eq(EndingScene.pick(true, false, 2, 1, 0, 0), DataEnums.Ending.TODOS, "everyone ashore, the companion too")
	assert_eq(EndingScene.pick(true, false, 2, 1, 0, 3), DataEnums.Ending.LOS_QUE_LLEGAMOS, "three drowned: not Todos")
	assert_eq(EndingScene.pick(true, false, 1, 0, 0, 3), DataEnums.Ending.SOLO, "the last one alone")
	# The review's case: three of four players drowned, one companion arrived.
	var made := RunSummary.new()
	made.landed = true
	made.entries.append(_entry("Yuni", false, &"raft"))
	for player_name: String in ["Lázaro", "Mayelín", "Osvaldo"]:
		made.entries.append(_entry(player_name, true))
	made.set_companions({PAPO: EndingRoleData.NpcEndState.ARRIVED} as Dictionary[StringName, int])
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.LOS_QUE_LLEGAMOS, "nobody says 'Ni a uno solo' over three drowned")
	var texts := _texts(made.ending_pages)
	assert_false(texts.has("No perdimos a nadie. Ni a uno solo."))
	assert_true(texts.has("Sobra una silla. Nadie la quita, y el café de ese puesto se lo toman entre to's."), "their chair stays")


func test_the_chair_is_set_only_for_someone_lost() -> void:
	var nobody := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es"))
	assert_false(nobody.has("Sobra una silla. Nadie la quita, y el café de ese puesto se lo toman entre to's."), "two who both made it, nobody met: no empty chair")
	var drowned := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {}, EndingScene.NO_VESSEL, 1))
	assert_eq(drowned.size(), nobody.size() + 1)
	assert_eq(drowned[3], "Sobra una silla. Nadie la quita, y el café de ese puesto se lo toman entre to's.", "a drowned teammate's chair")
	var left := _texts(EndingScene.pages(DataEnums.Ending.LOS_QUE_LLEGAMOS, GameState.content, "es", {PAPO: EndingRoleData.NpcEndState.LEFT_BEHIND} as Dictionary[StringName, int]))
	assert_eq(left[3], "Sobra una silla. Nadie la quita, y el café de ese puesto se lo toman entre to's.", "a companion left behind counts")


func test_solo_counts_heads_only_after_a_loss() -> void:
	var lone := _texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", {}, DataEnums.Vessel.RAFT))
	assert_false(lone.has("Por costumbre cuentas cabezas. Te da una sola. La cuentas otra vez, por si se apuntó alguien."), "a lone balsero lost nobody")
	var last := _texts(EndingScene.pages(DataEnums.Ending.SOLO, GameState.content, "es", {}, DataEnums.Vessel.RAFT, 3))
	assert_eq(last[2], "Por costumbre cuentas cabezas. Te da una sola. La cuentas otra vez, por si se apuntó alguien.", "the last of a party counts")
	assert_eq(last.size(), lone.size() + 1)


func test_the_vessel_is_the_route_most_survivors_left_by() -> void:
	var made := RunSummary.new()
	made.entries.append(_entry("Yuni", false, &"raft"))
	made.entries.append(_entry("Lázaro", false, DOLPHINS))
	made.entries.append(_entry("Mayelín", false, DOLPHINS))
	made.entries.append(_entry("Osvaldo", true, &"raft"))
	assert_eq(EndingScene.vessel_of(made, GameState.content), DataEnums.Vessel.DOLPHIN_POD, "two on the dolphins, one on the raft")
	var tie := RunSummary.new()
	tie.entries.append(_entry("Yuni", false, &"fishing_boat"))
	tie.entries.append(_entry("Lázaro", false, &"turtle"))
	assert_eq(EndingScene.vessel_of(tie, GameState.content), DataEnums.Vessel.BOAT, "a tie: the first survivor's")
	var sail := RunSummary.new()
	sail.entries.append(_entry("Yuni", false, &"tarp_sail"))
	assert_eq(EndingScene.vessel_of(sail, GameState.content), DataEnums.Vessel.RAFT, "the sail is a raft with a sail")
	assert_eq(EndingScene.vessel_of(RunSummary.new(), GameState.content), EndingScene.NO_VESSEL)


func test_solo_a_run_that_lands_by_the_dolphins_says_so() -> void:
	# One offline player whose last route was the dolphins: the summary's ending names the pod.
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	shell.start_solo()
	await get_tree().process_frame
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	routes.departed[1] = DOLPHINS
	var made := RunSummary.collect(shell.session, 6, 3, 600.0, shell.death_lines, GameState.content, shell.arrival_lines)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO)
	var texts := _texts(made.ending_pages)
	assert_true(texts[1].begins_with("Los delfines"), "the pod, not a raft")
	assert_false(texts.has("Por costumbre cuentas cabezas. Te da una sola. La cuentas otra vez, por si se apuntó alguien."), "nobody was lost")
	assert_true(String(made.entries[0]["line_id"]).begins_with("arrival_dolphins_"), "and the dolphins' own arrival line")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


# con-los-brazos: the raft fell apart within sight of Florida, and the ending laid it on the beach.
func test_solo_who_lost_the_raft_and_swam_in_is_told_so() -> void:
	NetManager.start_solo()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	shell.start_solo()
	await get_tree().process_frame
	(shell.session.get_node(^"Routes") as IslandRoutes).departed[1] = &"raft"
	var crossing := CrossingResult.new()
	crossing.route_id = &"raft"
	crossing.riders[1] = {"aboard": true, "dead": false}
	var results: Array[CrossingResult] = shell.travel._results
	results.append(crossing)
	var whole := RunSummary.collect(shell.session, 6, 4, 900.0, shell.death_lines, GameState.content, shell.arrival_lines)
	assert_false(whole.entries[0].has("swam"))
	assert_eq(EndingScene.vessel_of(whole, GameState.content), DataEnums.Vessel.RAFT, "a raft that held lands on the beach")
	crossing.broken = true
	var made := RunSummary.collect(shell.session, 6, 4, 900.0, shell.death_lines, GameState.content, shell.arrival_lines)
	made.landed = true
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.SOLO)
	var texts := _texts(made.ending_pages)
	assert_eq(texts[1], EndingScene.own_lines(_scene(DataEnums.Ending.SOLO), EndingScene.vessel_state(DataEnums.Vessel.SWIMMERS))[0].text_es, "out of the water on all fours")
	assert_false(" ".join(texts).to_lower().contains("balsa"), "and no raft on the beach")
	assert_true(String(made.entries[0]["line_id"]).begins_with("arrival_wrecked_"), "nor logs that held, under their name")
	assert_eq(made.entries[0]["route_id"], &"raft", "they did leave on one")
	assert_eq(EndingScene.vessel_of(made, GameState.content), DataEnums.Vessel.SWIMMERS, "nor in the picture")
	# A board is each rider's own.
	crossing.broken = false
	crossing.riders[1]["board_broken"] = true
	assert_true(shell.travel.swam_in(1))
	assert_false(shell.travel.swam_in(7), "nobody of that crossing")


func test_the_party_swims_in_when_most_of_the_boards_broke() -> void:
	var made := RunSummary.new()
	var lines := DeathLines.from_catalog(GameState.content, DeathLines.SURVIVOR_ID)
	for index: int in 3:
		made.add_survivor("Balsero", index + 1, &"tabla", 0, lines, GameState.content, "es", index > 0)
	assert_eq(EndingScene.vessel_of(made, GameState.content), DataEnums.Vessel.SWIMMERS, "two of three")
	assert_eq(made.entries[0]["line_id"], &"arrival_tabla_1")
	assert_ne(made.entries[1]["line_id"], made.entries[2]["line_id"], "each swimmer their own line")
	made.entries.remove_at(2)
	assert_ne(EndingScene.vessel_of(made, GameState.content), DataEnums.Vessel.SWIMMERS, "one of two")
