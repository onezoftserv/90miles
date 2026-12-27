extends GutTest
## crossing "Crossing HUD and telegraphs" with exactly 1 player, offline: the strip shows the vessel
## at the elapsed share and its integrity out of the route's, the squall's two lines come 30 s and
## 10 s before its hit, a fin's line names its side, a leak's line shows as it opens, the HUD sits
## clear of the sign note's place, and only the crossing's riders see it.

const K := CrossingBeat.Kind
const SETTINGS_NAME: String = "test_crossing_hud_settings.cfg"


func _hud(crossing: Crossing) -> CrossingHud:
	return crossing.get_node_or_null("Hud") as CrossingHud


func test_solo_reads_the_strip() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingRig.beat(5.0, K.SQUALL)])
	var body := crossing.body_of(1)
	CrossingRig.hold(crossing, body, 1.0)
	CrossingRig.release(crossing, body)
	CrossingRig.run(crossing, 30.0 - crossing.elapsed_s)
	var hud := _hud(crossing)
	assert_not_null(hud, "the crossing has its HUD")
	hud.local_peer = 1
	assert_almost_eq(hud.progress(), 0.5, 0.01, "the raft halfway")
	assert_eq(hud.integrity_text("es"), "Balsa 70/100")
	assert_eq(hud.integrity_text("en"), "Raft 70/100")


func test_the_squall_counts_down() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(70.0, K.SQUALL)])
	var hud := _hud(crossing)
	hud.local_peer = 1
	CrossingRig.run(crossing, 39.9)
	assert_eq(hud.current_line(), "")
	CrossingRig.run(crossing, 0.2)
	assert_eq(hud.current_line(), "Raya negra en el horizonte: turbonada, y viene pa'cá.")
	CrossingRig.run(crossing, 4.0)
	assert_eq(hud.current_line(), "", "the far line stays up 3 s")
	CrossingRig.run(crossing, 16.0)
	assert_eq(hud.current_line(), "¡Amárrate, que ahí viene!")


func test_a_fin_and_a_leak_are_called_out() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(30.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST), CrossingBeat.create(40.0, K.DEBRIS, 0)]
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, beats)
	var hud := _hud(crossing)
	hud.local_peer = 1
	CrossingRig.run(crossing, 25.1)
	await wait_process_frames(2)
	assert_eq(hud.current_line(), "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!")
	CrossingRig.run(crossing, 40.1 - crossing.elapsed_s)
	await wait_process_frames(2)
	assert_eq(hud.current_line(), "¡Un hueco! Tápalo.")


# al-caido-lo-suyo: whoever lies on the deck shoos nothing and plugs nothing: they read what comes, and can say so.
func test_whoever_is_down_reads_the_danger_and_no_order() -> void:
	var beats: Array[RefCounted] = [CrossingBeat.create(30.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST), CrossingBeat.create(50.0, K.SQUALL, 0)]
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, beats)
	crossing.body_of(2).meters.downed = true
	var hud := _hud(crossing)
	CrossingRig.run(crossing, 25.1)
	hud.local_peer = 2
	assert_eq(hud.current_line("es"), "¡Aleta por la izquierda!")
	assert_eq(hud.current_line("en"), "Fin on the left!")
	hud.local_peer = 1
	assert_eq(hud.current_line("es"), "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!", "whoever stands reads it whole")
	CrossingRig.run(crossing, 41.0 - crossing.elapsed_s)
	hud.local_peer = 2
	assert_eq(hud.current_line("es"), "¡Ahí viene!")
	crossing.body_of(2).meters.downed = false
	crossing.body_of(2).meters.dead = true
	assert_eq(hud.current_line("es"), "¡Ahí viene!", "nor is whoever died told to tie down")


func test_whoever_is_down_in_the_water_is_not_told_to_climb() -> void:
	var fin: Array[RefCounted] = [CrossingBeat.create(30.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)]
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, fin)
	var hud := _hud(crossing)
	hud.local_peer = 2
	crossing.body_of(2).meters.downed = true
	for slot: InventorySlot in crossing.body_of(2).inventory.slots:
		slot.clear()
	crossing.body_of(2).inventory.add(&"pliers", 1)
	crossing.body_of(2).held_slot = 0
	CrossingRig.run(crossing, 10.0)
	crossing.throw_in(2)
	hud._refresh()
	assert_true(crossing.overboard.dropped_at.has(2), "what they held went in too")
	assert_eq(hud.current_line("es"), "¡Al agua!")
	CrossingRig.run(crossing, 25.1 - crossing.elapsed_s)
	assert_eq(hud.current_line("es"), "¡Aleta por la izquierda!")


# What asks nothing is said whole: "¡Golpe de mar!" alone would leave out that the rope holds them.
func test_whoever_is_down_reads_whole_what_asks_nothing() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, [CrossingBeat.create(20.0, K.SWELL, 0, CrossingBeat.Side.WEST)])
	var hud := _hud(crossing)
	hud.local_peer = 2
	crossing.tie(2)
	crossing.body_of(2).meters.downed = true
	CrossingRig.run(crossing, 20.0 - crossing.swell.lead_s(crossing) + 0.1)
	assert_eq(hud.current_line("es"), SwellTuning.standard().tied[0])


# The swell's side comes before its order, in both languages: whoever lies there can still shout it.
func test_whoever_is_down_reads_which_side_the_swell_comes_from() -> void:
	var crossing := CrossingRig.make(self, &"raft", 2, 100.0, 90.0, [CrossingBeat.create(20.0, K.SWELL, 0, CrossingBeat.Side.WEST)])
	var hud := _hud(crossing)
	hud.local_peer = 2
	crossing.body_of(2).meters.downed = true
	CrossingRig.run(crossing, 20.0 - crossing.swell.lead_s(crossing) + 0.1)
	assert_eq(hud.current_line("es"), "¡Golpe de mar, izquierda!")
	assert_eq(hud.current_line("en"), "Swell on the left!")


# With the seconds their years give (downed_bonus_s) somebody alone lies on the deck too, in a last stand.
func test_solo_on_the_deck_in_a_last_stand_reads_no_order() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingBeat.create(30.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)])
	var hud := _hud(crossing)
	hud.local_peer = 1
	CrossingRig.run(crossing, 25.1)
	assert_eq(hud.current_line("es"), "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!")
	assert_false(crossing.troll._only_watches(crossing, 1), "alone, a bite is theirs, with or without a line")
	crossing.body_of(1).meters.last_stand = true
	assert_eq(hud.current_line("es"), "¡Aleta por la izquierda!")
	assert_true(crossing.troll._only_watches(crossing, 1), "and in a last stand it is nobody's")


func test_the_hud_sits_clear_of_the_sign_note() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var hud := _hud(crossing)
	var sign_note := Rect2(200.0, 22.0, 240.0, 38.0)
	assert_false(CrossingHud.STRIP_RECT.intersects(sign_note), "the strip")
	assert_false(CrossingHud.LINE_RECT.intersects(sign_note), "the line")
	assert_false(CrossingHud.STRIP_RECT.intersects(Rect2(140.0, 46.0, 360.0, 20.0)), "and the cay note label")
	assert_eq(hud.layer, CrossingHud.LAYER)


func test_only_the_crossings_riders_see_it() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var hud := _hud(crossing)
	hud.local_peer = 1
	await wait_process_frames(2)
	assert_true((hud.get_node("Strip") as Control).visible, "the rider sees it")
	hud.local_peer = 7
	await wait_process_frames(2)
	assert_false((hud.get_node("Strip") as Control).visible, "someone still on the island does not")


func test_a_swimmer_reads_a_nado() -> void:
	var crossing := CrossingRig.make(self, &"binoculars_swim", 1, 0.0, 60.0)
	var hud := _hud(crossing)
	hud.local_peer = 1
	assert_eq(hud.integrity_text("es"), "A nado")


# --- the HUD window kit (hud-window-kit D14, task 3.4) -----------------------------------------------

func test_the_strip_and_line_are_kit_windows() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, [CrossingRig.beat(70.0, K.SQUALL)])
	var hud := _hud(crossing)
	hud.local_peer = 1
	var strip := hud.get_node("Strip") as PanelContainer
	var line := hud.get_node("LinePanel") as PanelContainer
	assert_eq(strip.theme_type_variation, &"HudPanel", "the strip is a HudPanel window")
	assert_eq(line.theme_type_variation, &"HudPanelThin", "the line a HudPanelThin row")
	assert_eq(CrossingHud.LINE_RECT.size.y, 10.0, "a 10 px row")
	assert_true(strip.is_in_group(RunHud.OUTSIDE_PANEL_GROUP) and line.is_in_group(RunHud.OUTSIDE_PANEL_GROUP))
	await wait_process_frames(2)
	assert_false(line.visible, "no empty row while nothing is said")
	CrossingRig.run(crossing, 40.1)
	await wait_process_frames(2)
	assert_true(line.visible, "the row shows with the squall's line")
	assert_true(CrossingHud.LINE_RECT.encloses(line.get_global_rect()), "a 10 px row where the HUD puts it")
	assert_eq(line.get_global_rect().size.y, 10.0)
	assert_lt(line.get_global_rect().size.x, CrossingHud.LINE_RECT.size.x, "lo-justo: as wide as its words")
	assert_eq(strip.get_global_rect(), CrossingHud.STRIP_RECT, "and the strip's window keeps its rect")
	assert_false(strip.get_global_rect().intersects(line.get_global_rect()), "the two do not overlap")


func test_the_water_is_in_palette_colours() -> void:
	var palette: PackedStringArray = []
	var file := FileAccess.open("res://assets/art/palette/master_palette.gpl", FileAccess.READ)
	while not file.eof_reached():
		var parts := file.get_line().strip_edges().split(" ", false)
		if parts.size() >= 3 and parts[0].is_valid_int():
			palette.append(Color8(parts[0].to_int(), parts[1].to_int(), parts[2].split("\t")[0].to_int()).to_html(false))
	for colour: Color in [CrossingHud.TRACK_AHEAD, CrossingHud.TRACK_DONE, CrossingHud.CREST_AHEAD, CrossingHud.CREST_DONE, CrossingHud.WAKE]:
		assert_true(palette.has(colour.to_html(false)), "%s is a master palette colour" % colour.to_html(false))


func test_the_integrity_steps_at_half_and_a_quarter() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0)
	var hud := _hud(crossing)
	hud.local_peer = 1
	assert_eq(hud.integrity_color(), HudStyle.CREAM, "cream when whole")
	crossing.integrity.value = 51.0
	assert_eq(hud.integrity_color(), HudStyle.CREAM)
	crossing.integrity.value = 50.0
	assert_eq(hud.integrity_color(), HudStyle.ORANGE, "orange at half")
	crossing.integrity.value = 25.0
	assert_eq(hud.integrity_color(), HudStyle.ALERT, "alert at a quarter")


func test_the_strip_stays_between_the_meters_and_the_teammates() -> void:
	for rect: Rect2 in [CrossingHud.STRIP_RECT, CrossingHud.LINE_RECT]:
		assert_gte(rect.position.x, 137.0, "clear of the meters (x 136 and less)")
		assert_lte(rect.end.x, 501.0, "clear of the teammate list (x 502 and more)")


# A solo run in `shell`, its raft built and just launched.
func _put_to_sea() -> GameShell:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	var shell := (preload("res://scenes/shell/game_shell.tscn") as PackedScene).instantiate() as GameShell
	shell.settings_path = UserTmp.path(SETTINGS_NAME)
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	var site := shell.session.get_node("RaftSite") as BuildSite
	body.global_position = site.global_position
	body.inventory.add(&"driftwood", 6)
	body.inventory.add(&"inner_tube", 2)
	body.inventory.add(&"rope", 3)
	site.deposit(body)
	site.work(1.0)
	(shell.session.get_node("Raft") as Raft).interactable.interacted.emit(body)
	(shell.crossings[0] as Crossing).plan = CrossingPlan.create(60.0, [])
	return shell


func _back_ashore() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(UserTmp.path(SETTINGS_NAME)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(UserTmp.path(SETTINGS_NAME)))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(UserTmp.path(SETTINGS_NAME))))


func test_solo_run_hud_counts_the_crossing_strip() -> void:
	var shell: GameShell = _put_to_sea()
	var crossing := shell.crossings[0] as Crossing
	await wait_process_frames(3)
	var run_hud := shell.hud as RunHud
	assert_not_null(run_hud)
	if run_hud != null:
		var strip_rect: Rect2 = (crossing.get_node("Hud/Strip") as Control).get_global_rect()
		assert_true(run_hud.panel_rects().has(strip_rect), "the prompt keeps clear of the strip %s in %s" % [strip_rect, run_hud.panel_rects()])
		assert_eq(strip_rect, CrossingHud.STRIP_RECT, "the strip keeps its rect in the kit's window")
	_back_ashore()


# ultima-vuelta: a solo pause stops the crossing's own HUD, which wrote its words only as it went on.
func test_solo_a_language_changed_in_a_pause_reaches_the_sea_s_line() -> void:
	var shell: GameShell = _put_to_sea()
	var crossing := shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0, [CrossingRig.beat(5.0, K.SQUALL)])
	await wait_process_frames(3)
	var hud := crossing.get_node("Hud") as CrossingHud
	var before: String = hud.shown_line
	assert_ne(before, "", "a line is on the row")
	get_tree().paused = true
	shell.session.locale = "en"
	(shell.hud as RunHud).say_again()
	assert_ne(hud.shown_line, before, "it is said in the new language with the menu still open")
	assert_eq(hud.shown_line, hud.current_line("en"))
	_back_ashore()


func test_the_integrity_text_is_never_cut() -> void:
	FixtureRoutes.put_in()
	for route_id: StringName in [&"raft", &"test_car"]:
		var top: float = float((GameState.content.get_entry(&"routes", route_id) as RouteData).vessel_integrity)
		var crossing := CrossingRig.make(self, route_id, 1, top, 60.0)
		var hud := _hud(crossing)
		hud.local_peer = 1
		await wait_process_frames(2)
		var label := hud.get_node("Integrity") as Label
		var text_px: float = HudStyle.text_px(label.text)
		assert_gte(label.size.x, text_px, "%s: \"%s\" fits its label" % [route_id, label.text])
		assert_gte(hud.track_rect().position.x, CrossingHud.LABEL_INSET_PX + text_px, "and the track starts after it")
		assert_gte(hud.track_rect().size.x, CrossingHud.TRACK_MIN_PX, "with room for the track")
	FixtureRoutes.take_out()
