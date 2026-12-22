class_name BossBar
extends CanvasLayer
## el-tigre: a bodied boss's bar at the top of the screen on every peer (Don't Starve Together's
## boss health bar): its name, its health, and one line of what it does now, shown while this
## peer's player is near it. The boss creature adds it as its child; drawing only, it reads the
## synced creature (`health_left`, the state) and changes nothing. It also draws the boss larger
## than its kind.

const NODE_NAME: StringName = &"BossBar"
## Above the run HUD (layer 3), under menus.
const LAYER: int = 4
## Shown while this peer's player is this many tiles from the boss.
const NEAR_TILES: float = 18.0
const BAR_SIZE: Vector2 = Vector2(180.0, 6.0)
## la-jefa-avisa: under the clock, journey and objective rows (y 4 to 42) and the libreta's card
## beneath them (y 44 to 82), so it never covers the rows it used to draw across.
const TOP_PX: float = 94.0
const FONT_PX: int = 8
## How much larger than its kind the boss is drawn.
const BOSS_SCALE: float = 1.6
## la-barra: the bars on show (the hurricane's too), which the speech bubbles and the marks over the
## world keep clear of (RunHud.panel_rects). Each answers `drawn_rect`.
const GROUP: StringName = &"boss_bars"
## The keys of `CreatureData.bar_lines` that are not a state of the boss's brain.
const ASLEEP: StringName = &"asleep"
const ENRAGED: StringName = &"enraged"
const WINDUP: StringName = &"windup"
const DEFAULT: StringName = &"default"
## The lines drawn in the warning colour: what is about to hurt.
const WARNINGS: Array[StringName] = [ENRAGED, WINDUP, &"rise", &"circle", &"strike"]

## What is drawn now (tests read these).
var shown: bool = false
var share: float = 1.0
var line: String = ""
## The key of `line` among the boss's bar lines.
var line_key: StringName = DEFAULT

var _panel: Control = null


func _init() -> void:
	name = NODE_NAME
	layer = LAYER


func _ready() -> void:
	add_to_group(GROUP)
	_panel = Control.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.draw.connect(_draw_panel)
	add_child(_panel)
	var creature := get_parent() as Creature
	if creature != null:
		var look := creature.get_node_or_null(^"Look") as Node2D
		if look != null:
			look.scale = Vector2(BOSS_SCALE, BOSS_SCALE)


func _process(_delta: float) -> void:
	step()


## Reads the boss and this peer's player and redraws.
func step() -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null:
		return
	var local := _local_player(creature)
	shown = local != null and local.global_position.distance_to(creature.global_position) <= NEAR_TILES * CreatureNav.TILE
	share = clampf(creature.health_left / maxf(float(creature.data.health), 1.0), 0.0, 1.0)
	line_key = key_of(creature)
	line = HudText.pick(creature.data.bar_lines.get(line_key, PackedStringArray()), CoopSession.locale_of(CoopSession.of(creature)))
	_panel.visible = shown
	_panel.queue_redraw()


## Which of its bar lines `creature` reads now, from what every peer holds: asleep, else about to
## hit, else what it is doing, else furious under half its health, else its usual one. A moment it has no line for falls to
## the next.
static func key_of(creature: Creature) -> StringName:
	var lines: Dictionary[StringName, PackedStringArray] = creature.data.bar_lines
	if creature.asleep and lines.has(ASLEEP):
		return ASLEEP
	if creature.windup > 0.0 and lines.has(WINDUP):
		return WINDUP
	var state: StringName = CreatureTell.state_of(creature)
	if lines.has(state):
		return state
	if lines.has(ENRAGED) and creature.health_left < float(creature.data.health) * TigerHunt.RAGE_SHARE:
		return ENRAGED
	return DEFAULT


## Where the bar is drawn on screen, its title and line with it; an empty rect while it does not show.
func drawn_rect() -> Rect2:
	if not shown or _panel == null or not _panel.is_visible_in_tree():
		return Rect2()
	return rect_of(_panel.get_viewport_rect().size.x, line, top_px(_panel, line))


## Where the bar itself starts for `piece`, which draws it with `text` under it: TOP_PX, or under the
## libreta's card while one tall enough to cover it is up.
static func top_px(piece: Control, text: String) -> float:
	var top: float = TOP_PX
	if not piece.is_inside_tree():
		return top
	var usual: Rect2 = rect_of(piece.get_viewport_rect().size.x, text)
	for node: Node in piece.get_tree().get_nodes_in_group(LibretaCard.AVOID_GROUP):
		var card := node as Control
		if card != null and card.get_parent() is LibretaCard and card.is_visible_in_tree() and card.get_global_rect().intersects(usual):
			top = maxf(top, card.get_global_rect().end.y + 4.0 + FONT_PX)
	return top


## The room a bar that starts at `top`, with `text` under it, takes on a view `width` wide.
static func rect_of(width: float, text: String, top: float = TOP_PX) -> Rect2:
	var left: float = (width - BAR_SIZE.x) / 2.0
	return Rect2(left, top - 2.0 - FONT_PX, maxf(BAR_SIZE.x, HudStyle.text_px(text)), FONT_PX + 2.0 + BAR_SIZE.y + FONT_PX + 4.0)


func _draw_panel() -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null:
		return
	var width: float = _panel.get_viewport_rect().size.x
	var left: float = (width - BAR_SIZE.x) / 2.0
	var top: float = top_px(_panel, line)
	var font: Font = _panel.get_theme_default_font()
	var english: bool = CoopSession.locale_of(CoopSession.of(creature)).begins_with("en")
	var title: String = creature.data.get_display_name("en" if english else "es").to_upper()
	if font != null:
		_outlined(font, Vector2(left, top - 2.0), title, HudStyle.CREAM)
	var bar := Rect2(Vector2(left, top), BAR_SIZE)
	_panel.draw_rect(bar.grow(1.0), HudStyle.OUTLINE)
	_panel.draw_rect(bar, HudStyle.TRACK)
	_panel.draw_rect(Rect2(bar.position, Vector2(BAR_SIZE.x * share, BAR_SIZE.y)), HudStyle.ALERT)
	if font != null:
		_outlined(font, Vector2(left, top + BAR_SIZE.y + FONT_PX + 2.0), line, HudStyle.SUN if WARNINGS.has(line_key) else HudStyle.CREAM)


func _outlined(font: Font, at: Vector2, text: String, colour: Color) -> void:
	_panel.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_PX, 2, HudStyle.OUTLINE)
	_panel.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_PX, colour)


# This peer's own player in the boss's session, or null.
func _local_player(creature: Creature) -> PlayerBody:
	if not creature.is_inside_tree():
		return null
	for node: Node in creature.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body != null and body.local_player and body.player_input.enabled:
			return body
	return null
