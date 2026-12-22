extends GutTest
## el-mando-tiembla: the gamepad in hand shakes with what happens to its player, and only that one. 1
## player, offline.

const COMFORT: PackedScene = preload("res://scenes/shell/comfort_screen.tscn")
const PAD: int = 3

var settings_path: String = UserTmp.path("test_el_mando_tiembla.cfg")
var _now_s: float = 100.0


func before_each() -> void:
	AudioManager.reset_guard()
	AudioManager.clock = func() -> float: return _now_s
	add_child_autofree(PadShake.new())
	_press(true)


func after_each() -> void:
	PadShake.on = true
	Input.stop_joy_vibration(PAD)
	InputLabels.forget()
	AudioManager.reset_guard()
	AudioManager.clock = func() -> float: return Time.get_ticks_msec() / 1000.0
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))


# The last thing in the player's hands: gamepad PAD, or a key.
func _press(on_pad: bool) -> void:
	var event: InputEvent = InputEventJoypadButton.new() if on_pad else InputEventKey.new()
	event.set(&"pressed", true)
	event.device = PAD if on_pad else 0
	InputLabels.note(event)


func _felt() -> Vector2:
	return Input.get_joy_vibration_strength(PAD)


func test_a_hit_shakes_the_gamepad_in_hand_and_a_step_does_not() -> void:
	AudioManager.play_sfx(&"footstep")
	assert_eq(_felt(), Vector2.ZERO)
	AudioManager.play_sfx(&"hurt_hit")
	var hit: Vector2 = _felt()
	assert_gt(hit.y, 0.0)
	assert_almost_eq(Input.get_joy_vibration_duration(PAD), AudioManager.bank.entry(&"hurt_hit").rumble_s, 0.001)
	AudioManager.play_sfx(&"hurt_big")
	assert_gt(_felt().y, hit.y, "a bigger blow is felt more")
	assert_eq(Input.get_joy_vibration_strength(PAD + 1), Vector2.ZERO, "no other gamepad")


func test_a_blow_far_off_is_felt_less() -> void:
	AudioManager.play_sfx_at(&"deck_break", -12.0, 0.4)
	var bank_rumble: Vector2 = AudioManager.bank.entry(&"deck_break").rumble
	assert_almost_eq(_felt().y, bank_rumble.y * db_to_linear(-12.0), 0.01)


func test_nothing_shakes_with_keys_in_hand_or_with_it_off() -> void:
	_press(false)
	AudioManager.play_sfx(&"hurt_big")
	assert_eq(_felt(), Vector2.ZERO)
	_press(true)
	PadShake.on = false
	_now_s += 5.0
	AudioManager.play_sfx(&"hurt_big")
	assert_eq(_felt(), Vector2.ZERO)


func test_every_shake_is_short_and_within_the_motors() -> void:
	var shaking: int = 0
	for sound: SoundData in AudioManager.bank.entries:
		if sound.rumble == Vector2.ZERO:
			assert_eq(sound.rumble_s, 0.0, String(sound.id))
			continue
		shaking += 1
		assert_false(sound.loop, "%s would never stop" % sound.id)
		assert_between(sound.rumble_s, 0.05, 0.5, String(sound.id))
		assert_between(maxf(sound.rumble.x, sound.rumble.y), 0.05, 1.0, String(sound.id))
	assert_gt(shaking, 4)


func test_the_box_is_on_at_first_is_kept_and_shakes_as_it_is_turned_on() -> void:
	var screen := COMFORT.instantiate() as ComfortScreen
	add_child_autofree(screen)
	screen.changed.connect(func() -> void: PadShake.on = screen.settings.vibration)
	screen.ask(GameSettings.new(settings_path))
	assert_true(screen.vibration_box.button_pressed)
	screen.vibration_box.button_pressed = false
	assert_false(GameSettings.load_from(settings_path).vibration)
	assert_eq(_felt(), Vector2.ZERO)
	screen.vibration_box.button_pressed = true
	assert_true(GameSettings.load_from(settings_path).vibration)
	assert_eq(_felt(), PadShake.SAMPLE)
