class_name JoinScreen
extends Control
## ui-shell "Join screen": the host's address with an optional :port (7777 by default), or the whole
## invitation the host sent, pasted (la-invitacion). A bad
## address is refused here, before anything connects. A join from outside the game shows its
## target's label, which cannot be edited while it connects; a failure shows the reason's line and
## the screen stays open for another try. "Volver" asks the shell, which cancels a join under way.
## toc-toc: a public address that does not answer has another way in, in a window of its own.

signal connect_requested(address: String, port: int)
signal back_requested
## toc-toc: a join at a target that is no address yet, and the friend who gives up waiting there.
signal target_requested(target: NetJoinTarget)
signal target_given_up

const CONNECTING: String = "Conectando…"
const ASKS: String = "IP de quien hospeda"
const FAILED: String = "No se pudo conectar."
## quien-toca: nobody answers where this copy was playing until the host left.
const NOT_OPEN_YET: String = "Quien hospeda no contesta. Si la partida sigue abierta, dale a «Conectar» otra vez ya. Si se cerró, espera a que la abra."
## toc-toc: the same, for who came in by "Toc, toc": the host still calls at their door.
const NOT_BACK_YET: String = "La conexión no ha vuelto. Si la partida sigue abierta, dale a «Conectar» otra vez: entras por donde mismo entraste."
## palabra-de-balsero: the port on the router closes with the game, so one opened again asks for the button again.
const PORT_AGAIN: String = "Si la abrió de nuevo, que le dé otra vez a «Abrir por internet»."
## palabra-de-balsero: an address of a house this copy is not in now, as when it hopped to the phone's data.
const SAME_NET: String = "Antes mira tu red: tiene que ser la misma que la de quien hospeda."
## The failures that only mean that nobody answered.
const SILENCES: Array[NetFailure.Reason] = [NetFailure.Reason.UNREACHABLE, NetFailure.Reason.TIMED_OUT,
		NetFailure.Reason.HOME_ADDRESS, NetFailure.Reason.NO_ANSWER_OUTSIDE]
## la-invitacion: "Pegar" with no address in what was copied.
const NOTHING_TO_PASTE: String = "No hay ninguna dirección copiada. Copia la invitación que te mandaron."
const KNOCK_SCENE: PackedScene = preload("res://scenes/shell/toc_toc_screen.tscn")
## toc-toc: a friend's message, pasted where the host's goes.
const THAT_KNOCKS: String = "Ese «Toc, toc» lo pega quien hospeda, en «Desde otra casa». Aquí va su invitación."
## What to fix in a typed address, by NetPeers.Slip.
const SLIPS: Dictionary[int, String] = {
	NetPeers.Slip.BLANK: "Pega la invitación o escribe la IP de quien hospeda.",
	NetPeers.Slip.PORT: "El puerto debe ser un número del 1 al 65535.",
	NetPeers.Slip.ADDRESS: "Esa dirección no está bien escrita. Una IP son cuatro números con puntos, como 192.168.1.20.",
}
## The status line's looks: a failure in cream on a red band, anything else as panel text
## (ui-shell "Menu windows"; hud-window-kit design D10).
const ERROR_STYLE: StringName = &"ErrorLabel"
const STATUS_STYLE: StringName = &"PanelLabel"

## toc-toc: the window with the other way in, while it is open. Its settings keep this house's address.
var knock_screen: TocTocScreen = null
var settings: GameSettings = null

# What the last invitation pasted said of the host's house, or null for an address alone.
var _house: HouseNote = null

@onready var address_field: LineEdit = %Address
## Reads the clipboard. Tests replace it.
var clipboard: Callable = DisplayServer.clipboard_get

@onready var paste_button: Button = %Paste
@onready var connect_button: Button = %Connect
@onready var knock_button: Button = %Knock
@onready var back_button: Button = %Back
@onready var status: Label = %Status
@onready var panel: Control = %Panel


## {address, port, error}: error is "" when the address can be tried.
static func parse_address(text: String) -> Dictionary:
	var read: Dictionary = NetPeers.read_address(text)
	return {"address": read["address"], "port": read["port"], "error": SLIPS.get(read["slip"], "")}


func _ready() -> void:
	MenuLook.keep_rows(self)
	connect_button.pressed.connect(_try)
	paste_button.pressed.connect(paste)
	knock_button.pressed.connect(ask_knock)
	address_field.text_changed.connect(_on_text_changed)
	address_field.text_submitted.connect(func(_text: String) -> void: _try())
	back_button.pressed.connect(back_requested.emit)
	PadKeyboard.serve(address_field, PadKeyboard.Kind.ADDRESS, ASKS)
	address_field.select_all_on_focus = true
	address_field.grab_focus()


## letras-con-el-mando: the field opens with the address tried last, ready to be written over. With a
## gamepad "Conectar" is the one under A, since joining the same friend again is what it is mostly for.
func remember(address: String) -> void:
	address_field.text = address
	if address.is_empty():
		return
	_house = HouseNote.find(settings.last_house) if settings != null else null
	address_field.select_all()
	if InputLabels.current == InputLabels.Device.GAMEPAD:
		connect_button.grab_focus()


## la-invitacion: takes the address out of what was copied, the whole invitation or only the address, and
## leaves "Conectar" one press away.
func paste() -> void:
	if paste_button.disabled:
		return
	var copied: String = String(clipboard.call()).strip_edges()
	if _is_knock(copied):
		_show_status(THAT_KNOCKS, true)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	var read: Dictionary = NetPeers.read_address(copied)
	if read["slip"] != NetPeers.Slip.NONE:
		_show_status(NOTHING_TO_PASTE, true)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	_keep_house(copied)
	address_field.text = _held_address(copied)
	_show_status("", false)
	connect_button.grab_focus()


# An invitation pasted into the field itself leaves only its address there.
func _on_text_changed(text: String) -> void:
	knock_button.visible = false
	var held: String = _held_address(text)
	if held != text:
		_keep_house(text)
		address_field.text = held
		address_field.caret_column = held.length()


# The house's own word goes with the address the shell keeps once it is tried: another evening nobody pastes it again.
func _keep_house(text: String) -> void:
	_house = HouseNote.find(text)
	if settings != null:
		settings.last_house = _house.word() if _house != null else ""


static func _held_address(text: String) -> String:
	var note: HouseNote = HouseNote.find(text)
	var held: String = NetPeers.find_address(text) if note != null or text.strip_edges().contains(" ") else ""
	if held.is_empty() and note != null and note.kind == HouseNote.Kind.INVITES:
		held = NetPeers.spoken_address(note.four, note.port)
	return held if not held.is_empty() else text


static func _is_knock(text: String) -> bool:
	var note: HouseNote = HouseNote.find(text)
	return note != null and note.kind == HouseNote.Kind.KNOCKS


## toc-toc: opens the other way in to the host whose address is written.
func ask_knock() -> void:
	var read: Dictionary = NetPeers.read_address(address_field.text)
	if knock_screen != null or read["slip"] != NetPeers.Slip.NONE or not NetPeers.is_ip(read["address"]):
		return
	var address: String = read["address"]
	# A port written by hand wins over the one the invitation told.
	var house: HouseNote = _house if _house != null and _house.four == address and _house.port == int(read["port"]) else null
	if house == null:
		house = HouseNote.of(HouseNote.Kind.INVITES, address, PackedStringArray(), read["port"])
	knock_screen = KNOCK_SCENE.instantiate() as TocTocScreen
	add_child(knock_screen)
	MenuLook.hold_behind(panel, true)
	knock_screen.back_requested.connect(_on_knock_closed)
	knock_screen.target_requested.connect(target_requested.emit)
	knock_screen.bind(settings, house, NetPeers.spoken_address(address, read["port"]))


func _on_knock_closed() -> void:
	if knock_screen == null:
		return
	knock_screen.shut()
	knock_screen.queue_free()
	knock_screen = null
	MenuLook.hold_behind(panel, false)
	target_given_up.emit()
	_show_status("", false)
	knock_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


## los-menus-contestan: how a join that fails is heard: an engaged tone, the line that drops, or a no to what is
## no address. quien-toca-se-oye: and to a copy of the game that is not the host's: there somebody did answer.
static func said_of(reason: NetFailure.Reason) -> MenuSoundTuning.Said:
	match reason:
		NetFailure.Reason.NAME_UNKNOWN, NetFailure.Reason.INVALID_TARGET, NetFailure.Reason.VERSION_DIFFERS, NetFailure.Reason.BUILD_DIFFERS:
			return MenuSoundTuning.Said.REFUSED
		NetFailure.Reason.JOIN_DROPPED, NetFailure.Reason.HOST_LEFT:
			return MenuSoundTuning.Said.DROPPED
	return MenuSoundTuning.Said.NO_ANSWER


## The join failed: `text` is the reason's line (FAILED when blank). The field can be edited again
## and "Conectar" tries again. `was_in`: this copy was in that game a while ago and may be again.
func show_failed(text: String = FAILED, reason: NetFailure.Reason = NetFailure.Reason.NONE, was_in: bool = false) -> void:
	MenuSounds.say(said_of(reason))
	if knock_screen != null:
		knock_screen.show_failed(text if not text.is_empty() else FAILED)
		return
	_show_status(text if not text.is_empty() else FAILED, true)
	address_field.editable = true
	connect_button.disabled = false
	paste_button.disabled = false
	knock_button.visible = reason == NetFailure.Reason.NO_ANSWER_OUTSIDE
	# One press tries again; the field is a step up for another address.
	(knock_button if knock_button.visible and not was_in else connect_button).grab_focus()


## A join from outside the game: the field shows the target's `label` and cannot be edited, and
## the status reads CONNECTING, until it fails or the lobby or run shows.
func show_connecting(label: String) -> void:
	address_field.text = label
	address_field.editable = false
	connect_button.disabled = true
	paste_button.disabled = true
	back_button.grab_focus()
	_show_status(CONNECTING, false)


func _try() -> void:
	if connect_button.disabled:
		return
	knock_button.visible = false
	if _is_knock(address_field.text):
		_show_status(THAT_KNOCKS, true)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	var parsed := parse_address(address_field.text)
	if not String(parsed["error"]).is_empty():
		_show_status(parsed["error"], true)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	_show_status(CONNECTING, false)
	# What is being tried stays readable, and "Volver" is the one thing left to press.
	address_field.editable = false
	connect_button.disabled = true
	paste_button.disabled = true
	back_button.grab_focus()
	connect_requested.emit(parsed["address"], parsed["port"])


## Shows `text` on the status line, on the red band when it is an error.
func _show_status(text: String, error: bool) -> void:
	status.text = text
	# a-la-entrada: no hole in the window while there is nothing to say.
	status.visible = not text.is_empty()
	status.theme_type_variation = ERROR_STYLE if error else STATUS_STYLE
