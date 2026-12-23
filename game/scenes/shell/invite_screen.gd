class_name InviteScreen
extends Control
## la-invitacion (ui-shell "Inviting from another house"): how a friend who is not in the host's house
## gets in: the port to open in the router, the public address to look up, and one press that copies a
## whole invitation to send. abrir-por-internet: or one press that has the router do both. The address the
## host writes is kept on this computer. Opened from the host's lobby and, in a run, from its menu; never
## in solo.

signal back_requested

const STEPS: String = "1. Abre la página de tu router en el navegador (suele ser %s) y abre el puerto UDP %d para %s.\n2. Busca en internet «cuál es mi IP» y escríbela aquí. Cambia a veces."
## Where most routers answer when this computer's address does not tell; and what this computer is called
## when it has no address of its own to show.
const USUAL_ROUTER: String = "192.168.1.1"
const THIS_COMPUTER: String = "esta computadora"
const HELP: String = "Si Windows pregunta por la red, dale permiso al juego. ¿No entra nadie? Que hospede alguien más: hay casas donde no se puede."
const ASKS: String = "Tu IP pública"
const COPIED: String = "Copiada. Mándasela a tu gente: se pega entera en «Unirse»."
const BLANK: String = "Escribe tu IP pública, la que sale al buscar «cuál es mi IP»."
const WRONG: String = "Esa dirección no está bien escrita. Son cuatro números con puntos, como 203.0.113.5."
const INSIDE: String = "Esa dirección solo sirve dentro de tu casa. Busca «cuál es mi IP»."
const OPEN_IT: String = "Abrir por internet"
const CLOSE_IT: String = "Cerrar por internet"
const OFFER: String = "Un toque: el juego le pide al router que deje entrar a tus amigos, y lo cierra cuando acabe la partida."
## What the window says of the router, by RouterPort.State.
const ROUTER_LINES: Dictionary[int, String] = {
	RouterPort.State.CLOSED: OFFER,
	RouterPort.State.ASKING: "Hablando con tu router... Puede tardar unos segundos.",
	RouterPort.State.OPEN: "Abierto. Copia la invitación y mándala. Se cierra cuando acabe la partida.",
	RouterPort.State.NO_ROUTER: "El router no contesta: puede que tenga eso apagado (se llama UPnP). A mano:",
	RouterPort.State.REFUSED: "El router dijo que no. A mano:",
	RouterPort.State.SHARED: "Tu compañía de internet comparte una misma dirección entre varias casas. Desde aquí no se puede: que hospede alguien más.",
}
const OPEN_BLIND: String = "Abierto, pero el router no dice tu IP pública. Busca en internet «cuál es mi IP» y escríbela aquí."
const ERROR_STYLE: StringName = &"ErrorLabel"

var settings: GameSettings = null
var port: int = NetPeers.DEFAULT_PORT
## Puts a text on the clipboard. Tests replace it.
var copy: Callable = DisplayServer.clipboard_set

var _router: RouterPort = null
# The router was asked and has not answered yet.
var _asking: bool = false
# The status line's look when it is not an error: paper's, or the run's.
var _calm_style: StringName = &"PanelLabel"

@onready var router_line: Label = %RouterLine
@onready var router_button: Button = %Router
@onready var steps: Label = %Steps
@onready var field: LineEdit = %Address
@onready var copy_button: Button = %Copy
@onready var help: Label = %Help
@onready var status: Label = %Status
@onready var back_button: Button = %Back


func _ready() -> void:
	MenuLook.keep_rows(self)
	help.text = HELP
	copy_button.pressed.connect(give)
	router_button.pressed.connect(_on_router_pressed)
	field.text_submitted.connect(func(_text: String) -> void: give())
	back_button.pressed.connect(back_requested.emit)
	PadKeyboard.serve(field, PadKeyboard.Kind.ADDRESS, ASKS)


## The steps for the port this host opened and this computer's address at home ("" when unknown).
func bind(source: GameSettings, open_port: int, home_address: String) -> void:
	settings = source
	port = open_port if open_port > 0 else NetPeers.DEFAULT_PORT
	_calm_style = status.theme_type_variation
	var router: String = USUAL_ROUTER if home_address.is_empty() else home_address.get_slice(".", 0) + "." + home_address.get_slice(".", 1) + "." + home_address.get_slice(".", 2) + ".1"
	steps.text = Habla.t(STEPS) % [router, port, home_address if not home_address.is_empty() else Habla.t(PhoneNet.THIS_PHONE if TouchNames.on else THIS_COMPUTER)]
	field.text = settings.public_address if settings != null else ""
	_router = NetManager.backend.router_port() if NetManager.backend != null else null
	router_button.visible = _router != null
	router_line.visible = _router != null
	if _router == null:
		(field if field.text.is_empty() else copy_button).grab_focus()
		return
	if not _router.changed.is_connected(_show_router):
		_router.changed.connect(_show_router)
	router_button.grab_focus()
	_show_router()


func _on_router_pressed() -> void:
	if _router.state == RouterPort.State.OPEN:
		_router.close()
	else:
		_say("", _calm_style)
		_router.open(port)


# The steps by hand are for whoever has not got the router to do it.
func _show_router() -> void:
	var now: RouterPort.State = _router.state
	var open: bool = now == RouterPort.State.OPEN
	# It answers seconds after the press, when nobody may be looking.
	if _asking and now != RouterPort.State.ASKING and now != RouterPort.State.CLOSED:
		MenuSounds.say(MenuSoundTuning.Said.DONE if open else MenuSoundTuning.Said.REFUSED)
	_asking = now == RouterPort.State.ASKING
	router_line.text = OPEN_BLIND if open and _router.address.is_empty() else ROUTER_LINES[now]
	router_button.text = CLOSE_IT if open else OPEN_IT
	router_button.disabled = now == RouterPort.State.ASKING
	steps.visible = not open and now != RouterPort.State.SHARED
	if not open:
		return
	if not _router.address.is_empty():
		field.text = _router.address if _router.outside_port == port else NetPeers.spoken_address(_router.address, _router.outside_port)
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
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return false
	# A router may give the game another port on the outside; the one written wins.
	var outside: int = port
	if read["has_port"]:
		outside = read["port"]
	elif _router != null and _router.state == RouterPort.State.OPEN:
		outside = _router.outside_port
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
