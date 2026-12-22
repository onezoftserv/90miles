extends GutTest
## cada-cosa-a-su-volumen: the music, the ambience and the effects each at their own volume under the
## game's, kept with the settings, heard at once and never undone by a death moment. 1 player, offline.

const SOUND: PackedScene = preload("res://scenes/shell/sound_screen.tscn")
const SETTINGS: PackedScene = preload("res://scenes/shell/settings_screen.tscn")

var settings_path: String = UserTmp.path("test_cada_cosa_settings.cfg")


func after_each() -> void:
	AudioBuses.duck_all(0.0)
	for bus_name: StringName in AudioBuses.PLAYED:
		AudioBuses.set_share(bus_name, 1.0)
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


func _db(bus_name: StringName) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus_name))


func _muted(bus_name: StringName) -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(bus_name))


func test_each_bus_has_a_level_of_its_own_under_a_death_moment() -> void:
	AudioBuses.set_share(AudioBuses.MUSIC, 0.5)
	assert_almost_eq(_db(AudioBuses.MUSIC), linear_to_db(0.5), 0.01)
	assert_eq(_db(AudioBuses.SFX), 0.0, "the others stay")
	assert_eq(_db(AudioBuses.AMBIENCE), 0.0)
	MixDuck.apply(-12.0)
	assert_almost_eq(_db(AudioBuses.MUSIC), linear_to_db(0.5) - 12.0, 0.01)
	assert_almost_eq(_db(AudioBuses.SFX), -12.0, 0.01)
	MixDuck.apply(0.0)
	assert_almost_eq(_db(AudioBuses.MUSIC), linear_to_db(0.5), 0.01, "back at the player's own")
	AudioBuses.set_share(AudioBuses.AMBIENCE, 0.0)
	assert_true(_muted(AudioBuses.AMBIENCE))
	assert_false(_muted(AudioBuses.SFX))
	AudioBuses.set_share(AudioBuses.AMBIENCE, 0.3)
	assert_false(_muted(AudioBuses.AMBIENCE))


func test_the_music_ducks_under_loud_effects_as_the_beds_do() -> void:
	AudioBuses.ensure()
	for bus_name: StringName in [AudioBuses.AMBIENCE, AudioBuses.MUSIC]:
		assert_eq(AudioBuses.duck(bus_name).sidechain, AudioBuses.SFX)
	assert_null(AudioBuses.duck(AudioBuses.SFX))


func test_the_window_steps_saves_and_tells_the_shell() -> void:
	var screen := SOUND.instantiate() as SoundScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	watch_signals(screen)
	assert_eq(screen.values[&"volume"].text, "80 %")
	assert_eq(screen.values[&"music"].text, "100 %", "the mix as it is on a fresh install")
	assert_true(screen.ups[&"music"].disabled)
	for _i: int in 3:
		screen.downs[&"music"].pressed.emit()
	screen.downs[&"volume"].pressed.emit()
	assert_signal_emit_count(screen, "changed", 4)
	assert_eq(screen.values[&"music"].text, "70 %")
	var kept := GameSettings.load_from(settings_path)
	assert_eq([kept.volume, kept.music, kept.ambience, kept.effects, kept.voices], [7, 7, 10, 10, 10])
	var config := ConfigFile.new()
	config.set_value("audio", "music", 11)
	config.set_value("audio", "effects", "mucho")
	config.save(settings_path)
	var broken := GameSettings.load_from(settings_path)
	assert_eq([broken.music, broken.effects], [10, 10])


func test_a_button_that_reaches_its_end_hands_the_focus_on() -> void:
	var screen := SOUND.instantiate() as SoundScreen
	add_child_autofree(screen)
	screen.ask(GameSettings.new(settings_path))
	screen.downs[&"effects"].grab_focus()
	for _i: int in GameSettings.MAX_VOLUME:
		screen.step(&"effects", -1)
	assert_eq(screen.values[&"effects"].text, "0 %")
	assert_true(screen.downs[&"effects"].disabled)
	assert_true(screen.ups[&"effects"].has_focus(), "a gamepad is never left on a button that is off")


func test_it_opens_over_ajustes_which_shows_the_new_volume() -> void:
	var screen := SETTINGS.instantiate() as SettingsScreen
	add_child_autofree(screen)
	screen.bind(GameSettings.new(settings_path))
	watch_signals(screen)
	screen.sound_button.pressed.emit()
	assert_not_null(screen.sound_screen)
	screen.sound_screen.step(&"volume", -1)
	screen.sound_screen.step(&"ambience", -1)
	assert_signal_emit_count(screen, "volume_changed", 2)
	screen.sound_screen.back_button.pressed.emit()
	assert_null(screen.sound_screen)
	assert_eq(screen.volume_value.text, "70 %")
	assert_true(screen.sound_button.has_focus())
