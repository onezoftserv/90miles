class_name SpeechBubble
extends Node2D
## A quick-chat phrase over its speaker (coop-networking "Quick chat"): a label above the
## player for SHOW_S, and the phrase's voice clip when one exists. Added as a child of the
## speaker's body by CoopSession, so it follows the player. Over a player it follows the head
## (art-pass "Head anchor"; design.md P6, P11): its label's bottom on the head anchor, or above the
## name tag's label while the tag shows, and 3 px above the hidden mark and the interact prompt
## when they show over the same player. Island signs speak through it too, at OFFSET.

const SHOW_S: float = 2.5
## Over a speaker that is not a player: the top of the 16×16 sign post.
const OFFSET: Vector2 = Vector2(0.0, -16.0)
## Space left above a mark or a prompt below it (HUD px).
const STACK_GAP_PX: float = 3.0
## The label is the HUD's own font, cream on a dark plate with a cream edge, so a spoken line reads
## over sand, sea and night alike (owner's playtest, 2026-12-11: the outlined 8 px text did not).
const PLATE: Color = Color(HudStyle.OUTLINE, 0.92)
const PLATE_EDGE: Color = HudStyle.CREAM
const PLATE_PAD: Vector2 = Vector2(3.0, 2.0)
## A line with no width of its own wraps at this many pixels.
const WRAP_PX: float = 160.0
## A line stays at least this long for each glyph, so a long one can be read.
const READ_S_PER_GLYPH: float = 0.07
const READ_BASE_S: float = 1.5
## el-globo: the tail's rows under the plate, the pop-in's rise and time, and the fade at the end.
const TAIL_ROWS: int = 3
const POP_PX: float = 3.0
const POP_S: float = 0.1
const FADE_S: float = 0.25
const LOOK_NAME: StringName = &"BodyLook"
const TAG_NAME: StringName = &"NameTag"

## Set before the bubble enters the tree.
var text: String = ""
## The phrase's voice clip, or null while none has been recorded.
var voice: AudioStream = null
## Seconds it shows; a loudhailer line stays longer than a quick-chat phrase.
var show_s: float = SHOW_S
var _left_s: float = SHOW_S
var _age_s: float = 0.0

@onready var label: Label = $Label
@onready var voice_player: AudioStreamPlayer2D = $Voice


func _ready() -> void:
	position = OFFSET
	_left_s = maxf(show_s, READ_BASE_S + READ_S_PER_GLYPH * text.length())
	label.text = text
	# As wide as its words, up to WRAP_PX, centred over the speaker.
	var width: float = minf(label.get_minimum_size().x, WRAP_PX)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position.x = -roundf(width / 2.0)
	label.size.x = width
	label.custom_minimum_size.x = width
	if voice != null:
		voice_player.stream = voice
		voice_player.play()
	refresh()


func _process(delta: float) -> void:
	_age_s += delta
	refresh()
	_left_s -= delta
	modulate.a = clampf(_left_s / FADE_S, 0.0, 1.0)
	if _left_s <= 0.0:
		queue_free()


## el-globo: pixels the bubble is still below its place as it pops in (POP_PX on its first frame,
## 0 after POP_S), in whole pixels.
func pop_px() -> float:
	return roundf(POP_PX * (1.0 - clampf(_age_s / POP_S, 0.0, 1.0)))


func _draw() -> void:
	if label == null or label.text.is_empty():
		return
	var plate := Rect2(label.position, label.size).grow_individual(PLATE_PAD.x, PLATE_PAD.y, PLATE_PAD.x, PLATE_PAD.y)
	draw_rect(plate, PLATE)
	draw_rect(plate, PLATE_EDGE, false, 1.0)
	# el-globo: a tail under the plate's middle points at the speaker (DST's speech sits over the
	# head; the tail says whose line it is when two players stand close).
	var tip := Vector2(roundf(plate.get_center().x), plate.end.y)
	for row: int in TAIL_ROWS:
		var half: float = float(TAIL_ROWS - 1 - row)
		draw_rect(Rect2(tip + Vector2(-half - 1.0, float(row) - 1.0), Vector2(half * 2.0 + 3.0, 1.0)), PLATE_EDGE)
		draw_rect(Rect2(tip + Vector2(-half, float(row) - 1.0), Vector2(half * 2.0 + 1.0, 1.0)), PLATE)
	draw_rect(Rect2(tip + Vector2(0.0, float(TAIL_ROWS) - 1.0), Vector2(1.0, 1.0)), PLATE_EDGE)


## Places the bubble over its speaker now.
func refresh() -> void:
	queue_redraw()
	var player := get_parent() as PlayerBody
	if player == null:
		position = OFFSET + Vector2(0.0, pop_px())
		return
	var look := player.get_node_or_null(NodePath(LOOK_NAME)) as BodyLook
	var bottom: float = look.head_anchor_y() if look != null else OFFSET.y
	var tag := player.get_node_or_null(NodePath(TAG_NAME)) as NameTag
	if tag != null and tag.visible and tag.label != null:
		bottom = minf(bottom, tag.position.y + tag.label.position.y)
	# The HUD's pieces over the same player, below the bubble (design.md P11).
	for node: Node in get_tree().get_nodes_in_group(BodyMarks.GROUP):
		var marks := node as BodyMarks
		if marks != null and marks.has_marker(player):
			bottom = minf(bottom, _from_hud(player, marks.to_hud, marks.marker_rect(player).position.y - STACK_GAP_PX))
	for node: Node in get_tree().get_nodes_in_group(InteractPrompt.GROUP):
		var prompt := node as InteractPrompt
		if prompt != null and prompt.visible and (prompt.over_player() == player or _prompt_in_the_way(player, prompt, bottom)):
			bottom = minf(bottom, _from_hud(player, prompt.to_hud, prompt.prompt_rect().position.y - STACK_GAP_PX - PLATE_PAD.y))
	position = Vector2(0.0, bottom - TAIL_ROWS - (label.position.y + label.size.y) + pop_px())


# Whether `prompt`, shown over something else, lies where the bubble would be drawn with its bottom
# at `bottom` (the player's own pixels): the bubble then goes above it instead of under it.
func _prompt_in_the_way(player: PlayerBody, prompt: InteractPrompt, bottom: float) -> bool:
	var rect: Rect2 = prompt.prompt_rect()
	var canvas: Transform2D = player.get_global_transform_with_canvas()
	var centre: Vector2 = prompt.to_hud.call(canvas * Vector2(0.0, bottom))
	var mine := Rect2(centre.x - label.size.x / 2.0 - PLATE_PAD.x, centre.y - label.size.y - PLATE_PAD.y, label.size.x + PLATE_PAD.x * 2.0, label.size.y + PLATE_PAD.y * 2.0)
	return mine.intersects(rect)


# A HUD y as a y in `player`'s own pixels, through `to_hud` (the world view's mapping, which only
# moves and scales).
static func _from_hud(player: PlayerBody, to_hud: Callable, hud_y: float) -> float:
	var canvas: Transform2D = player.get_global_transform_with_canvas()
	var top: float = (to_hud.call(canvas * Vector2.ZERO) as Vector2).y
	var below: float = (to_hud.call(canvas * Vector2.DOWN) as Vector2).y
	if is_equal_approx(top, below):
		return hud_y - top
	return (hud_y - top) / (below - top)
