class_name HudNotice
extends Control
## The refusal line above the selected item's line (inventory-hud "Refused uses", design D1): one
## short Spanish reason on a HUD panel 10 px tall at y 306, as wide as its words (lo-justo) and 400 at most, for 2 s (longer for a long one), then nothing. No log: a new
## line replaces the old one. Between refusals the row shows its resting line, the selected item's
## effect line (inventory-hud "Effect line"; damage-feedback design D11), when it has one.
## letra-entera: a line wider than the row's TEXT_PX shows in two rows, broken at its spaces, the
## window growing up one HudStyle.ROW_PX so its bottom stays over the selected item's line.
## en-la-mala (harsh review 2026-12-12, "one notice row for everything": a level-up sat where a
## warning belonged): every line has a Priority. A line below the one on show waits in one slot and
## shows when the row comes free; a line at or above it shows at once, and a lower line it covers
## that is still up waits in the slot instead (DCSS ranks its lines by `msg_channel_type`, a danger
## line over a plain one; one slot here, not a log). A line waits at most WAIT_MAX_S: older news is gone.
## un-texto-a-la-vez: a line another one covers comes back with its whole time, or not at all once most of it was read.

const SHOW_S: float = 2.0
## el-precio-dicho: a line given no time stays SHOW_S, and READ_S_PER_GLYPH more for each glyph past
## SHORT_GLYPHS: two full rows were gone before a newcomer had read the first. A refusal still up after
## SHOW_S no longer holds an alert back: the alert covers it.
const AUTO_S: float = -1.0
const SHORT_GLYPHS: int = 30
const READ_S_PER_GLYPH: float = 0.05
## el-aviso (Don't Starve Together's spoken refusals, which pop up and fade): a refusal rises into
## its row from POP_PX lower, a pixel each POP_STEP_S, and fades out over its last FADE_S. The
## resting line neither pops nor fades.
const POP_PX: float = 2.0
const POP_STEP_S: float = 1.0 / 30.0
const FADE_S: float = 0.3
## The row's place, as the scene lays it out.
const ROW_Y: float = 306.0
## la-ficha-en-grande: how far the row stands over that with large letters, for the taller item line
## under it.
const LARGE_RISE_PX: float = 8.0
## letra-entera: the room one row's words have (400 px less an edge each side) and the most rows a line takes.
const TEXT_PX: float = 392.0
const ROWS_MAX: int = 2
const VIEW_WIDTH: float = 640.0
## en-la-mala: what a line is, lowest first. NEWS: what went well or changed (a level-up, a recipe,
## the promise, Ánimo's word). ALERT: what threatens or must be read (a raid, a squall, a found
## route's hint, a capture, a broken raft). REFUSAL: the answer to the player's own press.
enum Priority { NEWS, ALERT, REFUSAL }
## en-la-mala: the longest a line waits in the slot before it is dropped.
const WAIT_MAX_S: float = 10.0
## un-texto-a-la-vez: the share of its time after which a covered line counts as read.
const READ_SHARE: float = 0.5

## con-nombre-y-apellido: how far the row stands over its place, for a window under it (SuertesRow).
var raised_px: float = 0.0:
	set(value):
		if raised_px != value:
			raised_px = value
			if panel != null and panel.visible:
				_place()
## a-oscuras-no-se-lee: whether this peer's screen is covered now (RunHud answers): the black of an arrival, a
## sleeper's closed eyes. No line's time runs meanwhile, on show or waiting: nobody can read it.
var covered: Callable = func() -> bool: return false
## una-pagina-tras-otra: what takes several pages to say waits here for the row, whoever says it.
var pages: NoticePages = null

## ultima-vuelta: a window is open where the upper row of a line of two would stand, so such a line has its foot
## here, where the selected item's line is, and that one waits (RunHud says so); 0 while there is none.
var low_foot_y: float = 0.0:
	set(value):
		if low_foot_y != value:
			low_foot_y = value
			if panel != null and panel.visible:
				_place()

var _left_s: float = 0.0
# letra-entera: the line on show as it was given (the label holds it broken into rows) and its rows.
var _text: String = ""
var _rows: int = 1
# lo-justo: how wide the window round them is.
var _wide: float = 0.0
var _rest: String = ""
# el-aviso: seconds the refusal on show has been up, and how long it shows.
var _up_s: float = 0.0
var _for_s: float = 0.0
# en-la-mala: the priority of the line on show (-1 while resting), and the one line waiting: its
# text, its time to show, its priority and how long it has waited.
var _priority: int = -1
var _waiting_text: String = ""
var _waiting_for_s: float = 0.0
var _waiting_priority: int = -1
var _waited_s: float = 0.0

@onready var panel: PanelContainer = $Panel
@onready var line: Label = $Line


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A two-row refusal reaches over the foot of the panel that was refused (the set-piece panel): over the windows'
	# own 1 (HudHoldPanel, CraftList).
	z_index = 2
	# en-la-mala: the row ends a line before a writer reads it in the same frame, so a standing
	# warning's writer sees the row free on the frame its line ends (RaidWarning).
	process_priority = -10
	pages = NoticePages.new()
	pages.row = self
	add_child(pages)
	clear()


## el-precio-dicho: how long `text` stays when nobody says.
static func read_s(text: String) -> float:
	return SHOW_S + READ_S_PER_GLYPH * maxi(text.length() - SHORT_GLYPHS, 0)


## Shows `text` for `seconds` (AUTO_S: as long as it takes to read) at `priority` (a refusal unless
## told): at once over a line of the same or lower priority, else after it (en-la-mala).
func show_line(text: String, seconds: float = AUTO_S, priority: Priority = Priority.REFUSAL) -> void:
	if seconds == AUTO_S:
		seconds = read_s(text)
	var on_show: bool = _left_s > 0.0
	if on_show and priority < _priority and not (priority == Priority.ALERT and _yields()):
		_wait(text, seconds, priority)
		return
	if on_show and priority > _priority and not _text.is_empty() and _for_s - _left_s <= _for_s * READ_SHARE:
		_wait(_text, _for_s, _priority as Priority)
	_show_now(text, seconds, priority)


## The refusal on show, or "".
func shown_text() -> String:
	return _text if panel.visible and _left_s > 0.0 else ""


## en-la-mala: the priority of the line on show, or -1 (nothing, or the resting line). A refusal that
## yields counts as news, so a standing warning's writer sees it may cover it (el-precio-dicho).
func shown_priority() -> int:
	if _left_s <= 0.0:
		return -1
	return Priority.NEWS if _yields() else _priority


## la-noticia-entre-paginas: whether the line on show is news, still up: a hint's next page waits for it.
## dicho-como-es: and for news that waits behind a refusal, whose place in the line the page would take.
func shows_news() -> bool:
	return (_left_s > 0.0 and _priority == Priority.NEWS) or (not _waiting_text.is_empty() and _waiting_priority == Priority.NEWS)


# el-precio-dicho: whether the line on show is a refusal that has had its SHOW_S: an alert covers it.
func _yields() -> bool:
	return _priority == Priority.REFUSAL and _up_s >= SHOW_S


## en-la-mala: the line waiting for the row, or "".
func waiting_text() -> String:
	return _waiting_text


## en-la-mala: whether `text` is on show or waiting.
func has_line(text: String) -> bool:
	return not text.is_empty() and (shown_text() == text or _waiting_text == text)


## en-la-mala: takes `text` off the row, on show or waiting (a warning that no longer holds).
func drop_line(text: String) -> void:
	if text.is_empty():
		return
	if _waiting_text == text:
		_drop_waiting()
	if shown_text() == text:
		clear()


## The resting line: shown whenever no refusal is.
func show_rest(text: String) -> void:
	if _rest == text:
		return
	_rest = text
	if _left_s <= 0.0:
		_show_rest()


## The resting line on show now, or "" (none, or a refusal is over it).
func rest_text() -> String:
	return _text if panel.visible and _left_s <= 0.0 else ""


## letra-entera: how many rows the line on show takes (1 or 2).
func rows() -> int:
	return _rows


## lo-justo: where the window on show stands once it has risen, or where one row would.
func top_y() -> float:
	return ROW_Y - _grow_px() if panel.visible else ROW_Y


## letra-entera: `text` as the row shows it: broken at its spaces into rows of TEXT_PX, at most ROWS_MAX,
## and evenly (lo-justo).
static func rows_of(text: String) -> PackedStringArray:
	var rows: PackedStringArray = Letra.wrap(text, TEXT_PX)
	return rows.slice(0, ROWS_MAX) if rows.size() > ROWS_MAX else Letra.balance(text, TEXT_PX)


## Drops the line on show; a waiting line shows next, else the resting line comes back.
func clear() -> void:
	_left_s = 0.0
	_priority = -1
	if not _waiting_text.is_empty():
		var text: String = _waiting_text
		var seconds: float = _waiting_for_s
		var priority: Priority = _waiting_priority as Priority
		_drop_waiting()
		_show_now(text, seconds, priority)
		return
	_show_rest()


func _show_now(text: String, seconds: float, priority: Priority) -> void:
	_set_text(text)
	_left_s = seconds
	_up_s = 0.0
	_for_s = seconds
	_priority = priority
	_set_shown(not text.is_empty() and seconds > 0.0)
	_place()


# en-la-mala: `text` takes the slot unless a line of higher priority already waits there.
func _wait(text: String, seconds: float, priority: Priority) -> void:
	if text.is_empty() or seconds <= 0.0:
		return
	if not _waiting_text.is_empty() and _waiting_priority > priority:
		return
	_waiting_text = text
	_waiting_for_s = seconds
	_waiting_priority = priority
	_waited_s = 0.0


func _drop_waiting() -> void:
	_waiting_text = ""
	_waiting_for_s = 0.0
	_waiting_priority = -1
	_waited_s = 0.0


func _show_rest() -> void:
	_set_text(_rest)
	_set_shown(not _rest.is_empty())
	_place()


func _process(delta: float) -> void:
	if covered.call():
		return
	if not _waiting_text.is_empty():
		_waited_s += delta
		if _waited_s > WAIT_MAX_S:
			_drop_waiting()
	if _left_s <= 0.0:
		return
	_left_s -= delta
	_up_s += delta
	var alert_waits: bool = not _waiting_text.is_empty() and _waiting_priority == Priority.ALERT
	if _left_s <= 0.0 or (alert_waits and _yields()):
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


func _grow_px() -> float:
	return Letra.row_px() * _rows - HudStyle.ROW_PX + _lift_px()


# How far the row's foot stands over its place at one row of normal letters.
func _lift_px() -> float:
	if stands_low():
		return ROW_Y + HudStyle.ROW_PX - low_foot_y
	return raised_px + (LARGE_RISE_PX if Letra.is_large() else 0.0)


## con-nombre-y-apellido: the row stands clear of whatever has its top at `y`; INF puts it back.
func stand_over(y: float) -> void:
	raised_px = maxf(0.0, ROW_Y + HudStyle.ROW_PX - (LARGE_RISE_PX if Letra.is_large() else 0.0) - y)


## ultima-vuelta: where the top of a line of two rows stands in its usual place.
static func two_rows_y() -> float:
	return ROW_Y + HudStyle.ROW_PX - Letra.row_px() * ROWS_MAX - (LARGE_RISE_PX if Letra.is_large() else 0.0)


## ultima-vuelta: the line on show is over the selected item's.
func stands_low() -> bool:
	return low_foot_y > 0.0 and raised_px <= 0.0 and _rows > 1 and panel.visible


func _place() -> void:
	var dy: float = pop_px()
	# letra-entera: a second row grows the window up, keeping its bottom where one row's is.
	var tall: float = Letra.row_px() * _rows
	var grow: float = _grow_px()
	panel.position.y = ROW_Y - grow + dy
	line.position.y = ROW_Y - grow + dy
	var left: float = floorf((VIEW_WIDTH - _wide) / 2.0)
	panel.position.x = left
	line.position.x = left
	panel.size = Vector2(_wide, tall)
	line.size = Vector2(_wide, tall)
	var alpha: float = fade()
	panel.modulate.a = alpha
	line.modulate.a = alpha


## la-letra-al-momento: the line on show in the letters picked now, for a player who changes them while it is up.
func dress() -> void:
	_set_text(_text)
	_place()


func _set_text(text: String) -> void:
	_text = text
	var broken: PackedStringArray = rows_of(text)
	_rows = maxi(broken.size(), 1)
	Letra.dress(line)
	line.text = "\n".join(broken)
	_wide = Letra.widest_px(broken) + 2.0 * HudStyle.WORDS_PAD


func _set_shown(value: bool) -> void:
	panel.visible = value
	line.visible = value
