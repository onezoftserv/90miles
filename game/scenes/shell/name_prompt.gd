class_name NamePrompt
extends Control
## ui-shell "First-launch name" (run-menu design D7): a paper window over the title asking the
## player's name, once per install. "Listo" or Enter keeps the cleaned name (a blank keeps
## "Balsero"); Esc skips. Either way the install is marked as asked, and "Ajustes" still changes the
## name later. The idea of SPD's first-run welcome, as one short question.
## la-otra-lengua: the first thing a player reads, so it also offers the game's other language, named in
## itself; the window and the title under it change at once and the name being written stays.

## The window is done: the settings are saved and it can go.
signal closed
## The other language was picked, already saved: the shell applies it.
signal language_changed
## los-menus-en-grande: the other size of letters was picked, already saved: the shell applies it and makes the window
## again.
signal letters_changed

const QUESTION: String = "¿Cómo te llamas?"
const DONE_TEXT: String = "Listo"
## los-menus-en-grande: whoever plays from the sofa finds the size of the letters before any menu. Always written large.
const LARGER: String = "Letra grande"
const SMALLER: String = "Letra normal"

var settings: GameSettings

@onready var question: Label = %Question
@onready var field: LineEdit = %Field
@onready var done_button: Button = %Done
@onready var language_button: Button = %Language
@onready var letters_button: Button = %Letters


func _ready() -> void:
	question.text = QUESTION
	done_button.text = DONE_TEXT
	field.max_length = GameSettings.MAX_NAME_LENGTH
	field.placeholder_text = GameSettings.called(GameSettings.DEFAULT_NAME)
	field.text_submitted.connect(func(_text: String) -> void: give())
	done_button.pressed.connect(give)
	language_button.pressed.connect(switch_language)
	letters_button.pressed.connect(switch_letters)
	# A phone's menus are in large letters already.
	letters_button.visible = not TouchNames.on
	PadKeyboard.serve(field, PadKeyboard.Kind.NAME, QUESTION)


## Asks for the name that `source` keeps, with the field focused.
func ask(source: GameSettings) -> void:
	settings = source
	field.text = ""
	_offer_language()
	letters_button.text = SMALLER if settings.text_size == Letra.Size.LARGE else LARGER
	field.grab_focus()


## los-menus-en-grande: the game in the other size of letters from now on.
func switch_letters() -> void:
	settings.text_size = Letra.Size.NORMAL if settings.text_size == Letra.Size.LARGE else Letra.Size.LARGE
	settings.save()
	letters_changed.emit()


## The window made again in the other letters: the name as it was `written`, and the button pressed still under the
## player's hand.
func go_on(written: String) -> void:
	field.text = written
	field.caret_column = written.length()
	letters_button.grab_focus()


## la-otra-lengua: the game in its other language from now on.
func switch_language() -> void:
	settings.language = _other_language()
	settings.save()
	language_changed.emit()
	_offer_language()
	# Back to the name: Enter keeps meaning "Listo".
	field.grab_focus()


func _other_language() -> String:
	return Habla.LOCALES[(Habla.LOCALES.find(settings.language) + 1) % Habla.LOCALES.size()]


func _offer_language() -> void:
	language_button.text = Habla.LOCALE_LABELS[Habla.LOCALES.find(_other_language())]


## Keeps the typed name (cleaned; a blank keeps the default) and closes.
func give() -> void:
	if settings != null:
		settings.player_name = field.text
	_finish()


## Closes keeping the name as it is.
func skip() -> void:
	_finish()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		skip()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


func _finish() -> void:
	if settings != null:
		settings.name_asked = true
		settings.save()
	closed.emit()
