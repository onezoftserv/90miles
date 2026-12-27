class_name CompanionBadge
extends Control
## companion-badge: one companion on the HUD, a thin dark window of two lines: the companion's name
## and, under it, a health bar over a thinner row that holds the thirst bar and, beside it, the
## hunger bar (la-jama), next to what they need now ("Tiene sed", "No puede caminar", "Pide
## sábila"). A companion with no meters shows no bars; one who is gone shows only the name, greyed,
## and the line. It shows what CompanionBadges hands it and reads nothing itself.
## lo-chiquito: their own head stands at the window's left, cut from the figure they walk the island
## with, so a badge is known before its name is read; the bars are drawn over the window (they lay under
## it) and shaded as the player's own are.

const PANEL_STYLE: StringName = &"HudPanelTight"
const PAD: Vector2 = Vector2(4.0, 2.0)
## A line's height, by the size of the letters (que-se-vea-de-lejos: Letra's for a list).
const BARS_TOP_PX: Array[float] = [1.0, 3.0]
const BAR_GAP_PX: float = 4.0
## The head: this much of the figure from just over its top, and the gap to the words.
const HEAD_PX: Vector2 = Vector2(18.0, 18.0)
const HEAD_GAP_PX: float = 2.0

var tuning: CompanionBadgeTuning = null
## What is on show, for tests and for `summary`.
var npc_id: StringName = &""
var shown_name: String = ""
var need: String = ""
var need_kind: CompanionNeed.Kind = CompanionNeed.Kind.NONE
var health_share: float = 0.0
var thirst_share: float = 0.0
## la-jama: the hunger bar's share.
var hunger_share: float = 0.0
var bars_shown: bool = false
## lo-chiquito: the figure whose head is shown; null shows none and gives its room to the words.
var figure: Texture2D = null

## The pictures drawn over the window.
var art: Control = Control.new()
var panel: PanelContainer = PanelContainer.new()
var name_label: Label = Label.new()
var need_label: Label = Label.new()

# Figure -> where its head starts in the frame.
static var _heads: Dictionary[Texture2D, Vector2] = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.name = "Panel"
	panel.theme_type_variation = PANEL_STYLE
	name_label.name = "Name"
	need_label.name = "Need"
	art.name = "Art"
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	art.draw.connect(_draw_art)
	for piece: Control in [panel, art, name_label, need_label]:
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(piece)
	for label: Label in [name_label, need_label]:
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


## Shows `state` as `display_name`, with the need line `need_line` of kind `kind`.
func show_state(state: CompanionState, display_name: String, kind: CompanionNeed.Kind, need_line: String) -> void:
	npc_id = state.npc_id
	shown_name = display_name
	need = need_line
	need_kind = kind
	bars_shown = state.has_meters and state.alive
	health_share = state.health_share() if bars_shown else 0.0
	thirst_share = state.thirst_share() if bars_shown else 0.0
	hunger_share = state.hunger_share() if bars_shown else 0.0
	name_label.text = display_name
	need_label.text = need_line
	Letra.dress(name_label, true)
	Letra.dress(need_label, true)
	if kind == CompanionNeed.Kind.GONE:
		name_label.add_theme_color_override(&"font_color", tuning.gone_color)
		need_label.add_theme_color_override(&"font_color", tuning.gone_color)
	else:
		name_label.remove_theme_color_override(&"font_color")
		need_label.add_theme_color_override(&"font_color", tuning.need_color)
	place()
	art.queue_redraw()


## "<name> <health %> <thirst %> <need>", the row text the tests read ("-" for no bars).
func summary() -> String:
	var bars: String = "%d %d" % [roundi(health_share * 100.0), roundi(thirst_share * 100.0)] if bars_shown else "-"
	return ("%s %s %s" % [shown_name, bars, need]).strip_edges()


## The health bar's, the thirst bar's and the hunger bar's rects, in the badge's own coordinates:
## thirst and hunger share the row under the health bar, a pixel apart (la-jama).
func bar_rects() -> Array[Rect2]:
	var left: float = _words_left()
	var top: float = PAD.y + Letra.list_row_px() + BARS_TOP_PX[Letra.size]
	var row: float = top + tuning.health_bar_px + 1.0
	var thirst_width: float = floorf((tuning.bar_width_px - 1.0) * 0.5)
	return [
		Rect2(left, top, tuning.bar_width_px, tuning.health_bar_px),
		Rect2(left, row, thirst_width, tuning.thirst_bar_px),
		Rect2(left + thirst_width + 1.0, row, tuning.bar_width_px - thirst_width - 1.0, tuning.thirst_bar_px),
	]


## Where the head stands, its chin on the window's lower edge; empty with no figure.
func head_rect() -> Rect2:
	return Rect2(Vector2(PAD.x - 1.0, size.y - 3.0 - HEAD_PX.y), HEAD_PX) if figure != null else Rect2()


## lo-que-se-lee-entero: the width that shows the name and the need whole beside the bars.
func wanted_width() -> float:
	if tuning == null:
		return 0.0
	return ceilf(maxf(_words_left() + _text_width(name_label), _need_left() + _text_width(need_label)) + PAD.x)


func _words_left() -> float:
	return PAD.x + (HEAD_PX.x + HEAD_GAP_PX if figure != null else 0.0)


func _need_left() -> float:
	return _words_left() + (tuning.bar_width_px + BAR_GAP_PX if bars_shown else 0.0)


static func _text_width(label: Label) -> float:
	var font: Font = label.get_theme_font(&"font")
	return font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label.get_theme_font_size(&"font_size")).x


## Lays the pieces out over the badge's size.
func place() -> void:
	if tuning == null:
		return
	panel.position = Vector2.ZERO
	panel.size = size
	name_label.position = Vector2(_words_left(), PAD.y)
	name_label.size = Vector2(maxf(size.x - _words_left() - PAD.x, 0.0), Letra.list_row_px())
	var left: float = _need_left()
	need_label.position = Vector2(left, PAD.y + Letra.list_row_px())
	need_label.size = Vector2(maxf(size.x - left - PAD.x, 0.0), Letra.list_row_px())


func _draw_art() -> void:
	if tuning == null:
		return
	if figure != null:
		art.draw_texture_rect_region(figure, head_rect(), Rect2(head_of(figure), HEAD_PX), tuning.gone_tint if need_kind == CompanionNeed.Kind.GONE else Color.WHITE)
	if not bars_shown:
		return
	var rects: Array[Rect2] = bar_rects()
	_bar(rects[0], health_share, tuning.health_ramp)
	_bar(rects[1], thirst_share, tuning.thirst_ramp)
	_bar(rects[2], hunger_share, tuning.hunger_ramp)


## Where a figure's head starts in its frame: over its first drawn row, about its middle.
static func head_of(from: Texture2D) -> Vector2:
	if not _heads.has(from):
		var image: Image = from.get_image()
		var drawn: Rect2i = image.get_used_rect() if image != null else Rect2i(Vector2i.ZERO, Vector2i(from.get_size()))
		_heads[from] = Vector2(roundf(from.get_size().x * 0.5 - HEAD_PX.x * 0.5), drawn.position.y)
	return _heads[from]


# One bar: its empty part, then the fill with the light row over it and the dark row under it, from the
# meter's own ramp. A sliver never reads as empty: any share above 0 fills one whole pixel at least.
func _bar(rect: Rect2, share: float, ramp: Texture2D) -> void:
	art.draw_rect(rect, tuning.track_color)
	if share <= 0.0 or ramp == null:
		return
	var fill := Rect2(rect.position, Vector2(maxf(roundf(rect.size.x * share), 1.0), rect.size.y))
	art.draw_texture_rect(ramp, fill, false)
