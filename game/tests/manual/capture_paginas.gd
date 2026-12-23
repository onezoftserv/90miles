extends Node
## Manual captures of what a player reads (las-paginas): the libreta, the map and the credits, run windowed:
##   xvfb-run -a godot --path game --rendering-driver opengl3 --resolution 640x360 res://tests/manual/capture_paginas.tscn -- --out=<dir> [--locale=en] [--large]
## A solo run on the sandbar, its pages staged by hand: libreta.png (island 3, with things to do, notes and an
## album), libreta_end.png (the same, scrolled to its end), libreta_sea.png (40 % of the way to island 4),
## libreta_new.png (a run just begun), map.png (what a walk has shown), map_charted.png (with the charts),
## map_reef.png (a wide island), credits.png and credits_end.png. Each is enlarged ×2 with nearest filtering.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BASE: Vector2i = Vector2i(640, 360)
const SETTINGS_PATH: String = "user://capture_paginas.cfg"
const MORNING_S: float = 90.0

var out_dir: String = ""
var shell: GameShell


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for arg: String in args:
		if arg.begins_with("--out="):
			out_dir = arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 1)
	config.set_value("display", "pixel_filter", 0)
	config.set_value("text", "language", "en" if args.has("--locale=en") else "es")
	config.set_value("text", "size", Letra.Size.LARGE if args.has("--large") else Letra.Size.NORMAL)
	config.save(SETTINGS_PATH)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = SETTINGS_PATH
	shell.seed_source = func() -> int: return 5
	add_child(shell)
	await _frames(5)
	shell.show_credits()
	await _frames(10)
	await _shot("credits")
	(shell.screen as CreditsScreen).scroll.scroll_vertical = 100000
	await _frames(4)
	await _shot("credits_end")
	shell.show_title()
	await _frames(4)
	shell.start_solo()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(MORNING_S)
	var body: PlayerBody = shell.session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	await _frames(30)
	var menu: PauseMenu = shell.hud.pause_menu
	menu.open()
	menu.open_libreta()
	await _frames(10)
	await _shot("libreta_new")
	await _libreta(menu.view as LibretaPage)
	menu.resume()
	menu.open()
	menu.open_map()
	await _frames(10)
	await _shot("map")
	var map := menu.view as MapPage
	map.keeper.chart()
	await _frames(10)
	await _shot("map_charted")
	var reef: Dictionary = IslandSource.resolve(Journey.offers(3, 5)[0], 3, 5)
	if not reef.is_empty():
		var data := reef["layout"] as IslandLayoutData
		map.keeper.use(IslandLayout.build(data), data)
		map.keeper.chart()
		await _frames(10)
		await _shot("map_reef")
	get_tree().quit()


func _libreta(page: LibretaPage) -> void:
	var book := LibretaKeeper.of(shell.session).book()
	for index: int in [2, 3]:
		book.write_arrival(index, index, {})
	page.session = null
	var notes := page.apuntes if page.apuntes != null else Apuntes.new()
	for id: StringName in [&"land_crab", &"reef_shark", &"soldier"]:
		notes.observe([id] as Array[StringName], notes.table.watch_s)
	page.apuntes = notes
	var album := Perfil.new("user://capture_paginas_perfil.cfg")
	for id: StringName in [&"land_crab", &"reef_shark", &"morena", &"hutia", &"pelican"]:
		album.keep_seen(id)
	album.keep_killed([&"land_crab", &"morena"] as Array[StringName])
	page.album = album
	page.show_state(book, 3, -1.0, page.locale, {1: &"sandbar", 2: Journey.offers(2, book.run_seed)[0], 3: Journey.offers(3, book.run_seed)[0]})
	await _frames(6)
	await _shot("libreta")
	page.scroll.scroll_vertical = 100000
	await _frames(4)
	await _shot("libreta_end")
	page.scroll.scroll_vertical = 0
	page.show_state(book, 3, 0.4, page.locale, {1: &"sandbar", 2: Journey.offers(2, book.run_seed)[0], 3: Journey.offers(3, book.run_seed)[0]})
	await _frames(6)
	await _shot("libreta_sea")


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _shot(shot: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.resize(BASE.x * 2, BASE.y * 2, Image.INTERPOLATE_NEAREST)
	print("capture_paginas: %s %s" % [shot, error_string(image.save_png(out_dir.path_join(shot + ".png")))])
