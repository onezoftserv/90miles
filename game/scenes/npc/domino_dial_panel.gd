class_name DominoDialPanel
extends HudHoldPanel
## The dial panel (candado-de-domino, island-generation "Trying the lock"): opens on the HUD of the
## player who tapped a domino lock. One pip value per dial; up and down turn the dial in hand,
## interact sets it and goes to the next, and on the last dial sends the try to the host. The
## host's answer shows under the dials: how many are in their place and how many are in the code
## but on another dial. A wrong try makes no noise and costs nothing but time. Pause leaves.
## con-su-dibujo: each dial is a domino's half with its pips, the one in hand in the ring between its arrows.

const TITLE_ROW: int = 0
## The dials take the rows from this one to the turning keys'.
const DIALS_ROW: int = 1
const TURN_ROW: int = 4
const TRY_ROW: int = 5
const FACE_STEP_PX: float = 26.0
const FINGER_SCALE: float = 2.0
## As wide as its longest words need, by the size of the letters.
const WIDE_PX: Array[float] = [160.0, 216.0]

var locks: DominoKeeper = null
## The pips set on each dial, and the dial in hand.
var dials: PackedInt32Array = PackedInt32Array()
var selected: int = 0
# The last try and its score; empty before the first.
var _tried: PackedInt32Array = PackedInt32Array()
var _score: Vector2i = Vector2i.ZERO
var _faces: Array[DominoFace] = []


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


func panel_rect() -> Rect2:
	var rect: Rect2 = super()
	rect.size.x = WIDE_PX[Letra.size]
	return rect


## toca-la-fila: where dial `index` is in the HUD, and the dial at `at`, or -1. On a phone a half is twice as
## large, so that a finger turns it, and with large letters, so that its pips are counted from the couch.
func dial_rect(index: int) -> Rect2:
	return Rect2(_faces[index].position, DominoFace.SIZE * _faces[index].scale)


func dial_at(at: Vector2) -> int:
	for index: int in dials.size():
		if dial_rect(index).has_point(at):
			return index
	return -1


static func _face_scale() -> float:
	return FINGER_SCALE if TouchNames.on or Letra.is_large() else 1.0


# The room that larger halves take past the rows they have.
static func _larger_px() -> float:
	return maxf(0.0, DominoFace.SIZE.y * _face_scale() - (TURN_ROW - DIALS_ROW) * Letra.list_row_px())


func _row_top(index: int, used: int) -> float:
	return super(index, used) + (_larger_px() if index >= TURN_ROW and index < FOOT_ROW else 0.0)


func _inner_px() -> float:
	return super() + _larger_px()


func _lay_out() -> void:
	super()
	var top: float = _rows[DIALS_ROW].position.y
	var room: float = _rows[TURN_ROW].position.y - top
	for index: int in _faces.size():
		_faces[index].scale = Vector2.ONE * _face_scale()
		_faces[index].position = Vector2(_rows[TITLE_ROW].position.x + index * FACE_STEP_PX * _face_scale(), top + floorf((room - DominoFace.SIZE.y * _face_scale()) / 2.0))


func _refresh() -> void:
	_clear_rows()
	_set_row(TITLE_ROW, text.line(&"domino_title", locale))
	while _faces.size() < dials.size():
		_faces.append(DominoFace.new())
		add_child(_faces[-1])
	for index: int in _faces.size():
		_faces[index].visible = index < dials.size()
		if _faces[index].visible:
			_faces[index].show_pips(dials[index], index == selected)
	if not _tried.is_empty():
		var tried: PackedStringArray = []
		for value: int in _tried:
			tried.append(str(value))
		_set_row(TRY_ROW, text.line(&"domino_tried", locale) % "-".join(tried))
		_set_row(TRY_ROW + 1, text.line(&"domino_in_place", locale) % _score.x)
		_set_row(TRY_ROW + 2, text.line(&"domino_out_of_place", locale) % _score.y)
	_set_row(TURN_ROW, text.line(&"domino_turn", locale) % _move_keys())
	_set_row(PANEL_LINES - 1, text.line(&"domino_foot", locale) % [_key(INTERACT_ACTION), _close_key()])
