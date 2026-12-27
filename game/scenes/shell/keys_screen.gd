class_name KeysScreen
extends Control
## las-teclas-tuyas "Cambiar teclas": every action with its key and its gamepad button; press one,
## then press the new one. An input another action has is swapped with it (KeyBinds), so nothing is
## left without a key. Each change is saved and applied at once. It opens over the Controles card, on
## paper from the title and dark inside a run.
## lo-chiquito: drawn as that card is, a banded row for each action under "Teclado" and "Mando", with
## every key as a key: the one that waits is pressed down and yellow.

signal closed
## A key or a button changed, already saved: the shell writes the input map.
signal changed

const LABELS: Dictionary[StringName, String] = {
	&"move_up": "Caminar arriba", &"move_down": "Caminar abajo", &"move_left": "Caminar a la izquierda",
	&"move_right": "Caminar a la derecha", &"run": "Correr", &"crouch": "Agacharse, bucear",
	&"interact": "Interactuar", &"use_item": "Usar objeto", &"attack": "Golpear",
	&"give_item": "Dar o soltar objeto", &"rest": "Descansar, dormir", &"item_card": "Ficha del objeto",
	&"map": "Mapa", &"quick_chat": "Chat rápido", &"list_up": "Lista: arriba", &"list_down": "Lista: abajo",
	&"list_left": "Lista: izquierda", &"list_right": "Lista: derecha",
}
## Played only with others: a solo run's window leaves them out, as the card does.
const GROUP_ACTIONS: Array[StringName] = [&"quick_chat"]
const HINT: String = "Escoge una y pulsa la nueva. Si otra acción la usa, se cambian."
const ASK_KEY: String = "Pulsa la tecla para: %s"
const ASK_PAD: String = "Pulsa el botón para: %s"
const RESERVED: String = "Esa la usan los menús. Escoge otra."
const SWAPPED: String = "Se cambió con: %s"
const WAITING: String = "..."
## Whose names the gamepad's buttons go by, in the order of GameSettings.pad_names. The makers' names are
## the same in every language.
const PAD_NAMES: Array[String] = ["Mando: automático", "Xbox", "PlayStation", "Nintendo"]
## lo-chiquito: a column of keys, the narrowest key, and how a key looks standing and waiting.
const CELL_WIDTH: float = 96.0
const KEY_WIDTH: float = 26.0
const KEY_CAP: StringName = &"KeyCap"
const KEY_CAP_WAITING: StringName = &"KeyCapWaiting"

var settings: GameSettings = null
## The action waiting for its new input ("" for none), and whether it waits for a key or a button.
var waiting: StringName = &""
var waiting_keyboard: bool = true
## The buttons by action: keys, and gamepad buttons.
var key_buttons: Dictionary[StringName, Button] = {}
var pad_buttons: Dictionary[StringName, Button] = {}

# The words' room from the band's left end.
var _row_room: StyleBoxEmpty = StyleBoxEmpty.new()

@onready var list: GridContainer = %List
@onready var heads: HBoxContainer = %Heads
@onready var scroll: ScrollContainer = %Scroll
@onready var hint: Label = %Hint
@onready var names_picker: OptionButton = %PadNames
@onready var reset_button: Button = %Reset
@onready var back_button: Button = %Back


func _ready() -> void:
	MenuLook.keep_rows(self)
	for label: String in PAD_NAMES:
		names_picker.add_item(label)
	names_picker.item_selected.connect(func(index: int) -> void:
		settings.pad_names = index
		_keep())
	reset_button.pressed.connect(reset)
	back_button.pressed.connect(closed.emit)
	_row_room.content_margin_left = ControlsCard.BAND_OUT
	list.draw.connect(_draw_bands)
	list.sort_children.connect(list.queue_redraw)
	for word: String in [ControlsCard.KEYBOARD_HEADING, ControlsCard.GAMEPAD_HEADING]:
		var head := Label.new()
		head.text = word
		head.theme_type_variation = ControlsCard.HEADS
		head.custom_minimum_size.x = CELL_WIDTH
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heads.add_child(head)
	# The headings stay over their columns beside the scroll bar the rows leave room for.
	var beside := Control.new()
	beside.custom_minimum_size.x = scroll.get_v_scroll_bar().get_combined_minimum_size().x + scroll.get_theme_constant(&"scrollbar_h_separation")
	heads.add_child(beside)


## Shows `source`'s keys and keeps every change in it. `solo_run`: no row played only with others.
func ask(source: GameSettings, solo_run: bool = false) -> void:
	settings = source
	for action: StringName in KeyBinds.KEY_ACTIONS:
		if not (solo_run and GROUP_ACTIONS.has(action)):
			_add_row(action)
	_join_keys()
	hint.text = HINT
	names_picker.select(settings.pad_names)
	refresh()
	key_buttons[KeyBinds.KEY_ACTIONS[0]].grab_focus()
	# con-ojos-frescos: the rows have no places yet, and the ring asked for a pixel or two of a list with none.
	scroll.set_deferred(&"scroll_vertical", 0)


func _add_row(action: StringName) -> void:
	var label := Label.new()
	label.text = LABELS[action]
	label.theme_type_variation = &"PanelLabel"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_stylebox_override(&"normal", _row_room)
	list.add_child(label)
	key_buttons[action] = _add_button(action, true)
	if KeyBinds.PAD_ACTIONS.has(action):
		pad_buttons[action] = _add_button(action, false)
	else:
		var none := Label.new()
		none.text = ControlsCard.NO_BUTTON
		none.theme_type_variation = ControlsCard.HEADS
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		list.add_child(none)


func _add_button(action: StringName, keyboard: bool) -> Button:
	var cell := CenterContainer.new()
	cell.custom_minimum_size.x = CELL_WIDTH
	var button := Button.new()
	button.theme_type_variation = KEY_CAP
	button.custom_minimum_size.x = KEY_WIDTH
	# A key's name is what it prints, in no language.
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.pressed.connect(wait_for.bind(action, keyboard))
	cell.add_child(button)
	list.add_child(cell)
	MenuLook.follow_ring(scroll, button)
	return button


# lo-que-quedaba-suelto: the arrows go along the row and down the column. On its own the engine took the widest
# key ("Espacio") for the nearest from almost everywhere.
func _join_keys() -> void:
	for action: StringName in key_buttons:
		var key: Button = key_buttons[action]
		var beside: Button = pad_buttons.get(action, key)
		key.focus_neighbor_right = key.get_path_to(beside)
		beside.focus_neighbor_left = beside.get_path_to(key)
	for column: Array in [key_buttons.values(), pad_buttons.values()]:
		for i: int in range(1, column.size()):
			var above := column[i - 1] as Button
			var below := column[i] as Button
			above.focus_neighbor_bottom = above.get_path_to(below)
			below.focus_neighbor_top = below.get_path_to(above)


# Every other row on a band, as on the Controles card.
func _draw_bands() -> void:
	var band: Color = list.get_theme_color(&"band")
	for i: int in range(0, list.get_child_count(), list.columns * 2):
		var top: float = INF
		var end: float = 0.0
		for column: int in list.columns:
			var cell := list.get_child(i + column) as Control
			top = minf(top, cell.position.y)
			end = maxf(end, cell.position.y + cell.size.y)
		list.draw_rect(Rect2(0.0, top - 1.0, list.size.x, end - top + 2.0), band)


## Names every key and button as the settings have them.
func refresh() -> void:
	for button: Button in key_buttons.values() + pad_buttons.values():
		button.theme_type_variation = KEY_CAP
	for action: StringName in key_buttons:
		var code: String = KeyBinds.code_for(settings.keys, action, true)
		key_buttons[action].text = ControlsCard.key_word(int(code.substr(1)) as Key)
	var text := HudText.load_default()
	for action: StringName in pad_buttons:
		var event: InputEvent = KeyBinds.event_of(KeyBinds.code_for(settings.pads, action, false))
		var button := event as InputEventJoypadButton
		var trigger := event as InputEventJoypadMotion
		var whose: InputLabels.Pad = InputLabels.pad()
		pad_buttons[action].text = text.joy_button(button.button_index, Habla.locale, whose) if button != null else (text.joy_axis(trigger.axis, Habla.locale, whose) if trigger != null else "")


## `action` waits for its new key (or gamepad button).
func wait_for(action: StringName, keyboard: bool) -> void:
	waiting = action
	waiting_keyboard = keyboard
	_button().text = WAITING
	_button().theme_type_variation = KEY_CAP_WAITING
	hint.text = Habla.t(ASK_KEY if keyboard else ASK_PAD) % Habla.t(LABELS[action])


## The game's own keys and buttons again.
func reset() -> void:
	settings.keys.clear()
	settings.pads.clear()
	_keep()
	hint.text = HINT


func _button() -> Button:
	return key_buttons[waiting] if waiting_keyboard else pad_buttons[waiting]


func _keep() -> void:
	settings.save()
	changed.emit()
	refresh()


# Before anything else sees it: while a row waits, every press is its answer.
func _input(event: InputEvent) -> void:
	if waiting.is_empty():
		return
	var press: bool = event.is_pressed() or event is InputEventJoypadMotion
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	if not press or event.is_echo():
		return
	var code: String = KeyBinds.code_of(event)
	if event is InputEventJoypadMotion and code.is_empty():
		return
	# Esc, Start, a click, or the other device: never mind.
	if code.is_empty() or event.is_action(&"pause") or (event is InputEventKey) != waiting_keyboard:
		waiting = &""
		hint.text = HINT
		refresh()
		MenuSounds.say(MenuSoundTuning.Said.BACK)
		return
	_take(code)


func _take(code: String) -> void:
	var chosen: Dictionary[StringName, String] = settings.keys if waiting_keyboard else settings.pads
	match KeyBinds.choose(chosen, waiting, code):
		KeyBinds.Result.RESERVED:
			# Still waiting: the next press may be a good one.
			hint.text = RESERVED
			MenuSounds.say(MenuSoundTuning.Said.REFUSED)
			return
		KeyBinds.Result.SWAPPED:
			hint.text = Habla.t(SWAPPED) % Habla.t(LABELS[KeyBinds.swapped_with])
		KeyBinds.Result.SET:
			hint.text = HINT
	MenuSounds.say(MenuSoundTuning.Said.TAKEN)
	waiting = &""
	_keep()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		closed.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
