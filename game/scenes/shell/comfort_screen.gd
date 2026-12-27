class_name ComfortScreen
extends Control
## comodidad "Comodidad": the size of the letters, in a run and, on a computer, in the menus, the camera's shake,
## the flashes and what a held key does with one press. Each change is saved and applied at once. It opens over
## Ajustes, on paper from the title and dark inside a run.

signal closed
## Something changed, already saved: the shell hands it to whoever reads it.
signal changed

const SHAKE_LABELS: Array[String] = ["Completo", "Leve", "Nada"]
## On a computer it is read at the size picked, so the choice is seen before it is left.
const SAMPLE: String = "Oye, asere, ¿tú también vas pa'l norte?"

var settings: GameSettings = GameSettings.new()

@onready var size_picker: OptionButton = %TextSize
@onready var sample: Label = %Sample
@onready var shake_picker: OptionButton = %Shake
@onready var reduce_flashes_box: CheckBox = %ReduceFlashes
@onready var hold_box: CheckBox = %HoldToBreakFree
@onready var press_box: CheckBox = %OnePress
@onready var pace_box: CheckBox = %TogglesPace
@onready var vibration_box: CheckBox = %Vibration
@onready var back_button: Button = %Back


func _ready() -> void:
	for label: String in Letra.LABELS:
		size_picker.add_item(label)
	for label: String in SHAKE_LABELS:
		shake_picker.add_item(label)
	sample.text = SAMPLE
	size_picker.item_selected.connect(func(index: int) -> void:
		settings.text_size = index as Letra.Size
		_keep())
	shake_picker.item_selected.connect(func(index: int) -> void:
		settings.screen_shake = index as GameSettings.Shake
		_keep())
	reduce_flashes_box.toggled.connect(func(on: bool) -> void:
		settings.reduce_flashes = on
		_keep())
	hold_box.toggled.connect(func(on: bool) -> void:
		settings.hold_to_break_free = on
		_keep())
	press_box.toggled.connect(func(on: bool) -> void:
		settings.one_press = on
		_keep())
	pace_box.toggled.connect(func(on: bool) -> void:
		settings.toggles_pace = on
		_keep())
	vibration_box.toggled.connect(func(on: bool) -> void:
		settings.vibration = on
		_keep()
		# Felt as it is turned on.
		PadShake.shake(PadShake.SAMPLE, PadShake.SAMPLE_S))
	back_button.pressed.connect(closed.emit)
	# con-los-dedos: under a finger a tap always crouches and the stick says when to run; a phone has no room for the box.
	pace_box.visible = not TouchNames.on


## Shows `source` and saves into it from now on.
func ask(source: GameSettings) -> void:
	settings = source
	size_picker.select(settings.text_size)
	shake_picker.select(settings.screen_shake)
	reduce_flashes_box.set_pressed_no_signal(settings.reduce_flashes)
	hold_box.set_pressed_no_signal(settings.hold_to_break_free)
	press_box.set_pressed_no_signal(settings.one_press)
	pace_box.set_pressed_no_signal(settings.toggles_pace)
	vibration_box.set_pressed_no_signal(settings.vibration)
	Letra.dress(sample)
	size_picker.grab_focus()


func _keep() -> void:
	settings.save()
	changed.emit()
	Letra.dress(sample)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		closed.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
