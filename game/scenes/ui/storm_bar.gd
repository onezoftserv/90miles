class_name StormBar
extends Control
## el-ciclon (ui-shell "Telling the hurricane"): the hurricane's bar while it blows, drawn as the
## tiger's boss bar is (its name, a bar, one line) under the top rows: "EL CICLÓN", the share of its
## time still to blow, and whether the sea is rising or going down. It reads the island's keeper on
## this peer and changes nothing.
## la-pantalla-responde: it arrives and goes as the boss's bar does (BigBarCue).

const NODE_NAME: StringName = &"StormBar"
const BAR_SIZE: Vector2 = Vector2(180.0, 6.0)
const FONT_PX: int = 8

var session: CoopSession = null
## What is drawn now (tests read these).
var shown: bool = false
var share: float = 0.0
var line: String = ""
var title: String = ""
var _cue: BigBarCue = BigBarCue.new()


func _init() -> void:
	name = NODE_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_to_group(BossBar.GROUP)


func _process(delta: float) -> void:
	var left_share: float = share
	step()
	visible = _cue.step(delta, shown, share if shown else left_share, line)
	# Its own alpha: the HUD takes a staged scene's pieces away by their `modulate`.
	self_modulate.a = _cue.alpha()
	if visible:
		queue_redraw()


func bind(run_session: CoopSession) -> void:
	session = run_session
	step()


## Reads the keeper and redraws.
func step() -> void:
	var keeper: HurricaneKeeper = HurricaneKeeper.of(session) if is_instance_valid(session) else null
	var blowing: bool = keeper != null and keeper.tuning != null and keeper.is_blowing()
	shown = blowing
	visible = blowing
	if not blowing:
		share = 0.0
		return
	var locale: String = CoopSession.locale_of(session)
	share = keeper.left_share()
	title = keeper.tuning.bar_name(locale).to_upper()
	line = keeper.tuning.bar_line(keeper.tuning.sea_rising(keeper.weather, keeper.elapsed_s()), locale)
	queue_redraw()


## Where the bar is drawn on screen, as a boss's is; an empty rect while it does not show.
func drawn_rect() -> Rect2:
	return BossBar.rect_of(get_viewport_rect().size.x, line, BossBar.top_px(self, line)) if shown and is_visible_in_tree() else Rect2()


func _draw() -> void:
	var width: float = get_viewport_rect().size.x
	var left: float = (width - BAR_SIZE.x) / 2.0
	var top: float = BossBar.top_px(self, line)
	var font: Font = get_theme_default_font()
	if font != null and _cue.words():
		_outlined(font, Vector2(left, top - 2.0), title, HudStyle.CREAM)
	var bar := _cue.grown(Rect2(Vector2(left, top), BAR_SIZE))
	draw_rect(bar.grow(1.0), HudStyle.OUTLINE)
	draw_rect(bar, HudStyle.TRACK)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, BAR_SIZE.y)), HudStyle.ALERT)
	if font != null and _cue.words():
		_outlined(font, Vector2(left, top + BAR_SIZE.y + FONT_PX + 2.0 + _cue.line_rise()), line, HudStyle.CREAM)


func _outlined(font: Font, at: Vector2, text: String, colour: Color) -> void:
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_PX, 2, HudStyle.OUTLINE)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_PX, colour)
