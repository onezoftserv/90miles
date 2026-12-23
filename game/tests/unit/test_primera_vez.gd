extends GutTest
## primera-vez (first-time player review, 2026-12-12): the clock says the time left is time left
## ("en 14h"), a newer speech bubble keeps clear of an older one it would cover, and a profile's
## first two runs get a "how to play" page after the promise naming the bound keys. Through the
## shell with exactly 1 player, offline; the profile is a scratch file beside the scratch settings.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const BUBBLE_SCENE: PackedScene = preload("res://scenes/ui/speech_bubble.tscn")

var settings_path: String = UserTmp.path("test_primera_vez_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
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
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func test_the_clock_says_in_how_long() -> void:
	var text := HudText.load_default()
	assert_eq(DayStrip.left_text(0.0, text, "es"), "en 14h", "dawn: night in fourteen hours, not two in the afternoon")
	assert_eq(DayStrip.left_text(0.0, text, "en"), "in 14h")


func test_the_how_to_play_line_names_the_keyboard_keys() -> void:
	var line: String = LibretaKeeper.how_to_play_text(HudText.load_default(), "es", InputLabels.Device.KEYBOARD)
	assert_string_starts_with(line, "[W][A][S][D]: caminar.")
	assert_string_contains(line, "[E]: recoger")
	assert_string_contains(line, "[F]: usar")
	assert_string_contains(line, "El agua cansa.")
	assert_false(line.contains("%s"), "every key filled in")
	var lines: int = ceili(float(line.length()) * 6.0 / LibretaCard.TEXT_WIDTH) + 1
	assert_lt(lines, LibretaCard.MAX_LINES, "it fits the card")


func test_solo_first_run_shows_how_to_play_after_the_promise() -> void:
	var shell := _shell()
	var keeper := LibretaKeeper.of(shell.session)
	assert_eq(keeper.card.header_shown(), "Día 1 · Milla 0", "the promise first")
	keeper.card.dismiss()
	assert_true(keeper.card.is_showing())
	assert_eq(keeper.card.header_shown(), "Cómo se juega")
	assert_string_contains(keeper.card.text_shown(), "caminar")
	assert_false(get_tree().paused, "nothing pauses")


# ultima-vuelta: whoever opens the game in the wrong language changes it on these two pages: the one on show and the
# one that waits are in the new one.
func test_solo_the_first_pages_follow_the_language() -> void:
	var shell := _shell()
	var keeper := LibretaKeeper.of(shell.session)
	var promise: Dictionary = keeper.book().promise_entry()
	assert_eq(keeper.card.text_shown(), Libreta.text(promise, "es"))
	shell.settings.language = "en"
	shell.apply_language()
	assert_eq(keeper.card.header_shown(), "Day 1 · Mile 0")
	assert_eq(keeper.card.text_shown(), Libreta.text(promise, "en"))
	keeper.card.dismiss()
	assert_eq(keeper.card.header_shown(), "How to play")
	assert_string_contains(keeper.card.text_shown(), "walk")
	Habla.set_locale("es")


func test_solo_a_third_run_goes_straight_to_play() -> void:
	var perfil := Perfil.load_from(Perfil.path_beside(settings_path))
	perfil.runs = LibretaKeeper.HOW_TO_PLAY_RUNS
	perfil.save()
	var shell := _shell()
	var keeper := LibretaKeeper.of(shell.session)
	keeper.card.dismiss()
	assert_false(keeper.card.is_showing(), "no page after the promise")


func test_a_newer_bubble_keeps_clear_of_an_older_one() -> void:
	var world := Node2D.new()
	add_child_autofree(world)
	var boat := Node2D.new()
	boat.position = Vector2(200.0, 200.0)
	world.add_child(boat)
	var swimmer := Node2D.new()
	swimmer.position = Vector2(206.0, 204.0)
	world.add_child(swimmer)
	var older := BUBBLE_SCENE.instantiate() as SpeechBubble
	older.text = "Ciudadano, se encuentra en zona de vigilancia. No se mueva."
	boat.add_child(older)
	var newer := BUBBLE_SCENE.instantiate() as SpeechBubble
	newer.text = "La lancha. Agáchate y no respires."
	swimmer.add_child(newer)
	await wait_seconds(0.3)
	var older_at: Vector2 = older.global_position
	assert_false(newer.screen_rect().intersects(older.screen_rect()), "the two lines can both be read")
	assert_lt(newer.screen_rect().end.y, older.screen_rect().position.y + 0.01, "the newer goes above")
	assert_eq(older.global_position, older_at, "the older keeps its place over its speaker")


func test_bubbles_apart_do_not_move() -> void:
	var world := Node2D.new()
	add_child_autofree(world)
	var one := Node2D.new()
	one.position = Vector2(60.0, 200.0)
	world.add_child(one)
	var two := Node2D.new()
	two.position = Vector2(400.0, 200.0)
	world.add_child(two)
	var first := BUBBLE_SCENE.instantiate() as SpeechBubble
	first.text = "Hola"
	one.add_child(first)
	var second := BUBBLE_SCENE.instantiate() as SpeechBubble
	second.text = "Hola"
	two.add_child(second)
	await wait_seconds(0.3)
	assert_eq(second.position, SpeechBubble.OFFSET, "nothing to keep clear of")
