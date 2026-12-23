class_name ItemCard
extends Control
## item-card: the selected item's card, a dark HUD window (hud-window-kit) of short rows centred
## above the notice row, so it never reaches the meters window in the top-left corner or the strip
## under it. Its first two rows, the name and the weight, stand beside the item's picture, over a rule
## (con-su-dibujo). The strip shows it while the card button is held and hides it on release; the rows are
## ItemCardText's. Drawing only: it reads the item and writes nothing.

const VIEW_WIDTH: float = 640.0
const PANEL_STYLE: StringName = &"HudPanel"
const WELL_STYLE: StringName = &"HudSlot"

var tuning: ItemCardTuning = null
var panel: PanelContainer = PanelContainer.new()
# Typed with the base class: a typed array of one of our own classes can leak at exit.
var _rows: Array[Control] = []
var _shown: ItemCardText = null
var _well: Panel = Panel.new()
var _picture: TextureRect = TextureRect.new()
var _rule: ColorRect = ColorRect.new()


func _init() -> void:
	name = "ItemCard"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.name = "Panel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.theme_type_variation = PANEL_STYLE
	add_child(panel)
	_well.theme_type_variation = WELL_STYLE
	_rule.color = HudStyle.TRACK
	for node: Control in [_well, _rule]:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(node)
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_well.add_child(_picture)
	# la-ficha-en-grande: over the libreta's card, which its tallest rows reach with large letters.
	z_index = 1
	visible = false


func _ready() -> void:
	if tuning == null:
		tuning = load(ItemCardTuning.STANDARD_PATH) as ItemCardTuning


## Shows `card`'s rows beside `picture`; a card with no rows hides it.
func show_card(card: ItemCardText, picture: Texture2D = null) -> void:
	if card == null or card.size() == 0 or tuning == null:
		hide_card()
		return
	_shown = card
	while _rows.size() < card.size():
		var label := Label.new()
		label.name = "Row%d" % _rows.size()
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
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
		Letra.dress(label)
		label.position = tuning.row_rect(i).position
		label.size = tuning.row_rect(i).size
		label.add_theme_color_override(&"font_color", tone_color(card.tone(i)))
	_show_head(picture, rect.size.x, card.size() > tuning.head_rows)
	# la-pantalla-responde: it comes up from the strip it speaks of.
	if not visible:
		HudPop.play(self, HudPop.SLIDE, Vector2.DOWN)
	visible = true


func _show_head(picture: Texture2D, wide: float, ruled: bool) -> void:
	var slot: Rect2 = tuning.picture_rect()
	_well.position = slot.position
	_well.size = slot.size
	_picture.texture = picture
	if picture != null:
		_picture.size = picture.get_size()
		_picture.position = ((slot.size - _picture.size) / 2.0).floor()
	_rule.visible = ruled
	_rule.position = Vector2(tuning.pad_px, tuning.row_rect(tuning.head_rows).position.y - ceilf(tuning.rule_gap_px / 2.0))
	_rule.size = Vector2(wide - 2.0 * tuning.pad_px, 1.0)


func hide_card() -> void:
	_shown = null
	visible = false


## The rows on show, or null while hidden.
func shown() -> ItemCardText:
	return _shown if visible else null


## Where a card of `rows` rows sits, in HUD coordinates.
static func card_rect(rows: int, numbers: ItemCardTuning) -> Rect2:
	return numbers.rect(rows, VIEW_WIDTH)


static func tone_color(row_tone: ItemCardText.Tone) -> Color:
	match row_tone:
		ItemCardText.Tone.TITLE:
			return HudStyle.SUN
		ItemCardText.Tone.WARN:
			return HudStyle.ORANGE
		ItemCardText.Tone.DIM:
			return HudStyle.QUIET
	return HudStyle.CREAM
