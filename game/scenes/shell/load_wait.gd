class_name LoadWait
extends CanvasLayer
## en-un-dos-por-tres: a line over the picture while something is made that a run cannot start without. The game goes
## on drawing under it, and nothing pressed meanwhile does anything.

## The line is up; what it waited for is there; the picture is the game's again.
signal covered
signal made
signal cleared

## Spanish, English. One a wait, in turn.
const LINES: Array[Array] = [
	["Un momentico, que la isla se está peinando", "One sec, the island is fixing its hair"],
	["Espérate, que están dando el viento por la libreta", "Hold on, they're handing out the wind on the ration book"],
	["Ya va, ya va: el mar todavía está en la cola", "Coming, coming: the sea is still standing in line"],
	["Tranquilo, asere, que el sol anda buscando guagua", "Easy, asere, the sun is still out hunting for a guagua"],
]
## Over everything the game draws, its own fades and the pause menu too.
const ON_TOP: int = 90
const DOTS: String = "..."
const DOT_S: float = 0.35
const CLEAR_S: float = 0.3
## Pictures drawn before anything else, so that the line is on the screen, and after it, before it goes.
const PICTURES: int = 2

var shade := ColorRect.new()
var _up: bool = false
var _turn: int = 0
var _dots_s: float = 0.0
var _line := Label.new()


func _init() -> void:
	name = &"LoadWait"
	layer = ON_TOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	shade.color = RenderingServer.get_default_clear_color()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	# What is pressed under it is stopped in _input; while it clears, the picture is the game's again.
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_line.set_anchors_preset(Control.PRESET_FULL_RECT)
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# The dots come and go and the words stand still.
	_line.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_line.add_theme_font_override(&"font", Letra.MENU_FONT)
	_line.add_theme_font_size_override(&"font_size", Letra.LARGE_FONT_PX)
	_line.add_theme_color_override(&"font_color", HudStyle.CREAM)
	shade.add_child(_line)
	_turn = randi() % LINES.size()


func _process(delta: float) -> void:
	if visible:
		_dots_s += delta
		_line.visible_characters = _line.text.length() - DOTS.length() + 1 + int(_dots_s / DOT_S) % DOTS.length()


# Before any screen hears it.
func _input(_event: InputEvent) -> void:
	if _up:
		get_viewport().set_input_as_handled()


func is_up() -> bool:
	return _up


## Covers the picture and returns once `busy` says no. What the caller does next in the same call may stop the
## picture; the line goes after it.
func cover(busy: Callable) -> void:
	var said: Array = LINES[_turn % LINES.size()]
	_turn += 1
	_line.text = said[1 if Habla.english() else 0] + DOTS
	_dots_s = 0.0
	shade.modulate.a = 1.0
	_up = true
	visible = true
	_process(0.0)
	covered.emit()
	await _pictures()
	while busy.call():
		await get_tree().process_frame
	made.emit()
	_uncover.call_deferred()


func _uncover() -> void:
	await _pictures()
	_up = false
	cleared.emit()
	var clearing: Tween = create_tween()
	clearing.tween_property(shade, ^"modulate:a", 0.0, CLEAR_S)
	await clearing.finished
	if not _up:
		visible = false


func _pictures() -> void:
	for picture: int in PICTURES:
		await get_tree().process_frame
