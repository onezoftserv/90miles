class_name TocTocScreen
extends Control
## toc-toc (ui-shell "Toc, toc"): the way in for a friend whom the host's router does not let in. One press
## asks this house's own router (its address, and a port while they play); another copies the message for the
## host, and from then on the game knocks and waits until the host has pasted it. Opened by the join screen after
## a public address did not answer. Nothing is asked of anybody before a press.

## The message is on its way: whoever joins does it at this target, which waits for the host.
signal target_requested(target: NetJoinTarget)
signal back_requested

const WHY: String = "Un router no le abre a cualquiera, pero sí a quien él llamó primero. Así que los dos juegos se llaman a la vez, y cada router se cree que fue idea suya."
const STEPS: String = "1. Tu IP pública: que la diga tu router, o búscala en internet («cuál es mi IP») y escríbela aquí.\n2. Copia el «Toc, toc», mándaselo solo a quien hospeda y espera sin cerrar esta ventana. En cuanto lo pegue, entras."
const ASK_ROUTER: String = "Preguntarle a mi router"
const COPY_TEXT: String = "Copiar toc, toc"
const SEND_TEXT: String = "Mandar toc, toc"
## What the window says of this house's router, by RouterPort.State.
const ROUTER_LINES: Dictionary[int, String] = {
	RouterPort.State.CLOSED: "Un toque: el juego le pregunta tu IP y le pide que le abra a la otra casa mientras jueguen.",
	RouterPort.State.ASKING: "Hablando con tu router... Puede tardar unos segundos.",
	RouterPort.State.OPEN: "Tu router dijo que sí.",
	RouterPort.State.NO_ROUTER: "Tu router no contesta. No importa: con tu IP basta.",
	RouterPort.State.REFUSED: "Tu router dijo que no. No importa: con tu IP basta.",
	RouterPort.State.SHARED: "Tu router está detrás de otro. Busca tu IP y prueba: a veces entra y a veces no.",
}
const WAITING: String = "Copiado. Mándaselo a quien hospeda y espera aquí: en cuanto lo pegue, entras. Sirve diez minutos. Si Windows pregunta por la red, dale permiso."
const NO_DOOR: String = "No se pudo abrir un puerto. Prueba otra vez."
const ERROR_STYLE: StringName = &"ErrorLabel"
const STATUS_STYLE: StringName = &"PanelLabel"

var settings: GameSettings = null
## Puts a text on the clipboard. Tests replace it.
var copy: Callable = DisplayServer.clipboard_set

# What the host's invitation said, and how the join is called on the screen.
var _host_house: HouseNote = null
var _shown_label: String = ""
var _door: FriendDoor = null
var _router: RouterPort = null
var _asking: bool = false
# The message was copied and the host is waited for.
var _is_waiting: bool = false
# What the field said when the router was asked, and whether it had opened for the last message.
var _text_asked: String = ""
var _was_opened: bool = false

@onready var router_line: Label = %RouterLine
@onready var router_button: Button = %Router
@onready var steps: Label = %Steps
@onready var field: LineEdit = %Address
@onready var copy_button: Button = %Copy
@onready var status: Label = %Status
@onready var back_button: Button = %Back


func _ready() -> void:
	MenuLook.keep_rows(self)
	(%Why as Label).text = WHY
	steps.text = STEPS
	copy_button.text = COPY_TEXT
	router_button.text = ASK_ROUTER
	copy_button.pressed.connect(give)
	router_button.pressed.connect(_on_router_pressed)
	field.text_submitted.connect(func(_text: String) -> void: give())
	back_button.pressed.connect(back_requested.emit)
	PadKeyboard.serve(field, PadKeyboard.Kind.ADDRESS, InviteScreen.ASKS)


## `host_house` is where the host lives and `shown_label` what the player knows it by.
func bind(source: GameSettings, host_house: HouseNote, shown_label: String) -> void:
	settings = source
	_host_house = host_house
	_shown_label = shown_label
	# Without the port of a game hosted from here.
	field.text = NetPeers.read_address(settings.public_address)["address"] if settings != null else ""
	_router = NetManager.backend.router_port() if NetManager.backend != null else null
	router_line.visible = _router != null
	router_button.visible = _router != null
	if _router == null:
		(field if field.text.is_empty() else copy_button).grab_focus()
		return
	_router.changed.connect(_show_router)
	_show_router()
	(router_button if router_button.visible else copy_button).grab_focus()


## A phone may have found a Wi-Fi, or lost it, since the window opened (PhoneFrame asks every few seconds).
func look_again() -> void:
	if _router != null:
		_show_router()


## Shuts what this window opened: this computer's port and the router's.
func shut() -> void:
	if _router != null and _router.changed.is_connected(_show_router):
		_router.changed.disconnect(_show_router)
	if _router != null:
		_router.close()
	if _door != null:
		_door.close()
	_door = null


func _on_router_pressed() -> void:
	if not _has_door():
		return
	_say("", false)
	_text_asked = field.text
	_router.open(_door.port)


# The door's port is chosen at the first press, so a window that was only looked at opens none.
func _has_door() -> bool:
	if _door == null or not _door.is_open():
		_door = FriendDoor.open(_host_house)
	if _door == null:
		_refuse(NO_DOOR)
	return _door != null


func _show_router() -> void:
	var now: RouterPort.State = _router.state
	var answered: bool = _asking and now != RouterPort.State.ASKING and now != RouterPort.State.CLOSED
	_asking = now == RouterPort.State.ASKING
	# toc-toc-en-el-telefono: a phone on its company's network has no router to ask, and there a knock seldom gets through.
	var is_by_data: bool = TouchNames.on and (_router.networks.call() as PackedStringArray).is_empty()
	if is_by_data and router_button.has_focus():
		copy_button.grab_focus()
	router_button.visible = not is_by_data
	router_line.text = PhoneNet.BY_DATA if is_by_data else ROUTER_LINES[now]
	router_button.disabled = _asking or _is_waiting or now == RouterPort.State.OPEN
	copy_button.disabled = _asking
	if not answered:
		return
	MenuSounds.say(MenuSoundTuning.Said.DONE if now == RouterPort.State.OPEN else MenuSoundTuning.Said.REFUSED)
	# It takes seconds, and by then they may be writing the address themselves.
	if not _router.told_address.is_empty() and field.text == _text_asked:
		field.text = _router.told_address
	var on: Control = get_viewport().gui_get_focus_owner()
	if on == null or on == router_button:
		(field if field.text.is_empty() else copy_button).grab_focus()


## Checks this house's address, copies the message for the host and starts to wait. False, saying why, when it
## cannot be the one others see.
func give() -> bool:
	if copy_button.disabled:
		return false
	var address: String = NetPeers.read_address(field.text)["address"]
	var wrong: String = InviteScreen.wrong_with(field.text)
	if wrong.is_empty() and not NetPeers.is_ip(address):
		wrong = InviteScreen.WRONG
	if not wrong.is_empty():
		_refuse(wrong)
		return false
	if _is_waiting:
		copy.call(NetPeers.knock(_door.note.word()))
		return true
	if not _has_door():
		return false
	field.text = address
	if settings != null and NetPeers.read_address(settings.public_address)["address"] != address:
		settings.public_address = address
		settings.save()
	var opened: bool = _router != null and _router.state == RouterPort.State.OPEN
	_door.write(address, _router.outside_port if opened else 0, NetManager.backend.own_six())
	copy.call(NetPeers.knock(_door.note.word()))
	_is_waiting = true
	field.editable = false
	router_button.disabled = true
	_was_opened = opened
	_say(WAITING, false)
	# Pressed again it copies the same message; "Volver" would throw away the one just sent.
	copy_button.grab_focus()
	var target := NetJoinTarget.at_door(_door, _shown_label)
	target.by_router = opened
	target_requested.emit(target)
	return true


## The wait is over and nobody came for this friend: `text` says why, and another message can be sent.
func show_failed(text: String) -> void:
	_is_waiting = false
	_door = null
	field.editable = true
	_say(text, true)
	if _router != null:
		_show_router()
	# The next message goes by another port: a router that opened for this one has to be asked again.
	(router_button if _was_opened and router_button.visible else copy_button).grab_focus()


func _refuse(why: String) -> void:
	_say(why, true)
	MenuSounds.say(MenuSoundTuning.Said.REFUSED)


func _say(text: String, error: bool) -> void:
	status.text = text
	status.theme_type_variation = ERROR_STYLE if error else STATUS_STYLE


# Every way out of a phone's game may end in one back too many, so each one is warned of.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and TouchNames.on and _is_waiting:
		_say(WAITING, false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		# toc-toc-en-el-telefono: one back too many on the way from the chat would throw away the message just sent.
		if TouchNames.on and _is_waiting and status.text != PhoneNet.STILL_WAITING:
			_say(PhoneNet.STILL_WAITING, false)
		else:
			back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
