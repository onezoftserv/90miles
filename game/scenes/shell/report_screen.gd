class_name ReportScreen
extends Control
## contar-un-fallo "Contar un fallo": the text a player sends when something broke (FaultReport), whole and
## readable, to copy or to save as a file. The game sends nothing: the player does. It opens over Ajustes,
## on paper from the title and dark inside a run.

signal closed

const COPIED: String = "Copiado. Pégalo en la página del juego o mándaselo a quien te lo dio."
const SAVED: String = "Guardado: %s"
const NOT_SAVED: String = "No se pudo guardar. Usa «Copiar»."
const ERROR_STYLE: StringName = &"ErrorLabel"
## How many rows one press of up or down moves the text.
const SCROLL_ROWS: int = 3

## Puts a text on the clipboard. Tests replace it.
var copy: Callable = DisplayServer.clipboard_set
## Opens the folder of a file, with the file marked. Tests replace it.
var show_file: Callable = func(path: String) -> void: OS.shell_show_in_file_manager(ProjectSettings.globalize_path(path))
## Where the logs are and where the file goes. Tests set others.
var logs: String = FaultReport.folder()
var files: String = "user://" + FaultReport.FOLDER

var _run_path: String = ""
# The status line's look when it is not an error: paper's, or the run's.
var _calm_style: StringName = &""

## con-ojos-frescos: the room the text has in its frame: whole rows, and under them what is left over.
@onready var room: MarginContainer = %Room
@onready var scroll: ScrollContainer = %Scroll
@onready var text: Label = %Text
@onready var status: Label = %Status
@onready var copy_button: Button = %Copy
@onready var save_button: Button = %Save
@onready var back_button: Button = %Back


func _ready() -> void:
	HudStyle.keep_rows(%Help as Label)
	HudStyle.keep_rows(status)
	copy_button.pressed.connect(give)
	save_button.pressed.connect(keep)
	# A phone's player cannot open the game's folder.
	save_button.visible = not OS.has_feature("mobile")
	back_button.pressed.connect(closed.emit)
	room.resized.connect(_keep_whole_rows, CONNECT_DEFERRED)
	_keep_whole_rows.call_deferred()


func _row_px() -> int:
	return text.get_line_height() + text.get_theme_constant(&"line_spacing")


# con-ojos-frescos: the last row on show is a whole one.
func _keep_whole_rows() -> void:
	room.add_theme_constant_override(&"margin_bottom", int(room.size.y) % _row_px())


## Makes the text from the log, as things stand now.
func ask(settings: GameSettings) -> void:
	_calm_style = status.theme_type_variation
	RunTrail.note_now()
	_run_path = RunSave.new(Perfil.path_beside(settings.path)).path
	text.text = FaultReport.compose(FaultReport.names_of(settings), logs)
	copy_button.grab_focus()


## "Copiar".
func give() -> void:
	copy.call(text.text)
	_say(COPIED, _calm_style)


## "Guardar en un archivo". False, saying so, when the disk refuses.
func keep() -> bool:
	# guardar-sin-tirones: a save still on its way is whole before the report takes it.
	RunSave.settle(_run_path)
	var path: String = FaultReport.save(text.text, _run_path, files)
	if path.is_empty():
		_say(NOT_SAVED, ERROR_STYLE)
		return false
	_say(Habla.t(SAVED) % path.get_file(), _calm_style)
	show_file.call(path)
	return true


func _say(line: String, style: StringName) -> void:
	status.text = line
	status.theme_type_variation = style


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		closed.emit()
	elif event.is_action_pressed(&"ui_down", true):
		scroll.scroll_vertical += SCROLL_ROWS * _row_px()
	elif event.is_action_pressed(&"ui_up", true):
		scroll.scroll_vertical -= SCROLL_ROWS * _row_px()
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()
