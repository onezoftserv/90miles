class_name InviteScreen
extends Control
## la-invitacion (ui-shell "Inviting from another house"): how a friend who is not in the host's house
## gets in: the port to open in the router, the public address to look up, and one press that copies a
## whole invitation to send. The address the host writes is kept on this computer. Opened from the
## host's lobby and, in a run, from its menu; never in solo.

signal back_requested

const STEPS: String = "1. Abre la página de tu router en el navegador (suele ser %s) y abre el puerto UDP %d para %s.\n2. Busca en internet «cuál es mi IP» y escríbela aquí. Cambia a veces."
## Where most routers answer when this computer's address does not tell; and what this computer is called
## when it has no address of its own to show.
const USUAL_ROUTER: String = "192.168.1.1"
const THIS_COMPUTER: String = "esta computadora"
const HELP: String = "Si Windows pregunta por la red, dale permiso al juego. ¿No entra nadie? Que hospede un amigo: hay casas donde no se puede."
const ASKS: String = "Tu IP pública"
const COPIED: String = "Copiada. Mándasela a tu amigo: la pega entera en «Unirse»."
const BLANK: String = "Escribe tu IP pública, la que sale al buscar «cuál es mi IP»."
const WRONG: String = "Esa dirección no está bien escrita. Son cuatro números con puntos, como 203.0.113.5."
const INSIDE: String = "Esa dirección solo sirve dentro de tu casa. Busca «cuál es mi IP»."
const ERROR_STYLE: StringName = &"ErrorLabel"

var settings: GameSettings = null
var port: int = NetPeers.DEFAULT_PORT
## Puts a text on the clipboard. Tests replace it.
var copy: Callable = DisplayServer.clipboard_set

# The status line's look when it is not an error: paper's, or the run's.
var _calm_style: StringName = &"PanelLabel"

@onready var steps: Label = %Steps
@onready var field: LineEdit = %Address
@onready var copy_button: Button = %Copy
@onready var help: Label = %Help
@onready var status: Label = %Status
@onready var back_button: Button = %Back


func _ready() -> void:
	help.text = HELP
	copy_button.pressed.connect(give)
	field.text_submitted.connect(func(_text: String) -> void: give())
	back_button.pressed.connect(back_requested.emit)
	PadKeyboard.serve(field, PadKeyboard.Kind.ADDRESS, ASKS)


## The steps for the port this host opened and this computer's address at home ("" when unknown).
func bind(source: GameSettings, open_port: int, home_address: String) -> void:
	settings = source
	port = open_port if open_port > 0 else NetPeers.DEFAULT_PORT
	_calm_style = status.theme_type_variation
	var router: String = USUAL_ROUTER if home_address.is_empty() else home_address.get_slice(".", 0) + "." + home_address.get_slice(".", 1) + "." + home_address.get_slice(".", 2) + ".1"
	steps.text = Habla.t(STEPS) % [router, port, home_address if not home_address.is_empty() else Habla.t(THIS_COMPUTER)]
	field.text = settings.public_address if settings != null else ""
	(field if field.text.is_empty() else copy_button).grab_focus()


## Checks the address written, keeps it and copies the invitation. False, saying why, when a friend
## outside could not use it.
func give() -> bool:
	var read: Dictionary = NetPeers.read_address(field.text)
	var address: String = read["address"]
	var wrong: String = ""
	if read["slip"] == NetPeers.Slip.BLANK:
		wrong = BLANK
	elif read["slip"] != NetPeers.Slip.NONE or address.contains(":"):
		wrong = WRONG
	elif NetPeers.is_home_address(address):
		wrong = INSIDE
	if not wrong.is_empty():
		_say(wrong, ERROR_STYLE)
		return false
	# A router may give the game another port on the outside; the one written wins.
	var outside: int = read["port"] if read["has_port"] else port
	field.text = NetPeers.spoken_address(address, read["port"]) if read["has_port"] else address
	if settings != null:
		settings.public_address = field.text
		settings.save()
	copy.call(NetPeers.invitation(NetPeers.spoken_address(address, outside)))
	_say(COPIED, _calm_style)
	return true


func _say(text: String, style: StringName) -> void:
	status.text = text
	status.theme_type_variation = style


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
