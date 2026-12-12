class_name HudNotice
extends Control
## The refusal line above the selected item's line (inventory-hud "Refused uses", design D1): one
## short Spanish reason on a HUD panel at 120,306 (400×10) for 2 s, then nothing. No log: a new
## line replaces the old one. Between refusals the row shows its resting line, the selected item's
## effect line (inventory-hud "Effect line"; damage-feedback design D11), when it has one.

const SHOW_S: float = 2.0
## el-aviso (Don't Starve Together's spoken refusals, which pop up and fade): a refusal rises into
## its row from POP_PX lower, a pixel each POP_STEP_S, and fades out over its last FADE_S. The
## resting line neither pops nor fades.
const POP_PX: float = 2.0
const POP_STEP_S: float = 1.0 / 30.0
const FADE_S: float = 0.3
## The row's place, as the scene lays it out.
const ROW_Y: float = 306.0

var _left_s: float = 0.0
var _rest: String = ""
# el-aviso: seconds the refusal on show has been up, and how long it shows.
var _up_s: float = 0.0
var _for_s: float = 0.0

@onready var panel: PanelContainer = $Panel
@onready var line: Label = $Line


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clear()


## Shows `text` for `seconds`.
func show_line(text: String, seconds: float = SHOW_S) -> void:
	line.text = text
	_left_s = seconds
	_up_s = 0.0
	_for_s = seconds
	_set_shown(not text.is_empty() and seconds > 0.0)
	_place()


## The refusal on show, or "".
func shown_text() -> String:
	return line.text if panel.visible and _left_s > 0.0 else ""


## The resting line: shown whenever no refusal is.
func show_rest(text: String) -> void:
	if _rest == text:
		return
	_rest = text
	if _left_s <= 0.0:
		_show_rest()


## The resting line on show now, or "" (none, or a refusal is over it).
func rest_text() -> String:
	return line.text if panel.visible and _left_s <= 0.0 else ""


## Drops the refusal on show; the resting line comes back.
func clear() -> void:
	_left_s = 0.0
	_show_rest()


func _show_rest() -> void:
	line.text = _rest
	_set_shown(not _rest.is_empty())
	_place()


func _process(delta: float) -> void:
	if _left_s <= 0.0:
		return
	_left_s -= delta
	_up_s += delta
	if _left_s <= 0.0:
		clear()
	else:
		_place()


## el-aviso: how many pixels under its row the line is drawn now (0 once it has risen, and for the
## resting line).
func pop_px() -> float:
	if _left_s <= 0.0:
		return 0.0
	return maxf(0.0, POP_PX - floorf(_up_s / POP_STEP_S))


## el-aviso: the line's opacity now: 1, fading to 0 over a refusal's last FADE_S.
func fade() -> float:
	if _left_s <= 0.0 or _for_s <= FADE_S:
		return 1.0
	return clampf(_left_s / FADE_S, 0.0, 1.0)


func _place() -> void:
	var dy: float = pop_px()
	panel.position.y = ROW_Y + dy
	line.position.y = ROW_Y + dy
	var alpha: float = fade()
	panel.modulate.a = alpha
	line.modulate.a = alpha


func _set_shown(value: bool) -> void:
	panel.visible = value
	line.visible = value
