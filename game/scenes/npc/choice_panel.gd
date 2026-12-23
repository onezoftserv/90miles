class_name ChoicePanel
extends HudHoldPanel
## The choice panel (la-farera, npcs-dialogue "Choices in a talk"): opens on the HUD of the player
## whose talk with a standing NPC ran to a last line that ends with choices. It shows the NPC's name,
## one row per choice that holds for this player (at most three) and the keys. Up and down move the
## highlight, interact asks the host for the highlighted choice and closes, pause closes with nothing
## picked (the question comes back when that line plays again). Nothing here changes the game.
## con-su-dibujo: it stands where the talk's card stood, as wide as its words, with the NPC's portrait.

const VIEW_WIDTH_PX: float = 640.0
const FRAME_PX: float = ScenePanel.FRAME_SIZE.x
const FRAME_GAP_PX: float = 6.0
const LEAST_WIDTH_PX: float = 200.0

var choices: NpcChoices = null
var npc: NpcData = null
## The talk's last line the choices answer.
var line_id: StringName = &""
var shown: Array[ChoiceData] = []
var highlighted: int = 0
var _frame: PanelContainer = PanelContainer.new()
var _portrait: TextureRect = TextureRect.new()


func _init() -> void:
	super()
	name = "ChoicePanel"
	_frame.theme_type_variation = ScenePanel.FRAME_VARIATION
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP
	for node: Control in [_frame, _portrait]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(node)


## As wide as its widest row, in the middle of the view, its foot where the talk's card had it.
func panel_rect() -> Rect2:
	var widest: float = LEAST_WIDTH_PX - 2.0 * PADDING.x - FRAME_PX - FRAME_GAP_PX
	for row: Label in _rows:
		widest = maxf(widest, Letra.width_px(row.text))
	var tall: float = _inner_px() + 2.0 * PADDING.y + Letra.tail_px()
	var wide: float = ceilf(widest) + 2.0 * PADDING.x + FRAME_PX + FRAME_GAP_PX
	var foot: float = NpcTalkPanel.BOTTOM - (NpcTalkPanel.LARGE_RISE_PX if Letra.is_large() else 0.0)
	return Rect2(floorf((VIEW_WIDTH_PX - wide) / 2.0), foot - tall, wide, tall)


func _inner_px() -> float:
	return maxf(super(), FRAME_PX)


func _row_left(_index: int) -> float:
	return FRAME_PX + FRAME_GAP_PX


func _lay_out() -> void:
	super()
	_frame.position = panel_rect().position + PADDING
	_frame.size = ScenePanel.FRAME_SIZE
	_portrait.position = _frame.position + (ScenePanel.FRAME_SIZE - ScenePanel.PORTRAIT_SIZE) / 2.0
	_portrait.size = ScenePanel.PORTRAIT_SIZE


## Opens the panel for `of_npc`, who stands at `speaker`, with `picks` for the line `at_line`.
func show_for(of_npc: NpcData, at_line: StringName, picks: Array[ChoiceData], speaker: Node2D) -> bool:
	if of_npc == null or picks.is_empty():
		return false
	npc = of_npc
	line_id = at_line
	shown = picks.slice(0, NpcChoices.MAX_CHOICES)
	highlighted = 0
	_portrait.texture = NpcBody.portrait_of(of_npc)
	return _start(speaker, NpcChoices.REACH_TILES * IslandLayout.TILE)


## How many rows can be chosen.
func choice_count() -> int:
	return shown.size()


## Asks the host for row `index` and closes. Returns whether an ask was sent.
func choose(index: int) -> bool:
	if not _open or choices == null or npc == null or index < 0 or index >= shown.size():
		return false
	choices.send_ask(npc.id, line_id, shown[index].id)
	close()
	return true


## The words of `choice` in `locale` (Spanish when the English is empty).
static func label_of(choice: ChoiceData, locale: String) -> String:
	if choice == null:
		return ""
	return choice.label_en if locale.begins_with("en") and not choice.label_en.is_empty() else choice.label_es


func choice_at(row: int) -> int:
	return row - head_rows if row >= head_rows and row < head_rows + shown.size() else -1


func _move(direction: int) -> void:
	if choice_count() > 0:
		highlighted = posmod(highlighted + direction, choice_count())
		_refresh()


func _choose() -> void:
	choose(highlighted)


func _refresh() -> void:
	if npc == null:
		return
	var row: int = 0
	_set_row(row, text.line(&"choice_head", locale) % npc.get_display_name(locale))
	row += 1
	for index: int in shown.size():
		_set_row(row, label_of(shown[index], locale), false, index == highlighted)
		row += 1
	_clear_rows(row)
	_set_row(PANEL_LINES - 1, text.line(&"choice_foot", locale) % (_move_keys() + [_key(INTERACT_ACTION), _close_key()]))
