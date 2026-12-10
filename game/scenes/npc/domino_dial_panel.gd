class_name DominoDialPanel
extends HudHoldPanel
## The dial panel (candado-de-domino, island-generation "Trying the lock"): opens on the HUD of the
## player who tapped a domino lock. One pip value per dial; up and down turn the dial in hand,
## interact sets it and goes to the next, and on the last dial sends the try to the host. The
## host's answer shows under the dials: how many are in their place and how many are in the code
## but on another dial. A wrong try makes no noise and costs nothing but time. Pause leaves.

const TITLE_ROW: int = 0
const DIALS_ROW: int = 2
const TRY_ROW: int = 4

var locks: DominoKeeper = null
## The pips set on each dial, and the dial in hand.
var dials: PackedInt32Array = PackedInt32Array()
var selected: int = 0
# The last try and its score; empty before the first.
var _tried: PackedInt32Array = PackedInt32Array()
var _score: Vector2i = Vector2i.ZERO


func _init() -> void:
	super()
	name = "DominoDialPanel"


## Opens the panel at `box` with `dial_count` dials at 0, the player allowed `reach` pixels away.
func show_for(box: DominoBox, dial_count: int, reach: float) -> bool:
	if not is_instance_valid(box) or box.opened or dial_count <= 0:
		return false
	dials = PackedInt32Array()
	dials.resize(dial_count)
	selected = 0
	_tried = PackedInt32Array()
	return _start(box, reach)


## Turns the dial in hand up (1) or down (-1), wrapping from 6 to 0.
func turn(direction: int) -> void:
	if _open and selected < dials.size():
		dials[selected] = posmod(dials[selected] + direction, DominoCode.FACES)
		_refresh()


## Sets the dial in hand: the next dial comes, or after the last the try goes to the host.
## Returns whether a try was sent.
func set_dial() -> bool:
	if not _open:
		return false
	if selected < dials.size() - 1:
		selected += 1
		_refresh()
		return false
	selected = 0
	if locks != null:
		locks.send_try(dials)
	_refresh()
	return true


## The host scored the try `guess`.
func show_result(guess: PackedInt32Array, score: Vector2i) -> void:
	_tried = guess
	_score = score
	if _open:
		_refresh()


func _move(direction: int) -> void:
	turn(-direction)


func _choose() -> void:
	set_dial()


func _refresh() -> void:
	_clear_rows()
	_set_row(TITLE_ROW, text.line(&"domino_title", locale))
	var shown: PackedStringArray = []
	for index: int in dials.size():
		shown.append(("[%d]" if index == selected else " %d ") % dials[index])
	_set_row(DIALS_ROW, " ".join(shown), false, true)
	if not _tried.is_empty():
		var tried: PackedStringArray = []
		for value: int in _tried:
			tried.append(str(value))
		_set_row(TRY_ROW, text.line(&"domino_tried", locale) % "-".join(tried))
		_set_row(TRY_ROW + 1, text.line(&"domino_in_place", locale) % _score.x)
		_set_row(TRY_ROW + 2, text.line(&"domino_out_of_place", locale) % _score.y)
	_set_row(PANEL_LINES - 2, text.line(&"domino_turn", locale) % [_key(UP_ACTION), _key(DOWN_ACTION)])
	_set_row(PANEL_LINES - 1, text.line(&"domino_foot", locale) % [_key(INTERACT_ACTION), _key(PAUSE_ACTION)])
