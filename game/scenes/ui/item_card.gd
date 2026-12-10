class_name ItemCard
extends Control
## item-card: the selected item's card, a dark HUD window (hud-window-kit) of short rows centred
## above the notice row, so it never reaches the meters window in the top-left corner or the strip
## under it. The strip shows it while the card button is held and hides it on release; the rows are
## ItemCardText's. Drawing only: it reads the item and writes nothing.

const VIEW_WIDTH: float = 640.0
const PANEL_STYLE: StringName = &"HudPanel"

var tuning: ItemCardTuning = null
var panel: PanelContainer = PanelContainer.new()
# Typed with the base class: a typed array of one of our own classes can leak at exit.
var _rows: Array[Control] = []
var _shown: ItemCardText = null


func _init() -> void:
	name = "ItemCard"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.name = "Panel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.theme_type_variation = PANEL_STYLE
	add_child(panel)
	visible = false


func _ready() -> void:
	if tuning == null:
		tuning = load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning


## Shows `card`'s rows; a card with no rows hides it.
func show_card(card: ItemCardText) -> void:
	if card == null or card.size() == 0 or tuning == null:
		hide_card()
		return
	_shown = card
	while _rows.size() < card.size():
		var label := Label.new()
		label.name = "Row%d" % _rows.size()
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.clip_text = true
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(label)
		_rows.append(label)
	var rect: Rect2 = card_rect(card.size(), tuning)
	position = rect.position
	size = rect.size
	panel.position = Vector2.ZERO
	panel.size = rect.size
	for i: int in _rows.size():
		var label := _rows[i] as Label
		label.visible = i < card.size()
		if not label.visible:
			label.text = ""
			continue
		label.text = card.lines[i]
		label.position = Vector2(tuning.pad_px, tuning.pad_px + i * tuning.row_px)
		label.size = Vector2(rect.size.x - 2.0 * tuning.pad_px, tuning.row_px)
		label.add_theme_color_override(&"font_color", tone_color(card.tone(i)))
	visible = true


func hide_card() -> void:
	_shown = null
	visible = false


## The rows on show, or null while hidden.
func shown() -> ItemCardText:
	return _shown if visible else null


## Where a card of `rows` rows sits, in HUD coordinates: centred, its bottom on `bottom_y`.
static func card_rect(rows: int, numbers: ItemCardTuning) -> Rect2:
	var height: float = rows * numbers.row_px + 2.0 * numbers.pad_px
	return Rect2(floorf((VIEW_WIDTH - numbers.width_px) / 2.0), numbers.bottom_y - height, numbers.width_px, height)


static func tone_color(row_tone: ItemCardText.Tone) -> Color:
	match row_tone:
		ItemCardText.Tone.TITLE:
			return HudStyle.SUN
		ItemCardText.Tone.WARN:
			return HudStyle.ORANGE
	return HudStyle.CREAM
