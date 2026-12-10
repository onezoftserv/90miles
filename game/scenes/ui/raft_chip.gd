class_name RaftChip
extends PanelContainer
## la-travesia, ui-shell "Raft chip": the party's raft, on screen whenever there is one. A small dark
## window under the meters window, as wide as it: "Balsa 70/120", a pip per fitting a raft can take
## (cream when fitted, the dark track colour when not, in the catalog's order: clavazón, defensas,
## toldo) and under them a 2 px integrity bar. The words, the bar and nothing else step cream, orange
## and red with RaftReadout. Ashore it reads the session's built raft (`Raft`, whose state the host
## sends every peer); at sea the viewer's crossing HUD hands it the vessel (`sea_source`), and that
## HUD's strip then leaves its own integrity words out. No raft, no chip. RunHud places and feeds it
## every frame; it only redraws on a change. It never moves or blinks. Drawing only.

const GROUP: StringName = RaftReadout.CHIP_GROUP
const RAFT_NAME: NodePath = ^"Raft"
const HEIGHT_PX: float = 19.0
const PIP_SIZE: Vector2 = Vector2(4.0, 5.0)
const PIP_GAP_PX: float = 2.0
const BAR_HEIGHT_PX: float = 2.0

## The crossing HUD this chip read its vessel from on the last refresh, or null ashore.
var sea_source: Node = null
## What the chip shows now, or null while hidden.
var readout: RaftReadout = null

var _label: Label = Label.new()
var _pips: Control = Control.new()
var _bar: Control = Control.new()
var _known: Array[StringName] = []
var _shown_key: String = ""


func _ready() -> void:
	add_to_group(GROUP)
	_known = RaftReadout.known_fittings()
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override(&"separation", 1)
	add_child(column)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", 2)
	column.add_child(row)
	_label.name = &"Words"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.custom_minimum_size = Vector2(0.0, 10.0)
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.clip_text = true
	row.add_child(_label)
	_pips.name = &"Fittings"
	_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pips.custom_minimum_size = Vector2(pips_width(), 10.0)
	_pips.draw.connect(_draw_pips)
	row.add_child(_pips)
	_bar.name = &"Bar"
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.custom_minimum_size = Vector2(0.0, BAR_HEIGHT_PX)
	_bar.draw.connect(_draw_bar)
	column.add_child(_bar)
	visible = false


## Shows `next` at `top_left`, `width` wide; null hides the chip.
func show_readout(next: RaftReadout, source: Node, top_left: Vector2, width: float) -> void:
	readout = next
	sea_source = source if next != null else null
	visible = next != null
	if next == null:
		_shown_key = ""
		return
	position = top_left
	size = Vector2(width, HEIGHT_PX)
	var key: String = "%s|%.2f|%.2f|%s" % [next.label, next.value, next.maximum, next.fittings]
	if key == _shown_key:
		return
	_shown_key = key
	_label.text = next.label
	_label.add_theme_color_override(&"font_color", next.color())
	_pips.queue_redraw()
	_bar.queue_redraw()


## The readout for `session` as this peer holds it: the vessel of the viewer's crossing when one
## shows (found in `sea_group`, asked by name so this HUD never loads the crossing's scripts), else
## the built raft on the island, else null. `source_out` gets the crossing HUD it came from.
static func find(session: CoopSession, words: HudText, locale: String, sea_group: StringName, source_out: Array[Node]) -> RaftReadout:
	if not is_instance_valid(session) or not session.is_inside_tree():
		return null
	for node: Node in session.get_tree().get_nodes_in_group(sea_group):
		if CoopSession.of(node) != session or not node.has_method(&"vessel_readout") or not node.call(&"shown_to_viewer"):
			continue
		var at_sea := node.call(&"vessel_readout", locale) as RaftReadout
		if at_sea != null:
			source_out.append(node)
			return at_sea
		# A crossing with no vessel (swimmers): there is no raft to show, on the beach either.
		return null
	return of_raft(session.get_node_or_null(RAFT_NAME) as Raft, words, locale)


## The readout of a built `raft` on the beach, or null for none or one with no integrity yet.
static func of_raft(raft: Raft, text: HudText, locale: String) -> RaftReadout:
	if raft == null or raft.max_integrity <= 0.0:
		return null
	var words_now: String = text.line(&"raft_state", locale) % [ceili(raft.integrity), roundi(raft.max_integrity)]
	return RaftReadout.of_vessel(words_now, raft.integrity, raft.max_integrity, raft.fittings, true)


## The words on show ("Balsa 70/120"), or "" while hidden.
func words() -> String:
	return _label.text if visible else ""


## The words' colour now.
func words_color() -> Color:
	return _label.get_theme_color(&"font_color")


## One entry per fitting a raft can take, in order: whether this raft has it.
func pips() -> Array[bool]:
	var fitted: Array[bool] = []
	for id: StringName in _known:
		fitted.append(readout != null and readout.fittings.has(id))
	return fitted


## The width the pips take, in pixels.
func pips_width() -> float:
	var count: int = _known.size()
	return float(count) * PIP_SIZE.x + float(maxi(count - 1, 0)) * PIP_GAP_PX


## How many pixels of the bar are filled.
func bar_fill_px() -> float:
	if readout == null:
		return 0.0
	var filled: float = roundf(_bar.size.x * readout.ratio())
	# A sliver never reads as empty.
	return maxf(filled, 1.0) if readout.value > 0.0 else 0.0


func _draw_pips() -> void:
	var fitted: Array[bool] = pips()
	var top: float = floorf((_pips.size.y - PIP_SIZE.y) / 2.0)
	for i: int in fitted.size():
		var at := Vector2(float(i) * (PIP_SIZE.x + PIP_GAP_PX), top)
		_pips.draw_rect(Rect2(at, PIP_SIZE), HudStyle.CREAM if fitted[i] else HudStyle.TRACK)
		if not fitted[i]:
			_pips.draw_rect(Rect2(at + Vector2.ONE, PIP_SIZE - Vector2(2.0, 2.0)), HudStyle.OUTLINE)


func _draw_bar() -> void:
	_bar.draw_rect(Rect2(Vector2.ZERO, _bar.size), HudStyle.TRACK)
	if readout != null:
		_bar.draw_rect(Rect2(Vector2.ZERO, Vector2(bar_fill_px(), _bar.size.y)), readout.color())
