extends GutTest
## island-stop, inventory-hud "The raft's prompt shows its state", "Raft work list" and "Raft jobs in
## the prompt", with exactly 1 player, offline, on the coast cay with a raft beached at 48: the
## launch prompt adds where the mending is, the state and the warning, and still launches on a 1 s hold; E at the work
## point opens the raft's list with its state as the head line and the mend as a row, refused with
## its reason on a whole raft; choosing it opens the job, whose prompt names it and lists what is
## missing. The body, the prompt and the list are stepped by hand from the real input state.

const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const STEP_S: float = 0.1
const WARNING: String = "Así no llegas ni a la esquina."
const SENT: String = "craft_sent"

var island: SandbarIsland
var session: CoopSession
var hud: RunHud
var body: PlayerBody
var raft: Raft


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	island = ISLAND_SCENE.instantiate() as SandbarIsland
	island.layout = COAST_CAY
	add_child_autofree(island)
	session = SESSION_SCENE.instantiate() as CoopSession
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
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	watch_signals(hud.craft_list)


func after_each() -> void:
	_key(KEY_E, false)
	WeatherManager.stop()
	NetManager.leave()


func _frame() -> void:
	body.intent = body.player_input.build_intent()
	body.advance(STEP_S)
	hud.prompt.tick(STEP_S)
	hud.craft_list._process(STEP_S)


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _tap(keycode: Key) -> void:
	_key(keycode, true)
	_frame()
	_key(keycode, false)
	_frame()


func _at_work_point() -> void:
	body.global_position = raft.work_point.global_position
	_frame()


func _open_list() -> void:
	_at_work_point()
	assert_same(hud.prompt.target, raft.work_point, "the work point is the candidate")
	_tap(KEY_E)
	assert_true(hud.craft_list.is_open(), "E at the work point opens the raft's list")


func test_solo_at_a_worn_raft() -> void:
	body.global_position = raft.global_position
	_frame()
	assert_same(hud.prompt.target, raft.interactable)
	# pa-remendar: the goal is to mend her, so the launch says where that is.
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Zarpar en la balsa", "Pa' remendar, párate más al norte.", "Balsa 48/100", WARNING]))
	_key(KEY_E, true)
	for i: int in 12:
		_frame()
	_key(KEY_E, false)
	var routes := session.get_node("Routes") as IslandRoutes
	assert_true(routes.has_left(CoopSession.HOST_ID), "the warning never refuses: 1 s of E launches")
	assert_eq(routes.departure_integrity[&"raft"], 48.0)


func test_a_raft_at_half_or_more_shows_no_warning() -> void:
	raft.integrity = 90.0
	raft.max_integrity = 120.0
	body.global_position = raft.global_position
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Zarpar en la balsa", "Balsa 90/120"]))
	raft.integrity = 60.0
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Zarpar en la balsa", "Balsa 60/120"]), "60 is half: no warning")


func test_a_fitted_raft_lists_its_fittings_on_a_line_of_their_own() -> void:
	raft.integrity = 90.0
	raft.max_integrity = 120.0
	raft.fittings = [&"raft_clavazon", &"raft_toldo"] as Array[StringName]
	body.global_position = raft.global_position
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Zarpar en la balsa", "Balsa 90/120", "Clavazón · Toldo"]))
	var text := HudText.load_default()
	raft.fittings = [&"raft_clavazon", &"raft_defensas", &"raft_toldo"] as Array[StringName]
	assert_eq(InteractPrompt.raft_fittings_line(raft, text, "es"), "Clavazón · Defensas · Toldo", "all three fit the 30-glyph line")
	raft.fittings = [&"raft_clavazon", &"raft_toldo"] as Array[StringName]
	_open_list()
	assert_eq(hud.craft_list.head_texts(), PackedStringArray(["Balsa 90/120", "Clavazón · Toldo"]), "the list's head too")
	# primero-el-remiendo: a row is also dimmed while its materials are not all carried, as at the bench.
	assert_true(hud.craft_list.row_dimmed(_row("Defensas")), "nothing carried for the defensas")
	body.inventory.add(&"inner_tube", 1)
	body.inventory.add(&"rope", 1)
	_assert_the_four_rows("the rows below both head lines")
	assert_true(hud.craft_list.row_dimmed(_row("Clavazón")), "the clavazón it has is dimmed")
	assert_false(hud.craft_list.row_dimmed(_row("Defensas")), "the defensas it lacks are not")
	assert_true(hud.craft_list.row_dimmed(_row("Toldo")), "nor a second toldo")
	assert_false(hud.craft_list.choose(_row("Toldo")))
	assert_eq(hud.notice.shown_text(), "La balsa ya lo tiene.")
	assert_true(hud.craft_list.is_open(), "the list stays open")


func test_the_work_points_prompt() -> void:
	_at_work_point()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Arreglar la balsa"]))


func test_solo_opens_the_rafts_list_on_the_coast_cay() -> void:
	body.inventory.add(&"nails", 4)
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"rope", 1)
	_open_list()
	assert_eq(hud.craft_list.head_texts(), PackedStringArray(["Balsa 48/100"]))
	_assert_the_four_rows("the mend and the fittings")
	# Re-pinned 2026-12-22 (primero-el-remiendo): the rows are lit by what is carried, as at the bench.
	for row: String in ["Remiendo", "Clavazón"]:
		assert_false(hud.craft_list.row_dimmed(_row(row)), "%s: all carried" % row)
	for row: String in ["Defensas", "Toldo"]:
		assert_true(hud.craft_list.row_dimmed(_row(row)), "%s: not carried" % row)
	# Re-pinned 2026-12-22 (primero-remienda): on a worn raft the list opens on the mend.
	assert_eq(hud.craft_list.highlighted, _row("Remiendo"), "the mend highlighted first")
	hud.craft_list.highlight(_row("Clavazón"))
	assert_eq(hud.craft_list.detail_texts(), PackedStringArray(["Balsa y máximo: +20", "4/4 Clavos", "Toma 20 s"]), "the clavazón highlighted")
	hud.craft_list.highlight(_row("Remiendo"))
	assert_eq(hud.craft_list.detail_texts(), PackedStringArray(["Balsa +35", "1/1 Madera de la costa", "1/1 Soga", "Toma 10 s"]), "the mend")
	assert_signal_emit_count(hud.craft_list, SENT, 0, "opening sends nothing")
	assert_false(get_tree().paused, "the list does not pause")


func test_a_whole_raft_refuses_a_mend() -> void:
	raft.integrity = 100.0
	body.inventory.add(&"nails", 4)
	body.inventory.add(&"driftwood", 1)
	body.inventory.add(&"rope", 1)
	_open_list()
	assert_ne(hud.craft_list.highlighted, _row("Remiendo"), "with nothing to mend, by name again")
	assert_true(hud.craft_list.row_dimmed(_row("Remiendo")), "dimmed")
	assert_false(hud.craft_list.row_dimmed(_row("Clavazón")), "a fitting still is not")
	assert_false(hud.craft_list.choose(_row("Remiendo")))
	assert_eq(hud.notice.shown_text(), "La balsa está entera.")
	assert_true(hud.craft_list.is_open(), "the list stays open")
	assert_signal_emit_count(hud.craft_list, SENT, 0, "nothing is sent")
	assert_null(raft.job)


func test_choosing_the_mend_opens_the_job_and_its_prompt_names_it() -> void:
	_open_list()
	assert_true(hud.craft_list.choose(_row("Remiendo")))
	assert_signal_emitted_with_parameters(hud.craft_list, SENT, [&"raft_mend", session.get_path_to(raft)])
	assert_false(hud.craft_list.is_open(), "a sent choice closes the list")
	assert_not_null(raft.job, "the host opened the mend")
	_key(KEY_E, false)
	_frame()
	assert_same(hud.prompt.target, raft.job.interactable, "the job is the candidate now")
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Trabajar en Remiendo", "Falta: Madera de la costa x1", "Soga x1"]))


func test_solo_mend_missing_its_rope() -> void:
	_at_work_point()
	assert_true(session.craft_for(CoopSession.HOST_ID, &"raft_mend", session.get_path_to(raft)), "the mend is open")
	body.inventory.add(&"driftwood", 1)
	_frame()
	_tap(KEY_E)
	assert_eq(body.inventory.count_id(&"driftwood"), 0, "the driftwood is deposited")
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Trabajar en Remiendo", "Falta: Soga x1"]))


# Re-pinned 2026-12-23 (primero-el-remiendo): away from the raft as she is drawn, not from the work point alone.
func test_walking_away_closes_the_rafts_list() -> void:
	_open_list()
	body.global_position = raft.work_point.global_position + Vector2(0.0, 5.0 * IslandLayout.TILE)
	_frame()
	assert_false(hud.craft_list.is_open())


# Re-pinned 2026-12-10 (vela-de-lona, lo-pesao): the raft's list is every mend and fitting in the
# content, by id, and it grew (the tarp sail, the float drum, and other changes' own fittings). The
# rows are found by name, so one more fitting file never moves these tests again. Re-pinned
# 2026-12-15 (el-hoyo-azul): found among all the list's rows, on show or scrolled out of the panel
# (the outboard's "Motor en la popa" pushed the toldo below the rows that a fitted raft's two head
# lines leave on show); the index is the recipe's, which `row_dimmed`, `choose` and `highlight` take.
func _row(row_name: String) -> int:
	for index: int in hud.craft_list.recipe_count():
		if hud.craft_list._recipes[index].get_display_name("es") == row_name:
			return index
	return -1


# The mend and the three first fittings are listed, in that order among the rows (re-pinned
# 2026-12-22, primero-remienda: a raft that lacks something is mended first).
func _assert_the_four_rows(why: String) -> void:
	var at: Array[int] = []
	for row_name: String in ["Remiendo", "Clavazón", "Defensas", "Toldo"]:
		at.append(_row(row_name))
		assert_gte(at[at.size() - 1], 0, "%s: %s is listed" % [why, row_name])
	var sorted: Array[int] = at.duplicate()
	sorted.sort()
	assert_eq(at, sorted, "%s: the mend, then the fittings by name" % why)


# cabos-sueltos "A long fittings line wraps", 1 player, offline: four fittings no longer cut the
# fourth name off; what does not fit goes onto a second line, whole. Nine (every fitting there is) take two lines and
# end on how many are left unnamed, in the prompt and the list's head alike.
func test_cabos_sueltos_four_or_more_fittings_wrap_whole_onto_two_lines() -> void:
	raft.integrity = 90.0
	raft.max_integrity = 120.0
	raft.fittings = [&"raft_clavazon", &"raft_defensas", &"raft_toldo", &"raft_vela", &"raft_farol"] as Array[StringName]
	body.global_position = raft.global_position
	_frame()
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Zarpar en la balsa", "Balsa 90/120", "Clavazón · Defensas · Toldo · Vela de lona", "Farol"]), "the fifth goes onto a line of its own")
	raft.fittings = [&"raft_cajon", &"raft_clavazon", &"raft_defensas", &"raft_farol", &"raft_fogon", &"raft_relleno", &"raft_tanque", &"raft_toldo", &"raft_vela"] as Array[StringName]
	_frame()
	var nine := PackedStringArray(["Cajón · Clavazón · Defensas · Farol", "Fogón de lata · Relleno de goma · +3"])
	assert_eq(hud.prompt.lines(), PackedStringArray(["[E] Zarpar en la balsa", "Balsa 90/120"]) + nine, "two lines, then the count of the rest")
	var text := HudText.load_default()
	var room: float = CraftList.window().size.x - 2.0 * CraftList.PADDING.x
	for line: String in InteractPrompt.raft_fittings_lines(raft, text, "en", room):
		assert_lte(Letra.width_px(line), room, "%s fits a list row" % line)
		assert_false(line.ends_with("…"), "%s names its fittings whole" % line)
	_open_list()
	assert_eq(hud.craft_list.head_texts(), PackedStringArray(["Balsa 90/120", "Cajón · Clavazón · Defensas · Farol · Fogón de lata", "Relleno de goma · Tanque de flote · Toldo · +1"]), "the list's head too, as wide as the list")
	assert_gte(_row("Remiendo"), 0, "the rows still show below the three head lines")
	for child: Node in hud.craft_list.get_children():
		var label := child as Label
		if label != null and label.visible:
			assert_true(CraftList.RECT.encloses(label.get_global_rect()), "%s inside the panel" % label.text)
	raft.fittings = [] as Array[StringName]
	assert_eq(InteractPrompt.raft_fittings_lines(raft, text, "es"), PackedStringArray(), "no fittings, no line")
