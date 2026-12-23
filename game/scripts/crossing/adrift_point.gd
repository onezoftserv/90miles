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
## bota-algo: a rider threw it over themselves (`CrossingOverboard.throw_over`).
var thrown: bool = false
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
	if crossing.rider_state(crossing.peer_of(by as PlayerBody)) != Crossing.Rider.ABOARD:
		return false
	# bota-algo: whoever threw it over knows why, so it waits for a leak, for a fish on the line and for room, and
	# says nothing.
	if thrown and (crossing.stove.leak_in_reach(crossing, by) or crossing.troll.fish_in_reach(by as PlayerBody)):
		return false
	return not thrown or BagRoom.why(self, by as PlayerBody) == Inventory.Room.ROOM_OK


func prompt_id_for(_by: Node) -> StringName:
	return PROMPT_ID


func prompt_target(_by: Node, locale: String) -> String:
	return PlantLooks.shown_name(_item(), self, locale)


## bota-algo: it goes back in the bag, so the prompt says when there is no room.
func bag_item(_by: Node) -> StringName:
	var item := _item()
	return item.id if item != null else &""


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
	var icon: Texture2D = PlantLooks.shown_icon(item, self)
	if icon != null:
		var size: Vector2 = icon.get_size()
		draw_texture(icon, (-size * 0.5).floor() + Vector2(0.0, bob))
	else:
		draw_rect(Rect2(-4.0, -3.0 + bob, 8.0, 6.0), HudStyle.OUTLINE)
		draw_rect(Rect2(-3.0, -2.0 + bob, 6.0, 4.0), HudStyle.CREAM)
	draw_line(Vector2(-7.0, 5.0), Vector2(-3.0, 5.0), HudStyle.CREAM, 1.0)
	draw_line(Vector2(3.0, 5.0), Vector2(7.0, 5.0), HudStyle.CREAM, 1.0)
