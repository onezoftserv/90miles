class_name PadKeyboard
extends Control
## letras-con-el-mando: the letters a gamepad writes with. A (the menus' accept) on a text field opens
## it over the window that field belongs to: the D-pad walks its keys and goes round its edges, A
## writes one, and X, Y and Start delete, leave a space and are done, as "Listo" is, which is what Enter
## is to the field. B goes back to the field with what is written. A keyboard's keys write in it too.
## It writes only in the field; whoever owns the field checks the text, as when it is typed.

## It is done with and going.
signal closed
## los-menus-contestan: a letter was written or taken back, with whichever button.
signal typed

enum Kind { NAME, ADDRESS }

const SCENE_PATH: String = "res://scenes/shell/pad_keyboard.tscn"
## The keys, a row a string, as many in each. A name's letters are written large at its start and after a
## space, and small after that.
const ROWS: Dictionary[int, Array] = {
	Kind.NAME: ["1234567890", "qwertyuiop", "asdfghjklñ", "zxcvbnm-'.", "áéíóúü&!?ç"],
	Kind.ADDRESS: ["1234567890", "qwertyuiop", "asdfghjkl-", "zxcvbnm.:_"],
}
const KEY_SIZE: Vector2 = Vector2(28.0, 18.0)
const CARET: String = "_"
const NAME_HINT: String = "[%s] Borrar  [%s] Espacio  [%s] Listo"
const ADDRESS_HINT: String = "[%s] Borrar  [%s] Listo"
const DELETE_BUTTON: JoyButton = JOY_BUTTON_X
const SPACE_BUTTON: JoyButton = JOY_BUTTON_Y
const DONE_BUTTON: JoyButton = JOY_BUTTON_START
## The D-pad and the delete button go on by themselves while held: after REPEAT_AFTER_S, every REPEAT_S.
const WALKS: Dictionary[JoyButton, Side] = {
	JOY_BUTTON_DPAD_LEFT: SIDE_LEFT, JOY_BUTTON_DPAD_RIGHT: SIDE_RIGHT,
	JOY_BUTTON_DPAD_UP: SIDE_TOP, JOY_BUTTON_DPAD_DOWN: SIDE_BOTTOM,
}
## The menus' actions that leave a field being written in, and to which side.
const LEAVES: Dictionary[StringName, Side] = {&"ui_down": SIDE_BOTTOM, &"ui_up": SIDE_TOP}
const REPEAT_AFTER_S: float = 0.4
const REPEAT_S: float = 0.09

var kind: Kind = Kind.NAME
var field: LineEdit = null
## The next letter is written large.
var large: bool = false
var _keys: Array[Button] = []
var _held: JoyButton = JOY_BUTTON_INVALID
var _held_s: float = 0.0

@onready var heading: Label = %Heading
@onready var written: Label = %Written
@onready var rows: VBoxContainer = %Keys
@onready var shift_button: Button = %Shift
@onready var space_button: Button = %Space
@onready var delete_button: Button = %Delete
@onready var done_button: Button = %Done
@onready var hint: Label = %Hint


## From now on a gamepad's accept on `on` opens the letters under the heading `asks`.
## a-la-entrada: and the caret stands after what is written, not over its first letter.
static func serve(on: LineEdit, kind_of: Kind, asks: String) -> void:
	on.focus_entered.connect(func() -> void:
		on.caret_column = on.text.length()
		# del-campo-se-sale: a LineEdit reached with an arrow key has the focus and is not written in.
		if InputLabels.current == InputLabels.Device.KEYBOARD and _by_arrow():
			on.edit()
			on.deselect())
	on.gui_input.connect(_leave_with_a_key.bind(on))
	on.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventJoypadButton and event.is_action_pressed(&"ui_accept") and on.editable:
			on.accept_event()
			open(on, kind_of, asks))


# del-campo-se-sale: a field that is being written in keeps Down, Up and Esc for itself, and they do nothing
# there. Down and Up go to what is under or over it, and Esc stops the writing and goes on to the window, so
# one press goes back from it.
static func _leave_with_a_key(event: InputEvent, on: LineEdit) -> void:
	if not on.is_editing() or on.has_ime_text():
		return
	if event.is_action_pressed(&"ui_cancel"):
		on.unedit()
		return
	for way: StringName in LEAVES:
		if event.is_action_pressed(way, true):
			var next: Control = on.find_valid_focus_neighbor(LEAVES[way])
			if next != null and next != on:
				on.accept_event()
				next.grab_focus()
			return


# Whether an arrow key (or what does its job) is down now.
static func _by_arrow() -> bool:
	return Input.is_action_pressed(&"ui_up") or Input.is_action_pressed(&"ui_down") \
		or Input.is_action_pressed(&"ui_left") or Input.is_action_pressed(&"ui_right")


static func open(on: LineEdit, kind_of: Kind, asks: String) -> PadKeyboard:
	var letters := (load(SCENE_PATH) as PackedScene).instantiate() as PadKeyboard
	letters.kind = kind_of
	letters.field = on
	(on.owner if on.owner != null else on.get_parent()).add_child(letters)
	letters.heading.text = asks
	return letters


func _ready() -> void:
	for row: String in ROWS[kind]:
		var line := HBoxContainer.new()
		line.add_theme_constant_override(&"separation", 2)
		for letter: String in row:
			line.add_child(_key(letter))
		rows.add_child(line)
	# What is written stands in a field as the one behind does.
	(%Paper as PanelContainer).add_theme_stylebox_override(&"panel", get_theme_stylebox(&"normal", &"LineEdit"))
	shift_button.visible = kind == Kind.NAME
	space_button.visible = kind == Kind.NAME
	shift_button.pressed.connect(func() -> void: _set_large(not large))
	space_button.pressed.connect(write.bind(" "))
	delete_button.pressed.connect(delete)
	done_button.pressed.connect(done)
	_join_edges()
	_show()
	_keys[0].grab_focus()


func _key(letter: String) -> Button:
	var button := Button.new()
	button.custom_minimum_size = KEY_SIZE
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.text = letter
	button.pressed.connect(func() -> void: write(button.text))
	_keys.append(button)
	return button


# Every key knows its four neighbours, round the edges too, so the focus never walks out to the window
# behind and the far side is a step away.
func _join_edges() -> void:
	var across: int = String(ROWS[kind][0]).length()
	var down: int = ROWS[kind].size()
	var last: Array[Button] = []
	for button: Button in [shift_button, space_button, delete_button, done_button]:
		if button.visible:
			last.append(button)
	for i: int in _keys.size():
		var column: int = i % across
		var row: int = floori(float(i) / across)
		var under: Button = last[floori(float(column) * last.size() / across)]
		_neighbours(_keys[i], _keys[row * across + posmod(column - 1, across)], _keys[row * across + (column + 1) % across],
			_keys[i - across] if row > 0 else under, _keys[i + across] if row < down - 1 else under)
	for i: int in last.size():
		var column: int = floori((i + 0.5) * across / last.size())
		_neighbours(last[i], last[posmod(i - 1, last.size())], last[(i + 1) % last.size()], _keys[(down - 1) * across + column], _keys[column])


func _neighbours(of: Button, left: Button, right: Button, top: Button, bottom: Button) -> void:
	of.focus_neighbor_left = of.get_path_to(left)
	of.focus_neighbor_right = of.get_path_to(right)
	of.focus_neighbor_top = of.get_path_to(top)
	of.focus_neighbor_bottom = of.get_path_to(bottom)
	of.focus_previous = of.focus_neighbor_left
	of.focus_next = of.focus_neighbor_right


## Writes `text` at the end of the field, if it still fits.
func write(text: String) -> void:
	if field.max_length <= 0 or field.text.length() + text.length() <= field.max_length:
		field.text += text
		typed.emit()
	_show()


func delete() -> void:
	if not field.text.is_empty():
		typed.emit()
	field.text = field.text.left(-1)
	_show()


## "Listo", Start or Enter: back to the field, which takes it as Enter.
func done() -> void:
	close()
	field.text_submitted.emit(field.text)


## B or Esc: back to the field, with what is written.
func close() -> void:
	field.grab_focus()
	field.caret_column = field.text.length()
	closed.emit()
	queue_free()


func _show() -> void:
	written.text = field.text + CARET
	_set_large(kind == Kind.NAME and (field.text.is_empty() or field.text.ends_with(" ")))
	var words := HudText.load_default()
	var names := PackedStringArray()
	for button: JoyButton in [DELETE_BUTTON, SPACE_BUTTON, DONE_BUTTON]:
		if button != SPACE_BUTTON or kind == Kind.NAME:
			names.append(words.joy_button(button, Habla.locale, InputLabels.pad()))
	hint.text = Habla.t(NAME_HINT if kind == Kind.NAME else ADDRESS_HINT) % Array(names)


func _set_large(value: bool) -> void:
	large = value
	for button: Button in _keys:
		button.text = button.text.to_upper() if large else button.text.to_lower()


func _process(delta: float) -> void:
	if _held == JOY_BUTTON_INVALID:
		return
	_held_s += delta
	if _held_s < REPEAT_AFTER_S:
		return
	_held_s -= REPEAT_S
	if _held == DELETE_BUTTON:
		delete()
		return
	var on: Control = get_viewport().gui_get_focus_owner()
	var next: Control = on.find_valid_focus_neighbor(WALKS[_held]) if on != null else null
	if next != null:
		next.grab_focus()


# Before the window behind sees it. The D-pad and A are the focused key's.
func _input(event: InputEvent) -> void:
	var pad := event as InputEventJoypadButton
	var key := event as InputEventKey
	if pad != null:
		_held = pad.button_index if pad.pressed and (WALKS.has(pad.button_index) or pad.button_index == DELETE_BUTTON) else JOY_BUTTON_INVALID
		_held_s = 0.0
	if is_queued_for_deletion() or not event.is_pressed():
		return
	if event.is_action_pressed(&"ui_cancel"):
		close()
	elif pad != null and pad.button_index == DELETE_BUTTON:
		delete()
	elif pad != null and pad.button_index == SPACE_BUTTON:
		if kind == Kind.NAME:
			write(" ")
	elif pad != null and pad.button_index == DONE_BUTTON:
		done()
	elif key != null and key.keycode == KEY_BACKSPACE:
		delete()
	elif key != null and (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER):
		done()
	elif key != null and key.unicode >= KEY_SPACE and GameSettings.is_printable(key.unicode):
		write(String.chr(key.unicode))
	else:
		return
	get_viewport().set_input_as_handled()
