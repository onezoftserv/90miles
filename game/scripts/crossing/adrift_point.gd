class_name AdriftPoint
extends Interactable
## lo-que-se-lleva-el-mar: a dropped item floating astern. A rider aboard holds interact on it to
## fish it out when it floats within reach (a swimmer takes it by touch, with no hold). It only
## reports the hold; the host's CrossingOverboard decides. It also draws the item: its own icon,
## bobbing, blinking through its last seconds (drawing only).

const PROMPT_ID: StringName = &"grab"
const BOB_S: float = 0.4
const BLINK_S: float = 0.15
## Over the sea and the hazards, under the deck.
const FLOAT_Z: int = -25

var crossing: Crossing = null
var overboard: CrossingOverboard = null
var thing_id: int = 0
## Where the item floats from this point: the point sits an arm's length nearer the deck.
var draw_offset: Vector2 = Vector2.ZERO


func _init() -> void:
	prompt_id = PROMPT_ID
	z_index = FLOAT_Z


func _process(_delta: float) -> void:
	queue_redraw()


func usable_by(by: Node) -> bool:
	if not is_instance_valid(crossing) or overboard == null or not by is PlayerBody:
		return false
	if overboard.thing(thing_id).is_empty():
		return false
	return crossing.rider_state(crossing.peer_of(by as PlayerBody)) == Crossing.Rider.ABOARD


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


func prompt_target(_by: Node, locale: String) -> String:
	var item := _item()
	return item.get_display_name(locale) if item != null else ""


## Whether the item is drawn this frame: always, but every other blink step near its end.
func shown() -> bool:
	if not is_instance_valid(crossing) or overboard == null:
		return false
	var entry: Dictionary = overboard.thing(thing_id)
	if entry.is_empty():
		return false
	var left: float = float(entry["until_s"]) - crossing.elapsed_s
	return left > overboard.tuning.blink_s or posmod(floori(left / BLINK_S), 2) == 0


func _item() -> ItemData:
	var entry: Dictionary = overboard.thing(thing_id) if overboard != null else {}
	return GameState.content.get_entry(&"items", entry.get("item", &"")) as ItemData if not entry.is_empty() else null


func _draw() -> void:
	if not shown():
		return
	var item := _item()
	var bob: float = float(posmod(floori(crossing.elapsed_s / BOB_S), 2))
	draw_set_transform(draw_offset + Vector2(CrossingRide.slip_px(crossing), 0.0))
	if item != null and item.sprite != null:
		var size: Vector2 = item.sprite.get_size()
		draw_texture(item.sprite, (-size * 0.5).floor() + Vector2(0.0, bob))
	else:
		draw_rect(Rect2(-4.0, -3.0 + bob, 8.0, 6.0), HudStyle.OUTLINE)
		draw_rect(Rect2(-3.0, -2.0 + bob, 6.0, 4.0), HudStyle.CREAM)
	draw_line(Vector2(-7.0, 5.0), Vector2(-3.0, 5.0), HudStyle.CREAM, 1.0)
	draw_line(Vector2(3.0, 5.0), Vector2(7.0, 5.0), HudStyle.CREAM, 1.0)
