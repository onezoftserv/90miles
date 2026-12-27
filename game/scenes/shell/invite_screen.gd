class_name InviteScreen
extends Control
## la-invitacion (ui-shell "Inviting from another house"): how a friend who is not in the host's house
## gets in. abrir-por-internet: one press has the router let them in. toc-toc: where it will not, the friend's
## answer is pasted here and the two games call each other. Either way one press copies a whole invitation to
## send. The address the host writes is kept on this computer. Opened from the host's lobby and, in a run, from
## its menu; never in solo.

signal back_requested

const STEPS: String = "1. Busca en internet «cuál es mi IP» y escríbela aquí. Cambia a veces.\n2. Copia la invitación y mándala.\n3. ¿Alguien no entra? Que te mande el «Toc, toc» que le da su juego. Cópialo y dale a «Pegar toc, toc»."
## Where most routers answer when this computer's address does not tell; and what this computer is called
## when it has no address of its own to show.
const USUAL_ROUTER: String = "192.168.1.1"
const THIS_COMPUTER: String = "esta computadora"
const HELP: String = "Si Windows pregunta por la red, dale permiso al juego. Para abrirlo a mano: el puerto UDP %d para %s, en la página de tu router, que suele ser %s."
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
	RouterPort.State.NO_ROUTER: "El router no contesta: puede que tenga eso apagado (se llama UPnP). No importa, hay otra manera:",
	RouterPort.State.REFUSED: "El router dijo que no. No importa, hay otra manera:",
	RouterPort.State.SHARED: "Tu router está detrás de otro: el de tu compañía, o uno que comparten varias casas. Abrir este no basta, pero hay otra manera:",
}
const OPEN_BLIND: String = "Abierto, pero el router no dice tu IP pública. Busca en internet «cuál es mi IP» y escríbela aquí."
## What Windows does with the game, by WindowsDoor.State, where there is something to say.
const WINDOWS_LINES: Dictionary[int, String] = {
	WindowsDoor.State.SHUT: "Windows no deja entrar a nadie a este juego. Ve a «Permitir una aplicación a través del firewall» y marca las dos casillas de 90 Millas.",
	WindowsDoor.State.SOME: "Windows deja entrar a tus amigos en unas redes y en otras no. Si no entra nadie, ve a «Permitir una aplicación a través del firewall» y marca las dos casillas de 90 Millas.",
}
## toc-toc: what became of the friend's message, by HostCalls.State.
const CALL_LINES: Dictionary[int, String] = {
	HostCalls.State.CALLING: "Llamando a la otra casa. Que allá no cierren la ventana: suele ser un segundo, pero hay routers que tardan tres minutos.",
	HostCalls.State.INSIDE: "Ya está adentro.",
	HostCalls.State.UNANSWERED: "Nadie contesta. Que allá le den a «Volver», revisen su IP, le pregunten a su router y te manden otro «Toc, toc». Si ni así, que hospede alguien más.",
}
const NO_KNOCK: String = "Ahí no hay ningún «Toc, toc» entero. Copia todo el mensaje, o que te lo manden otra vez."
const THAT_INVITES: String = "Eso es una invitación. Aquí va el «Toc, toc» que te manden."
const SAME_ADDRESS: String = "Esa casa tiene tu misma dirección. Si es la tuya, manda la primera invitación, la de «Hospedar partida»."
## The same where this computer's address at home is known: in a run there is no first invitation to copy.
const SAME_ADDRESS_HERE: String = "Esa casa tiene tu misma dirección. Si es la tuya, que escriban %s en «Unirse»."
const ERROR_STYLE: StringName = &"ErrorLabel"

var settings: GameSettings = null
var port: int = NetPeers.DEFAULT_PORT
## Puts a text on the clipboard, and reads what is there. Tests replace them.
var copy: Callable = DisplayServer.clipboard_set
var clipboard: Callable = DisplayServer.clipboard_get
var windows := WindowsDoor.new()

var _router: RouterPort = null
var _calls: HostCalls = null
# The house this window called last.
var _house: HostCalls.House = null
# un-no-tambien-se-oye: the house of which it was said that nobody answers.
var _unanswered: HostCalls.House = null
# The router was asked and has not answered yet.
var _asking: bool = false
# What the field said before the last change, and when the router was asked.
var _text_before: String = ""
var _text_asked: String = ""
# This computer's address at home, "" when unknown.
var _home_address: String = ""
# The status line's look when it is not an error: paper's, or the run's.
var _calm_style: StringName = &"PanelLabel"

@onready var router_line: Label = %RouterLine
@onready var router_button: Button = %Router
@onready var windows_line: Label = %WindowsLine
@onready var windows_button: Button = %Windows
@onready var steps: Label = %Steps
@onready var field: LineEdit = %Address
@onready var copy_button: Button = %Copy
@onready var knock_button: Button = %Knock
@onready var help: Label = %Help
@onready var status: Label = %Status
@onready var back_button: Button = %Back


func _ready() -> void:
	MenuLook.keep_rows(self)
	steps.text = STEPS
	copy_button.pressed.connect(give)
	knock_button.pressed.connect(take_knock)
	router_button.pressed.connect(_on_router_pressed)
	windows_button.pressed.connect(WindowsDoor.open_its_page)
	windows.changed.connect(_show_windows)
	field.text_submitted.connect(func(_text: String) -> void: give())
	field.text_changed.connect(_on_text_changed)
	back_button.pressed.connect(back_requested.emit)
	NetManager.turned_away.connect(_on_turned_away)
	PadKeyboard.serve(field, PadKeyboard.Kind.ADDRESS, ASKS)
	_show_windows()


func _process(_delta: float) -> void:
	windows.poll()


func _exit_tree() -> void:
	windows.finish()


# Back from Windows' own page: it may let the game through now.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready():
		windows.look()


## The steps for the port this host opened and this computer's address at home ("" when unknown).
func bind(source: GameSettings, open_port: int, home_address: String) -> void:
	settings = source
	port = open_port if open_port > 0 else NetPeers.DEFAULT_PORT
	_home_address = home_address
	_calm_style = status.theme_type_variation
	var router: String = USUAL_ROUTER if home_address.is_empty() else home_address.get_slice(".", 0) + "." + home_address.get_slice(".", 1) + "." + home_address.get_slice(".", 2) + ".1"
	help.text = Habla.t(PhoneNet.HELP if TouchNames.on else HELP) % [port, home_address if not home_address.is_empty() else Habla.t(PhoneNet.THIS_PHONE if TouchNames.on else THIS_COMPUTER), router]
	_write(settings.public_address if settings != null else "")
	windows.look()
	_calls = NetManager.backend.host_calls() if NetManager.backend != null else null
	knock_button.visible = _calls != null
	if _calls != null and not _calls.changed.is_connected(_show_call):
		_calls.changed.connect(_show_call)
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
		_text_asked = field.text
		_router.open(port)


# The steps by hand are for whoever has not got the router to do it.
func _show_router() -> void:
	var now: RouterPort.State = _router.state
	var open: bool = now == RouterPort.State.OPEN
	# It answers seconds after the press, when nobody may be looking.
	if _asking and now != RouterPort.State.ASKING and now != RouterPort.State.CLOSED:
		MenuSounds.say(MenuSoundTuning.Said.DONE if open else MenuSoundTuning.Said.REFUSED)
		# A router that opens nothing may still know this house's address. By now they may have written it themselves,
		# or it was there already with the port they opened by hand.
		if not open and not _router.told_address.is_empty() and field.text == _text_asked and NetPeers.read_address(field.text)["address"] != _router.told_address:
			_write(_router.told_address)
	_asking = now == RouterPort.State.ASKING
	router_line.text = OPEN_BLIND if open and _router.address.is_empty() else ROUTER_LINES[now]
	router_button.text = CLOSE_IT if open else OPEN_IT
	router_button.disabled = now == RouterPort.State.ASKING
	steps.visible = not open
	_show_help()
	if not open:
		return
	if not _router.address.is_empty():
		_write(_router.address if _router.outside_port == port else NetPeers.spoken_address(_router.address, _router.outside_port))
	(field if field.text.is_empty() else copy_button).grab_focus()


func _show_windows() -> void:
	var held: bool = windows_button.has_focus()
	windows_line.visible = WINDOWS_LINES.has(windows.state)
	windows_line.text = WINDOWS_LINES.get(windows.state, "")
	windows_button.visible = windows_line.visible
	_show_help()
	# Back from Windows' page with the game let through: the button that was pressed is gone.
	if held and not windows_button.visible:
		(field if field.text.is_empty() else copy_button).grab_focus()


# How to open it by hand is for whoever has not got the router to do it. What to do with Windows goes first, and the
# window has no room for both.
func _show_help() -> void:
	help.visible = not windows_line.visible and (_router == null or _router.state != RouterPort.State.OPEN)


## What is wrong with `text` as the public address of a house, "" when nothing is.
static func wrong_with(text: String) -> String:
	var read: Dictionary = NetPeers.read_address(text)
	var address: String = read["address"]
	if read["slip"] == NetPeers.Slip.BLANK:
		return BLANK
	if read["slip"] != NetPeers.Slip.NONE or address.contains(":"):
		return WRONG
	return INSIDE if NetPeers.is_home_address(address) else ""


## Checks the address written, keeps it and copies the invitation. False, saying why, when a friend
## outside could not use it.
func give() -> bool:
	var wrong: String = wrong_with(field.text)
	if not wrong.is_empty():
		_refuse(wrong)
		return false
	var read: Dictionary = NetPeers.read_address(field.text)
	var address: String = read["address"]
	# A router may give the game another port on the outside; the one written wins.
	var outside: int = port
	if read["has_port"]:
		outside = read["port"]
	elif _router != null and _router.state == RouterPort.State.OPEN:
		outside = _router.outside_port
	_write(NetPeers.spoken_address(address, read["port"]) if read["has_port"] else address)
	if settings != null:
		settings.public_address = field.text
		settings.save()
	copy.call(NetPeers.invitation(NetPeers.spoken_address(address, outside), _word(address, outside)))
	_say(COPIED, _calm_style)
	return true


# toc-toc: the house's word goes along only where it says more than the address: a computer with IPv6.
func _word(address: String, outside: int) -> String:
	var six: PackedStringArray = NetManager.backend.own_six() if NetManager.backend != null else PackedStringArray()
	return HouseNote.of(HouseNote.Kind.INVITES, address, six, outside).word() if NetPeers.is_ip(address) and not six.is_empty() else ""


## toc-toc: takes the friend's message out of what was copied and has their house called. False, saying why,
## when there is none in it.
func take_knock() -> bool:
	var copied: String = clipboard.call()
	var note: HouseNote = HouseNote.find(copied)
	if note == null or note.kind != HouseNote.Kind.KNOCKS:
		_refuse(NO_KNOCK if note == null and NetPeers.find_address(copied).is_empty() else THAT_INVITES)
		return false
	_call(note)
	return true


func _call(note: HouseNote) -> void:
	_house = _calls.add(note)
	_show_call()


# Pasted into the field, the friend's message is taken all the same, and the address that was there stays.
func _on_text_changed(text: String) -> void:
	var note: HouseNote = HouseNote.find(text) if _calls != null else null
	if note == null or note.kind != HouseNote.Kind.KNOCKS:
		_text_before = text
		return
	_write(_text_before)
	field.caret_column = field.text.length()
	_call(note)


func _write(text: String) -> void:
	field.text = text
	_text_before = text


# Two games behind one router seldom reach each other by its public address, however long they call.
func _show_call() -> void:
	if _house == null or not _calls.houses.has(_house):
		return
	var same: bool = not _house.note.four.is_empty() and _house.note.four == NetPeers.read_address(field.text)["address"]
	if not same or _house.state == HostCalls.State.INSIDE:
		_say(CALL_LINES[_house.state], _calm_style)
		# un-no-tambien-se-oye: three minutes after the press, when nobody may be looking. Only with the words to read.
		if _house.state == HostCalls.State.UNANSWERED and _unanswered != _house:
			_unanswered = _house
			MenuSounds.say(MenuSoundTuning.Said.NO_ANSWER)
	else:
		_say(SAME_ADDRESS if _home_address.is_empty() else Habla.t(SAME_ADDRESS_HERE) % NetPeers.spoken_address(_home_address, port), _calm_style)


# They got as far as the game, which would not have them: "adentro" would be no more than the half of it.
func _on_turned_away(reason: NetFailure.Reason, who: String) -> void:
	_say(NetFailure.turned_away_line(reason, who), ERROR_STYLE)


func _refuse(why: String) -> void:
	_say(why, ERROR_STYLE)
	MenuSounds.say(MenuSoundTuning.Said.REFUSED)


func _say(text: String, style: StringName) -> void:
	status.text = text
	status.theme_type_variation = style


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
