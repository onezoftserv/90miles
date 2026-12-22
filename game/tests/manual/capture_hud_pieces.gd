extends Node
## Manual capture of the run's HUD a piece at a time and together, for the HUD changes that follow
## letra-propia, run windowed (it needs a real renderer, so never headless and never in CI):
##   godot --path game res://tests/manual/capture_hud_pieces.tscn -- --out=<dir> [--locale=en] [--large] [--only=<a,b>]
## It hosts a run alone, seats three made-up teammates beside the host and sets each scene up by hand,
## in either language and at either size of letters. It writes, in <dir>:
##   crew       everything at once: six meters, a wound, a squall, the compass, three teammates
##   talk       a speech bubble, a notice, the note over the bench and the prompt
##   card       the item card held open over the strip
##   list       the crafting list with its recipe note
##   wheel      the quick-chat wheel
##   note       the hut's note read
##   page       a page of the libreta, and the hint that one can rest here
##   npc        the first person of the island spoken to (where the island has one)

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SETTINGS_PATH: String = "user://capture_hud_pieces.cfg"
const BASE: Vector2i = Vector2i(640, 360)
const SETTLE_FRAMES: int = 30
const RUN_WAIT_S: float = 15.0
## weather-daynight: 0 s is 06:00 and one in-game hour is 30 s, so 210 s is 13:00.
const NOON_S: float = 210.0
const AT_BENCH: Vector2 = Vector2(0.0, 14.0)
const CREW: Dictionary[int, String] = {5: "Dayana", 6: "Ñico de la Loma1", 7: "Papo"}
const GEAR: Dictionary[StringName, int] = {&"knife": 1, &"coco": 3, &"driftwood": 4, &"rope": 2, &"dry_grass": 1, &"brujula_rota": 1}

var _out_dir: String = ""
var _only: PackedStringArray = []
var _shell: GameShell
var _body: PlayerBody


func _ready() -> void:
	var locale: String = "es"
	var large: bool = false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.trim_prefix("--out=")
		elif arg.begins_with("--only="):
			_only = arg.trim_prefix("--only=").split(",", false)
		elif arg.begins_with("--locale="):
			locale = arg.trim_prefix("--locale=")
		elif arg == "--large":
			large = true
	if _out_dir.is_empty() or DisplayServer.get_name() == "headless":
		push_error("capture_hud_pieces: run windowed and pass --out=<dir>")
		get_tree().quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)
	_write_settings(locale, large)
	_shell = SHELL_SCENE.instantiate() as GameShell
	_shell.settings_path = SETTINGS_PATH
	add_child(_shell)
	await _frames(5)
	if await _begin():
		await _crew()
		await _talk()
		await _card()
		await _list()
		await _wheel()
		await _note()
		await _page()
		await _npc()
	_shell.back_to_title()
	await _frames(2)
	get_tree().quit()


func _write_settings(locale: String, large: bool) -> void:
	var config := ConfigFile.new()
	config.set_value("player", "name", "Yuni")
	config.set_value("display", "fullscreen", false)
	config.set_value("display", "ui_scale", 1)
	config.set_value("display", "pixel_filter", 0)
	config.set_value("text", "language", locale)
	config.set_value("text", "size", Letra.Size.LARGE if large else Letra.Size.NORMAL)
	config.save(SETTINGS_PATH)


# Hosts a run alone and seats the made-up crew by the host.
func _begin() -> bool:
	_shell.port = 0
	_shell.start_host()
	await _frames(10)
	if _shell.session == null or not _shell.session.begin_run():
		push_error("capture_hud_pieces: the run did not start")
		return false
	var deadline: int = Time.get_ticks_msec() + int(RUN_WAIT_S * 1000.0)
	while (_shell.flow != GameShell.Flow.RUN or _shell.hud == null) and Time.get_ticks_msec() < deadline:
		await _frames(1)
	if _shell.hud == null:
		push_error("capture_hud_pieces: no HUD")
		return false
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(NOON_S)
	_body = _shell.session.body(_shell.session.multiplayer.get_unique_id())
	_body.player_input.enabled = false
	for id: StringName in GEAR:
		_body.inventory.add(id, GEAR[id])
	_shell.hud.strip.select(1)
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn))
	return true


func _crew() -> void:
	if not _wanted("crew"):
		return
	var session := _shell.session
	var step: float = -40.0
	for peer_id: int in CREW:
		session._add_player(peer_id)
		session.roster[peer_id] = CREW[peer_id]
		var mate := session.body(peer_id)
		mate.player_input.enabled = false
		mate.global_position = _body.global_position + Vector2(step, 22.0)
		step += 40.0
	session.body(5).meters.health = 62.0
	session.body(5).meters.thirst = 41.0
	session.body(6).meters.health = 88.0
	session._dropped[6] = 60.0
	session.body(7).meters.health = 12.0
	session.body(7).meters.thirst = 8.0
	var meters := _body.meters
	meters.health = 71.0
	meters.thirst = 48.0
	meters.hunger = 23.0
	meters.energy = 90.0
	meters.morale = 55.0
	meters.heat = 63.0
	meters.set_status(DataEnums.Status.BLEEDING, true)
	WeatherManager.sky.weather.start_weather(&"squall")
	WeatherManager.sky.advance(0.01)
	await _frames(SETTLE_FRAMES * 3)
	await _save("crew")
	meters.set_status(DataEnums.Status.BLEEDING, false)
	WeatherManager.sky.weather.start_weather(WeatherCycle.DEFAULT_ID)
	for peer_id: int in CREW:
		session._dropped.erase(peer_id)
		session.body(peer_id).global_position = Vector2(-900.0, -900.0)
	await _frames(SETTLE_FRAMES)


func _talk() -> void:
	if not _wanted("talk"):
		return
	await _to_bench()
	var english: bool = Habla.english()
	_shell.session.say(1)
	_shell.hud.notice.show_line("The gull stole your bread. Shout at it before it gets away with it." if english else "La gaviota te robó el pan. Grítale antes de que se vaya con él.", 20.0, HudNotice.Priority.ALERT)
	NoteLabel.show_in(_shell.session, "Una brújula vieja que no mira al norte. Mira pa'l cayo que no sale en ningún mapa.", "An old compass that does not look north. It looks at the key that is on no map.")
	await _frames(SETTLE_FRAMES)
	await _save("talk")


func _card() -> void:
	if not _wanted("card"):
		return
	_shell.hud.notice.clear()
	var strip := _shell.hud.strip
	strip.select(1)
	strip.card.show_card(strip.card_text(1))
	strip.set_process(false)
	await _frames(4)
	await _save("card")
	strip.set_process(true)
	await _frames(4)


func _list() -> void:
	if not _wanted("list"):
		return
	await _to_bench()
	await _press()
	await _save("list")
	_shell.hud.craft_list.close()
	await _frames(4)


func _wheel() -> void:
	if not _wanted("wheel") or _shell.hud.wheel == null:
		return
	_shell.hud.wheel.open()
	_shell.hud.wheel.set_process(false)
	_shell.hud.wheel.aim(Vector2.RIGHT * 40.0)
	await _frames(4)
	await _save("wheel")
	_shell.hud.wheel.release()
	_shell.hud.wheel.set_process(true)
	await _frames(4)


func _note() -> void:
	if not _wanted("note"):
		return
	for node: Node in _shell.island.find_children("*", "Interactable", true, false) + _shell.session.find_children("*", "Interactable", true, false):
		if node is IslandSign:
			await _place((node as Node2D).global_position + Vector2(0.0, 12.0))
			await _press()
			await _save("note")
			_shell.hud.sign_note.close()
			await _frames(4)
			return


func _page() -> void:
	if not _wanted("page"):
		return
	await _place(IslandLayout.cell_center(_shell.island.built.solo_spawn))
	var english: bool = Habla.english()
	var card := _shell.hud.find_child("LibretaCard", true, false) as LibretaCard
	card.clear()
	card.show_page("Day 2 · Mile 6" if english else "Día 2 · Milla 6", "The coast is behind us and it still smells of coffee. Nobody looks back twice." if english else "La costa se quedó atrás y todavía huele a café. Nadie mira pa'trás dos veces.", 60.0)
	await _frames(SETTLE_FRAMES * 2)
	await _save("page")
	card.clear()


func _npc() -> void:
	if not _wanted("npc"):
		return
	for node: Node in _shell.session.find_children("*", "NpcBody", true, false):
		await _place((node as Node2D).global_position + Vector2(0.0, 14.0))
		await _press()
		await _save("npc")
		return


func _to_bench() -> void:
	var bench := _shell.session.get_node_or_null(^"HutWorkbench") as Workbench
	if bench != null:
		await _place(bench.global_position + AT_BENCH)


# One press of the use button by the host's body.
func _press() -> void:
	_body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_body.intent = MoveIntent.new()
	await _frames(SETTLE_FRAMES)


func _wanted(file: String) -> bool:
	return _only.is_empty() or _only.has(file)


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame


func _place(at: Vector2) -> void:
	_body.global_position = at
	_body.camera.reset_smoothing()
	await _frames(SETTLE_FRAMES)


func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image.get_size() != BASE:
		image.resize(BASE.x, BASE.y, Image.INTERPOLATE_NEAREST)
	var path := _out_dir.path_join(file + ".png")
	print("capture_hud_pieces: %s (%s)" % [path, error_string(image.save_png(path))])
