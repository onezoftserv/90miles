extends GutTest
## ui-shell "Title screen": the menu, the description of the focused option and the version.
## art-pass adds "Créditos" before "Salir" (design.md P8); run-menu adds "Controles" between
## "Ajustes" and "Créditos" (design D6).

const TITLE_SCENE: PackedScene = preload("res://scenes/shell/title_screen.tscn")
const LABELS: Array[String] = ["Jugar a solas", "Hospedar partida", "Unirse", "Recuerdos", "Ajustes", "Controles", "Créditos", "Salir"]


func _title() -> TitleScreen:
	var title := TITLE_SCENE.instantiate() as TitleScreen
	add_child_autofree(title)
	return title


func test_the_menu_in_order() -> void:
	var labels: Array[String] = []
	for button: Button in _title().buttons():
		labels.append(button.text)
	assert_eq(labels, LABELS)


func test_the_first_button_has_focus_on_arrival() -> void:
	var title := _title()
	assert_eq(get_viewport().gui_get_focus_owner(), title.buttons()[0])


func test_focus_describes_the_option() -> void:
	var title := _title()
	title.buttons()[1].grab_focus()
	assert_string_contains(title.description.text, "7777")
	assert_string_contains(title.description.text, "IP")
	for button: Button in title.buttons():
		button.grab_focus()
		assert_false(title.description.text.is_empty(), button.text)


func test_each_button_asks_the_shell_for_its_screen() -> void:
	var title := _title()
	watch_signals(title)
	# Re-pinned 2026-12-12 (oficio-cierto): "Jugar a solas" asks the oficio first (test_oficio_cierto_solo.gd).
	var expected: Array[String] = ["", "host_requested", "join_requested", "recuerdos_requested", "settings_requested", "controls_requested", "credits_requested", "quit_requested"]
	for i: int in expected.size():
		title.buttons()[i].pressed.emit()
		if i == 0:
			assert_not_null(title.oficio_screen, "Jugar a solas opens the oficio window")
			assert_signal_not_emitted(title, "solo_requested", "and asks for no run yet")
			title.oficio_screen.close()
			continue
		assert_signal_emitted(title, expected[i])


func test_logo_flavour_and_version() -> void:
	var title := _title()
	# Re-pinned 2026-12-22 (a-la-entrada): the name is a picture, whole and at the screen's own pixels.
	assert_eq(title.logo.texture.resource_path, "res://assets/art/ui/title_logo.png")
	assert_eq(title.logo.size, title.logo.texture.get_size())
	assert_almost_eq(title.logo.get_global_rect().get_center().x, 320.0, 1.0)
	assert_eq(title.flavour.text, "De Cuba a la Florida: 90 millas de mar.")
	assert_eq(title.version.text, "v%s" % ProjectSettings.get_setting("application/config/version", ""))
	assert_false(String(ProjectSettings.get_setting("application/config/version", "")).is_empty())


# el-paquete: the longest number a build shows (one that is not on main) fits its corner.
func test_a_builds_number_fits() -> void:
	var title := _title()
	var room: float = title.version.size.x
	title.version.text = "v0.1.12345-1a2b3c4"
	assert_lte(title.version.get_minimum_size().x, room)


func test_the_sea_moves() -> void:
	var title := _title()
	assert_not_null(title.sea)
	assert_true(title.sea.material is ShaderMaterial, "an animated sea shader")


func test_focus_on_controles_describes_the_card() -> void:
	var title := _title()
	title.buttons()[5].grab_focus()
	assert_eq(title.buttons()[5].text, "Controles")
	assert_string_contains(title.description.text, "teclas")


func test_focus_can_be_put_back_on_a_button() -> void:
	var title := _title()
	title.focus_button(&"Controls")
	assert_eq(get_viewport().gui_get_focus_owner(), title.buttons()[5])
	assert_string_contains(title.description.text, "mando")
