class_name SoundScreen
extends Control
## cada-cosa-a-su-volumen "Sonido": the whole game's volume and, under it, the music's, the ambience's, the
## effects' and (la-habladera) the voices', each 0 to 100 % in steps of 10. Each step is saved and heard at once. Under them,
## whether the run's HUD writes what is heard (sonidos-por-escrito). It opens over Ajustes, on paper
## from the title and dark inside a run.

signal closed
## A volume or "Escribir en pantalla lo que suena" changed, already saved: the shell applies it.
signal changed

## los-menus-contestan: `part`'s volume moved (as heard: `changed` has gone out already).
signal stepped(part: StringName)

## The rows, by GameSettings' names.
const ROWS: Dictionary[StringName, String] = {
	&"volume": "General", &"music": "Música", &"ambience": "Ambiente", &"effects": "Efectos",
	&"voices": "Voces",
}
const STEP_WIDTH: float = 20.0
const VALUE_WIDTH: float = 32.0

var settings: GameSettings = GameSettings.new()
var values: Dictionary[StringName, Label] = {}
var downs: Dictionary[StringName, Button] = {}
var ups: Dictionary[StringName, Button] = {}
## a-la-entrada: each volume as cells, between its two buttons.
var bars: Dictionary[StringName, LevelBar] = {}

@onready var list: VBoxContainer = %List
@onready var written_box: CheckBox = %Written
@onready var back_button: Button = %Back


func _ready() -> void:
	for part: StringName in ROWS:
		_add_row(part)
	written_box.toggled.connect(func(on: bool) -> void:
		settings.written_sounds = on
		settings.written_chosen = true
		WrittenSounds.unasked = false
		settings.save()
		changed.emit())
	back_button.pressed.connect(closed.emit)


# con-el-telefono-callao: this is where somebody tries the phone's own volume keys, and the box says what is so.
func _process(_delta: float) -> void:
	if not settings.written_chosen:
		written_box.set_pressed_no_signal(settings.written_sounds or WrittenSounds.unasked)


## Shows `source` and saves into it from now on.
func ask(source: GameSettings) -> void:
	settings = source
	written_box.set_pressed_no_signal(settings.written_sounds or WrittenSounds.unasked)
	_show()
	var first: Button = downs[&"volume"]
	(first if not first.disabled else ups[&"volume"]).grab_focus()


## `part`'s volume `direction` steps of 10 %, down (below 0) or up.
func step(part: StringName, direction: int) -> void:
	var before: int = settings.get(part)
	settings.set(part, before + direction)
	if settings.get(part) == before:
		return
	settings.save()
	changed.emit()
	stepped.emit(part)
	_show()


func _add_row(part: StringName) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 6)
	var label := Label.new()
	label.text = ROWS[part]
	label.theme_type_variation = &"PanelLabel"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	downs[part] = _add_step(row, "-", part, -1)
	bars[part] = LevelBar.new()
	bars[part].picked.connect(func(level: int) -> void: step(part, level - int(settings.get(part))))
	row.add_child(bars[part])
	ups[part] = _add_step(row, "+", part, 1)
	var value := Label.new()
	value.custom_minimum_size.x = VALUE_WIDTH
	value.theme_type_variation = &"PanelLabel"
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	values[part] = value
	list.add_child(row)
	# lo-que-quedaba-suelto: left and right stay in the row. On its own the engine takes the wide box under them for the nearest.
	downs[part].focus_neighbor_right = downs[part].get_path_to(ups[part])
	ups[part].focus_neighbor_left = ups[part].get_path_to(downs[part])


func _add_step(row: HBoxContainer, sign_text: String, part: StringName, direction: int) -> Button:
	var button := Button.new()
	button.text = sign_text
	button.custom_minimum_size.x = STEP_WIDTH
	button.pressed.connect(step.bind(part, direction))
	row.add_child(button)
	return button


# A button at its end is off, and the focus it had goes to the other one of its row.
func _show() -> void:
	for part: StringName in ROWS:
		var level: int = settings.get(part)
		values[part].text = "%d %%" % (level * 100 / GameSettings.MAX_VOLUME)
		bars[part].level = level
		_turn(downs[part], ups[part], level > 0)
		_turn(ups[part], downs[part], level < GameSettings.MAX_VOLUME)


func _turn(button: Button, other: Button, on: bool) -> void:
	var had_focus: bool = button.has_focus()
	button.disabled = not on
	if not on and had_focus:
		other.disabled = false
		other.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		closed.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
