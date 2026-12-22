extends GutTest
## art-pass "Credits screen" and the ui-shell "Title screen" delta ("Credits offered offline"):
## offline, with no session, the title offers "Créditos" before "Salir"; its description names the
## art, the fonts and their licences; it opens a screen that lists every entry of credits.tres, the
## CC BY packs first with "CC BY 4.0", the licence's address and the source page, then the CC0 and
## OFL lines, scrolling when taller than the screen; "Volver" and Esc return to
## the title. Solo first-class: no network peer exists at any point (design.md D10, P8, K20).

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CREDITS_SCENE: PackedScene = preload("res://scenes/shell/credits_screen.tscn")
var settings_path: String = UserTmp.path("test_credits_screen_settings.cfg")
const SCREEN_RECT: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const CREDITS_INDEX: int = 6
const CC_BY: String = "CC BY 4.0"
const CC_BY_URL: String = "https://creativecommons.org/licenses/by/4.0/"
const SMALL_FONT: String = "res://assets/fonts/NoventaChica.ttf"
## Containers sort and labels wrap over the next frames.
const LAYOUT_FRAMES: int = 3


func before_each() -> void:
	NetManager.start_solo()


func after_each() -> void:
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _shell() -> GameShell:
	# An install that was already asked its name, so the title's buttons take the focus (run-menu D7).
	var config := ConfigFile.new()
	config.set_value("player", "name_asked", true)
	config.save(settings_path)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	return shell


# No port, no peer, no run: what a solo player has on the title.
func _assert_offline(shell: GameShell, when: String) -> void:
	assert_true(shell.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "the offline peer %s" % when)
	assert_false(NetManager.is_online(), "no network peer %s" % when)
	assert_null(shell.session, "no session %s" % when)


func _open_credits(shell: GameShell) -> CreditsScreen:
	(shell.screen as TitleScreen).buttons()[CREDITS_INDEX].pressed.emit()
	return shell.screen as CreditsScreen


## The shipped credits with their entries twice, which no view shows whole.
func _long_credits() -> ArtCredits:
	var long := ArtCredits.new()
	long.entries.assign(_credits().entries + _credits().entries)
	return long


func _cancel_event() -> InputEventAction:
	var event := InputEventAction.new()
	event.action = &"ui_cancel"
	event.pressed = true
	return event


func _down_event() -> InputEventAction:
	var event := InputEventAction.new()
	event.action = &"ui_down"
	event.pressed = true
	return event


func _credits() -> ArtCredits:
	return load(ArtCredits.STANDARD_PATH) as ArtCredits


# The page as the screen's plain-text line shows it, without its scheme.
func _bare(url: String) -> String:
	return url.trim_prefix("https://").trim_prefix("http://")


func _index_of(texts: Array[String], part: String) -> int:
	for i: int in texts.size():
		if texts[i].contains(part):
			return i
	return -1


func test_the_title_offers_credits_before_quit_inside_the_screen() -> void:
	var shell := _shell()
	await wait_frames(LAYOUT_FRAMES)
	var buttons := (shell.screen as TitleScreen).buttons()
	assert_eq(buttons.size(), 8)
	assert_eq(buttons[CREDITS_INDEX - 1].text, "Controles")
	assert_eq(buttons[CREDITS_INDEX].text, "Créditos")
	assert_eq(buttons[CREDITS_INDEX + 1].text, "Salir")
	for button: Button in buttons:
		assert_true(SCREEN_RECT.encloses(button.get_global_rect()), "%s inside 640×360: %s" % [button.text, button.get_global_rect()])
	_assert_offline(shell, "on the title")


func test_focusing_credits_names_the_art_the_fonts_and_their_licences() -> void:
	var shell := _shell()
	var title := shell.screen as TitleScreen
	title.buttons()[CREDITS_INDEX].grab_focus()
	assert_string_contains(title.description.text, "arte")
	assert_string_contains(title.description.text, "fuentes")
	assert_string_contains(title.description.text, "licencias")
	_assert_offline(shell, "while Créditos has focus")


func test_pressing_credits_opens_the_credits_screen() -> void:
	var shell := _shell()
	var screen := _open_credits(shell)
	assert_eq(shell.flow, GameShell.Flow.CREDITS)
	assert_not_null(screen, "the credits screen")
	assert_eq(get_viewport().gui_get_focus_owner(), screen.back_button, "Volver has focus")
	_assert_offline(shell, "on the credits screen")


func test_the_cc_by_packs_come_first_with_the_licence_address_and_source() -> void:
	var shell := _shell()
	var texts := _open_credits(shell).entry_texts()
	var credits: ArtCredits = _credits()
	assert_eq(texts.size(), credits.entries.size(), "one line per credits entry")
	var attribution: Array[ArtCredit] = []
	for entry: ArtCredit in credits.entries:
		if entry.attribution_required:
			attribution.append(entry)
	assert_eq(attribution.size(), 2, "DawnLike and Tiny, Tiny Heroes - Animals")
	for i: int in attribution.size():
		var entry := attribution[i]
		assert_string_contains(texts[i], entry.line_es)
		assert_string_contains(texts[i], CC_BY)
		assert_string_contains(texts[i], _bare(entry.source))
	var first_ones := "\n".join(PackedStringArray(texts.slice(0, attribution.size())))
	for part: String in ["DawnLike", "DragonDePlatino", "paleta de DawnBringer", "Tiny, Tiny Heroes - Animals", "Kacper Woźniak"]:
		assert_string_contains(first_ones, part)
	_assert_offline(shell, "while the credits show")


func test_then_the_cc0_and_ofl_lines_from_the_credits_data() -> void:
	var shell := _shell()
	var texts := _open_credits(shell).entry_texts()
	var last_courtesy: int = -1
	var first_font: int = texts.size()
	var cc_by: int = _credits().entries.filter(func(entry: ArtCredit) -> bool: return entry.attribution_required).size()
	for entry: ArtCredit in _credits().entries:
		var at := _index_of(texts, entry.line_es)
		assert_gt(at, -1, "%s is listed" % entry.pack)
		if entry.attribution_required:
			continue
		assert_gte(at, cc_by, "%s after the CC BY packs" % entry.pack)
		assert_false(texts[at].contains(CC_BY_URL), "%s carries no CC BY address" % entry.pack)
		if entry.licence.begins_with("SIL OFL"):
			first_font = mini(first_font, at)
		elif entry.licence == "MIT":
			assert_eq(at, texts.size() - 1, "the engine last")
		else:
			last_courtesy = maxi(last_courtesy, at)
	assert_lt(last_courtesy, first_font, "the CC0 packs before the OFL fonts")
	assert_string_contains(texts[_index_of(texts, "MetroCity")], "(CC0)")
	assert_string_contains(texts[_index_of(texts, "Press Start 2P")], "SIL OFL 1.1")


func test_a_modified_pack_is_marked() -> void:
	var shell := _shell()
	var texts := _open_credits(shell).entry_texts()
	for entry: ArtCredit in _credits().entries:
		var text := texts[_index_of(texts, entry.line_es)]
		assert_eq(text.contains("modificado"), entry.modified, entry.pack)


func test_the_list_is_in_the_small_font_inside_the_screen_and_scrolls() -> void:
	var shell := _shell()
	var screen := _open_credits(shell)
	screen.show_credits(_long_credits())
	await wait_frames(LAYOUT_FRAMES)
	assert_eq(screen.scroll.horizontal_scroll_mode, ScrollContainer.SCROLL_MODE_DISABLED, "lines wrap, never scroll sideways")
	assert_gt(screen.list_height(), screen.scroll.size.y, "taller than its view")
	assert_true(SCREEN_RECT.encloses(screen.scroll.get_global_rect()), "the view inside 640×360")
	assert_true(SCREEN_RECT.encloses(screen.back_button.get_global_rect()), "Volver inside 640×360")
	for label: Label in screen.entry_labels():
		# menu-clarity design D1 (owner Q16): the credits are body text in the small font.
		assert_eq(label.get_theme_font(&"font").resource_path, SMALL_FONT, "%s: the small font" % label.text)
		assert_eq(label.get_theme_font_size(&"font_size"), 8, label.text)
		assert_lte(label.get_global_rect().end.x, SCREEN_RECT.end.x, "%s fits across" % label.text)
	screen._unhandled_input(_down_event())
	await wait_frames(1)
	assert_gt(screen.scroll.scroll_vertical, 0, "the down key scrolls the list")
	screen.scroll.scroll_vertical = 100000
	await wait_frames(1)
	var end: float = screen.list_height() - screen.scroll.size.y
	assert_almost_eq(float(screen.scroll.scroll_vertical), end, 1.0, "scrolls to the end")
	_assert_offline(shell, "while scrolling")


func test_volver_returns_to_the_title() -> void:
	var shell := _shell()
	var screen := _open_credits(shell)
	screen.back_button.pressed.emit()
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_true(shell.screen is TitleScreen)
	_assert_offline(shell, "back on the title")


func test_esc_returns_to_the_title() -> void:
	var shell := _shell()
	var screen := _open_credits(shell)
	screen._unhandled_input(_cancel_event())
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	assert_true(shell.screen is TitleScreen)
	_assert_offline(shell, "after Esc")


func test_a_solo_player_reads_the_credits_then_plays() -> void:
	var shell := _shell()
	_open_credits(shell)
	shell.screen._unhandled_input(_cancel_event())
	assert_eq(shell.flow, GameShell.Flow.TITLE)
	(shell.screen as TitleScreen).solo_requested.emit()
	assert_eq(shell.flow, GameShell.Flow.RUN)
	assert_true(shell.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "solo opens no port")
	assert_eq(shell.session.peer_ids(), [1] as Array[int])



# art-pass "Credits screen", scenarios "The address once" and "More below" (menu-clarity design D9).
func test_the_licence_address_shows_once_under_its_heading() -> void:
	var shell := _shell()
	var screen := _open_credits(shell)
	var all := "\n".join(PackedStringArray(screen.list_texts()))
	assert_eq(all.count(CC_BY_URL), 1, "the address appears exactly once")
	assert_eq(screen.list_texts()[1], "Con licencia CC BY 4.0\n" + CC_BY_URL, "under the CC BY heading, the first after the game's own lines")
	assert_false(all.contains("Licencia: "), "no address per entry")


func test_a_cue_shows_while_more_lies_below() -> void:
	var shell := _shell()
	var screen := _open_credits(shell)
	screen.show_credits(_long_credits())
	await wait_frames(LAYOUT_FRAMES)
	assert_eq(screen.more.text, "▼ Más abajo")
	assert_true(screen.more.visible, "at the top of a longer list")
	assert_eq(screen.more.get_theme_font(&"font").resource_path, SMALL_FONT)
	assert_eq(screen.more.get_theme_font_size(&"font_size"), 8)
	assert_true(SCREEN_RECT.encloses(screen.more.get_global_rect()), "inside the screen")
	screen.scroll.scroll_vertical = 100000
	await wait_frames(LAYOUT_FRAMES)
	assert_false(screen.more.visible, "gone at the end")


# letra-propia: the shipped list fits its view once the cue's own row is free, so no cue points at nothing.
func test_no_cue_for_a_list_that_fits_without_it() -> void:
	var shell := _shell()
	var screen := _open_credits(shell)
	await wait_frames(LAYOUT_FRAMES)
	assert_eq(screen.more.visible, screen.list_height() > screen.scroll.size.y + 1.0, "the cue shows only over a list that is cut")
	assert_false(screen.more_below() and not screen.more.visible, "and never misses one")


## las-cuentas-claras: what the game says of itself comes first and the engine's licence last, word for word.
func test_the_games_own_lines_open_the_list_and_the_engines_licence_closes_it() -> void:
	var shell := _shell()
	var texts := _open_credits(shell).list_texts()
	assert_eq(texts[0], _credits().about_es)
	var spaces := RegEx.create_from_string("\\s+")
	assert_eq(spaces.sub(texts[-1], " ", true), spaces.sub(Engine.get_license_text().strip_edges(), " ", true), "word for word")
	assert_string_contains(texts[-1], "Permission is hereby granted, free of charge")
	assert_true(texts.has("Motor del juego"), "the engine's heading")
	_assert_offline(shell, "while the credits show")


func test_in_english_the_games_own_lines_are_english() -> void:
	Habla.set_locale("en")
	var screen := CREDITS_SCENE.instantiate() as CreditsScreen
	add_child_autofree(screen)
	screen.show_credits(_credits())
	assert_eq(screen.list_texts()[0], _credits().about_en)
	Habla.set_locale("es")
