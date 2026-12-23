class_name SetPieceRows
extends RefCounted
## la-balsa-en-la-sala (ui-shell "The set-piece panel"): the set-piece panel's rows, pure, so the
## panel (SetPiecePanel) and the content check (a piece's words fit its panel whole) read one layout.
## The panel is the HUD window kit's hold panel: ROWS text rows `row_width` pixels wide (HudHoldPanel's
## PANEL_LINES and row_width, held equal by a test; this script names no HUD node, so the content
## check and the smoke run's own script compile with no autoload). The rows: the piece's name, its words
## wrapped, a blank row when there is room, each choice's words in at most CHOICE_ROWS rows, and the
## keys on the last row.

const ROWS: int = 13
## The room a row's words have, normal and with large letters.
const ROW_WIDTH_PX: float = 272.0
const LARGE_ROW_WIDTH_PX: float = 292.0
## The most rows one choice's words take.
const CHOICE_ROWS: int = 2
const CUT: String = "…"


static func row_width() -> float:
	return LARGE_ROW_WIDTH_PX if Letra.is_large() else ROW_WIDTH_PX


## The words of `choice` in `locale` (Spanish when the English is empty).
static func label_of(choice: ChoiceData, locale: String) -> String:
	if choice == null:
		return ""
	return choice.label_en if locale.begins_with("en") and not choice.label_en.is_empty() else choice.label_es


## The line a refused `choice` shows in `locale`.
static func refusal_of(choice: ChoiceData, locale: String) -> String:
	if choice == null:
		return ""
	return choice.refusal_en if locale.begins_with("en") and not choice.refusal_en.is_empty() else choice.refusal_es


## `piece`'s words in `locale`.
static func words_of(piece: SetPieceData, locale: String) -> String:
	if piece == null:
		return ""
	return piece.description_en if locale.begins_with("en") and not piece.description_en.is_empty() else piece.description_es


## The panel's rows for `piece` with `choices` on show, in `locale`, the keys' row left out: the name,
## the words (cut with "…" to the room the choices leave), a blank row when there is room, then each
## choice's rows (at most CHOICE_ROWS, the last cut with "…"). `entry_rows` gets each choice's first
## row.
static func rows_for(piece: SetPieceData, choices: Array[ChoiceData], locale: String, entry_rows: Array[int] = []) -> PackedStringArray:
	var rows := PackedStringArray()
	entry_rows.clear()
	if piece == null:
		return rows
	rows.append(piece.get_display_name(locale))
	var entries: Array[PackedStringArray] = []
	var entry_count: int = 0
	for choice: ChoiceData in choices:
		var wrapped: PackedStringArray = Letra.balance(label_of(choice, locale), row_width())
		if wrapped.size() > CHOICE_ROWS:
			wrapped = wrapped.slice(0, CHOICE_ROWS)
			wrapped[CHOICE_ROWS - 1] = _cut(wrapped[CHOICE_ROWS - 1])
		entries.append(wrapped)
		entry_count += wrapped.size()
	var room: int = ROWS - 1 - rows.size() - entry_count
	var words: PackedStringArray = Letra.balance(words_of(piece, locale), row_width())
	if words.size() > room:
		words = words.slice(0, maxi(room, 0))
		if not words.is_empty():
			words[words.size() - 1] = _cut(words[words.size() - 1])
	rows.append_array(words)
	if rows.size() + entry_count < ROWS - 1:
		rows.append("")
	for wrapped: PackedStringArray in entries:
		entry_rows.append(rows.size())
		rows.append_array(wrapped)
	return rows


## Whether `piece`'s name, words and every choice fit the panel whole in `locale`: no row is cut.
static func fits(piece: SetPieceData, locale: String) -> bool:
	if piece == null:
		return true
	var entry_count: int = 0
	for choice: ChoiceData in piece.choices:
		var wrapped: PackedStringArray = Letra.balance(label_of(choice, locale), row_width())
		if wrapped.size() > CHOICE_ROWS:
			return false
		entry_count += wrapped.size()
	var words: int = Letra.wrap(words_of(piece, locale), row_width()).size()
	return Letra.width_px(piece.get_display_name(locale)) <= row_width() and 1 + words + entry_count + 1 <= ROWS


## The entry whose rows hold row `index` among rows laid out with `entry_rows` (its choices' first rows),
## or -1 for the name's, the words' and the blank row.
static func entry_at(index: int, entry_rows: Array[int]) -> int:
	var found: int = -1
	for entry: int in entry_rows.size():
		if index >= entry_rows[entry]:
			found = entry
	if found < 0:
		return -1
	var next_start: int = entry_rows[found + 1] if found + 1 < entry_rows.size() else ROWS - 1
	return found if index < next_start else -1


static func _cut(row: String) -> String:
	return Letra.cut(row + CUT, row_width()) if Letra.width_px(row + CUT) > row_width() else row + CUT
