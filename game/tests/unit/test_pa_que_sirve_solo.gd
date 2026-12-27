extends GutTest
## pa-que-sirve (inventory-hud "What raft work does", "Raft work done is said", "A launch says what work
## it loses") with exactly 1 player, offline, on the coast cay with a raft beached at 48: every row of the
## raft's list says what it brings and fits its line, in both languages; a mend finished is said with what
## it added; and the launch prompt warns only while half-done work would be lost.

const LIST_SCENES: GDScript = preload("res://tests/unit/test_raft_list.gd")
const LOST: String = "El arreglo a medias se pierde."

var session: CoopSession
var hud: RunHud
var body: PlayerBody
var raft: Raft
var text: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var island := LIST_SCENES.ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = LIST_SCENES.COAST_CAY
	add_child_autofree(island)
	session = LIST_SCENES.SESSION_SCENE.instantiate() as CoopSession
	session.terrain = island.terrain
	session.climate = island.climate
	session.spawn_points = island.spawn_points(true)
	add_child_autofree(session)
	island.with_creatures = false
	island.furnish(session)
	session.start()
	island.beach_raft(48.0)
	raft = session.get_node("Raft") as Raft
	body = session.body(1)
	body.player_input.enabled = false
	body.global_position = raft.work_point.global_position
	hud = LIST_SCENES.HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _recipe(id: StringName) -> RecipeData:
	return GameState.content.get_entry(&"recipes", id) as RecipeData


func _does(id: StringName) -> PackedStringArray:
	return RaftWork.does_lines(_recipe(id), raft, text, "es")


func _open_mend() -> RaftJob:
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"rope", 1)
	assert_true(session.craft_for(CoopSession.HOST_ID, &"raft_mend", session.get_path_to(raft)))
	raft.job.deposit(body)
	return raft.job


func test_every_raft_work_says_what_it_brings_in_a_line_that_fits() -> void:
	var count: int = 0
	for id: StringName in GameState.content.list_ids(&"recipes"):
		var recipe := _recipe(id)
		if not Raft.is_job_recipe(recipe):
			continue
		count += 1
		for locale: String in ["es", "en"]:
			var lines := RaftWork.does_lines(recipe, raft, text, locale)
			assert_gt(lines.size(), 0, "%s says what it is for" % id)
			for line: String in lines:
				assert_false(line.is_empty() or line.contains("%d"), "%s: %s" % [id, line])
				assert_lte(Letra.width_px(line), CraftList.sheet_px(), "%s fits: %s" % [id, line])
	assert_gt(count, 10)


func test_the_words_come_from_the_numbers() -> void:
	assert_eq(_does(&"raft_clavazon"), PackedStringArray(["Balsa y máximo: +20"]))
	assert_eq(_does(&"raft_defensas"), PackedStringArray(["Golpes de piedra: -25%"]))
	assert_eq(_does(&"raft_vela"), PackedStringArray(["Travesía un 20% más corta"]))
	assert_eq(_does(&"raft_farol"), PackedStringArray(["Golpes de piedra: -10%", "Alumbra de noche"]))
	assert_eq(_does(&"raft"), PackedStringArray(), "the raft itself is no work on a raft")
	assert_eq(_does(&"raft_mend"), PackedStringArray(["Balsa +35"]))
	raft.integrity = 83.0
	assert_eq(_does(&"raft_mend"), PackedStringArray(["Balsa +35 (cabían 17)"]))
	# cada-loco-con-su-tema: "(no cabe)" would say that the raft does not fit.
	raft.integrity = raft.max_integrity
	assert_eq(_does(&"raft_mend"), PackedStringArray(["Balsa +35 (ya entera)"]))
	assert_eq(RaftWork.does_lines(_recipe(&"raft_mend"), raft, text, "en"), PackedStringArray(["Raft +35 (already whole)"]))


func test_solo_a_finished_mend_is_said_with_what_it_added() -> void:
	raft.integrity = 83.0
	await wait_process_frames(2)
	assert_true(_open_mend().work(1.0))
	assert_eq(raft.integrity, 100.0)
	assert_eq(hud.notice.shown_text(), "Listo: Remiendo (Balsa +17)")


func test_solo_the_launch_warns_only_of_work_that_would_be_lost() -> void:
	var job := _open_mend()
	assert_false(InteractPrompt.raft_lines(raft, text, "es").has(LOST), "the materials come back")
	job.work(0.5)
	assert_true(InteractPrompt.raft_lines(raft, text, "es").has(LOST))
	job.work(0.5)
	assert_false(InteractPrompt.raft_lines(raft, text, "es").has(LOST), "done")
