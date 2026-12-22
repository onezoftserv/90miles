class_name JoinScreen
extends Control
## ui-shell "Join screen": the host's address with an optional :port (7777 by default). A bad
## address is refused here, before anything connects. A join from outside the game shows its
## target's label, which cannot be edited while it connects; a failure shows the reason's line and
## the screen stays open for another try. "Volver" asks the shell, which cancels a join under way.

signal connect_requested(address: String, port: int)
signal back_requested

const CONNECTING: String = "Conectando…"
const ASKS: String = "IP del anfitrión"
const FAILED: String = "No se pudo conectar."
## What to fix in a typed address, by NetPeers.Slip.
const SLIPS: Dictionary[int, String] = {
	NetPeers.Slip.BLANK: "Escribe la IP del anfitrión.",
	NetPeers.Slip.PORT: "El puerto debe ser un número del 1 al 65535.",
	NetPeers.Slip.ADDRESS: "Esa dirección no está bien escrita. Una IP son cuatro números con puntos, como 192.168.1.20.",
}
## The status line's looks: a failure in cream on a red band, anything else as panel text
## (ui-shell "Menu windows"; hud-window-kit design D10).
const ERROR_STYLE: StringName = &"ErrorLabel"
const STATUS_STYLE: StringName = &"PanelLabel"

@onready var address_field: LineEdit = %Address
@onready var connect_button: Button = %Connect
@onready var back_button: Button = %Back
@onready var status: Label = %Status


## {address, port, error}: error is "" when the address can be tried.
static func parse_address(text: String) -> Dictionary:
	var read: Dictionary = NetPeers.read_address(text)
	return {"address": read["address"], "port": read["port"], "error": SLIPS.get(read["slip"], "")}


func _ready() -> void:
	connect_button.pressed.connect(_try)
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


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()


## The join failed: `text` is the reason's line (FAILED when blank). The field can be edited again
## and "Conectar" tries again.
func show_failed(text: String = FAILED) -> void:
	_show_status(text if not text.is_empty() else FAILED, true)
	address_field.editable = true
	connect_button.disabled = false
	# One press tries again; the field is a step up for another address.
	connect_button.grab_focus()


## A join from outside the game: the field shows the target's `label` and cannot be edited, and
## the status reads CONNECTING, until it fails or the lobby or run shows.
func show_connecting(label: String) -> void:
	address_field.text = label
	address_field.editable = false
	connect_button.disabled = true
	back_button.grab_focus()
	_show_status(CONNECTING, false)


func _try() -> void:
	if connect_button.disabled:
		return
	var parsed := parse_address(address_field.text)
	if not String(parsed["error"]).is_empty():
		_show_status(parsed["error"], true)
		return
	_show_status(CONNECTING, false)
	# What is being tried stays readable, and "Volver" is the one thing left to press.
	address_field.editable = false
	connect_button.disabled = true
	back_button.grab_focus()
	connect_requested.emit(parsed["address"], parsed["port"])


## Shows `text` on the status line, on the red band when it is an error.
func _show_status(text: String, error: bool) -> void:
	status.text = text
	status.theme_type_variation = ERROR_STYLE if error else STATUS_STYLE
