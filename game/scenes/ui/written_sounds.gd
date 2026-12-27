class_name WrittenSounds
extends PanelContainer
## sonidos-por-escrito: what is heard, in writing, for a player who cannot hear it or plays with the sound
## off: a thin dark window, in the lower left corner on a computer and clear of the thumbs on a phone's glass
## (TouchControls), with a row a sound, its words from the sound bank (SoundData.caption_es, caption_en) and a
## small arrow on the side it comes from. It reads what the game asks of AudioManager, so whatever is too far to
## be heard is not written either, and the game's own volume does not matter (a phone's, at zero, turns this on:
## PhoneQuiet). A sound heard again keeps its row. A warning that loops (a patrol's motor, the drone) keeps
## its row for as long as it is heard; a place's loop (a generator, a party) is written as it starts to be
## heard. Drawing only: it plays nothing, sends nothing and never changes the simulation.

## The longest words a row holds.
const GLYPHS: int = 15
## Where the window ends, and the height its rows share, under the notice row (HudNotice.ROW_Y) and left
## of the strip at its widest: three rows, or two of large letters.
const CORNER: Vector2 = Vector2(4.0, 356.0)
const ROOM_PX: float = 36.0
## What the window has over and under its rows, both together.
const EDGES_PX: float = 4.0
const SHOW_S: float = 2.5
## A loop at this level (0 to 1, on top of its bank level) or more is heard.
const LOOP_HEARD: float = 0.1
## A sound this far to a side (0 centre to 1) has an arrow.
const SIDE_PAN: float = 0.2

## con-el-telefono-callao: the row that says why a phone writes though nobody asked, and for how long.
const WHY: Dictionary[String, String] = {"es": "Teléfono callao", "en": "Phone on mute"}
const WHY_S: float = 5.0

## This install's choice (GameSettings.written_sounds); GameShell writes it.
static var on: bool = false
## con-el-telefono-callao: the phone's sound is off and its player has chosen nothing. PhoneFrame's, as are the
## corner of the window, CORNER on a computer, whether that is its right one, and the height its rows share.
static var unasked: bool = false
static var corner: Vector2 = CORNER
static var at_right: bool = false
static var room_px: float = ROOM_PX

## Where the sounds are heard from: the AudioManager service unless a test hands its own.
var audio: Node = null
## True while a screen covers the run.
var held: bool = false

var _rows: Array[Row] = []
var _list: VBoxContainer = null
# The bank's loops that have words, and those heard at the last step.
var _loops: Array[SoundData] = []
var _heard: Dictionary[StringName, bool] = {}
var _said_why: bool = false


## One sound on show.
class Row:
	var text: String = ""
	## -1 left, 0 ahead or everywhere, 1 right.
	var side: int = 0
	var left_s: float = 0.0
	## It goes on: a warning's loop.
	var lasting: bool = false
	## lo-que-ya-no-es-suyo: it tells of what is about to fall (SoundData.caption_s), and stays until then.
	var warns: bool = false


## A pixel arrow to one side, or its empty place, so the words of every row start together.
class SideMark:
	extends Control
	const SIZE: Vector2 = Vector2(4.0, 7.0)
	var pointing: int = 0:
		set(value):
			if pointing != value:
				pointing = value
				queue_redraw()

	func _init() -> void:
		custom_minimum_size = SIZE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for column: int in int(SIZE.x) if pointing != 0 else 0:
			var x: float = column if pointing < 0 else SIZE.x - 1.0 - column
			draw_rect(Rect2(x, SIZE.x - 1.0 - column, 1.0, column * 2.0 + 1.0), HudStyle.SUN)


func _init() -> void:
	name = &"WrittenSounds"
	theme_type_variation = &"HudPanelThin"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_list = VBoxContainer.new()
	_list.add_theme_constant_override(&"separation", 0)
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_list)


func _ready() -> void:
	if audio == null:
		audio = AudioManager
	audio.connect(&"sfx_played", _on_played)
	audio.connect(&"sfx_placed", _on_placed)
	var bank: SoundBank = audio.get(&"bank")
	for sound: SoundData in bank.entries if bank != null else []:
		if sound.loop and not sound.caption_es.is_empty():
			_loops.append(sound)


func _process(delta: float) -> void:
	step(delta)


## Whether what is heard is written.
static func writes() -> bool:
	return on or unasked


func step(delta: float) -> void:
	if not unasked:
		_said_why = false
	elif not _said_why:
		_said_why = true
		say(WHY[Habla.locale], WHY_S)
	if not writes():
		_rows.clear()
		_heard.clear()
		visible = false
		return
	for row: Row in _rows:
		row.left_s -= delta
	_step_loops()
	for i: int in range(_rows.size() - 1, -1, -1):
		if _rows[i].left_s <= 0.0:
			_rows.remove_at(i)
	# A window opened, and under it there is room for fewer. The warnings that go on leave a row for the rest there too.
	var lasting: Array[Row] = _rows.filter(func(row: Row) -> bool: return row.lasting)
	while lasting.size() > most() - 1:
		var gone: Row = _first_to_go(lasting)
		lasting.erase(gone)
		_rows.erase(gone)
	while _rows.size() > most():
		_rows.erase(_first_to_go(_rows))
	_show()


## The words on show, the oldest first (tests read them).
func texts() -> Array[String]:
	var out: Array[String] = []
	for row: Row in _rows:
		out.append(row.text)
	return out


## The side `text` is heard from: -1 left, 1 right, 0 neither or not on show.
func side_of(text: String) -> int:
	for row: Row in _rows:
		if row.text == text:
			return row.side
	return 0


## How many rows fit at the size the words are read at.
static func most() -> int:
	return floori(room_px / Letra.row_px())


func _on_played(id: StringName) -> void:
	_write(id, 0.0, false)


# AudioManager says that it played first and from where next: the row is there already.
func _on_placed(id: StringName, _db_offset: float, pan: float, _pitch: float) -> void:
	_write(id, pan, false)


func _step_loops() -> void:
	for sound: SoundData in _loops:
		var heard: bool = float(audio.call(&"loop_target", sound.id)) >= LOOP_HEARD
		var lasting: bool = sound.bus == SoundData.Bus.SFX
		if not heard:
			_heard.erase(sound.id)
		elif lasting or not _heard.has(sound.id):
			# lo-que-ya-no-es-suyo: refused a row by a bolt's warning, a place's loop asks again.
			if _write(sound.id, float(audio.call(&"loop_pan", sound.id)), lasting) or not writes():
				_heard[sound.id] = true


# Whether it stands written now.
func _write(id: StringName, pan: float, lasting: bool) -> bool:
	if not writes():
		return false
	var sound: SoundData = (audio.get(&"bank") as SoundBank).entry(id)
	var warns: bool = sound != null and sound.caption_s > 0.0
	return say(Habla.field(sound, "caption"), sound.caption_s if warns else SHOW_S, pan, lasting, warns)


## A row that says `text` for `seconds`, heard from `pan` (-1 left to 1 right); `warns`: of what is about to fall. False when no
## row is free for it.
func say(text: String, seconds: float, pan: float = 0.0, lasting: bool = false, warns: bool = false) -> bool:
	if text.is_empty():
		return true
	var row: Row = null
	for known: Row in _rows:
		if known.text == text:
			row = known
	if row == null:
		if not _make_room(lasting, warns):
			return false
		row = Row.new()
		row.text = text
		_rows.append(row)
	row.side = 0 if absf(pan) < SIDE_PAN else (1 if pan > 0.0 else -1)
	row.left_s = seconds
	row.lasting = lasting
	row.warns = warns
	return true


# Room for one more: the sound that would go first goes now. The warnings that go on leave a row for
# what is heard once, and what is about to fall gives its row to no other sound.
func _make_room(lasting: bool, warns: bool) -> bool:
	var going: Array[Row] = []
	var staying: int = 0
	for row: Row in _rows:
		if row.lasting:
			staying += 1
		elif warns or not row.warns:
			going.append(row)
	if lasting and staying >= most() - 1:
		return false
	if _rows.size() < most():
		return true
	if going.is_empty():
		return false
	_rows.erase(_first_to_go(going))
	return true


# The one of `rows` that would go first; what is about to fall after what was heard, and a warning that goes on after all
# the rest.
static func _first_to_go(rows: Array[Row]) -> Row:
	var first: Row = rows[0]
	for row: Row in rows:
		var last: int = _staying_power(first) - _staying_power(row)
		if last > 0 or (last == 0 and row.left_s < first.left_s):
			first = row
	return first


static func _staying_power(row: Row) -> int:
	return 2 if row.lasting else (1 if row.warns else 0)


func _show() -> void:
	visible = not _rows.is_empty() and not held
	if not visible:
		return
	while _list.get_child_count() < _rows.size():
		_list.add_child(_new_line())
	var tall: float = Letra.row_px()
	for i: int in _list.get_child_count():
		var line := _list.get_child(i) as HBoxContainer
		line.visible = i < _rows.size()
		if not line.visible:
			continue
		(line.get_child(0) as SideMark).pointing = mini(_rows[i].side, 0)
		(line.get_child(2) as SideMark).pointing = maxi(_rows[i].side, 0)
		var cell := line.get_child(1) as Control
		var words := cell.get_child(0) as Label
		words.text = _rows[i].text
		Letra.dress(words)
		# Rows Letra.row_px() apart, whatever the font leaves over and under its letters.
		cell.custom_minimum_size = Vector2(Letra.width_px(words.text), tall)
		words.position.y = maxf(floorf((tall - words.get_minimum_size().y) / 2.0), 0.0)
	reset_size()
	position = corner - Vector2(size.x if at_right else 0.0, size.y)


func _new_line() -> HBoxContainer:
	var line := HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 2)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(SideMark.new())
	var cell := Control.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := Label.new()
	words.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	cell.add_child(words)
	line.add_child(cell)
	line.add_child(SideMark.new())
	return line
