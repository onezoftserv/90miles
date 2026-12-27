class_name AdriftPoint
extends Interactable
## lo-que-se-lleva-el-mar: a dropped item floating astern. A rider aboard holds interact on it to
## fish it out when it floats within reach (a swimmer takes it by touch, with no hold). It only
## reports the hold; the host's CrossingOverboard decides. It also draws the item (drawing only).
## del-agua-a-la-balsa: it flies out of its owner's hands, throws up the water where it falls, floats to its
## waterline in a ring as the flotsam does, and through its last seconds goes under a pixel at a time.

const PROMPT_ID: StringName = &"grab"
## Over the sea and the hazards, under the deck.
const FLOAT_Z: int = -25
## In the air: over the deck and who stands on it.
const FLY_Z: int = 3
const FLY_S: float = 0.36
const FLY_HOP_PX: float = 14.0
## The ring round what floats (2 frames, side by side).
const RING: Texture2D = preload("res://assets/art/sea/flotsam_ring.png")

var crossing: Crossing = null
var overboard: CrossingOverboard = null
var thing_id: int = 0
## bota-algo: a rider threw it over themselves (`CrossingOverboard.throw_over`).
var thrown: bool = false
## Where the item floats from this point: the point sits an arm's length nearer the deck.
var draw_offset: Vector2 = Vector2.ZERO

# Where its owner's hands were as it left them (INF: this peer did not see it go), and the water it throws up.
var _from: Vector2 = Vector2.INF
var _flew: bool = false
var _marks: SeaMarks = null
var _cut_of: Texture2D = null
var _cut: Rect2 = Rect2(0.0, 0.0, 8.0, 6.0)
var _sunk_px: int = 0


func _init() -> void:
	prompt_id = PROMPT_ID
	z_index = FLOAT_Z


func _process(delta: float) -> void:
	step(delta)


## One frame of its picture.
func step(delta: float) -> void:
	var flying: bool = in_the_air()
	if flying and not _flew:
		_leave_the_hands()
	elif _flew and not flying:
		_fall_in()
	_flew = flying
	z_index = FLY_Z if flying else FLOAT_Z
	if sunk_px() != _sunk_px:
		_sunk_px = sunk_px()
		if _sunk_px == 1:
			_water().ring(floats_at() + Vector2(0.0, 4.0))
	if _marks != null:
		_marks.step(delta)
	queue_redraw()


## Whether it is still on its way from its owner's hands to the water.
func in_the_air() -> bool:
	return shown() and _age_s() < FLY_S


## Where it floats, or where it is in the air, in the world.
func drawn_at() -> Vector2:
	if _from == Vector2.INF or not in_the_air():
		return floats_at()
	var share: float = clampf(_age_s() / FLY_S, 0.0, 1.0)
	return (_from.lerp(floats_at(), share) - Vector2(0.0, sin(PI * share) * FLY_HOP_PX)).round()


func floats_at() -> Vector2:
	return global_position + (draw_offset + Vector2(CrossingRide.slip_px(crossing), 0.0)).round()


## How many of its rows the sea has over its waterline: none until its last seconds, all of it at the end.
func sunk_px() -> int:
	if not shown() or in_the_air():
		return 0
	var left_s: float = float(overboard.thing(thing_id)["until_s"]) - crossing.elapsed_s
	return floori((1.0 - clampf(left_s / maxf(overboard.tuning.sink_s, 0.01), 0.0, 1.0)) * _waterline().size.y)


func _age_s() -> float:
	return crossing.elapsed_s - float(overboard.thing(thing_id).get("from_s", -INF))


func _leave_the_hands() -> void:
	var body := crossing.body_of(int(overboard.thing(thing_id)["owner"]))
	if body == null:
		return
	_from = body.global_position + body.drawn_off
	# por-donde-viene-la-ola: a swell has their body over the far side already, and the figure still where it stood.
	var look := body.get_node_or_null(^"Look") as PlayerLook
	if look != null and look.water.passage.drawn().distance_to(_from) <= look.water.tuning.far_px:
		_from = look.water.passage.drawn()
	_from += TakeFly.HANDS


func _fall_in() -> void:
	if not shown():
		return
	var at: Vector2 = floats_at() + Vector2(0.0, 4.0)
	_water().throws.splash(at, true)
	_water().ring(at, 0.1)


func _water() -> SeaMarks:
	if _marks == null:
		_marks = SeaMarks.new()
		_marks.drift = Vector2(0.0, crossing.tuning.scroll_tiles_per_s * Crossing.TILE_PX * crossing.route.speed_multiplier)
		add_child(_marks)
	return _marks


# The part of its icon over the water.
func _waterline() -> Rect2:
	var icon: Texture2D = PlantLooks.shown_icon(_item(), self)
	if icon != _cut_of:
		_cut_of = icon
		_cut = Rect2(CrossingArt.waterline_cut(icon.get_image(), ArtTuning.standard())) if icon != null else Rect2(0.0, 0.0, 8.0, 6.0)
	return _cut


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


## a-bordo-con-nombre: what fell from another rider's hands, or had no room in their bag, is named as theirs, so whoever
## fishes it out knows whom to give it back to; what they threw over they let go.
func prompt_target(by: Node, locale: String) -> String:
	var called: String = PlantLooks.shown_name(_item(), self, locale)
	var session := crossing.session() if is_instance_valid(crossing) else null
	if thrown or called.is_empty() or session == null or not by is PlayerBody:
		return called
	var owner_peer: int = overboard.thing(thing_id)["owner"]
	if owner_peer == crossing.peer_of(by as PlayerBody):
		return called
	return CrossingText.pick(overboard.tuning.whose, locale).replace("{cosa}", called).replace("{nombre}", session.player_name(owner_peer))


## bota-algo: it goes back in the bag, so the prompt says when there is no room.
func bag_item(_by: Node) -> StringName:
	var item := _item()
	return item.id if item != null else &""


## Whether there is something to draw: it has not sunk, nor has anybody taken it.
func shown() -> bool:
	return is_instance_valid(crossing) and overboard != null and not overboard.thing(thing_id).is_empty()


func _item() -> ItemData:
	var entry: Dictionary = overboard.thing(thing_id) if overboard != null else {}
	return GameState.content.get_entry(&"items", entry.get("item", &"")) as ItemData if not entry.is_empty() else null


func _draw() -> void:
	if not shown():
		return
	var icon: Texture2D = PlantLooks.shown_icon(_item(), self)
	var size: Vector2 = icon.get_size() if icon != null else Vector2(8.0, 6.0)
	var at: Vector2 = drawn_at() - global_position - (size * 0.5).floor()
	if in_the_air():
		_draw_rows(icon, at, Rect2(Vector2.ZERO, size))
		return
	var bob: int = CrossingArt.bob(thing_id, crossing.elapsed_s, ArtTuning.standard())
	var over: Rect2 = _waterline()
	var line_y: float = at.y + over.size.y + bob
	over.size.y -= sunk_px()
	_draw_rows(icon, Vector2(at.x, line_y - over.size.y), over)
	if size.x <= Crossing.TILE_PX:
		var ring := Vector2(RING.get_width() * 0.5, RING.get_height())
		var frame: int = posmod(floori(crossing.elapsed_s / ArtTuning.standard().flotsam_bob_s), 2)
		draw_texture_rect_region(RING, Rect2((Vector2(at.x + size.x * 0.5 - ring.x * 0.5, line_y - 1.0 - floorf(ring.y * 0.5))).floor(), ring), Rect2(Vector2(frame * ring.x, 0.0), ring))


func _draw_rows(icon: Texture2D, at: Vector2, rows: Rect2) -> void:
	if rows.size.y <= 0.0:
		return
	if icon != null:
		draw_texture_rect_region(icon, Rect2(at, rows.size), rows)
		return
	draw_rect(Rect2(at, rows.size), HudStyle.OUTLINE)
	draw_rect(Rect2(at, rows.size).grow(-1.0), HudStyle.CREAM)
