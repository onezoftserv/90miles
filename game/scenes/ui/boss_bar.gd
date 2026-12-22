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
const LINES: Dictionary[StringName, Array] = {
	&"hunting": ["Ronda el cayo: sigue la balsa que sale", "It circles the cay: it'll follow any raft that leaves"],
	&"driven": ["Se fue mar afuera... por ahora", "Gone out to sea... for now"],
	&"enraged": ["¡Está brava!", "It's furious!"],
}

## What is drawn now (tests read these).
var shown: bool = false
var share: float = 1.0
var line: String = ""

var _panel: Control = null


func _init() -> void:
	name = NODE_NAME
	layer = LAYER


func _ready() -> void:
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
	var key: StringName = &"hunting"
	if CreatureTell.state_of(creature) == &"driven_off":
		key = &"driven"
	elif share < TigerHunt.RAGE_SHARE:
		key = &"enraged"
	var english: bool = CoopSession.locale_of(CoopSession.of(creature)).begins_with("en")
	line = String(LINES[key][1 if english else 0])
	_panel.visible = shown
	_panel.queue_redraw()


func _draw_panel() -> void:
	var creature := get_parent() as Creature
	if creature == null or creature.data == null:
		return
	var width: float = _panel.get_viewport_rect().size.x
	var left: float = (width - BAR_SIZE.x) / 2.0
	var font: Font = _panel.get_theme_default_font()
	var english: bool = CoopSession.locale_of(CoopSession.of(creature)).begins_with("en")
	var title: String = creature.data.get_display_name("en" if english else "es").to_upper()
	if font != null:
		_outlined(font, Vector2(left, TOP_PX - 2.0), title, HudStyle.CREAM)
	var bar := Rect2(Vector2(left, TOP_PX), BAR_SIZE)
	_panel.draw_rect(bar.grow(1.0), HudStyle.OUTLINE)
	_panel.draw_rect(bar, HudStyle.TRACK)
	_panel.draw_rect(Rect2(bar.position, Vector2(BAR_SIZE.x * share, BAR_SIZE.y)), HudStyle.ALERT)
	if font != null:
		_outlined(font, Vector2(left, TOP_PX + BAR_SIZE.y + FONT_PX + 2.0), line, HudStyle.SUN if share < TigerHunt.RAGE_SHARE else HudStyle.CREAM)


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
