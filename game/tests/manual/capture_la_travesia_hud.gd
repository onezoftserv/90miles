extends Node
## Manual capture for la-travesia slice B (the HUD), run windowed (it needs a real renderer, so never
## headless and never in CI); under Xvfb with the software GL driver it runs anywhere:
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 640x360 res://tests/manual/capture_la_travesia_hud.tscn -- --out=<dir> [--scale=3]
## It starts a solo sandbar run at 09:00 with the weather held calm and saves what the window shows:
##   paper.png         the run's first frames: the libreta's promise card under the objective row,
##                     the journey and objective rows in view (libreta-page design D6)
##   libreta_page.png  the run menu's "Libreta" page (libreta-page), staged by hand and named so:
##                     the history moved to island 3 and the libreta given islands 2 and 3's lines
##   libreta_page_sea.png  the same page with the party 40 % of the way to island 4 (staged)
##   menu.png          the run menu with its "Libreta" button
##   ashore.png        island 1 a few seconds in: four meter rows, the trend marks, the journey row
##   ashore_raft.png   the raft built: the raft chip under the meters
##   ashore_staged.png staged by hand, and named so: the history moved to island 3, the raft worn to
##                     44/120 with two fittings, Ánimo low and falling (the HUD only reads these)
##   act.png           the act's name on arrival at island 3 (staged the same way)
##   sea.png           the real launch from island 1, the crossing set to 45 % of a 60 s plan
## and a top-band crop of each (`*_top.png`, the top 96 rows).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTINGS_PATH: String = "user://capture_la_travesia_hud.cfg"
const MAX_SCALE: int = 4
const SETTLE_FRAMES: int = 30
## Long enough for the trend window to fill.
const TREND_FRAMES: int = 300
const MORNING_S: float = 90.0
## 21:00: a launch by day is seen by the patrol and does not start.
const NIGHT_S: float = 450.0
const TOP_BAND: Rect2i = Rect2i(0, 0, 640, 96)

var _out_dir: String = ""
var _scale: int = 1
var _shell: GameShell
var _body: PlayerBody


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--scale="):
			_scale = arg.trim_prefix("--scale=").to_int()
	if _out_dir.is_empty() or DisplayServer.get_name() == "headless" or _scale < 1 or _scale > MAX_SCALE:
		push_error("capture_la_travesia_hud: run windowed and pass --out=<dir> and optionally --scale=1..%d" % MAX_SCALE)
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", _scale)
	config.set_value("display", "pixel_filter", 0)
	config.save(SETTINGS_PATH)
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = SETTINGS_PATH
	add_child(_shell)
	await _frames(5)
	_shell.start_solo()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(MORNING_S)
	_body = _shell.session.body(CoopSession.HOST_ID)
	_body.player_input.enabled = false
	_body.global_position = IslandLayout.cell_center(_shell.island.built.solo_spawn)
	_body.camera.reset_smoothing()
	await _frames(SETTLE_FRAMES)
	await _save_pair("paper")
	_clear_paper()
	await _capture_page()
	_body.meters.thirst = 64.0
	_body.meters.hunger = 71.0
	await _frames(TREND_FRAMES)
	await _save_pair("ashore")
	var raft := await _build_raft()
	if raft == null:
		push_error("capture_la_travesia_hud: no raft was built")
		get_tree().quit(1)
		return
	await _frames(SETTLE_FRAMES)
	await _save_pair("ashore_raft")
	await _capture_staged(raft)
	await _capture_sea(raft)
	_shell.back_to_title()
	get_tree().quit()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _save_pair(stem: String) -> void:
	await _save("%s.png" % stem)
	await _save("%s_top.png" % stem, TOP_BAND)


# Saves the window, or only `crop` (in base pixels) of it.
func _save(file_name: String, crop: Rect2i = Rect2i()) -> void:
	await RenderingServer.frame_post_draw
	var window_size := DisplayFit.window_size(_scale)
	var image := get_viewport().get_texture().get_image()
	if image.get_size() != window_size:
		image.resize(window_size.x, window_size.y, Image.INTERPOLATE_NEAREST)
	if crop.has_area():
		image = image.get_region(Rect2i(crop.position * _scale, crop.size * _scale))
	var path := _out_dir.path_join(file_name)
	print("capture_la_travesia_hud: %s (%s)" % [path, error_string(image.save_png(path))])


# The libreta's card (slice C) leaves, so the rows under it can be seen; `paper.png` keeps one shot
# with it on.
func _clear_paper() -> void:
	for child: Node in _shell.hud.get_children():
		if child.has_method(&"clear") and child.has_method(&"card_rect"):
			child.call(&"clear")


# The run menu and its Libreta page. Staged by hand: island 3 in the history, with the lines this
# libreta writes for islands 2 and 3; then a crossing's progress given to the page directly.
func _capture_page() -> void:
	var travel := IslandTravel.of(_shell.session)
	var keeper := LibretaKeeper.of(_shell.session)
	var had: Array[IslandHistory.Entry] = travel.history.entries.duplicate()
	var had_lines: Array[Dictionary] = keeper.book().entries.duplicate()
	travel.history.arrive(Journey.island_id(2), 2, false)
	travel.history.arrive(Journey.island_id(3), 3, false)
	keeper.book().write_arrival(2, 2, {})
	keeper.book().write_arrival(3, 3, {})
	var menu: PauseMenu = _shell.hud.pause_menu
	menu.open()
	await _frames(SETTLE_FRAMES)
	await _save("menu.png")
	menu.open_libreta()
	await _frames(SETTLE_FRAMES)
	await _save("libreta_page.png")
	var page := menu.view as LibretaPage
	page.session = null
	page.show_state(keeper.book(), 3, 0.4)
	await _frames(SETTLE_FRAMES)
	await _save("libreta_page_sea.png")
	menu.resume()
	travel.history.entries = had
	keeper.book().entries = had_lines
	_shell.hud.journey_row.forget()
	await _frames(SETTLE_FRAMES)


# Fills the raft site and works it, as a player with the materials would.
func _build_raft() -> Raft:
	var site := _shell.session.get_node_or_null(^"RaftSite") as BuildSite
	if site == null:
		return null
	for id: StringName in site.recipe.inputs:
		site.deposited[id] = site.recipe.inputs[id]
	for tag: int in site.recipe.input_tags:
		site.tags_deposited[tag] = site.recipe.input_tags[tag]
	site.work(1.0)
	await _frames(2)
	return _shell.session.get_node_or_null(^"Raft") as Raft


# Staged by hand: island 3 in the history, a worn and fitted raft, Ánimo low and falling. The act's
# name shows first, then the miles.
func _capture_staged(raft: Raft) -> void:
	var travel := IslandTravel.of(_shell.session)
	var had: Array[IslandHistory.Entry] = travel.history.entries.duplicate()
	var kept_integrity: float = raft.integrity
	var kept_max: float = raft.max_integrity
	travel.history.arrive(Journey.island_id(2), 2, false)
	await _frames(2)
	travel.history.arrive(Journey.island_id(3), 3, false)
	raft.fittings = [&"raft_clavazon", &"raft_toldo"] as Array[StringName]
	raft.max_integrity = 120.0
	raft.integrity = 44.0
	_body.meters.morale = 58.0
	_clear_paper()
	await _frames(SETTLE_FRAMES)
	await _save_pair("act")
	for i: int in TREND_FRAMES:
		_body.meters.morale -= 0.1 / 60.0
		await get_tree().process_frame
	await _save_pair("ashore_staged")
	travel.history.entries = had
	raft.fittings = [] as Array[StringName]
	raft.max_integrity = kept_max
	raft.integrity = kept_integrity
	_body.meters.morale = 100.0
	await _frames(SETTLE_FRAMES)


# The real launch, with the plan swapped for an empty 60 s one and the clock moved to 45 %.
func _capture_sea(raft: Raft) -> void:
	WeatherManager.sky.start_at(NIGHT_S)
	await _frames(2)
	_body.global_position = raft.global_position
	raft.interactable.interacted.emit(_body)
	await _frames(2)
	if _shell.crossings.is_empty():
		push_error("capture_la_travesia_hud: the launch did not start a crossing")
		return
	var crossing := _shell.crossings[0] as Crossing
	crossing.plan = CrossingPlan.create(60.0, [])
	crossing.elapsed_s = 27.0
	_clear_paper()
	await _frames(TREND_FRAMES)
	await _save_pair("sea")
