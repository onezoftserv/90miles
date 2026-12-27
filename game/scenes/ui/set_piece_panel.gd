class_name SetPiecePanel
extends HudHoldPanel
## The set-piece panel (la-balsa-en-la-sala, ui-shell "The set-piece panel"): opens on the HUD of the
## player whose press landed on a set piece's site (InteractPrompt.set_piece_pressed), from the HUD
## window kit as the choice panel. It shows the piece's name, its words wrapped, a blank row when there
## is room, one entry per choice whose `conditions` hold for this player (each in at most
## CHOICE_ROWS rows; an entry whose `needs` fail for this player now is dimmed) and the keys. Up and
## down move the highlight; interact asks the host for the highlighted choice and closes, or, on a
## dimmed entry, shows its refusal on the notice row and sends nothing; pause closes. It closes when the
## player walks out of the site's reach, goes down or leaves, or when the piece closes. Its rows are
## laid out by SetPieceRows and read from what this peer knows; the host decides (SetPieceSite.decide).

const FOOT_KEY: StringName = &"set_piece_foot"

## The site the panel is open at.
var site: SetPieceSite = null
## The choices on show, in the piece's order.
var shown: Array[ChoiceData] = []
var highlighted: int = 0
# The first row of each choice.
var _entry_rows: Array[int] = []


func _init() -> void:
	super()
	name = "SetPiecePanel"


## Opens the panel at `at` for this peer's player. Returns whether it opened.
func show_for(at: SetPieceSite) -> bool:
	if at == null or not is_instance_valid(at) or not at.is_open():
		return false
	var picks: Array[ChoiceData] = at.shown_choices(_body())
	if picks.is_empty():
		return false
	site = at
	shown = picks
	highlighted = 0
	return _start(at, SetPieceSite.REACH_TILES * IslandLayout.TILE)


## How many entries can be chosen.
func choice_count() -> int:
	return shown.size()


## Whether entry `index` shows dimmed: its needs fail for this peer's player now.
func is_dimmed(index: int) -> bool:
	if site == null or not is_instance_valid(site) or index < 0 or index >= shown.size():
		return false
	var body := _body()
	return body != null and not site.needs_hold(shown[index], body)


## Asks the host for entry `index` and closes; a dimmed entry shows its refusal instead and the panel
## stays. Returns whether an ask was sent.
func choose(index: int) -> bool:
	if not _open or site == null or not is_instance_valid(site) or index < 0 or index >= shown.size():
		return false
	var picked: ChoiceData = shown[index]
	if is_dimmed(index):
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		var refusal: String = SetPieceRows.refusal_of(picked, locale)
		if hud != null and is_instance_valid(hud) and hud.notice != null and not refusal.is_empty():
			hud.notice.show_line(refusal)
		return false
	site.send_ask(picked.id)
	close()
	return true


func choice_at(row: int) -> int:
	return SetPieceRows.entry_at(row, _entry_rows) if row < FOOT_ROW and not _rows[row].text.is_empty() else -1


func _move(direction: int) -> void:
	if choice_count() > 0:
		highlighted = posmod(highlighted + direction, choice_count())
		_refresh()


func _choose() -> void:
	choose(highlighted)


func _may_stay_open() -> bool:
	return super() and site != null and is_instance_valid(site) and site.is_open()


func _refresh() -> void:
	if site == null or not is_instance_valid(site) or site.piece == null:
		return
	var rows: PackedStringArray = SetPieceRows.rows_for(site.piece, shown, locale, _entry_rows)
	for index: int in rows.size():
		var entry: int = SetPieceRows.entry_at(index, _entry_rows)
		_set_row(index, rows[index], entry >= 0 and is_dimmed(entry), entry >= 0 and entry == highlighted)
	_clear_rows(rows.size())
	_set_row(PANEL_LINES - 1, text.line(FOOT_KEY, locale) % (_move_keys() + [_key(INTERACT_ACTION), _close_key()]))
