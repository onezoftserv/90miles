class_name ControlsCard
extends Control
## ui-shell "Controles card" (run-menu design D6): each control with its keyboard key and its
## gamepad button, read from the input map when the card opens, so a rebinding shows at once (the
## idea of DCSS's help screens, which print each command's current key). Built on paper for the
## title; MenuLook.to_run turns it dark inside a run. Esc, the gamepad back button and "Volver" close
## it.

signal back_requested
## las-teclas-tuyas: the player chose another key or button: the shell writes the input map.
signal keys_changed

## Loaded when the button is pressed, never preloaded.
const KEYS_SCENE: String = "res://scenes/shell/keys_screen.tscn"
const KEYBOARD_HEADING: String = "Teclado"
const GAMEPAD_HEADING: String = "Mando"
const NO_BUTTON: String = "—"
## Several bindings of one action are joined by this; several actions' keys by a space.
const JOIN: String = " / "
const RANGE_JOIN: String = " … "
const GROUP_MARK: String = " (en grupo)"
## a-la-entrada: how the card writes a key, and a gamepad's button: the font draws "[E]" as a key's cap.
const KEY_CAP: String = "[%s]"
const BARE: String = "%s"
const HEADS: StringName = &"PanelQuiet"
## How far a row's band runs out past the words on each side.
const BAND_OUT: float = 4.0
## The rows, top to bottom. `keys`: the actions whose keyboard keys the row shows (one action: all
## its keys; several: the first key of each). `range`: the first and last of a run of actions.
## `pad`: the actions whose gamepad buttons the row shows. `group`: only played with others.
const ROWS: Array[Dictionary] = [
	{"id": &"move", "label": "Moverse", "keys": [&"move_up", &"move_left", &"move_down", &"move_right"], "pad": [&"move_up", &"move_left", &"move_down", &"move_right"]},
	{"id": &"run", "label": "Correr", "keys": [&"run"], "pad": [&"run"]},
	{"id": &"crouch", "label": "Agacharse, bucear", "keys": [&"crouch"], "pad": [&"crouch"]},
	{"id": &"interact", "label": "Interactuar", "keys": [&"interact"], "pad": [&"interact"]},
	{"id": &"use_item", "label": "Usar objeto", "keys": [&"use_item"], "pad": [&"use_item"]},
	{"id": &"give_item", "label": "Dar o soltar objeto", "keys": [&"give_item"], "pad": [&"give_item"]},
	{"id": &"attack", "label": "Golpear", "keys": [&"attack"], "pad": [&"attack"]},
	{"id": &"rest", "label": "Descansar, dormir", "keys": [&"rest"], "pad": [&"rest"]},
	{"id": &"pick_item", "label": "Elegir objeto", "range": [&"slot_1", &"slot_12"], "pad": [&"slot_prev", &"slot_next"]},
	{"id": &"item_card", "label": "Ficha del objeto", "keys": [&"item_card"], "pad": [&"item_card"]},
	{"id": &"craft_list", "label": "Lista de fabricar", "keys": [&"list_up", &"list_down"], "pad": [&"list_up", &"list_down"]},
	{"id": &"point", "label": "Señalar (un toque)", "keys": [&"quick_chat"], "pad": [&"quick_chat"], "group": true},
	{"id": &"quick_chat", "label": "Chat rápido", "keys": [&"quick_chat"], "pad": [&"quick_chat"], "group": true},
	{"id": &"pause", "label": "Menú", "keys": [&"pause"], "pad": [&"pause"]},
	{"id": &"map", "label": "Mapa", "keys": [&"map"], "pad": [&"map"]},
	{"id": &"fullscreen", "label": "Pantalla completa", "keys": [&"toggle_fullscreen"], "pad": []},
]
## Named keys in words that fit the card; a printed key reads as the keyboard layout prints it.
const KEY_WORDS: Dictionary[int, String] = {
	KEY_ESCAPE: "Esc",
	KEY_SHIFT: "Mayús",
	KEY_CTRL: "Ctrl",
	KEY_ALT: "Alt",
	KEY_ENTER: "Intro",
	KEY_SPACE: "Espacio",
	KEY_TAB: "Tab",
}
## The arrow keys, and their words for a font that lacks the glyph.
const ARROWS: Dictionary[int, String] = {
	KEY_UP: "↑",
	KEY_DOWN: "↓",
	KEY_LEFT: "←",
	KEY_RIGHT: "→",
}
const ARROW_WORDS: Dictionary[int, String] = {
	KEY_UP: "Arriba",
	KEY_DOWN: "Abajo",
	KEY_LEFT: "Izquierda",
	KEY_RIGHT: "Derecha",
}

## The row labels and keys shown, by row id, for the tests and the shell.
var shown: Dictionary[StringName, PackedStringArray] = {}
## las-teclas-tuyas: the window where the player changes them, while it is open, else null.
var keys_screen: KeysScreen = null
var _settings: GameSettings = null
var _in_run: bool = false
var _solo: bool = false

@onready var grid: GridContainer = %Grid
@onready var panel: Control = %Panel
@onready var change_button: Button = %Change
@onready var back_button: Button = %Back


func _ready() -> void:
	back_button.pressed.connect(back_requested.emit)
	change_button.pressed.connect(open_keys)
	change_button.visible = false
	grid.draw.connect(_draw_bands)
	grid.sort_children.connect(grid.queue_redraw)
	refresh()
	back_button.grab_focus()


## Inside a run: a solo run has no row played only with others (giving an item, coop-hands, and
## quick chat); a co-op run's rows need no "(en grupo)".
func for_run(solo: bool) -> void:
	_in_run = true
	_solo = solo
	refresh()


## las-teclas-tuyas: shows "Cambiar teclas", which keeps the player's choice in `settings`.
func offer_keys(settings: GameSettings) -> void:
	_settings = settings
	# con-los-dedos: the buttons on a phone's glass are always the same.
	change_button.visible = settings != null and not TouchNames.on


func open_keys() -> void:
	if keys_screen != null or _settings == null:
		return
	keys_screen = (load(KEYS_SCENE) as PackedScene).instantiate() as KeysScreen
	add_child(keys_screen)
	# Out of sight, not only out of reach: a run window lets what is behind show through.
	panel.visible = false
	keys_screen.closed.connect(_on_keys_closed)
	keys_screen.changed.connect(_on_keys_changed)
	keys_screen.ask(_settings, _in_run and _solo)
	if _in_run:
		MenuLook.to_run(keys_screen)


func _on_keys_changed() -> void:
	keys_changed.emit()
	refresh()


func _on_keys_closed() -> void:
	panel.visible = true
	if keys_screen != null:
		keys_screen.queue_free()
		keys_screen = null
	change_button.grab_focus()


## Reads the input map again and rebuilds the rows.
func refresh() -> void:
	if grid == null:
		return
	for child: Node in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	shown.clear()
	grid.columns = 2 if TouchNames.on else 3
	if not TouchNames.on:
		_add_cells(["", KEYBOARD_HEADING, GAMEPAD_HEADING], HEADS)
	var text := HudText.load_default()
	for row: Dictionary in ROWS:
		var group: bool = row.get("group", false)
		if group and _in_run and _solo:
			continue
		var label: String = Habla.t(row["label"]) + (Habla.t(GROUP_MARK) if group and not _in_run else "")
		var keys: String = keyboard_text(row)
		var pad: String = gamepad_text(row, text)
		if TouchNames.on:
			# Only what the glass has a button for; the rest is a tap on the thing itself.
			if TouchNames.has(pad):
				shown[row["id"]] = PackedStringArray([label, pad])
				_add_cells([pad, label])
			continue
		shown[row["id"]] = PackedStringArray([label, keys, pad])
		_add_cells([label, keyboard_text(row, KEY_CAP), gamepad_text(row, text, KEY_CAP)])


func _add_cells(texts: Array[String], look: StringName = &"PanelLabel") -> void:
	for cell: String in texts:
		var label := Label.new()
		label.text = cell
		label.theme_type_variation = look if cell != NO_BUTTON else HEADS
		grid.add_child(label)


# a-la-entrada: every other row on a band, so the eye keeps to one from its name to its button.
func _draw_bands() -> void:
	var band: Color = grid.get_theme_color(&"band")
	for i: int in range(grid.columns, grid.get_child_count(), grid.columns * 2):
		var cell := grid.get_child(i) as Control
		grid.draw_rect(Rect2(-BAND_OUT, cell.position.y - 1.0, grid.size.x + 2.0 * BAND_OUT, cell.size.y + 2.0), band)


func _unhandled_input(event: InputEvent) -> void:
	if visible and keys_screen == null and event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


## The keyboard column of `row`, each key's name written as `cap` says.
static func keyboard_text(row: Dictionary, cap: String = BARE) -> String:
	if row.has("range"):
		var ends: Array = row["range"]
		return "%s%s%s" % [_first_key(ends[0], cap), RANGE_JOIN, _first_key(ends[ends.size() - 1], cap)]
	var actions: Array = row.get("keys", [])
	if actions.size() == 1:
		var all: PackedStringArray = _keys(actions[0], cap)
		return JOIN.join(all) if not all.is_empty() else NO_BUTTON
	var firsts := PackedStringArray()
	for action: StringName in actions:
		var first: String = _first_key(action, cap)
		if not first.is_empty():
			firsts.append(first)
	return " ".join(firsts) if not firsts.is_empty() else NO_BUTTON


## The gamepad column of `row`: every button of a lone action; of several, one label each, the same one
## once. In plain words a shared first word ("Cruz ↑", "Cruz ↓") is written once ("Cruz ↑ ↓"); as caps each
## is a cap of its own.
static func gamepad_text(row: Dictionary, text: HudText, cap: String = BARE) -> String:
	var labels := PackedStringArray()
	var actions: Array = row.get("pad", [])
	if actions.size() == 1:
		for label: String in InputLabels.pad_labels(actions[0], text):
			labels.append(cap % label)
		return JOIN.join(labels) if not labels.is_empty() else NO_BUTTON
	for action: StringName in actions:
		var label: String = InputLabels.label_for(action, InputLabels.Device.GAMEPAD, text)
		if not label.is_empty() and not labels.has(cap % label):
			labels.append(cap % label)
	if labels.is_empty():
		return NO_BUTTON
	if labels.size() == 1 or cap != BARE:
		return " ".join(labels)
	var word: String = labels[0].get_slice(" ", 0)
	for label: String in labels:
		if label.get_slice(" ", 0) != word or label.get_slice_count(" ") < 2:
			return " ".join(labels)
	var rests := PackedStringArray()
	for label: String in labels:
		rests.append(label.substr(word.length() + 1))
	return "%s %s" % [word, " ".join(rests)]


## Every key bound to `action`, in its order, with Alt and Ctrl written before a modified key.
static func _keys(action: StringName, cap: String = BARE) -> PackedStringArray:
	var found := PackedStringArray()
	if not InputMap.has_action(action):
		return found
	for event: InputEvent in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key == null:
			continue
		var name: String = cap % key_word(key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode)
		if key.alt_pressed:
			name = cap % "Alt" + "+" + name
		if key.ctrl_pressed:
			name = cap % "Ctrl" + "+" + name
		found.append(name)
	return found


static func _first_key(action: StringName, cap: String = BARE) -> String:
	var all: PackedStringArray = _keys(action, cap)
	return all[0] if not all.is_empty() else ""


## How the card names `physical`: a short word for a named key, an arrow (or its word when the
## body font lacks it), else what the keyboard layout prints.
static func key_word(physical: Key) -> String:
	if KEY_WORDS.has(physical):
		return Habla.t(KEY_WORDS[physical])
	if ARROWS.has(physical):
		return ARROWS[physical] if body_font_has(ARROWS[physical]) else Habla.t(ARROW_WORDS[physical])
	return InputLabels.key_label(physical)


## Whether the body font (the theme's default) draws `glyph`.
static func body_font_has(glyph: String) -> bool:
	var theme: Theme = ThemeDB.get_project_theme()
	var font: Font = theme.default_font if theme != null else null
	return font != null and font.has_char(glyph.unicode_at(0))
