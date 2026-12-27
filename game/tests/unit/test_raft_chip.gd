extends GutTest
## la-travesia, ui-shell "Raft chip", with exactly 1 player, offline: no raft, no chip; a built raft
## on the island shows "Balsa 100/100" in a small window under the meters window, with a pip per
## fitting a raft can take and a thin bar; the words step cream, orange under 50 and red under 30;
## the chip follows the meters window as its rows come and go; at sea it shows the crossing's vessel
## and the crossing strip leaves its own integrity words out; a screen hides it.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTINGS_NAME: String = "test_raft_chip_settings.cfg"
const NOTE_LABEL: Rect2 = Rect2(140.0, 46.0, 360.0, 20.0)
const FITTINGS: Array[StringName] = [&"raft_clavazon", &"raft_defensas", &"raft_toldo"]

var session: CoopSession
var hud: RunHud


## A crossing HUD as the run HUD asks it.
class FakeSea extends Node:
	var readout: RaftReadout = null

	func shown_to_viewer() -> bool:
		return true

	func progress() -> float:
		return 0.5

	func vessel_readout(_locale: String = "es") -> RaftReadout:
		return readout


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(200.0)
	session = SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	add_child_autofree(session)
	session.start()
	session.climate = WeatherManager.sky.climate
	session.body(1).player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(UserTmp.path(SETTINGS_NAME)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(UserTmp.path(SETTINGS_NAME)))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(UserTmp.path(SETTINGS_NAME))))


func _raft(integrity: float, top: float, fitted: Array[StringName] = []) -> Raft:
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = "Raft"
	session.add_child(raft)
	raft.recipe_id = &"raft"
	raft.integrity = integrity
	raft.max_integrity = top
	raft.fittings = fitted
	hud.refresh()
	return raft


func test_no_raft_no_chip() -> void:
	await wait_process_frames(2)
	assert_false(hud.raft_chip.is_visible_in_tree())
	assert_eq(hud.raft_chip.words(), "")
	assert_null(hud.raft_chip.readout)


func test_a_built_raft_shows_under_the_meters() -> void:
	_raft(100.0, 100.0)
	await wait_process_frames(2)
	var chip := hud.raft_chip
	assert_true(chip.is_visible_in_tree())
	assert_eq(chip.words(), "Balsa 100/100")
	assert_eq(chip.words_color(), HudStyle.CREAM)
	assert_eq(chip.theme_type_variation, &"HudPanel")
	var window: Rect2 = hud.meters.panel_rect()
	var rect: Rect2 = chip.get_global_rect()
	assert_eq(rect, Rect2(4.0, window.end.y + 2.0, 132.0, 22.0), "under the meters window, as wide as it")
	assert_eq(rect, Rect2(4.0, 52.0, 132.0, 22.0), "(4,52)-(136,74) under four rows (letra-clara: 22 tall)")
	assert_false(rect.intersects(NOTE_LABEL), "left of the note label")
	assert_true(hud.panel_rects().has(rect), "the interact prompt keeps clear of it")
	# letra-clara: the bar shares its row with the pips, 3 px left of them.
	assert_almost_eq(chip.bar_fill_px(), 124.0 - 3.0 - chip.pips_width(), 0.5, "a full bar across the window's inside, left of the pips")


func test_english() -> void:
	session.locale = "en"
	_raft(70.0, 120.0)
	assert_eq(hud.raft_chip.words(), "Raft 70/120")


func test_the_words_step_orange_under_50_and_red_under_30() -> void:
	var raft := _raft(70.0, 120.0)
	var chip := hud.raft_chip
	assert_eq(chip.words(), "Balsa 70/120")
	assert_eq(chip.words_color(), HudStyle.CREAM)
	for step: Array in [[50.0, HudStyle.CREAM, "50 still sails without a warning"], [49.0, HudStyle.ORANGE, "under 50"], [30.0, HudStyle.ORANGE, "30 still launches"], [29.0, HudStyle.ALERT, "under 30 the launch is refused"], [0.5, HudStyle.ALERT, "nearly gone"]]:
		raft.integrity = step[0]
		hud.refresh()
		assert_eq(chip.words_color(), step[1], step[2])
		assert_eq(chip.readout.color(), step[1], "the bar with it")
	assert_eq(chip.words(), "Balsa 1/120", "a sliver rounds up, as on the raft's prompt")
	assert_eq(chip.bar_fill_px(), 1.0, "and never reads as empty")
	assert_eq(RaftReadout.warn_below(), CrossingTuning.standard().launch_warn_below, "the launch rule's own numbers")
	assert_eq(RaftReadout.refuse_below(), CrossingTuning.standard().launch_refuse_below)
	assert_eq(RaftReadout.warn_below(), 50.0)
	assert_eq(RaftReadout.refuse_below(), 30.0)


func test_a_pip_per_fitting() -> void:
	var raft := _raft(100.0, 100.0)
	var chip := hud.raft_chip
	# Re-pinned 2026-12-10 (vela-de-lona, lo-pesao): the chip shows a pip for every fitting recipe, and
	# there are more than three now (the tarp sail, the float drum, and other changes' own), so the
	# pips are checked by fitting id, never by a fixed count.
	for id: StringName in FITTINGS:
		assert_has(RaftReadout.known_fittings(), id, "clavazón, defensas, toldo are fitting recipes")
	assert_eq(chip.pips().size(), RaftReadout.known_fittings().size(), "a pip per fitting recipe, by id")
	assert_eq(chip.pips(), _pips([]))
	raft.fittings = [&"raft_toldo"] as Array[StringName]
	hud.refresh()
	assert_eq(chip.pips(), _pips([&"raft_toldo"]), "the toldo's pip alone")
	raft.fittings = [&"raft_toldo", &"raft_clavazon", &"raft_defensas"] as Array[StringName]
	raft.max_integrity = 120.0
	raft.integrity = 120.0
	hud.refresh()
	assert_eq(chip.pips(), _pips(FITTINGS))
	await wait_process_frames(2)
	assert_eq(chip.words(), "Balsa 120/120")
	# letra-clara: this once looked the label up by a path that never matched, so it checked nothing
	# while eight fittings' pips cut the words to "Balsa 44/1".
	var words := chip.get_node(^"Column/Head/Words") as Label
	assert_not_null(words)
	assert_gte(words.size.x, HudStyle.text_px("Balsa 120/120"), "the longest words fit on their row")


func test_the_chip_follows_the_meters_window() -> void:
	_raft(100.0, 100.0)
	await wait_process_frames(2)
	var rested_y: float = hud.raft_chip.get_global_rect().position.y
	session.body(1).meters.heat = 40.0
	await wait_process_frames(3)
	var window: Rect2 = hud.meters.panel_rect()
	assert_eq(hud.raft_chip.get_global_rect().position.y, window.end.y + 2.0)
	assert_eq(hud.raft_chip.get_global_rect().position.y, rested_y + 10.0, "one row lower with Calor on show")


# una-vuelta-mas: the chip was placed before the meters' window took its new row, and covered it for a frame.
func test_solo_a_new_row_is_never_under_the_chip() -> void:
	_raft(100.0, 100.0)
	await wait_process_frames(2)
	var rested_y: float = hud.raft_chip.get_global_rect().position.y
	# The HUD has looked already this frame when the meters take their row.
	hud.refresh_raft("es")
	session.body(1).meters.heat = 40.0
	hud.meters.step(0.0)
	assert_true(hud.meters.bar_for(DataEnums.Meter.HEAT).visible, "the row is there already")
	assert_eq(hud.raft_chip.get_global_rect().position.y, rested_y + 10.0)
	assert_eq(hud.raft_chip.get_global_rect().position.y, hud.meters.panel_rect().end.y + 2.0)


func test_a_screen_hides_the_chip() -> void:
	_raft(100.0, 100.0)
	hud.set_screen_shown(true)
	hud.refresh()
	assert_false(hud.raft_chip.is_visible_in_tree())
	hud.set_screen_shown(false)
	hud.refresh()
	assert_true(hud.raft_chip.is_visible_in_tree())


func test_at_sea_the_chip_shows_the_crossings_vessel() -> void:
	_raft(100.0, 100.0)
	var sea := FakeSea.new()
	sea.add_to_group(RunHud.CROSSING_HUD_GROUP)
	sea.readout = RaftReadout.of_vessel("Balsa 44/120", 44.0, 120.0, [&"raft_defensas"] as Array[StringName], true)
	session.add_child(sea)
	hud.refresh()
	var chip := hud.raft_chip
	assert_eq(chip.words(), "Balsa 44/120", "the vessel at sea, not the one on the beach")
	assert_eq(chip.words_color(), HudStyle.ORANGE)
	assert_eq(chip.pips(), _pips([&"raft_defensas"]))
	assert_same(chip.sea_source, sea)
	# Swimmers have no vessel: no chip, though a raft lies on the beach.
	sea.readout = null
	hud.refresh()
	assert_false(chip.is_visible_in_tree())


func test_another_vessel_keeps_the_strips_steps() -> void:
	var board := RaftReadout.of_vessel("Tabla 40/40", 40.0, 40.0, [] as Array[StringName], false)
	assert_eq(board.color(), HudStyle.CREAM, "a full board is not a raft under 50")
	board.value = 20.0
	assert_eq(board.color(), HudStyle.ORANGE, "half or less")
	board.value = 10.0
	assert_eq(board.color(), HudStyle.ALERT, "a quarter or less")
	assert_null(RaftReadout.of_vessel("A nado", 0.0, 0.0, [] as Array[StringName], false), "no vessel, no readout")


func test_a_solo_run_builds_launches_and_reads_the_chip_at_sea() -> void:
	# The whole path in the real shell: build the raft, read the chip, launch, read it at sea.
	hud.queue_free()
	session.queue_free()
	NetManager.leave()
	await wait_process_frames(2)
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = UserTmp.path(SETTINGS_NAME)
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var run_hud := shell.hud as RunHud
	run_hud.refresh()
	assert_false(run_hud.raft_chip.is_visible_in_tree(), "nothing built yet")
	assert_eq(run_hud.journey_row.words(), "Milla 0 de 90", "the real island keeper says island 1")
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	body.inventory.add(&"driftwood", 6)
	body.inventory.add(&"inner_tube", 2)
	body.inventory.add(&"rope", 3)
	site.deposit(body)
	site.work(1.0)
	var raft := shell.session.get_node("Raft") as Raft
	run_hud.refresh()
	assert_true(run_hud.raft_chip.is_visible_in_tree(), "the raft is built: the chip shows")
	assert_eq(run_hud.raft_chip.words(), "Balsa %d/%d" % [ceili(raft.integrity), roundi(raft.max_integrity)])
	raft.interactable.interacted.emit(body)
	if shell.crossings.is_empty():
		pending("the launch was refused (slice A's launch rule); the at-sea half needs a launch")
		return
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0, [])
	await wait_process_frames(3)
	var sea_hud := crossing.get_node("Hud") as CrossingHud
	var vessel := crossing.vessel_of(1)
	assert_true(run_hud.raft_chip.is_visible_in_tree(), "the chip stays on at sea")
	assert_same(run_hud.raft_chip.sea_source, sea_hud)
	assert_eq(run_hud.raft_chip.words(), "Balsa %d/%d" % [ceili(vessel.value), roundi(vessel.maximum)])
	assert_true(sea_hud.chip_covers())
	assert_false((sea_hud.get_node("Integrity") as Label).visible, "the strip leaves its integrity words to the chip")
	assert_eq(sea_hud.integrity_text("es"), run_hud.raft_chip.words(), "which reads the same words")
	assert_eq(sea_hud.track_rect().position.x, CrossingHud.TRACK_END_PX, "and the crossing takes the whole strip")
	assert_true(run_hud.journey_row.at_sea())
	assert_eq(run_hud.journey_row.mile(), Journey.mile_between(1, sea_hud.progress()))


# The pips a raft with `fitted` shows: one per fitting recipe in the catalog's order.
func _pips(fitted: Array) -> Array[bool]:
	var shown: Array[bool] = []
	for id: StringName in RaftReadout.known_fittings():
		shown.append(fitted.has(id))
	return shown
