extends GutTest
## oficio-cierto through the shell with exactly 1 player, offline (no hosting, no port, no second
## peer): "Jugar a solas" asks the oficio first, the pick starts the run as that background with its kit
## in the bag, "Volver" leaves the title as it was, and each background starts a run with its own kit
## and nothing else. The bare-player rules are in test_oficio_cierto.gd, host and client in
## test_oficio_cierto_net.gd.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 7
## Background -> its kit (the data's, as test_oficio_cierto.gd pins it).
const KITS: Dictionary[StringName, Dictionary] = {
	&"pescador": {&"fishing_line": 1},
	&"mecanico": {&"pliers": 1, &"nails": 4},
	&"medico": {&"aloe": 2, &"cloth": 2},
	&"maestro": {&"charts": 1},
	&"musico": {&"maracas": 1},
	&"ex_militar": {&"machete": 1, &"military_belt": 1},
}

var settings_path: String = UserTmp.path("test_oficio_cierto_solo_settings.cfg")


func before_each() -> void:
	_forget()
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


# The title of an install that saved `background` and was already asked its name.
func _title_shell(background: StringName = GameSettings.DEFAULT_BACKGROUND) -> GameShell:
	var saved := GameSettings.new(settings_path)
	saved.name_asked = true
	saved.background_id = background
	saved.save()
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	return shell


func _title(shell: GameShell) -> TitleScreen:
	return shell.screen as TitleScreen


# The window's button for the background whose Spanish name is `name_es`.
func _button(screen: OficioScreen, name_es: String) -> Button:
	for button: Button in screen.buttons():
		if button.text.begins_with(name_es):
			return button
	return null


# Each item of the bag, by id and count.
func _bag(body: PlayerBody) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for slot: InventorySlot in body.inventory.slots:
		if not slot.is_empty():
			found[slot.item_id] = found.get(slot.item_id, 0) + slot.count
	return found


func test_jugar_solo_asks_the_oficio_first() -> void:
	var shell := _title_shell()
	var title := _title(shell)
	title.buttons()[0].pressed.emit()
	var screen := title.oficio_screen
	assert_not_null(screen, "the oficio window opens over the title")
	assert_eq(screen.heading.text, "¿Qué oficio llevas?")
	assert_eq(shell.flow, GameShell.Flow.TITLE, "no run yet")
	assert_true(_button(screen, "Pescador").has_focus(), "the saved oficio has the focus")
	_button(screen, "Mecánico").grab_focus()
	assert_eq(screen.kit.text, "Lleva: Alicate, Clavos ×4", "the window says what he carries")
	_button(screen, "Mecánico").pressed.emit()
	await wait_process_frames(2)
	assert_eq(shell.flow, GameShell.Flow.RUN, "the pick starts the run")
	var body := shell.session.body(1)
	assert_eq(body.background_id, &"mecanico")
	assert_eq(body.inventory.count_id(&"pliers"), 1, "with his kit")
	assert_eq(body.inventory.count_id(&"nails"), 4)
	assert_eq(GameSettings.load_from(settings_path).background_id, &"mecanico", "and the install keeps it")


func test_volver_leaves_the_title_as_it_was() -> void:
	var shell := _title_shell(&"medico")
	var title := _title(shell)
	title.buttons()[0].pressed.emit()
	assert_not_null(title.oficio_screen)
	title.oficio_screen.back_button.pressed.emit()
	await wait_process_frames(2)
	assert_null(title.oficio_screen, "the window is gone")
	assert_eq(shell.flow, GameShell.Flow.TITLE, "and no run started")
	assert_eq(get_viewport().gui_get_focus_owner(), title.buttons()[0], "Jugar a solas has the focus back")
	assert_eq(GameSettings.load_from(settings_path).background_id, &"medico", "the saved oficio is unchanged")


func test_each_background_starts_with_its_kit_and_nothing_else() -> void:
	for id: StringName in KITS:
		var shell := _title_shell(id)
		_title(shell).solo_requested.emit()
		await wait_process_frames(2)
		var body := shell.session.body(1)
		assert_eq(body.background_id, id)
		assert_eq(_bag(body), KITS[id] as Dictionary[StringName, int], "%s starts with his kit alone" % id)
		shell.back_to_title()
		shell.queue_free()
		await wait_process_frames(2)
		NetManager.start_solo()


func test_the_kit_is_handed_once_a_run() -> void:
	var shell := _title_shell(&"ex_militar")
	_title(shell).solo_requested.emit()
	await wait_process_frames(2)
	var body := shell.session.body(1)
	assert_eq(body.inventory.count_id(&"machete"), 1)
	Oficio.of(body).choose(&"ex_militar")
	Oficio.of(body).choose(&"pescador")
	assert_eq(body.inventory.count_id(&"machete"), 1, "a second choice hands nothing")
	assert_eq(body.inventory.count_id(&"fishing_line"), 0)
	assert_eq(body.background_id, &"ex_militar")


func test_the_ex_militar_swings_quieter_in_a_run() -> void:
	var radii: Dictionary[StringName, float] = {}
	for id: StringName in [&"pescador", &"ex_militar"]:
		var shell := _title_shell(id)
		_title(shell).solo_requested.emit()
		await wait_process_frames(2)
		shell.island.with_creatures = false
		var events := shell.session.get_node(^"WorldEvents") as WorldEvents
		var before: int = events.noise_count
		assert_eq(shell.session.attack_for(1), Pelea.Outcome.MISSED, "%s swings at the air" % id)
		assert_eq(events.noise_count, before + 1, "and it makes a noise")
		radii[id] = events.last_noise.radius_tiles
		shell.back_to_title()
		shell.queue_free()
		await wait_process_frames(2)
		NetManager.start_solo()
	assert_gt(radii[&"pescador"], 0.0)
	assert_almost_eq(radii[&"ex_militar"], radii[&"pescador"] * 0.5, 0.001, "the Ex-militar's carries half as far")
