class_name ClaveScreen
extends Control
## la-clave (ui-shell "Tengo una clave"): a paper window where a friend's trip is typed or pasted. The line under
## the field says, as it is written, what the text is, so nobody opens the wrong trip without seeing it, and "Usar"
## is off for a slip and for nothing. The window only answers with a number: whoever opened it knows what to do
## with it. It is one height whatever it says (docs/v2/art/la-clave.md).

## "Usar", or Enter: the trip of `number`.
signal chosen(number: int)
## The window is done and can go.
signal closed

const HEADING: String = "¿Cuál es la clave?"
const PASTE_TEXT: String = "Pegar"
const USE_TEXT: String = "Usar"
const BACK_TEXT: String = "Volver"
const NOT_COUNTED: String = "Un viaje con clave no suma: se va por gusto."
const HINT: String = "Cuatro palabras, el mensaje entero de un socio o la frase que se te ocurra."
const WHOLE: String = "Clave completa: %s."
const OTHER_SERIES: String = "Esa clave es de la serie %d y tu juego va por la %d: las palabras son las mismas, las islas no."
const PHRASE: String = "De esa frase sale un viaje. Quien la escriba igual cae en el mismo."
const SLIP_GUESS: String = "«%s» no está en la lista. ¿Será «%s»?"
const SLIP: String = "«%s» no está en la lista. Pregunta otra vez, que por teléfono se oye cualquier cosa."
const NOTHING_COPIED: String = "No hay nada copiado."
const MOST_LETTERS: int = 200
## The most letters of a word off the list that the line shows: a stranger's "word" can be as long as the field.
const WORD_SHOWN: int = 20
const WIDTH: float = 358.0
const WIDTH_LARGE: float = 442.0
## The rows the line keeps, whatever it says.
const LINE_ROWS: int = 3
const OFF_ALPHA: float = 0.3
const SLIP_INK := Color("ac3232")
const CELLS: Texture2D = preload("res://assets/art/ui/clave_fichas.png")
const CELL_PX := Vector2(11.0, 9.0)

## The cells of the sheet, left to right.
enum Cell { EMPTY, TICK, CROSS, PHRASE, CLOCK, OTHER_SERIES }

## Reads the clipboard. Tests replace it.
var clipboard: Callable = DisplayServer.clipboard_get

# What the field was read as last.
var _read: Dictionary = {}
var _seen: String = ""

@onready var panel: PanelContainer = %Panel
@onready var heading: Label = %Heading
@onready var field: LineEdit = %Field
@onready var line: Label = %Line
@onready var paste_button: Button = %Paste
@onready var use_button: Button = %Use
@onready var back_button: Button = %Back
@onready var quiet: Label = %Quiet
@onready var _cells: HBoxContainer = %Cells


func _ready() -> void:
	MenuLook.keep_rows(self)
	heading.text = HEADING
	paste_button.text = PASTE_TEXT
	use_button.text = USE_TEXT
	back_button.text = BACK_TEXT
	quiet.text = NOT_COUNTED
	var width: float = WIDTH_LARGE if Letra.is_large() else WIDTH
	panel.custom_minimum_size.x = width
	panel.offset_left = -width / 2.0
	panel.offset_right = width / 2.0
	for i: int in Clave.WORDS:
		var cell := TextureRect.new()
		var texture := AtlasTexture.new()
		texture.atlas = CELLS
		cell.texture = texture
		cell.stretch_mode = TextureRect.STRETCH_KEEP
		_cells.add_child(cell)
	field.max_length = MOST_LETTERS
	field.text_changed.connect(func(_text: String) -> void: _refresh())
	field.text_submitted.connect(func(_text: String) -> void: use())
	paste_button.pressed.connect(paste)
	use_button.pressed.connect(use)
	back_button.pressed.connect(closed.emit)
	PadKeyboard.serve(field, PadKeyboard.Kind.NAME, HEADING)
	_refresh()
	field.grab_focus()


# The line's three rows, in the letters it has now: a phone's theme comes after _ready.
func _keep_rows_room() -> void:
	var font: Font = line.get_theme_font(&"font")
	var px: int = line.get_theme_font_size(&"font_size")
	var tall: float = LINE_ROWS * font.get_height(px) + (LINE_ROWS - 1) * line.get_theme_constant(&"line_spacing")
	if line.custom_minimum_size.y != tall:
		line.custom_minimum_size.y = tall


# The letters on the screen write into the field without its signal.
func _process(_delta: float) -> void:
	_keep_rows_room()
	if field.text != _seen:
		_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		closed.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


## Takes what was copied into the field, on one line. A clave in a message too long for the field goes in alone.
func paste() -> void:
	var copied: String = String(clipboard.call())
	for code: int in range(1, 32):
		copied = copied.replace(String.chr(code), " ")
	copied = copied.strip_edges()
	if copied.is_empty():
		line.text = Habla.t(NOTHING_COPIED)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	if copied.length() > MOST_LETTERS:
		var whole: Dictionary = Clave.read(copied)
		if whole["state"] == Clave.State.CLAVE:
			copied = Clave.words_of(whole["number"])
			if whole["series"] > 0:
				copied += " serie %d" % whole["series"]
	field.text = copied.left(MOST_LETTERS)
	field.caret_column = field.text.length()
	_refresh()
	(field if use_button.disabled else use_button).grab_focus()


## "Usar": answers with the number, when the text makes one.
func use() -> void:
	_refresh()
	if use_button.disabled:
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	chosen.emit(int(_read["number"]))
	closed.emit()


## The cell of the sheet each of the four shows now, or -1 for one that is not there.
func cells() -> Array[int]:
	var out: Array[int] = []
	for cell: TextureRect in _cells.get_children():
		out.append(int((cell.texture as AtlasTexture).region.position.x / CELL_PX.x) if cell.modulate.a > 0.0 else -1)
	return out


# What the line says of `read`, in this install's language.
static func line_for(read: Dictionary) -> String:
	match read["state"]:
		Clave.State.CLAVE:
			if read["series"] > 0 and read["series"] != Serie.NUMBER:
				return Habla.t(OTHER_SERIES) % [read["series"], Serie.NUMBER]
			return Habla.t(WHOLE) % Clave.words_of(read["number"])
		Clave.State.PHRASE:
			return Habla.t(PHRASE)
		Clave.State.SLIP:
			var word: String = read["word"]
			if word.length() > WORD_SHOWN:
				word = word.left(WORD_SHOWN) + "…"
			if String(read["guess"]).is_empty():
				return Habla.t(SLIP) % word
			return Habla.t(SLIP_GUESS) % [word, read["guess"]]
	return Habla.t(HINT)


func _refresh() -> void:
	_seen = field.text
	_keep_rows_room()
	_read = Clave.read(field.text)
	line.text = line_for(_read)
	var state: int = _read["state"]
	if state == Clave.State.SLIP:
		line.add_theme_color_override(&"font_color", SLIP_INK)
	else:
		line.remove_theme_color_override(&"font_color")
	use_button.disabled = state == Clave.State.SLIP or state == Clave.State.NOTHING
	use_button.modulate.a = OFF_ALPHA if use_button.disabled else 1.0
	_show_cells(state)


func _show_cells(state: int) -> void:
	var shown: Array[int] = [Cell.EMPTY, Cell.EMPTY, Cell.EMPTY, Cell.EMPTY]
	match state:
		Clave.State.CLAVE:
			if _read["series"] > 0 and _read["series"] != Serie.NUMBER:
				shown = [-1, -1, -1, Cell.OTHER_SERIES]
			else:
				shown = [Cell.TICK, Cell.TICK, Cell.TICK, Cell.TICK]
		Clave.State.PHRASE:
			shown = [-1, -1, -1, Cell.PHRASE]
		Clave.State.SLIP:
			var tokens: PackedStringArray = Clave.clean(field.text).split(" ", false)
			for i: int in Clave.WORDS:
				shown[i] = Cell.CROSS if tokens[i] == _read["word"] else Cell.TICK
	for i: int in Clave.WORDS:
		var cell := _cells.get_child(i) as TextureRect
		cell.modulate.a = 0.0 if shown[i] < 0 else 1.0
		(cell.texture as AtlasTexture).region = Rect2(Vector2(maxi(shown[i], 0) * CELL_PX.x, 0.0), CELL_PX)
