class_name NeveraDerivaView
extends Node2D
## la-nevera-a-la-deriva (art-pass "The floating cooler's look and the can's icon", design D8): the
## floating cooler as this peer draws it. The closed cooler's own icon on the cooler's cell, rising
## 1 px and settling again on a slow loop, with a thin ring of foam at its waterline and no shadow,
## over the sea and under a swimmer. Its keeper hides it once the cooler is taken. Drawing only: it
## reads its keeper and changes nothing.

const NAME: StringName = &"Look"
const ICON_ITEM: StringName = &"nevera_cerrada"
const ITEMS: StringName = &"items"
## One rise and settle, in seconds.
const BOB_S: float = 1.6
## The icon's top-left from the cell's centre: it sits low, its bottom third under the water.
const ICON_OFFSET: Vector2 = Vector2(-8.0, -11.0)
## The foam ring at the waterline: its centre and half sizes.
const FOAM_CENTRE: Vector2 = Vector2(0.0, 2.0)
const FOAM_HALF: Vector2 = Vector2(8.0, 2.0)
const FOAM_POINTS: int = 20
const FOAM: Color = Color(0.93, 0.97, 1.0, 0.85)
## Over the water and the ground, under the bodies.
const FLOAT_Z: int = -1

var keeper: NeveraDeriva = null
var icon: Texture2D = null
var clock_s: float = 0.0


func _init() -> void:
	name = NAME
	z_index = FLOAT_Z


## Draws `of_keeper`'s cooler on its cell.
func bind(of_keeper: NeveraDeriva) -> void:
	keeper = of_keeper
	position = of_keeper.spot()
	var content: ContentCatalog = GameState.content
	if content != null and content.has_entry(ITEMS, ICON_ITEM):
		var item := content.get_entry(ITEMS, ICON_ITEM) as ItemData
		icon = item.sprite if item != null else null
	visible = of_keeper.afloat


func _process(delta: float) -> void:
	clock_s += delta
	queue_redraw()


## How far up the cooler rides `clock_s` seconds into its loop: 1 px through the first half of each
## BOB_S, 0 through the second.
static func bob_px(at_s: float) -> float:
	return 1.0 if fposmod(at_s, BOB_S) < BOB_S * 0.5 else 0.0


func _draw() -> void:
	var rise := Vector2(0.0, -bob_px(clock_s))
	if icon != null:
		draw_texture(icon, ICON_OFFSET + rise)
	var ring := PackedVector2Array()
	for i: int in FOAM_POINTS + 1:
		var turn: float = TAU * float(i) / float(FOAM_POINTS)
		ring.append(FOAM_CENTRE + Vector2(cos(turn) * FOAM_HALF.x, sin(turn) * FOAM_HALF.y))
	draw_polyline(ring, FOAM, 1.0)
