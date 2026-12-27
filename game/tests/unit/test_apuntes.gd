extends GutTest
## apuntes: the notes as data (a handwritten entry per creature kind, es + en), as pure state
## (ten unbroken seconds write a kind, three notes in use at most), and through the shell with
## exactly 1 player, offline (no hosting, no port, no second peer): watching a creature unseen
## writes its libreta entry, the page lists the notes, and a note in use marks what it says.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAGE_SCENE: PackedScene = preload("res://scenes/shell/libreta_page.tscn")
const CRAB: StringName = &"land_crab"
const SOLDIER: StringName = &"shore_soldier"
const BOAT: StringName = &"patrol_boat"

var settings_path: String = UserTmp.path("test_apuntes_settings.cfg")
var table: ApuntesTable


func before_each() -> void:
	_forget()
	table = ApuntesTable.standard()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.session.body(1).auto_advance = false
	shell.island.with_creatures = false
	return shell


func _keeper(shell: GameShell) -> ApuntesKeeper:
	var keeper := ApuntesKeeper.of(shell.session)
	keeper.set_process(false)
	return keeper


# A creature of kind `id`, `tiles` east of the player; with no world it stays as it is put.
func _creature(shell: GameShell, id: StringName, tiles: float = 3.0) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var player: PlayerBody = shell.session.body(1)
	var creature := shell.session.spawn_creature(data, shell.session.to_local(player.global_position) + Vector2(tiles * 16.0, 0.0))
	creature.set_physics_process(false)
	return creature


func _state(creature: Creature, named: StringName) -> void:
	creature.state_id = creature.brain.names().find(named)
	assert_gte(creature.state_id, 0, "%s has the state %s" % [creature.data.id, named])


# --- data ----------------------------------------------------------------------------------------

func test_every_creature_kind_has_a_handwritten_entry_in_both_languages() -> void:
	assert_eq(table.problems(), PackedStringArray())
	assert_eq(table.watch_s, 10.0, "ten seconds of watching")
	assert_eq(table.max_in_use, 3, "three notes in use")
	var texts: Dictionary[String, bool] = {}
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var row: Apunte = table.row_for(id)
		assert_not_null(row, "%s has its note" % id)
		if row == null:
			continue
		assert_false(row.text_es.is_empty() or row.text_en.is_empty(), "%s: es and en" % id)
		assert_false(texts.has(row.text_es), "%s: an entry of its own" % id)
		texts[row.text_es] = true
	for row: Apunte in table.rows:
		assert_true(GameState.content.has_entry(&"creatures", row.creature_id), "%s is a creature file" % row.creature_id)
		var data := GameState.content.get_entry(&"creatures", row.creature_id) as CreatureData
		var brain := CreatureBrain.for_behavior(data.behavior)
		if brain == null:
			continue
		for state: StringName in row.aware_states + row.away_states + row.mark_states:
			assert_true(brain.names().has(state), "%s: %s is a state of its brain" % [row.creature_id, state])
	assert_eq(table.row_for(BOAT).perk, Apunte.Perk.LANDING_MARK, "the patrol's note marks the landing")
	assert_true(table.row_for(BOAT).needs_unspotted and table.row_for(SOLDIER).needs_unspotted)


# --- pure state ----------------------------------------------------------------------------------

func test_ten_unbroken_seconds_write_a_kind_once() -> void:
	var notes := Apuntes.new(table)
	var crab: Array[StringName] = [CRAB]
	var nothing: Array[StringName] = []
	assert_eq(notes.observe(crab, 6.0), nothing)
	assert_almost_eq(notes.progress(CRAB), 0.6, 0.001)
	assert_eq(notes.observe(nothing, 0.1), nothing, "a break")
	assert_eq(notes.progress(CRAB), 0.0, "starts the count again")
	assert_eq(notes.observe(crab, 6.0), nothing)
	assert_eq(notes.observe(crab, 4.0), crab, "ten seconds: written")
	assert_true(notes.has(CRAB))
	assert_true(notes.is_in_use(CRAB), "and in use while there is room")
	assert_eq(notes.observe(crab, 20.0), nothing, "once a run")
	var unknown: Array[StringName] = [&"no_such_creature"]
	assert_eq(notes.observe(unknown, 20.0), nothing, "a kind with no row writes nothing")


func test_three_notes_in_use_at_most_and_the_page_chooses() -> void:
	var notes := Apuntes.new(table)
	var kinds: Array[StringName] = [CRAB, &"reef_shark", SOLDIER, BOAT]
	for id: StringName in kinds:
		var one: Array[StringName] = [id]
		notes.observe(one, table.watch_s)
	assert_eq(notes.written, kinds)
	var first_three: Array[StringName] = [CRAB, &"reef_shark", SOLDIER]
	assert_eq(notes.in_use, first_three, "the fourth is written but not in use")
	assert_null(notes.active(BOAT, Apunte.Perk.LANDING_MARK))
	assert_true(notes.toggle(BOAT), "putting it in use")
	var swapped: Array[StringName] = [&"reef_shark", SOLDIER, BOAT]
	assert_eq(notes.in_use, swapped, "takes the place of the one longest in use")
	assert_not_null(notes.active(BOAT, Apunte.Perk.LANDING_MARK))
	assert_null(notes.active(BOAT, Apunte.Perk.AWARE_MARK), "a note gives its own perk only")
	assert_true(notes.toggle(SOLDIER))
	assert_false(notes.is_in_use(SOLDIER), "a second press takes it out")
	assert_false(notes.toggle(&"hutia"), "a kind not written cannot be used")
	var listed: Array[Dictionary] = notes.listing("es")
	assert_eq(listed.size(), 4)
	assert_eq(listed[0]["name"], "Cangrejo")
	assert_false(listed[0]["in_use"])
	assert_eq(notes.listing("en")[3]["name"], "The patrol boat")


# --- exactly 1 player, offline, through the shell -------------------------------------------------

func test_solo_watching_a_crab_unseen_for_ten_seconds_writes_its_entry() -> void:
	var shell := _shell()
	var keeper := _keeper(shell)
	var player: PlayerBody = shell.session.body(1)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_not_null(keeper, "the notes keeper stands beside the libreta's")
	var crab := _creature(shell, CRAB)
	watch_signals(keeper)
	player.own_step = Vector2.ZERO
	keeper.step(6.0)
	assert_eq(keeper.watching.size(), 1, "standing still, within sight, and it is on to nobody")
	assert_false(keeper.apuntes.has(CRAB))
	keeper.step(4.0)
	assert_true(keeper.apuntes.has(CRAB), "ten seconds")
	assert_signal_emitted(keeper, "noted")
	var libreta: Libreta = LibretaKeeper.of(shell.session).libreta
	assert_true(libreta.has_note(Apuntes.note_key(CRAB)), "the entry is in the libreta")
	var entry: Dictionary = libreta.entries[-1]
	assert_eq(entry["es"], table.row_for(CRAB).text_es)
	assert_eq(entry["en"], table.row_for(CRAB).text_en)
	keeper.step(20.0)
	assert_eq(keeper.watching.size(), 0, "a kind already written is not watched again")
	assert_eq(libreta.entries.size(), 1, "and is written once")
	assert_true(is_instance_valid(crab))


func test_solo_moving_upright_far_away_or_noticed_is_not_watching() -> void:
	var shell := _shell()
	var keeper := _keeper(shell)
	var player: PlayerBody = shell.session.body(1)
	var crab := _creature(shell, CRAB)
	player.own_step = Vector2(40.0, 0.0)
	player.movement_state = MovementStep.Move.WALK
	keeper.step(1.0)
	assert_eq(keeper.watching.size(), 0, "walking is not watching")
	player.movement_state = MovementStep.Move.CROUCH
	keeper.step(1.0)
	assert_eq(keeper.watching.size(), 1, "crouched, moving or not, is")
	player.own_step = Vector2.ZERO
	player.movement_state = MovementStep.Move.WALK
	_state(crab, &"CHASE")
	keeper.step(1.0)
	assert_eq(keeper.watching.size(), 0, "a crab that is after someone is not watched unseen")
	assert_eq(keeper.apuntes.progress(CRAB), 0.0, "and the count starts again")
	_state(crab, &"WANDER")
	crab.global_position = player.global_position + Vector2((table.sight_tiles + 1.0) * 16.0, 0.0)
	keeper.step(1.0)
	assert_eq(keeper.watching.size(), 0, "out of sight")
	crab.global_position = player.global_position + Vector2(32.0, 0.0)
	player.meters.downed = true
	player.downed = true
	keeper.step(1.0)
	assert_eq(keeper.watching.size(), 0, "nor from the ground")


func test_solo_the_patrol_is_watched_only_with_the_eye_shut() -> void:
	var shell := _shell()
	var keeper := _keeper(shell)
	var player: PlayerBody = shell.session.body(1)
	var soldier := _creature(shell, SOLDIER)
	_state(soldier, &"WALK")
	player.own_step = Vector2.ZERO
	player.spot_shown = 0.4
	keeper.step(5.0)
	assert_eq(keeper.watching.size(), 0, "while the eye is open they are on to you")
	player.spot_shown = 0.0
	keeper.step(5.0)
	keeper.step(5.0)
	assert_true(keeper.apuntes.has(SOLDIER))
	# In use: the guard is marked while he heads straight for a point, and not otherwise.
	assert_true(keeper.apuntes.is_in_use(SOLDIER))
	keeper.step(0.1)
	assert_eq(keeper.aware_marks.size(), 0)
	# cada-oficio-cumple: SEARCH is the walk to the point, POINT_SEARCH the look round once on it.
	for heading: StringName in [&"SEARCH", &"POINT_SEARCH"]:
		_state(soldier, heading)
		keeper.step(0.1)
		assert_eq(keeper.aware_marks.size(), 1, heading)
		# se-ve-al-preso: over him as he is drawn, and clear of his cap.
		assert_eq(keeper.marks()[0].x, soldier.global_position.x)
		assert_lt(keeper.marks()[0].y + table.mark_px, soldier.global_position.y + SquadLook.soldier_top_y())
	keeper.apuntes.toggle(SOLDIER)
	keeper.step(0.1)
	assert_eq(keeper.aware_marks.size(), 0, "a note kept out of use marks nothing")


func test_solo_the_patrols_note_marks_the_beach_the_squad_rows_to() -> void:
	var shell := _shell()
	var keeper := _keeper(shell)
	var boat := _creature(shell, BOAT, 10.0)
	assert_true(boat.is_patrol())
	boat.state_id = PatrolRoute.State.DOCKED
	boat.squad_state = PatrolRoute.Squad.ROWING_IN
	boat.landing = Vector2i(4, 5)
	keeper.step(0.1)
	assert_eq(keeper.landing_marks.size(), 0, "no note, no mark")
	var one: Array[StringName] = [BOAT]
	keeper.apuntes.observe(one, table.watch_s)
	keeper.step(0.1)
	assert_eq(keeper.landing_marks, [LandingWarning.landing_px(Vector2i(4, 5))] as Array[Vector2], "from the moment the dinghy is lowered")
	boat.squad_state = 0
	keeper.step(0.1)
	assert_eq(keeper.landing_marks.size(), 0)


func test_solo_the_libreta_page_lists_the_notes_and_a_press_chooses() -> void:
	var shell := _shell()
	var keeper := _keeper(shell)
	var player: PlayerBody = shell.session.body(1)
	_creature(shell, CRAB)
	player.own_step = Vector2.ZERO
	keeper.step(5.0)
	keeper.step(5.0)
	var page := PAGE_SCENE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.bind(shell.session, shell.hud)
	assert_eq(page.apuntes, keeper.apuntes, "the page reads this peer's notes")
	assert_true(page.texts().has(table.row_for(CRAB).text_es), "the entry is one of the libreta's lines")
	var buttons: Array[Button] = page.apunte_buttons()
	assert_eq(buttons.size(), 1)
	assert_eq(buttons[0].text, "✓ Cangrejo: %s" % table.row_for(CRAB).perk_es, "in use, with what it gives")
	var line := page.find_child("Lines", true, false).get_child(0) as Label
	assert_eq(buttons[0].get_theme_font_size(&"font_size"), 8, "as big as the lines, not twice as big")
	buttons[0].pressed.emit()
	assert_false(keeper.apuntes.is_in_use(CRAB), "a press takes it out of use")
	assert_eq(page.apunte_buttons()[0].text, "· Cangrejo: %s" % table.row_for(CRAB).perk_es)
	page.apunte_buttons()[0].pressed.emit()
	assert_true(keeper.apuntes.is_in_use(CRAB))


func test_a_page_with_no_notes_has_no_notes_section() -> void:
	var page := PAGE_SCENE.instantiate() as LibretaPage
	add_child_autofree(page)
	page.show_state(Libreta.open(7, 0), 2, -1.0, "es")
	assert_eq(page.apunte_buttons().size(), 0)


# lo-chiquito: what stands over a creature being studied is a scrap with a line on it, not a bar.
func test_solo_the_pencil_writes_across_the_scrap() -> void:
	assert_eq(table.problems(), PackedStringArray())
	var keeper := _keeper(_shell())
	assert_eq([keeper.written_px(0.0), keeper.written_px(0.5), keeper.written_px(1.0)], [0, table.line_px / 2, table.line_px])
	var paper := Rect2(Vector2.ONE, table.scrap.get_size() - Vector2(3.0, 3.0))
	for i: int in table.line_px:
		var dot := Rect2(table.line_at + Vector2(i, table.line_hand[i % table.line_hand.size()]), Vector2.ONE)
		assert_true(paper.encloses(dot), "pixel %d of the line is on the paper" % i)
	var bubble := (load("res://scenes/ui/speech_bubble.tscn") as PackedScene).instantiate() as SpeechBubble
	assert_lt(keeper.z_index, bubble.z_index, "under what the player says")
	bubble.free()
