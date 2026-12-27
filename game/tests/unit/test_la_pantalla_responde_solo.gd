extends GutTest
## la-pantalla-responde with exactly 1 player, offline (ui-shell "What changes on the screen says so" and
## the rules after it, inventory-hud "The prompt walks to its place", "A hold ends with a finish", "A
## refused item shakes and a spent one dips", crossing "A called danger is marked"): whatever changes on
## the HUD moves its drawing for a moment and never its rect, says one change once, and then rests.

const K := CrossingBeat.Kind
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const HUD_SCENE: PackedScene = preload("res://scenes/ui/run_hud.tscn")
const ISLAND_SCENE: PackedScene = preload("res://scenes/levels/sandbar_island.tscn")
const RAFT_SCENE: PackedScene = preload("res://scenes/structures/raft.tscn")
const CARD_SCENE: PackedScene = preload("res://scenes/ui/libreta_card.tscn")
const FRAME_S: float = 1.0 / 60.0
const HOLD_STEP_S: float = 0.1
## Where the window with the raft's state ends, left of the crossing's row.
const RAFT_WINDOW_END_PX: float = 135.0

var session: CoopSession
var hud: RunHud


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(200.0)
	HurtCues.reduce_flashes = false


func after_each() -> void:
	HurtCues.reduce_flashes = false
	Letra.size = Letra.Size.NORMAL
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()


# A run with one player and its HUD, on no island (`on_island` builds the sandbar).
func _run(on_island: bool = false) -> PlayerBody:
	session = SESSION_SCENE.instantiate() as CoopSession
	session.local_name = "Yuni"
	var island: SandbarIsland = null
	if on_island:
		island = ISLAND_SCENE.instantiate() as SandbarIsland
		add_child_autofree(island)
		session.terrain = island.terrain
		session.spawn_points = island.spawn_points(true)
	session.climate = WeatherManager.sky.climate
	add_child_autofree(session)
	if island != null:
		island.with_creatures = false
		island.furnish(session)
	session.start()
	var body := session.body(1)
	body.player_input.enabled = false
	hud = HUD_SCENE.instantiate() as RunHud
	add_child_autofree(hud)
	hud.bind(session, 1, true)
	if island != null:
		var palm := island.get_node(^"Palms").get_child(0) as Palm
		palm.coconuts = 2
		body.global_position = palm.global_position + Vector2(4.0, 0.0)
		hud.prompt.tick(HOLD_STEP_S)
	return body


# --- Reading the motions --------------------------------------------------------------------------

func _pop(target: Control) -> HudPop:
	return target.get_node_or_null(NodePath(HudPop.NODE_NAME)) as HudPop


func _offset(target: Control) -> Vector2:
	return HudPop.offset_of(target)


# Every offset `target`'s drawing takes from now to its rest, a HudPop step apart.
func _path(target: Control) -> PackedVector2Array:
	var path := PackedVector2Array([_offset(target)])
	var pop := _pop(target)
	while pop != null and pop.is_processing() and path.size() < 60:
		pop.step(pop._step_s)
		path.append(_offset(target))
	return path


# Ends whatever moves on `target`.
func _rest(target: Control) -> void:
	HudPop.rest(target)


func _ghosts(under: Node) -> Array[Control]:
	var found: Array[Control] = []
	for child: Node in under.get_children(true):
		for inner: Node in child.get_children(true):
			if inner is HudGhost and not child.is_queued_for_deletion():
				found.append(child as Control)
	return found


# --- What changes on the screen says so -----------------------------------------------------------

func test_solo_a_motion_moves_the_drawing_and_never_the_rect() -> void:
	var piece := Control.new()
	piece.position = Vector2(5.0, 6.0)
	piece.size = Vector2(40.0, 10.0)
	add_child_autofree(piece)
	HudPop.play(piece, HudPop.SLIDE, Vector2.DOWN)
	assert_eq(piece.get_rect(), Rect2(5.0, 6.0, 40.0, 10.0), "its place from the first frame")
	assert_eq(piece.get_child_count(), 0, "nothing a layout or a count can see")
	assert_eq(_path(piece), PackedVector2Array([Vector2(0, 4), Vector2(0, 2), Vector2(0, 1), Vector2.ZERO]))
	assert_false(piece.offset_transform_enabled)
	assert_false(_pop(piece).is_processing(), "at rest nothing runs")


func test_solo_words_move_little_and_soon_rest() -> void:
	for steps: PackedFloat32Array in [HudPop.POP, HudPop.SLIDE] as Array[PackedFloat32Array]:
		for step: float in steps:
			assert_lte(absf(step), 4.0, "at most 4 px")
			assert_eq(step, roundf(step), "whole pixels")
		assert_lte(float(steps.size()) * HudPop.STEP_S, 0.15, "at rest within 0.15 s")
	assert_lte(float(HudGhost.MOVES.size()) * HudGhost.STEP_S, 0.151)


func test_solo_reduced_flashes_shakes_nothing_and_still_slides() -> void:
	var piece := Control.new()
	add_child_autofree(piece)
	HurtCues.reduce_flashes = true
	HudPop.jolt(piece)
	assert_eq(_offset(piece), Vector2.ZERO)
	HudPop.play(piece, HudPop.SLIDE, Vector2.LEFT)
	assert_eq(_offset(piece), Vector2(-4, 0))
	HudPop.rest(piece)
	HurtCues.reduce_flashes = false
	HudPop.jolt(piece, 0.3)
	assert_eq(absf(_offset(piece).x), 1.0)
	assert_eq(_path(piece).size(), 10, "0.3 s of steps, and rest")


func test_solo_a_held_colour_gives_the_words_their_own_back() -> void:
	var words := Label.new()
	add_child_autofree(words)
	words.add_theme_color_override(&"font_color", HudStyle.ALERT)
	HudTint.hold(words, HudStyle.SUN, 1.0)
	HudTint.hold(words, HudStyle.CREAM, 1.0)
	assert_eq(words.get_theme_color(&"font_color"), HudStyle.CREAM)
	(words.get_node(NodePath(HudTint.NODE_NAME)) as HudTint).step(1.0)
	assert_eq(words.get_theme_color(&"font_color"), HudStyle.ALERT)
	HudTint.hold(words, HudStyle.SUN, 1.0)
	words.add_theme_color_override(&"font_color", HudStyle.ORANGE)
	HudTint.rest(words)
	assert_eq(words.get_theme_color(&"font_color"), HudStyle.ORANGE, "a colour given meanwhile stays")


func test_solo_at_rest_nothing_moves() -> void:
	_run()
	await wait_seconds(1.0)
	for node: Node in hud.find_children("*", "Control", true, false):
		assert_eq(_offset(node as Control), Vector2.ZERO, "%s is on its place" % node.name)
		var pop := _pop(node as Control)
		if pop != null:
			assert_false(pop.is_processing(), "%s rests" % node.name)
		assert_eq(_ghosts(node).size(), 0, "nothing left behind under %s" % node.name)


# --- A called danger is marked --------------------------------------------------------------------

func _sea(beats: Array[RefCounted]) -> CrossingHud:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0, beats)
	var sea := crossing.get_node(^"Hud") as CrossingHud
	sea.local_peer = 1
	return sea


func _sail(sea: CrossingHud, seconds: float) -> void:
	for i: int in roundi(seconds * 10.0):
		CrossingRig.run(sea.get_parent() as Crossing, 0.1)
		sea._process(0.0)


func _mark(sea: CrossingHud) -> DangerMark:
	return sea.get_node(^"Danger") as DangerMark


func test_solo_a_rock_ahead_is_marked_on_the_side_to_row() -> void:
	var text := CrossingText.standard()
	for lane: int in [-1, 1] as Array[int]:
		var sea := _sea([CrossingBeat.create(20.0, K.ROCK, lane)])
		watch_signals(sea)
		var way: int = -signi(lane)
		_sail(sea, 14.8)
		assert_false(_mark(sea).visible, "nothing is asked yet")
		for i: int in 4:
			if not _mark(sea).visible:
				_sail(sea, 0.1)
		var line: String = (text.rock_go_east if way > 0 else text.rock_go_west)[0]
		assert_eq(sea.current_line("es"), line)
		var mark := _mark(sea)
		assert_true(mark.visible)
		assert_eq(mark.way, way, "the chevrons and the words name the same side")
		assert_eq(mark.get_rect(), sea.line_rect(), "the edge is the row's")
		assert_eq(_offset(mark), Vector2(0, 4), "it slides in")
		assert_eq(_offset(sea._line), Vector2(0, 4), "with its words")
		_sail(sea, 1.0)
		assert_signal_emit_count(sea, "danger_told", 1, "told once")
		assert_signal_emitted_with_parameters(sea, "danger_told", [line])
		assert_gt(signf(mark.flag().get_center().x - mark.size.x / 2.0) * float(way), 0.0, "the flag is on that side")
		var words := Rect2((mark.size.x - HudStyle.text_px(line)) / 2.0, 0.0, HudStyle.text_px(line), mark.size.y)
		assert_false(mark.flag().intersects(words), "and covers no word")
		for box: Rect2 in mark.chevrons():
			assert_true(mark.flag().encloses(box))
			assert_eq(box.position, box.position.round(), "whole pixels")


# la-flecha-no-tapa: the flag asked how wide the words are in small letters, so with large ones it lay over
# "¡Una tromba por la izquierda! ¡Vete pa' la derecha y rema!".
func test_solo_with_large_letters_the_flag_covers_no_word_either() -> void:
	Letra.size = Letra.Size.LARGE
	for extra: int in [0, CrossingBeat.WATERSPOUT] as Array[int]:
		for lane: int in [-1, 1] as Array[int]:
			var sea := _sea([CrossingBeat.create(20.0, K.ROCK, lane, extra)])
			_sail(sea, 15.8)
			var mark := _mark(sea)
			assert_true(mark.visible and mark.way != 0, "called, with a side to row")
			var wide: float = Letra.widest_px(sea._line.text.split("\n"))
			var words := Rect2(mark.position.x + (mark.size.x - wide) / 2.0, mark.position.y, wide, mark.size.y)
			var flag := Rect2(mark.position + mark.flag().position, mark.flag().size)
			assert_gt(wide, 0.0)
			assert_false(flag.intersects(words), "beside the words: %s" % sea._line.text)
			assert_gte(flag.position.x, RAFT_WINDOW_END_PX, "clear of the raft's window: %s" % sea._line.text)
			assert_lte(flag.end.x, 640.0 - RAFT_WINDOW_END_PX)
			assert_lte(sea._line.text.split("\n").size(), CrossingHud.LARGE_LINE_ROWS)


func test_solo_the_chevrons_walk_outward_and_hurry_at_the_end() -> void:
	var mark := DangerMark.new()
	add_child_autofree(mark)
	mark.tell(Rect2(0, 0, 320, 11), 1, 5.0, 100.0)
	assert_eq(mark.lit(), 0)
	assert_lt(mark.chevrons()[0].position.x, mark.chevrons()[2].position.x, "the last one is the outer one")
	mark.step(1.0 / DangerMark.STEPS_PER_S)
	assert_eq(mark.lit(), 1)
	mark.tell(Rect2(0, 0, 320, 11), 1, 1.0, 100.0)
	mark.step(1.0 / DangerMark.LAST_STEPS_PER_S)
	assert_eq(mark.lit(), 2, "faster in the last second and a half")
	HurtCues.reduce_flashes = true
	mark.step(1.0)
	assert_eq(mark.lit(), 2, "still with reduced flashes")
	mark.tell(Rect2(0, 0, 320, 11), -1, 5.0, 100.0)
	assert_eq(mark.flag().position.x, 0.0, "the other side")
	assert_gt(mark.chevrons()[0].position.x, mark.chevrons()[2].position.x)


func test_solo_a_fin_has_the_edge_and_no_chevrons() -> void:
	var sea := _sea([CrossingBeat.create(20.0, K.SHARK_PASS, 0, CrossingBeat.Side.WEST)])
	_sail(sea, 19.0)
	assert_true(_mark(sea).visible)
	assert_eq(_mark(sea).way, 0)
	assert_eq(_mark(sea).chevrons().size(), 0)
	assert_false(_mark(sea).is_processing(), "an edge is still")


func test_solo_a_rock_that_hit_is_news_and_the_row_thins_out() -> void:
	var sea := _sea([CrossingBeat.create(6.0, K.ROCK, 0)])
	assert_eq(_ghosts(sea).size(), 0, "a crossing that begins has no line to thin out")
	_sail(sea, 6.3)
	assert_eq(sea.current_line("es"), CrossingText.standard().rock_struck[0])
	assert_false(_mark(sea).visible, "nothing to do about it any more")
	assert_eq(_offset(sea._line), Vector2(0, 2), "it only pops in")
	await wait_seconds(0.3)
	assert_eq(_ghosts(sea).size(), 0)
	for i: int in 200:
		if sea._line_panel.visible:
			_sail(sea, 0.1)
	assert_false(sea._line_panel.visible, "gone at once")
	assert_eq(_ghosts(sea).size(), 2, "its window and its words thin out")


# --- The raft's bar takes a blow -------------------------------------------------------------------

func _raft(integrity: float) -> Raft:
	var raft := RAFT_SCENE.instantiate() as Raft
	raft.name = "Raft"
	session.add_child(raft)
	raft.recipe_id = &"raft"
	raft.integrity = integrity
	raft.max_integrity = 100.0
	hud.refresh()
	return raft


func test_solo_a_blow_holds_and_drains_and_a_leak_only_trails() -> void:
	_run()
	var raft := _raft(100.0)
	var chip := hud.raft_chip
	var cue: ChipCue = chip._cue
	watch_signals(chip)
	assert_false(cue.trail.is_running(), "the first showing is no blow")
	raft.integrity = 60.0
	hud.refresh()
	var rect: Rect2 = chip.get_rect()
	assert_eq(chip.words(), "Balsa 60/100", "the true number at once")
	assert_signal_emit_count(chip, "raft_hit", 1)
	assert_signal_emitted_with_parameters(chip, "raft_hit", [40.0])
	assert_eq(absf(_offset(chip).x), 1.0, "it shakes 1 px")
	assert_eq(chip.get_rect(), rect)
	cue.step(0.35)
	assert_eq(cue.trail.top(60.0), 100.0, "the lost part is held")
	cue.step(0.1)
	cue.step(0.25)
	assert_between(cue.trail.top(60.0), 61.0, 99.0, "then it drains")
	cue.step(0.5)
	assert_false(cue.trail.is_running())
	assert_false(cue.is_processing(), "and rests")
	_rest(chip)
	raft.integrity = 59.0
	hud.refresh()
	assert_signal_emit_count(chip, "raft_hit", 1, "a leak is no blow")
	assert_eq(_offset(chip), Vector2.ZERO)
	assert_true(cue.trail.is_running())
	cue.step(2.0)
	cue.step(2.0)
	raft.integrity = 90.0
	hud.refresh()
	assert_signal_emit_count(chip, "raft_hit", 1, "nor is a repair")
	assert_gt(cue._gain_left_s, 0.0, "its gained part shows")


func test_solo_what_a_landing_wears_off_is_no_blow() -> void:
	_run()
	var chip := hud.raft_chip
	hud.set_process(false)
	watch_signals(chip)
	var sea := Node.new()
	add_child_autofree(sea)
	chip.show_readout(RaftReadout.of_vessel("Balsa 52/100", 52.0, 100.0, [] as Array[StringName], true), sea, Vector2(4.0, 52.0), 132.0)
	chip.show_readout(RaftReadout.of_vessel("Balsa 22/100", 22.0, 100.0, [] as Array[StringName], true), null, Vector2(4.0, 52.0), 132.0)
	assert_eq(chip.words(), "Balsa 22/100")
	assert_signal_not_emitted(chip, "raft_hit", "the raft on the beach is not the one at sea")
	assert_eq(_offset(chip), Vector2.ZERO)
	assert_false(chip._cue.trail.is_running())


func test_solo_a_blow_with_reduced_flashes_shakes_nothing() -> void:
	_run()
	var raft := _raft(100.0)
	HurtCues.reduce_flashes = true
	raft.integrity = 60.0
	hud.refresh()
	assert_eq(_offset(hud.raft_chip), Vector2.ZERO)
	assert_true(hud.raft_chip._cue.trail.is_running(), "the lost part still shows")


func test_solo_a_fitting_drops_into_its_place() -> void:
	_run()
	var raft := _raft(100.0)
	var cue: ChipCue = hud.raft_chip._cue
	raft.fittings = [&"raft_toldo"] as Array[StringName]
	hud.refresh()
	assert_true(cue.is_fresh(&"raft_toldo"))
	assert_false(cue.is_fresh(&"raft_defensas"))
	assert_eq(cue.pip_rise(&"raft_toldo"), ChipCue.PIP_DROP_PX)
	cue.step(0.1)
	assert_eq(cue.pip_rise(&"raft_toldo"), 0.0)
	cue.step(1.0)
	assert_false(cue.is_fresh(&"raft_toldo"))


# --- Paper ----------------------------------------------------------------------------------------

func test_solo_a_page_slides_in_and_leaves_a_copy() -> void:
	var card := CARD_SCENE.instantiate() as LibretaCard
	add_child_autofree(card)
	card.show_page("Día 1", "Una página de prueba.", 1.0)
	card.show_page("Día 1", "Otra página.", 1.0)
	assert_true(card.visible)
	var rect: Rect2 = card.card_rect()
	assert_eq(_offset(card), Vector2(0, -4), "from under the rows")
	assert_eq(card.time_left(), 1.0, "its reading time does not wait for it")
	_rest(card)
	assert_eq(card.card_rect().position, rect.position)
	card.dismiss()
	assert_eq(card.text_shown(), "Otra página.")
	assert_eq(_offset(card), Vector2(2, 0), "the next page is a flick")
	var before: int = get_child_count()
	card.dismiss()
	assert_false(card.visible, "gone for the game at once")
	assert_eq(get_child_count(), before, "its copy is counted nowhere")
	var ghosts := _ghosts(self)
	assert_eq(ghosts.size(), 1)
	assert_lt(ghosts[0].modulate.a, 1.0)
	assert_eq(ghosts[0].mouse_filter, Control.MOUSE_FILTER_IGNORE)
	await wait_seconds(0.4)
	assert_eq(_ghosts(self).size(), 0, "and freed")


func test_solo_a_page_held_back_comes_in_at_its_new_place_only() -> void:
	_run()
	var card := CARD_SCENE.instantiate() as LibretaCard
	hud.add_child(card)
	card.show_page("Día 1", "Una página de prueba.", 5.0)
	# Held aside, as while a danger is called, and then due at the foot of the screen.
	card.visible = false
	card._low = true
	card._process(0.0)
	assert_true(card.visible)
	assert_eq(card.card_rect().end.y, LibretaCard.SEA_BOTTOM_Y)
	assert_eq(_offset(card), Vector2(0, 4), "from below")
	assert_eq(_ghosts(hud).size(), 0, "nothing leaves a place it was not on show at")


func test_solo_a_note_pops_once_and_a_sign_closed_is_closed() -> void:
	_run()
	hud.note_label.show_text("Aquí enterraron algo.")
	assert_true(_offset(hud.note_label.label) != Vector2.ZERO or _offset(hud.note_label) != Vector2.ZERO, "it pops in")
	var rects: int = hud.panel_rects().size()
	hud.note_label.step(1000.0)
	assert_eq(hud.note_label.shown_text(), "")
	assert_lt(hud.panel_rects().size(), rects, "a note that thins out keeps nothing clear of itself")


# --- The goal and the hour ------------------------------------------------------------------------

func test_solo_a_new_goal_is_felt_and_a_count_only_pops() -> void:
	_run()
	var row := hud.objective_row
	hud.set_process(false)
	row.show_line("Busca madera (0/2)")
	_rest(row)
	HudTint.rest(row.label)
	watch_signals(row)
	row.show_line("Busca madera (1/2)")
	assert_eq(_offset(row), Vector2(0, 2))
	assert_signal_not_emitted(row, "goal_changed")
	assert_ne(row.label.get_theme_color(&"font_color"), HudStyle.SUN)
	_rest(row)
	row.show_line("Busca madera (1/2)")
	assert_eq(_offset(row), Vector2.ZERO, "the same line is no change")
	row.show_line("")
	row.show_line("Busca madera (1/2)")
	assert_eq(_offset(row), Vector2.ZERO, "back from under a paper")
	row.show_line("Arma la balsa")
	assert_eq(_offset(row), Vector2(0, 2))
	assert_eq(row.label.get_theme_color(&"font_color"), HudStyle.SUN)
	assert_signal_emit_count(row, "goal_changed", 1)
	(row.label.get_node(NodePath(HudTint.NODE_NAME)) as HudTint).step(ObjectiveRow.GOAL_S)
	assert_ne(row.label.get_theme_color(&"font_color"), HudStyle.SUN)


func test_solo_dusk_night_and_a_new_day_are_felt() -> void:
	_run()
	var clock := hud.clock
	hud.set_process(false)
	assert_eq(_offset(hud.phase_label), Vector2.ZERO, "the first showing is no change")
	WeatherManager.sky.start_at(DayClock.DUSK_START_S - 1.0)
	hud.refresh()
	_rest(hud.phase_label)
	watch_signals(clock)
	WeatherManager.sky.advance(2.0)
	hud.refresh()
	assert_eq(_offset(hud.phase_label), Vector2(0, 2), "the dusk pops")
	assert_eq(hud.phase_label.get_theme_color(&"font_color"), HudStyle.ORANGE)
	assert_signal_emit_count(clock, "phase_turned", 1)
	_rest(hud.phase_label)
	hud.refresh()
	assert_eq(_offset(hud.phase_label), Vector2.ZERO)
	assert_signal_emit_count(clock, "phase_turned", 1)
	WeatherManager.sky.advance(DayClock.NIGHT_START_S - DayClock.DUSK_START_S)
	hud.refresh()
	assert_signal_emit_count(clock, "phase_turned", 2)
	_rest(hud.phase_label)
	WeatherManager.sky.advance(DayClock.DAY_S - DayClock.NIGHT_START_S)
	hud.refresh()
	assert_eq(clock.day_label.text, "Día 2")
	assert_eq(_offset(hud.phase_label), Vector2.ZERO, "at dawn the number moves and the word does not")
	assert_eq(hud.phase_label.get_theme_color(&"font_color"), HudStyle.SUN)
	var roll := clock.day_label.get_node_or_null(NodePath(DigitRoll.NODE_NAME)) as DigitRoll
	assert_not_null(roll, "the number turns")
	if roll == null:
		return
	assert_true(roll.visible)
	assert_eq(clock.day_label.visible_characters, 4, "only its changed end")
	roll.step(DigitRoll.ROLL_S)
	assert_false(roll.visible)
	assert_eq(clock.day_label.visible_characters, -1)


# --- Panels ---------------------------------------------------------------------------------------

func test_solo_the_run_menu_is_live_on_its_first_frame() -> void:
	_run()
	hud.pause_menu.open()
	var menu := hud.pause_menu
	assert_true(get_tree().paused)
	assert_true(menu.frame.is_ancestor_of(get_viewport().gui_get_focus_owner()), "the focus is already in it")
	assert_eq(_offset(menu.frame), Vector2(0, 4))
	var shade := menu.get_node(^"Shade") as CanvasItem
	assert_lt(shade.self_modulate.a, 1.0, "the dark comes in with it")
	assert_true(_pop(menu.frame).can_process(), "while the run is frozen")
	assert_eq(_path(menu.frame), PackedVector2Array([Vector2(0, 4), Vector2(0, 2), Vector2(0, 1), Vector2.ZERO]))
	var dark := shade.get_node(NodePath(HudShade.NODE_NAME)) as HudShade
	assert_true(dark.can_process())
	dark.step(0.1)
	assert_eq(shade.self_modulate.a, 1.0)
	assert_false(dark.is_processing())
	menu.resume()
	assert_false(menu.visible, "closing takes one frame")
	assert_false(get_tree().paused)


# --- The strip ------------------------------------------------------------------------------------

func test_solo_a_refused_item_shakes_and_a_spent_one_dips() -> void:
	var body := _run()
	var strip := hud.strip
	hud.set_process(false)
	body.inventory.add(&"driftwood", 2)
	strip.refresh()
	strip.select(0)
	var slot := strip.slot_view(0)
	watch_signals(slot)
	assert_eq(_offset(slot.icon), Vector2.ZERO, "a gain hops, as before")
	strip._begin_use()
	assert_signal_emit_count(slot, "refused", 1, "driftwood is no food")
	assert_eq(_path(slot.icon), PackedVector2Array([Vector2(-2, 0), Vector2(2, 0), Vector2(-1, 0), Vector2(1, 0), Vector2.ZERO]))
	body.inventory.remove_id(&"driftwood", 1)
	strip.refresh()
	assert_signal_emit_count(slot, "spent", 1)
	assert_eq(_path(slot.icon), PackedVector2Array([Vector2(0, 1), Vector2(0, 2), Vector2(0, 1), Vector2.ZERO]))
	strip.refresh()
	assert_signal_emit_count(slot, "spent", 1, "one change, one dip")
	body.inventory.remove_id(&"driftwood", 1)
	strip.refresh()
	assert_signal_emit_count(slot, "spent", 2)
	assert_null(slot.icon.texture)
	assert_gt(_ghosts(slot).size(), 0, "the last of it dips out")


# --- The boss's bar -------------------------------------------------------------------------------

func _tiger(body: PlayerBody) -> Creature:
	body.player_input.enabled = true
	var data := GameState.content.get_entry(&"creatures", &"el_tigre") as CreatureData
	return session.spawn_creature(data, session.to_local(body.global_position + Vector2(40.0, 40.0)))


func test_solo_a_bosss_bar_arrives_takes_a_blow_and_shakes_in_rage() -> void:
	var tiger := _tiger(_run())
	tiger.set_physics_process(false)
	var bar := tiger.get_node(NodePath(BossBar.NODE_NAME)) as BossBar
	bar.set_process(false)
	watch_signals(bar)
	bar._process(FRAME_S)
	var whole := Rect2(230.0, 94.0, 180.0, 6.0)
	assert_signal_emit_count(bar, "arrived", 1)
	var first: Rect2 = bar.plate.cue.grown(whole)
	assert_lt(first.size.x, whole.size.x, "it grows")
	assert_eq(first.get_center().x, whole.get_center().x, "from its middle")
	assert_false(bar.plate.cue.words())
	bar._process(BigBarCue.GROW_S)
	assert_eq(bar.plate.cue.grown(whole), whole)
	assert_true(bar.plate.cue.words())
	tiger.health_left = tiger.data.health * 0.75
	bar._process(FRAME_S)
	assert_almost_eq(bar.share, 0.75, 0.01, "the true share at once")
	assert_almost_eq(bar.plate.cue._trail.top(bar.share), 1.0, 0.01, "and what the blow took")
	assert_signal_not_emitted(bar, "raged")
	tiger.health_left = tiger.data.health * 0.1
	bar._process(FRAME_S)
	assert_signal_emit_count(bar, "raged", 1)
	assert_eq(absf(_offset(bar.plate).x), 1.0)
	bar._process(FRAME_S)
	assert_signal_emit_count(bar, "raged", 1)
	var near: Vector2 = tiger.global_position
	for spot: Vector2 in [near + Vector2(900.0, 0.0), near] as Array[Vector2]:
		tiger.global_position = spot
		bar._process(FRAME_S)
	assert_signal_emit_count(bar, "arrived", 1, "a bar that had not gone yet does not come up again")
	assert_eq(bar.plate.cue.alpha(), 1.0)


func test_solo_a_slain_bosss_bar_says_goodbye_and_leaves_nothing() -> void:
	var tiger := _tiger(_run())
	await wait_seconds(0.4)
	assert_true((tiger.get_node(NodePath(BossBar.NODE_NAME)) as BossBar).shown)
	var others: int = session.entities.get_child_count()
	tiger.health_left = 0.0
	tiger.queue_free()
	await wait_process_frames(2)
	var last := _last_bar()
	assert_not_null(last, "its bar outlives it")
	assert_eq(last.share, 0.0)
	assert_eq(last.plate.cell(), BossPlate.Mood.OUT, "its eyes shut")
	assert_eq(last.plate.line, "", "and nothing more to say")
	assert_eq(session.entities.get_child_count(), others - 1, "and is no creature of the island")
	await wait_seconds(1.2)
	assert_null(_last_bar(), "gone")


func test_solo_a_boss_that_dies_mid_bite_ends_with_no_lunge() -> void:
	var plate := BossPlate.new()
	plate.say("El tigre", "Muerde", 0.1, BossPlate.Mood.ABOUT_TO_HURT, true)
	plate.answer(1.0, true)
	plate.answer(1.0, true)
	var last: BossPlate = autofree(plate.twin())
	plate.free()
	assert_eq([last.title, last.line, last.share, last.mood, last.warned], ["El tigre", "Muerde", 0.1, BossPlate.Mood.ABOUT_TO_HURT, true], "it goes on from what it showed")
	last.say("El tigre", "", 0.0, BossPlate.Mood.OUT, false)
	last.answer(HudPop.STEP_S, true)
	assert_lte(last.cue.face_px(), 0.0, "a blow, and no jaws that open")


func test_solo_only_a_boss_that_can_be_enraged_shakes() -> void:
	var body := _run()
	body.player_input.enabled = true
	var data := GameState.content.get_entry(&"creatures", &"el_viejo") as CreatureData
	assert_false(data.bar_lines.has(BossBar.ENRAGED))
	var viejo := session.spawn_creature(data, session.to_local(body.global_position + Vector2(40.0, 40.0)))
	viejo.set_physics_process(false)
	var bar := viejo.get_node(NodePath(BossBar.NODE_NAME)) as BossBar
	bar.set_process(false)
	watch_signals(bar)
	bar._process(FRAME_S)
	assert_true(bar.shown)
	viejo.health_left = data.health * 0.3
	bar._process(FRAME_S)
	assert_almost_eq(bar.share, 0.3, 0.01)
	assert_signal_not_emitted(bar, "raged")
	assert_eq(_offset(bar.plate), Vector2.ZERO)


func _last_bar() -> BossBar:
	for child: Node in session.entities.get_children(true):
		if child is BossBar and not child.is_queued_for_deletion():
			return child as BossBar
	return null


func test_solo_a_bosss_face_lunges_as_its_jaws_open() -> void:
	var plate: BossPlate = autofree(BossPlate.new())
	plate.say("Tiburón", "Ronda", 1.0, BossPlate.Mood.CALM, false)
	plate.answer(1.0, true)
	plate.answer(1.0, true)
	assert_eq(plate.cue.face_px(), 0.0)
	plate.say("Tiburón", "Embiste", 1.0, BossPlate.Mood.ABOUT_TO_HURT, true)
	plate.answer(HudPop.STEP_S, true)
	assert_eq(plate.cue.face_px(), 2.0, "towards its words")
	plate.say("Tiburón", "Muerde", 1.0, BossPlate.Mood.ABOUT_TO_HURT, true)
	plate.answer(HudPop.STEP_S * 3.0, true)
	assert_eq(plate.cue.face_px(), 0.0, "once for each time they open")


func test_solo_a_bar_that_goes_thins_in_steps() -> void:
	var cue := BigBarCue.new()
	assert_false(cue.step(FRAME_S, false, 1.0, ""), "nothing to see before it")
	assert_true(cue.step(FRAME_S, true, 1.0, "Ronda"))
	assert_eq(cue.alpha(), 1.0)
	assert_eq(cue.line_rise(), 0.0, "its first line comes with it")
	cue.step(1.0, true, 1.0, "Brava")
	assert_eq(cue.line_rise(), HudPop.POP[0], "another one pops")
	assert_eq(cue.face_px(), 0.0)
	cue.step(1.0, true, 0.9, "Más brava")
	assert_eq(cue.line_rise(), 0.0, "but not one that came with a blow")
	assert_eq(cue.face_px(), BigBarCue.FLINCH[0], "its face flinches")
	assert_true(cue.is_moving())
	cue.step(1.0, true, 1.0, "Brava")
	cue.step(1.0, true, 1.0, "Brava")
	assert_true(cue.step(FRAME_S, false, 1.0, "Brava"))
	assert_eq(cue.alpha(), 0.75)
	assert_true(cue.step(BigBarCue.LEAVE_S * 0.5, false, 1.0, "Brava"))
	assert_eq(cue.alpha(), 0.5)
	assert_false(cue.step(BigBarCue.LEAVE_S, false, 1.0, "Brava"))


func test_solo_the_hurricanes_time_running_down_is_no_blow() -> void:
	var cue: BigBarCue = (autofree(StormBar.new()) as StormBar).plate.cue
	for i: int in 60:
		cue.step(FRAME_S, true, 1.0 - 0.0001 * i, "Sube el mar")
	assert_false(cue._trail.is_running())
	cue.step(FRAME_S, true, 0.95, "Sube el mar")
	assert_false(cue._trail.is_running(), "nor is a jump of it, with the host asleep")
	assert_eq(cue.face_px(), 0.0)
	cue.step(FRAME_S, true, 0.95, "Baja el mar")
	assert_eq(cue.line_rise(), HudPop.POP[0], "its new line pops")
	cue.step(FRAME_S, false, 0.95, "Baja el mar")
	assert_eq(cue.alpha(), 0.75, "and it goes with no wait")


# --- Arrows and statuses --------------------------------------------------------------------------

func test_solo_the_arrow_nudges_when_the_site_leaves_the_view_and_only_then() -> void:
	_run()
	hud.set_process(false)
	var site := Node2D.new()
	site.name = "RaftSite"
	session.add_child(site)
	var arrow := hud.site_arrow
	var where: Array[Vector2] = [SiteArrow.CENTRE]
	arrow.to_hud = func(_point: Vector2) -> Vector2: return where[0]
	arrow.avoid = func() -> Array[Rect2]: return []
	arrow.tick()
	watch_signals(arrow)
	assert_false(arrow.shown())
	where[0] = Vector2(900.0, 180.0)
	arrow.tick()
	assert_true(arrow.shown())
	assert_signal_emit_count(arrow, "arrow_appeared", 1)
	var path := _path(arrow)
	assert_eq(path[1], Vector2(2, 0), "2 px the way it points")
	assert_eq(path[path.size() - 1], Vector2.ZERO)
	arrow.held = true
	arrow.tick()
	arrow.held = false
	arrow.tick()
	assert_true(arrow.shown())
	assert_eq(_offset(arrow), Vector2.ZERO, "back from under a list it says nothing")
	where[0] = SiteArrow.CENTRE
	arrow.tick()
	where[0] = Vector2(900.0, 180.0)
	arrow.tick()
	assert_signal_emit_count(arrow, "arrow_appeared", 1, "nor again so soon")
	arrow._told_ms -= SiteArrow.QUIET_MS
	where[0] = SiteArrow.CENTRE
	arrow.tick()
	where[0] = Vector2(-300.0, 180.0)
	arrow.tick()
	assert_signal_emit_count(arrow, "arrow_appeared", 2)
	assert_eq(_offset(arrow), Vector2(-1, 0))


func test_solo_the_arrow_nudges_once_the_screen_is_clear() -> void:
	_run()
	hud.set_process(false)
	var site := Node2D.new()
	site.name = "RaftSite"
	session.add_child(site)
	var arrow := hud.site_arrow
	var dark: Array[bool] = [true]
	arrow.to_hud = func(_point: Vector2) -> Vector2: return Vector2(900.0, 180.0)
	arrow.avoid = func() -> Array[Rect2]: return []
	arrow.covered = func() -> bool: return dark[0]
	watch_signals(arrow)
	arrow.tick()
	assert_true(arrow.shown(), "it is in its place under the fade")
	assert_signal_not_emitted(arrow, "arrow_appeared", "and says nothing there")
	dark[0] = false
	arrow.tick()
	assert_signal_emit_count(arrow, "arrow_appeared", 1, "it nudges where it can be seen")
	arrow._told_ms -= SiteArrow.QUIET_MS
	arrow.tick()
	assert_signal_emit_count(arrow, "arrow_appeared", 1, "the same site: nothing new")
	arrow.sheltering = true
	arrow.tick()
	assert_false(arrow.shown(), "no roof to go to")
	assert_signal_emit_count(arrow, "arrow_appeared", 1)
	arrow.sheltering = false
	arrow.tick()
	arrow._told_ms -= SiteArrow.QUIET_MS
	arrow.sheltering = true
	arrow.shelter = Vector2.ZERO
	arrow.tick()
	assert_signal_emit_count(arrow, "arrow_appeared", 3, "back to the site, and then to a roof: each is news")


func test_solo_a_status_that_begins_hops_and_one_bound_does_not() -> void:
	var body := _run()
	var row := hud.meters.status_row(&"bleeding")
	body.meters.set_status(DataEnums.Status.BLEEDING, true)
	assert_true(row.visible)
	assert_eq(row.word.get_theme_color(&"font_color"), HudStyle.CREAM)
	var highest: float = 0.0
	for offset: Vector2 in _path(row.icon):
		highest = minf(highest, offset.y)
	assert_eq(highest, -2.0, "it hops 2 px")
	(row.word.get_node(NodePath(HudTint.NODE_NAME)) as HudTint).step(StatusRow.NEW_S)
	assert_ne(row.word.get_theme_color(&"font_color"), HudStyle.CREAM, "then its own colour")
	var fresh := HUD_SCENE.instantiate() as RunHud
	add_child_autofree(fresh)
	fresh.bind(session, 1, true)
	var bound := fresh.meters.status_row(&"bleeding")
	assert_true(bound.visible)
	assert_eq(_offset(bound.icon), Vector2.ZERO, "a status already there is no news")
	assert_ne(bound.word.get_theme_color(&"font_color"), HudStyle.CREAM)


# --- The prompt and the hold ----------------------------------------------------------------------

func test_solo_a_prompt_walks_and_a_moving_camera_is_no_jump() -> void:
	var prompt := Control.new()
	prompt.position = Vector2(100.0, 100.0)
	prompt.size = Vector2(60.0, 10.0)
	add_child_autofree(prompt)
	var palm := Node2D.new()
	add_child_autofree(palm)
	var motion := PromptMotion.new()
	motion.follow(prompt, palm, Vector2(130.0, 130.0))
	assert_eq(_offset(prompt), Vector2(0, 2), "a new one rises into its place")
	_rest(prompt)
	prompt.position += Vector2(-30.0, 12.0)
	motion.follow(prompt, palm, Vector2(100.0, 142.0))
	assert_eq(_offset(prompt), Vector2.ZERO, "the camera moved, not the prompt")
	prompt.position += Vector2(0.0, 40.0)
	motion.follow(prompt, palm, Vector2(100.0, 142.0))
	assert_eq(prompt.position, Vector2(70.0, 152.0), "its rect is there at once")
	assert_eq(_path(prompt), PackedVector2Array([Vector2(0, -20), Vector2(0, -8), Vector2(0, -2), Vector2.ZERO]))
	prompt.size.y = 20.0
	motion.follow(prompt, palm, Vector2(100.0, 142.0))
	assert_eq(_offset(prompt), Vector2.ZERO, "a second line is no jump")


func test_solo_a_hold_seen_through_has_a_finish_and_one_let_go_drains() -> void:
	var body := _run(true)
	hud.set_process(false)
	var prompt := hud.prompt
	watch_signals(prompt)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 10:
		body.advance(HOLD_STEP_S)
		prompt.tick(HOLD_STEP_S)
	assert_almost_eq(prompt.ring.value, 0.5, 0.01)
	body.intent = MoveIntent.new()
	body.advance(HOLD_STEP_S)
	prompt.tick(HOLD_STEP_S)
	assert_eq(prompt.ring.value, 0.0, "the hold is over at once")
	assert_gt(prompt.ring._draining, 0.0, "its ring drains")
	prompt.ring._process(HudRing.DRAIN_S * 0.75)
	assert_gt(prompt.ring._draining, 0.0, "in the same 0.1 s when it was only half full, or nobody would see it")
	prompt.ring._process(HudRing.DRAIN_S * 0.25 + 0.001)
	assert_eq(prompt.ring._draining, 0.0)
	assert_false(prompt.ring.is_processing())
	assert_signal_not_emitted(prompt, "hold_finished")
	assert_eq(_finishes(prompt), 0)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	for i: int in 22:
		body.advance(HOLD_STEP_S)
		prompt.tick(HOLD_STEP_S)
	assert_eq(body.inventory.count_id(&"coco"), 1)
	assert_signal_emit_count(prompt, "hold_finished", 1)
	assert_eq(_finishes(prompt), 1)
	await wait_seconds(0.3)
	assert_eq(_finishes(prompt), 0, "0.1 s and gone")


func _finishes(prompt: InteractPrompt) -> int:
	return prompt.get_parent().get_children(true).filter(func(node: Node) -> bool: return node is RingFinish).size()


func test_solo_a_plate_with_a_long_way_to_go_is_there_as_soon() -> void:
	var body := _run()
	var bubble := session.show_bubble(body, "Ahora sí.")
	bubble.set_process(false)
	bubble._age_s = 1.0
	bubble._was_at = bubble.position + bubble.label.position + Vector2(0.0, -72.0)
	bubble._walk(FRAME_S)
	assert_between(HudPop.offset_of(bubble.label).y, -71.0, -1.0, "its drawing is on the way")
	for i: int in 6:
		bubble._walk(FRAME_S)
	assert_eq(HudPop.offset_of(bubble.label), Vector2.ZERO, "and there within 0.15 s")
	body.drawn_off = Vector2(9.0, -6.0)
	bubble.refresh()
	bubble._walk(FRAME_S)
	assert_eq(HudPop.offset_of(bubble.label), Vector2.ZERO, "and a friend's figure and their words step together")


func test_solo_a_cost_floats_clear_of_the_prompt() -> void:
	var body := _run(true)
	hud.set_process(false)
	hud.floats.set_process(false)
	hud.prompt.tick(HOLD_STEP_S)
	assert_true(hud.prompt.visible)
	hud.floats.float_over(body, "-5 Energía", HudStyle.ORANGE)
	for i: int in 55:
		hud.floats.step(FRAME_S)
		assert_true(hud.floats.rect_of(body, "-5 Energía").has_area())
		assert_false(hud.floats.rect_of(body, "-5 Energía").intersects(hud.prompt.prompt_rect()), "no part of it behind the prompt")
