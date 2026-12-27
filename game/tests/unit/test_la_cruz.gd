extends GutTest
## la-cruz (survival-meters "La cruz"): a death leaves a place. Where a player falls on land a
## cross stands with a handwritten epitaph; it carries an aura and a teammate's visit writes a line
## in their libreta. With exactly 1 player, offline, the cross is kept in the profile (a scratch
## file here, never the real one) and waits on that island in the next run, where reading it
## writes a line and lets it go.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const COAST: StringName = &"coast_cay"
const PAPO: int = 7

var settings_path: String = UserTmp.path("test_la_cruz_settings.cfg")
var profile_path: String = UserTmp.path("test_la_cruz_perfil.cfg")
var tuning: DueloTuning
var pool: DeathLines


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	tuning = DueloTuning.standard()
	pool = DeathLines.from_catalog(GameState.content, tuning.lines_id)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path), profile_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _texts(state: StringName, english: bool = false) -> Array[String]:
	var texts: Array[String] = []
	for nth: int in pool.count(state):
		var line := pool.line_for(state, nth, 0)
		texts.append(line.text_en if english else line.text_es)
	return texts


func _shell(seed_value: int = 3) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return seed_value
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _go(shell: GameShell, id: StringName) -> void:
	shell.travel.travel(id)
	await wait_process_frames(2)


# A land cell of the island the shell is on, well away from its landing.
func _land_cell(places: AnimoPlaces) -> Vector2i:
	var free: Array[Vector2i] = places._free_cells(COAST_CAY, 4)
	return free[free.size() / 2]


# --- the profile ----------------------------------------------------------------------------------

func test_the_profile_keeps_one_cross_and_lets_it_go() -> void:
	var perfil := Perfil.load_from(profile_path)
	assert_false(perfil.has_cruz(), "a first profile has none")
	perfil.keep_line("Una línea.", "A line.")
	assert_true(perfil.keep_cruz(&"coast_cay", 2, Vector2i(12, 9), &"duelo_epitaph_2"))
	var again := Perfil.load_from(profile_path)
	assert_true(again.has_cruz())
	assert_eq(again.cruz_layout, &"coast_cay")
	assert_eq(again.cruz_index, 2)
	assert_eq(again.cruz_cell, Vector2i(12, 9))
	assert_eq(again.cruz_line, &"duelo_epitaph_2")
	assert_eq(again.last_line_es, "Una línea.", "the libreta's line is still there")
	assert_true(again.keep_cruz(&"sandbar", 1, Perfil.NO_CELL, &"duelo_epitaph_1"), "a later one takes its place")
	assert_eq(Perfil.load_from(profile_path).cruz_layout, &"sandbar")
	assert_false(again.keep_cruz(&"", 1, Vector2i.ZERO, &"x"), "no island, no cross")
	assert_true(again.clear_cruz())
	var cleared := Perfil.load_from(profile_path)
	assert_false(cleared.has_cruz())
	assert_eq(cleared.last_line_es, "Una línea.")
	var text: String = FileAccess.get_file_as_string(profile_path)
	assert_false(text.contains("cruz"), "nothing of it is left in the file")


# --- a death in the party, one session with no network --------------------------------------------

func test_a_cross_stands_where_a_teammate_fell_with_an_epitaph() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session._add_player(PAPO)
	var built := IslandLayout.build(COAST_CAY)
	var keeper := AnimoPlaces.furnish(session, built, COAST_CAY, 2)
	var me := session.body(1)
	var papo := session.body(PAPO)
	for body: PlayerBody in [me, papo]:
		body.player_input.enabled = false
		body.terrain = built.terrain
	var cell: Vector2i = _land_cell(keeper)
	papo.global_position = IslandLayout.cell_center(cell) + Vector2(3.0, -2.0)
	me.global_position = papo.global_position + Vector2(200.0, 0.0)
	watch_signals(keeper)
	papo.meters._die(DeathCause.THIRST)
	assert_eq(keeper.crosses.size(), 1)
	assert_signal_emit_count(keeper, "cross_raised", 1)
	var cross: AnimoPlace = keeper.crosses[0]
	assert_eq(cross.position, IslandLayout.cell_center(cell), "on the cell where they fell")
	assert_true(_texts(AnimoPlaces.EPITAPH).has(cross.line("es")), "an epitaph from the pool")
	assert_true(_texts(AnimoPlaces.EPITAPH, true).has(cross.line("en")))
	assert_eq(cross.look, tuning.cruz_look, "drawn with the kit's crossed sticks")
	assert_false(cross.drawn_from_shapes())
	assert_eq(cross.visit_pool, AnimoPlaces.CRUZ_VISIT)
	assert_false(cross.remembered)
	assert_false(AnimoAuras.around(me).has(tuning.cruz_aura_id), "far from it: nothing")
	me.global_position = cross.global_position + Vector2(16.0, 0.0)
	assert_true(AnimoAuras.around(me).has(tuning.cruz_aura_id), "beside it: its aura")
	assert_eq(keeper.sent_count, 0, "no client: nothing is sent")


# A cross is only looked at, and it stands where people fall: it never takes the press from a
# downed teammate's drag, a pick-up or any other thing in reach, however near it is.
func test_a_cross_yields_the_press_to_every_thing_in_reach() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var built := IslandLayout.build(COAST_CAY)
	var keeper := AnimoPlaces.furnish(session, built, COAST_CAY, 2)
	var me := session.body(1)
	me.player_input.enabled = false
	var at: Vector2 = IslandLayout.cell_center(_land_cell(keeper))
	var cross: AnimoPlace = keeper.raise_cross(at, pool.line_for(AnimoPlaces.EPITAPH, 0, 0).id, AnimoPlaces.CrossKind.FALLEN)
	var thing := Interactable.new()
	thing.position = at + Vector2(10.0, 0.0)
	session.add_child(thing)
	var both: Array[Interactable] = [cross, thing]
	assert_same(InteractionPicker.pick(at, both), thing, "standing on the cross, the thing 10 px away has the press")
	thing.enabled = false
	assert_same(InteractionPicker.pick(at, both), cross, "alone in reach, the cross is looked at")
	assert_lt(cross.priority, thing.priority)
	assert_gt(cross.priority, GroundCraft.PRIORITY, "and it is still looked at where a fogatica could be made")


func test_the_sea_keeps_no_cross() -> void:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session._add_player(PAPO)
	var built := IslandLayout.build(COAST_CAY)
	var keeper := AnimoPlaces.furnish(session, built, COAST_CAY, 2)
	var papo := session.body(PAPO)
	papo.player_input.enabled = false
	papo.terrain = built.terrain
	papo.global_position = Vector2(-400.0, -400.0)
	assert_eq(keeper.fell_cell(papo), AnimoPlaces.NO_CELL)
	papo.meters._die(DeathCause.OTHER)
	assert_true(keeper.crosses.is_empty(), "off the land there is no place to mark")
	assert_true(Luto.carries(session.body(1).meters), "it weighs all the same")


# --- exactly 1 player, offline, through the shell -------------------------------------------------

func _die_on_the_coast(shell: GameShell) -> Vector2i:
	await _go(shell, COAST)
	var places := AnimoPlaces.of(shell.session)
	var cell: Vector2i = _land_cell(places)
	var me := shell.session.body(1)
	me.global_position = IslandLayout.cell_center(cell)
	me.meters._die(DeathCause.THIRST)
	return cell


# la-tropa-entera: two on one cay and one on the next, each in words this player had not read.
func test_solo_each_cross_of_a_run_is_visited_in_other_words() -> void:
	var shell := _shell()
	var words: Array[String] = []
	for island: int in 2:
		await _go(shell, COAST)
		var places := AnimoPlaces.of(shell.session)
		var free: Array[Vector2i] = places._free_cells(COAST_CAY, 4)
		for i: int in 2 - island:
			places.raise_cross(IslandLayout.cell_center(free[i * 5]), pool.line_for(AnimoPlaces.EPITAPH, 0, i).id, AnimoPlaces.CrossKind.FALLEN)
		for cross: AnimoPlace in places.crosses:
			words.append(str(AnimoPlaces.visited(LibretaKeeper.of(shell.session), cross).get("es", "")))
	assert_eq(words.size(), 3)
	assert_does_not_have(words, "")
	for line: String in words:
		assert_eq(words.count(line), 1, line)


func test_solo_the_cross_goes_to_the_profile_with_no_name_and_no_count() -> void:
	var shell := _shell()
	var cell: Vector2i = await _die_on_the_coast(shell)
	var kept := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_true(kept.has_cruz(), "the lone balsero's cross is kept")
	assert_eq(kept.cruz_layout, COAST)
	assert_eq(kept.cruz_index, 2)
	assert_eq(kept.cruz_cell, cell)
	var ids: Array[StringName] = []
	for nth: int in pool.count(AnimoPlaces.EPITAPH):
		ids.append(pool.line_for(AnimoPlaces.EPITAPH, nth, 0).id)
	assert_true(ids.has(kept.cruz_line), "its epitaph is one of the pool's")
	var text: String = FileAccess.get_file_as_string(Perfil.path_beside(settings_path))
	assert_false(text.contains(shell.session.local_name), "it never holds the player's name")
	for key: String in ["cause", "deaths", "count", "name"]:
		assert_false(text.contains(key), "no %s in the profile" % key)


func test_solo_the_cross_waits_on_its_island_in_the_next_run() -> void:
	var shell := _shell()
	var cell: Vector2i = await _die_on_the_coast(shell)
	assert_eq(shell.flow, GameShell.Flow.SUMMARY)
	(shell.screen as SummaryScreen).restart_requested.emit()
	var first := AnimoPlaces.of(shell.session)
	assert_true(first.crosses.is_empty(), "not on the sandbar: it fell on the coast")
	await _go(shell, COAST)
	var places := AnimoPlaces.of(shell.session)
	assert_eq(places.crosses.size(), 1, "it waits where they fell")
	var cross: AnimoPlace = places.crosses[0]
	assert_true(cross.remembered)
	assert_eq(cross.position, IslandLayout.cell_center(cell))
	assert_true(_texts(AnimoPlaces.EPITAPH).has(cross.line("es")))
	assert_eq(places.sent_count, 0, "nothing is sent with 1 player")
	# Reading it: the sign note shows the epitaph; putting it away writes the libreta's line.
	var libreta := LibretaKeeper.of(shell.session)
	var before: int = libreta.book().entries.size()
	libreta.card.clear()
	var me := shell.session.body(1)
	me.global_position = cross.global_position + Vector2(0.0, 8.0)
	shell.hud.sign_note.open(cross)
	assert_true(shell.hud.sign_note.is_open())
	assert_eq(shell.hud.sign_note.text_shown(), cross.line("es"))
	assert_eq(libreta.book().entries.size(), before, "nothing yet: one paper at a time")
	shell.hud.sign_note.close()
	assert_eq(libreta.book().entries.size(), before + 1)
	var entry: Dictionary = libreta.book().entries[-1]
	assert_true(_texts(AnimoPlaces.CRUZ_BEFORE).has(entry["es"]), "from the pool for a cross found")
	assert_eq(libreta.card.text_shown(), entry["es"])
	shell.hud.sign_note.open(cross)
	shell.hud.sign_note.close()
	assert_eq(libreta.book().entries.size(), before + 1, "a second reading writes nothing")
	assert_false(Perfil.load_from(Perfil.path_beside(settings_path)).has_cruz(), "visited: it waits no more")
	assert_true(AnimoAuras.around(me).has(tuning.cruz_aura_id), "and it keeps you company while you stand there")


func test_solo_a_death_in_the_water_waits_by_the_shore() -> void:
	var shell := _shell()
	await _go(shell, COAST)
	var me := shell.session.body(1)
	me.global_position = Vector2(-400.0, -400.0)
	me.meters._die(DeathCause.OTHER)
	var kept := Perfil.load_from(Perfil.path_beside(settings_path))
	assert_true(kept.has_cruz())
	assert_eq(kept.cruz_cell, Perfil.NO_CELL, "the sea kept them")
	(shell.screen as SummaryScreen).restart_requested.emit()
	await _go(shell, COAST)
	var places := AnimoPlaces.of(shell.session)
	assert_eq(places.crosses.size(), 1)
	assert_eq(places.crosses[0].position, places.points[0].position + AnimoPlaces.PLANTED_OFFSET, "a cross by the water, facing the sea")
