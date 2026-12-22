class_name CompanionBadge
extends Control
## companion-badge: one companion on the HUD, a thin dark window of two lines: the companion's name
## and, under it, a health bar over a thinner row that holds the thirst bar and, beside it, the
## hunger bar (la-jama), next to what they need now ("Tiene sed", "No puede caminar", "Pide
## sábila"). A companion with no meters shows no bars; one who is gone shows only the name, greyed,
## and the line. It shows what CompanionBadges hands it and reads nothing itself.

const PANEL_STYLE: StringName = &"HudPanelTight"
const PAD: Vector2 = Vector2(3.0, 1.0)
const LINE_PX: float = 10.0
const BAR_GAP_PX: float = 4.0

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

var panel: PanelContainer = PanelContainer.new()
var name_label: Label = Label.new()
var need_label: Label = Label.new()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.name = "Panel"
	panel.theme_type_variation = PANEL_STYLE
	name_label.name = "Name"
	need_label.name = "Need"
	for piece: Control in [panel, name_label, need_label]:
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(piece)
	for label: Label in [name_label, need_label]:
		label.clip_text = true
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
	if kind == CompanionNeed.Kind.GONE:
		name_label.add_theme_color_override(&"font_color", tuning.gone_color)
		need_label.add_theme_color_override(&"font_color", tuning.gone_color)
	else:
		name_label.remove_theme_color_override(&"font_color")
		need_label.add_theme_color_override(&"font_color", tuning.need_color)
	place()
	queue_redraw()


## "<name> <health %> <thirst %> <need>", the row text the tests read ("-" for no bars).
func summary() -> String:
	var bars: String = "%d %d" % [roundi(health_share * 100.0), roundi(thirst_share * 100.0)] if bars_shown else "-"
	return ("%s %s %s" % [shown_name, bars, need]).strip_edges()


## The health bar's, the thirst bar's and the hunger bar's rects, in the badge's own coordinates:
## thirst and hunger share the row under the health bar, a pixel apart (la-jama).
func bar_rects() -> Array[Rect2]:
	var top: float = PAD.y + LINE_PX + 1.0
	var row: float = top + tuning.health_bar_px + 1.0
	var thirst_width: float = floorf((tuning.bar_width_px - 1.0) * 0.5)
	return [
		Rect2(PAD.x, top, tuning.bar_width_px, tuning.health_bar_px),
		Rect2(PAD.x, row, thirst_width, tuning.thirst_bar_px),
		Rect2(PAD.x + thirst_width + 1.0, row, tuning.bar_width_px - thirst_width - 1.0, tuning.thirst_bar_px),
	]


## lo-que-se-lee-entero: the width that shows the name and the need whole beside the bars.
func wanted_width() -> float:
	if tuning == null:
		return 0.0
	return ceilf(maxf(PAD.x + _text_width(name_label), _need_left() + _text_width(need_label)) + PAD.x)


func _need_left() -> float:
	return PAD.x + (tuning.bar_width_px + BAR_GAP_PX if bars_shown else 0.0)


static func _text_width(label: Label) -> float:
	var font: Font = label.get_theme_font(&"font")
	return font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label.get_theme_font_size(&"font_size")).x


## Lays the pieces out over the badge's size.
func place() -> void:
	if tuning == null:
		return
	panel.position = Vector2.ZERO
	panel.size = size
	name_label.position = PAD
	name_label.size = Vector2(size.x - 2.0 * PAD.x, LINE_PX)
	var left: float = _need_left()
	need_label.position = Vector2(left, PAD.y + LINE_PX - 1.0)
	need_label.size = Vector2(maxf(size.x - left - PAD.x, 0.0), LINE_PX)


func _draw() -> void:
	if tuning == null or not bars_shown:
		return
	var rects: Array[Rect2] = bar_rects()
	_bar(rects[0], health_share, tuning.health_color)
	_bar(rects[1], thirst_share, tuning.thirst_color)
	_bar(rects[2], hunger_share, tuning.hunger_color)


# A sliver never reads as empty: any share above 0 fills one whole pixel at least.
func _bar(rect: Rect2, share: float, fill: Color) -> void:
	draw_rect(rect, tuning.track_color)
	if share <= 0.0:
		return
	draw_rect(Rect2(rect.position, Vector2(maxf(roundf(rect.size.x * share), 1.0), rect.size.y)), fill)
