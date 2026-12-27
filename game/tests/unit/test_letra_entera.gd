extends GutTest
## letra-entera, with exactly 1 player, offline: every line the crossing's line row can show fits its
## two rows of 40 glyphs; a long line shows whole in two rows and a short one in one; the Strait's
## opening reads page by page; the notice row shows a long line whole in two rows, growing up; and a
## player at sea sees none of the island's raid warning, patrol calls or horizon chip.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const K := CrossingBeat.Kind
const STEP_S: float = 0.1
const NIGHT_S: float = 430.0


class FakeAudio:
	extends Node
	var played: Array[StringName] = []

	func play_sfx(id: StringName, _db_offset: float = 0.0) -> void:
		played.append(id)


var settings_path: String = UserTmp.path("test_letra_entera_settings.cfg")
var tuning: ThreatTuning = load(ThreatTuning.STANDARD_PATH) as ThreatTuning
var net: NetHarness = null


func before_each() -> void:
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	if net != null:
		net.teardown()
		net = null
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fits(words: String, what: String) -> void:
	for size: Letra.Size in [Letra.Size.LARGE, Letra.Size.NORMAL]:
		Letra.size = size
		var rows: PackedStringArray = Letra.wrap(words, CrossingHud.line_width())
		assert_lte(rows.size(), CrossingHud.most_rows(), "%s fits the line row's rows, %s: \"%s\"" % [what, Letra.LABELS[size], words])


func _lines_of(resource: Resource, fields: Array[String], prefix: String, into: Dictionary[String, PackedStringArray]) -> void:
	for field: String in fields:
		var words: Variant = resource.get(field)
		assert_true(words is PackedStringArray, "%s.%s is a list of lines" % [prefix, field])
		if words is PackedStringArray:
			into["%s.%s" % [prefix, field]] = words


func test_every_line_the_crossing_row_shows_fits_two_rows() -> void:
	var lists: Dictionary[String, PackedStringArray] = {}
	var text := CrossingText.standard()
	for property: Dictionary in text.get_property_list():
		if property.type == TYPE_PACKED_STRING_ARRAY and (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0:
			lists["crossing_text.%s" % property.name] = text.get(property.name)
	var cutter := load("res://resources/cutter_tuning.tres") as CutterTuning
	_lines_of(cutter, ["warn_start", "warn_start_board", "warn_start_swim", "warn_fog", "called_west", "called_east", "called_fog_west", "called_fog_east", "called_board_west", "called_board_east", "loudhailer", "spotted", "chase_hail", "passed", "lost", "caught", "in_port"], "cutter", lists)
	var americans := load("res://resources/cutter_us_tuning.tres") as CutterTuning
	_lines_of(americans, ["warn_start", "warn_start_board", "warn_start_swim", "warn_fog", "called_west", "called_east", "called_fog_west", "called_fog_east", "called_board_west", "called_board_east", "loudhailer", "spotted", "chase_hail", "passed", "lost", "caught", "in_port"], "cutter_us", lists)
	for id: String in ["cardumen", "naufrago", "otra_balsa", "tortuga_enredada"]:
		var met := load("res://resources/encounter_%s.tres" % id) as EncounterTuning
		_lines_of(met, ["taken_line", "lost_line", "sight_line"], id, lists)
		for i: int in met.moods.size():
			_lines_of(met.moods[i], ["taken_line", "lost_line", "sight_line"], "%s.%d" % [id, i], lists)
	lists["crossing.sargassum"] = Crossing.SARGASSUM_LINE
	lists["crossing.waterspout_east"] = Crossing.WATERSPOUT_EAST
	lists["crossing.waterspout_west"] = Crossing.WATERSPOUT_WEST
	_lines_of(EstrechoTuning.standard(), ["opening", "held_opening", "calm_opening", "calm_held_opening", "beam_opening", "fisherman_opening", "fisherman_pages"], "estrecho", lists)
	for i: int in EstrechoTuning.standard().fisherman_more.size():
		lists["estrecho.fisherman_more.%d" % i] = EstrechoTuning.standard().fisherman_more[i]
	for i: int in EstrechoTuning.standard().opening_more.size():
		lists["estrecho.opening_more.%d" % i] = EstrechoTuning.standard().opening_more[i]
		lists["estrecho.fisherman_opening_more.%d" % i] = EstrechoTuning.standard().fisherman_opening_more[i]
	_lines_of(SwellTuning.standard(), ["from_west", "from_east", "holding", "tied", "held", "swept"], "swell", lists)
	_lines_of(TrollTuning.standard(), ["bite", "landed", "snapped", "got_away"], "troll", lists)
	_lines_of(OverboardTuning.standard(), ["dropped", "dropped_broken", "dropped_dived", "sank"], "overboard", lists)
	_lines_of(BottleTuning.standard(), ["fished"], "bottle", lists)
	_lines_of(FardoTuning.standard(), ["sight_line", "taken_line"], "fardo", lists)
	_lines_of(RaftBaseTuning.standard(), ["sea_doused", "sea_eaten"], "stove", lists)
	assert_gt(lists.size(), 20, "the lists were found")
	for key: String in lists:
		for words: String in lists[key]:
			_fits(words, key)


## lo-justo: a window `tall` px tall at `top`, as wide as the widest of its rows, in the middle of the view.
func _stands(rect: Rect2, top: float, tall: float, rows: String) -> void:
	assert_eq(rect.position.y, top)
	assert_eq(rect.size.y, tall, rows)
	assert_eq(rect.size.x, HudStyle.widest_px(rows.split("\n")) + 2.0 * HudStyle.WORDS_PAD, rows)
	assert_almost_eq(rect.get_center().x, 320.0, 1.0, "in the middle: %s" % rect)


func test_a_long_line_shows_whole_in_two_rows_and_a_short_one_in_one() -> void:
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingRig.beat(45.0, K.SQUALL)])
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = 1
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var opening := EstrechoTuning.standard()
	assert_eq(opening.opening_pages(), 2, "the Strait's opening has two pages")
	await wait_process_frames(2)
	var panel := hud.get_node(^"LinePanel") as PanelContainer
	var line := hud.get_node(^"Line") as Label
	assert_eq(hud.current_line("es"), opening.opening[0], "the first page as the Strait starts")
	assert_true(hud.shows_drift(), "the Gulf Stream drifts the Strait, so the row sits under the gauge")
	var under: Vector2 = CrossingHud.LINE_RECT.position + Vector2(0.0, CrossingHud.DRIFT_GROW_PX)
	_stands(panel.get_global_rect(), under.y, 20.0, line.text)
	assert_eq(line.get_global_rect(), panel.get_global_rect(), "the words lie on their window")
	assert_eq(line.text.count("\n"), 1, "broken once")
	assert_eq(line.text.replace("\n", " "), opening.opening[0], "nothing is cut")
	CrossingRig.run(crossing, opening.line_s / 2.0 + 0.05)
	assert_eq(hud.current_line("es"), opening.opening[2], "the second page halfway")
	assert_eq(hud.current_line("en"), opening.opening[3])
	CrossingRig.run(crossing, opening.line_s / 2.0)
	assert_ne(hud.current_line("es"), opening.opening[2], "and then it is done")
	# The squall's first call (30 s before its hit) is one row.
	CrossingRig.run(crossing, 15.0 - opening.line_s - 0.05 + 0.2)
	await wait_process_frames(2)
	assert_eq(hud.current_line("es"), CrossingText.pick(hud.text.squall_far, "es"))
	_stands(panel.get_global_rect(), under.y, 10.0, line.text)
	assert_eq(line.get_global_rect(), panel.get_global_rect(), "its words still on their window")
	assert_eq(line.text.count("\n"), 0)


func test_the_two_row_line_stays_clear_of_the_top_band_and_the_columns() -> void:
	var tall := Rect2(CrossingHud.LINE_RECT.position, Vector2(CrossingHud.LINE_RECT.size.x, HudStyle.ROW_PX * CrossingHud.LINE_ROWS))
	var drifting := Rect2(tall.position + Vector2(0.0, CrossingHud.DRIFT_GROW_PX), tall.size)
	assert_false(tall.intersects(CrossingHud.STRIP_RECT), "under the strip")
	assert_false(drifting.intersects(CrossingHud.STRIP_RECT.grow_side(SIDE_BOTTOM, CrossingHud.DRIFT_GROW_PX)), "under the grown strip")
	for rect: Rect2 in [tall, drifting]:
		assert_gte(rect.position.x, 137.0, "clear of the meters")
		assert_lte(rect.end.x, 501.0, "clear of the teammate list")
		assert_lt(rect.end.y, CallWindows.TOP_BAND_Y, "inside the top band")


func test_the_notice_row_shows_a_long_line_in_two_rows_growing_up() -> void:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	notice.set_process(false)
	var raid: String = "%s %s" % [tuning.raid_line("es"), tuning.raid_line("es")]
	assert_gt(HudStyle.text_px(raid), HudNotice.TEXT_PX, "longer than one row")
	notice.show_line(raid, 2.0)
	notice._process(1.0)
	assert_eq(notice.rows(), 2)
	assert_eq(notice.shown_text(), raid, "the row still says the whole line")
	assert_eq(notice.line.text.replace("\n", " "), raid, "nothing is cut")
	_stands(notice.panel.get_global_rect(), HudNotice.ROW_Y - HudStyle.ROW_PX, 20.0, notice.line.text)
	assert_eq(notice.line.get_global_rect(), notice.panel.get_global_rect())
	notice.show_line("No puedes.", 2.0)
	notice._process(1.0)
	assert_eq(notice.rows(), 1)
	_stands(notice.panel.get_global_rect(), HudNotice.ROW_Y, 10.0, notice.line.text)
	for words: String in [tuning.warning_line("es"), tuning.warning_line("en"), tuning.raid_line("en")]:
		assert_lte(HudNotice.rows_of(words).size(), HudNotice.ROWS_MAX)
		assert_eq(" ".join(HudNotice.rows_of(words)), words, "%s shows whole" % words)


# A solo run's host on the coast cay as island 3 with a raid gathered at its nest.
func _gathered_raid() -> Array:
	net = NetHarness.new(self)
	var host := net.add_host()
	var spawner := CreatureSpawner.new()
	spawner.stage = 1
	spawner.journey_index = 3
	host.add_child(spawner)
	spawner.setup(host, COAST_CAY)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	host.body(1).player_input.enabled = false
	host.body(1).global_position = IslandLayout.cell_center(spawner.built.solo_spawn)
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	while spawner.raid.state == RaidDirector.Stage.WAITING:
		spawner.raid.step(STEP_S)
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	var warning := RaidWarning.new()
	var audio := FakeAudio.new()
	add_child_autofree(audio)
	warning.audio = audio
	add_child_autofree(warning)
	warning.set_process(false)
	warning.bind(host, notice, 1)
	return [host, warning, notice]


func _launch(session: CoopSession, peer: int) -> void:
	var routes := session.get_node_or_null(^"Routes") as IslandRoutes
	if routes == null:
		routes = IslandRoutes.new()
		routes.name = "Routes"
		session.add_child(routes)
	routes.departed[peer] = &"raft"


func test_solo_at_sea_the_islands_raid_warning_is_not_shown() -> void:
	var parts: Array = _gathered_raid()
	var host := parts[0] as CoopSession
	var warning := parts[1] as RaidWarning
	var notice := parts[2] as HudNotice
	warning.step()
	assert_eq(notice.shown_text(), tuning.warning_line("es"), "on the island the warning shows")
	_launch(host, 1)
	assert_true(host.off_island(1), "launched, the player is off the island")
	warning.step()
	assert_eq(notice.shown_text(), "", "at sea the island's warning leaves the row")
	assert_false(warning.is_warning())
	notice._process(2.0)
	warning.step()
	assert_eq(notice.shown_text(), "", "and does not come back")


# A solo run on the sandbar at night, through the game shell.
func _night_run() -> GameShell:
	NetManager.start_solo()
	WeatherManager.sky.weather.rolls_enabled = false
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(CoopSession.HOST_ID).player_input.enabled = false
	await wait_physics_frames(3)
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)
	var spawner := shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner
	spawner.apply_phase(WeatherManager.phase())
	spawner.set_physics_process(false)
	var boat: Creature = spawner.creatures(&"patrol_boat")[0]
	boat.set_physics_process(false)
	(boat.brain as PatrolRoute).set_clock(0.0)
	boat.advance(0.0)
	return shell


func test_solo_at_sea_the_islands_patrol_calls_and_horizon_chip_are_not_shown() -> void:
	var shell: GameShell = await _night_run()
	var session := shell.session
	var hud: RunHud = shell.hud
	var boat: Creature = (session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures(&"patrol_boat")[0]
	assert_eq(boat.state_name(), &"HORIZON")
	hud.patrol_horizon.tick()
	assert_gt(hud.patrol_horizon.mark_count(), 0, "on the island the horizon light shows")
	session.show_call(boat, "Se procede a la inspección del cayo.")
	assert_eq(hud.call_windows.count(), 1, "and the boat's call shows")
	_launch(session, CoopSession.HOST_ID)
	hud.patrol_horizon.tick()
	assert_eq(hud.patrol_horizon.mark_count(), 0, "at sea the island's horizon light is gone")
	hud.call_windows.tick(0.0)
	assert_eq(hud.call_windows.count(), 0, "the call on show closes")
	session.show_call(boat, "Colaboren con la autoridad.")
	assert_eq(hud.call_windows.count(), 0, "and no new call opens")
