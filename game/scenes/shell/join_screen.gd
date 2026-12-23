class_name JoinScreen
extends Control
## ui-shell "Join screen": the host's address with an optional :port (7777 by default), or the whole
## invitation the host sent, pasted (la-invitacion). A bad
## address is refused here, before anything connects. A join from outside the game shows its
## target's label, which cannot be edited while it connects; a failure shows the reason's line and
## the screen stays open for another try. "Volver" asks the shell, which cancels a join under way.

signal connect_requested(address: String, port: int)
signal back_requested

const CONNECTING: String = "Conectando…"
const ASKS: String = "IP de quien hospeda"
const FAILED: String = "No se pudo conectar."
## quien-toca: nobody answers where this copy was playing until the host left.
const NOT_OPEN_YET: String = "Quien hospeda no contesta. Si la partida sigue abierta, dale a «Conectar» otra vez ya. Si se cerró, espera a que la abra."
## palabra-de-balsero: the port on the router closes with the game, so one opened again asks for the button again.
const PORT_AGAIN: String = "Si la abrió de nuevo, que le dé otra vez a «Abrir por internet»."
## palabra-de-balsero: an address of a house this copy is not in now, as when it hopped to the phone's data.
const SAME_NET: String = "Antes mira tu red: tiene que ser la misma que la de quien hospeda."
## The failures that only mean that nobody answered.
const SILENCES: Array[NetFailure.Reason] = [NetFailure.Reason.UNREACHABLE, NetFailure.Reason.TIMED_OUT,
		NetFailure.Reason.HOME_ADDRESS, NetFailure.Reason.NO_ANSWER_OUTSIDE]
## la-invitacion: "Pegar" with no address in what was copied.
const NOTHING_TO_PASTE: String = "No hay ninguna dirección copiada. Copia la invitación que te mandaron."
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

@onready var address_field: LineEdit = %Address
## Reads the clipboard. Tests replace it.
var clipboard: Callable = DisplayServer.clipboard_get

@onready var paste_button: Button = %Paste
@onready var connect_button: Button = %Connect
@onready var back_button: Button = %Back
@onready var status: Label = %Status


## {address, port, error}: error is "" when the address can be tried.
static func parse_address(text: String) -> Dictionary:
	var read: Dictionary = NetPeers.read_address(text)
	return {"address": read["address"], "port": read["port"], "error": SLIPS.get(read["slip"], "")}


func _ready() -> void:
	MenuLook.keep_rows(self)
	connect_button.pressed.connect(_try)
	paste_button.pressed.connect(paste)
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
	address_field.select_all()
	if InputLabels.current == InputLabels.Device.GAMEPAD:
		connect_button.grab_focus()


## la-invitacion: takes the address out of what was copied, the whole invitation or only the address, and
## leaves "Conectar" one press away.
func paste() -> void:
	if paste_button.disabled:
		return
	var copied: String = String(clipboard.call()).strip_edges()
	var read: Dictionary = NetPeers.read_address(copied)
	if read["slip"] != NetPeers.Slip.NONE:
		_show_status(NOTHING_TO_PASTE, true)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	address_field.text = _held_address(copied)
	_show_status("", false)
	connect_button.grab_focus()


# An invitation pasted into the field itself leaves only its address there.
func _on_text_changed(text: String) -> void:
	var held: String = _held_address(text)
	if held != text:
		address_field.text = held
		address_field.caret_column = held.length()


static func _held_address(text: String) -> String:
	var held: String = NetPeers.find_address(text) if text.strip_edges().contains(" ") else ""
	return held if not held.is_empty() else text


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
## and "Conectar" tries again.
func show_failed(text: String = FAILED, reason: NetFailure.Reason = NetFailure.Reason.NONE) -> void:
	_show_status(text if not text.is_empty() else FAILED, true)
	MenuSounds.say(said_of(reason))
	address_field.editable = true
	connect_button.disabled = false
	paste_button.disabled = false
	# One press tries again; the field is a step up for another address.
	connect_button.grab_focus()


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
