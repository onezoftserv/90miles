class_name CrossingWeed
extends Node2D
## la-balsa-se-mece (art-pass "The sargassum holds the vessel"): the weed that hangs on a hull while a mat of
## sargassum holds it. As the mat goes by under it, tufts of it catch one after another at the bow and down both
## sides; they go with the hull a step behind it, while the wake is half of what it was and the bow makes no
## ripple (CrossingWake); in the last second they let go one by one and are left astern. How long comes from the
## beat's time and the tuning, as the host counts it; a mat that missed leaves nothing. `Weed` in crossing.tscn,
## over the deck and its fittings, under the mast. Drawing only.

## The first tuft caught on a hull, and the last one gone (session coordinates). For sound.
signal caught(at: Vector2)
signal let_go(at: Vector2)
## The last tuft came loose of a hull that is still afloat: the vessel is free (a-su-tiempo). It is seen astern for
## `ASTERN_S` more.
signal loosened(at: Vector2)

## `sargazo_prendido.png`: its kinds of tuft, and the frames of each.
const KINDS: int = 3
const FRAMES: int = 2
const FRAME_S: float = 0.8
## Seconds from one tuft's catching to the next one's, from one's letting go to the next one's, and for how long a
## loose one is still seen.
const CATCH_S: float = 0.1
const LOOSE_S: float = 0.2
const ASTERN_S: float = 2.4
## The tufts on a deck: which kind, and where its frame's middle lies from the hull's, by shares of its half size.
const ON_DECK: Array[Vector3] = [Vector3(0, -0.45, -0.85), Vector3(1, 0.4, -0.95), Vector3(2, -0.92, 0.35), Vector3(1, 0.96, 0.25), Vector3(0, -0.62, 0.86), Vector3(2, 0.72, -0.5)]
const ON_BOARD: Array[Vector3] = [Vector3(1, -0.5, -0.7), Vector3(2, 0.7, 0.1)]
## A tuft that has let go passes under the hull.
const UNDER_Z: int = -21

## The tufts (3 kinds, 2 frames each, 16x13).
@export var texture: Texture2D

# Hull -> [when the mat caught it, the sea's clock when its tufts begin to let go].
var _held: Dictionary[int, Vector2] = {}
# The hulls whose last tuft has come loose.
var _loose: Dictionary[int, bool] = {}
var _late: Dictionary[int, Vector2] = {}
var _now: Dictionary[int, Vector2] = {}
var _step: int = -1
var _under: Node2D = null


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	_under = Node2D.new()
	_under.name = "Under"
	_under.z_as_relative = false
	_under.z_index = UNDER_Z
	_under.draw.connect(func() -> void: _paint(_under, true))
	add_child(_under)


func _process(_delta: float) -> void:
	step()


## The weed of `crossing`, or null (a crossing built without its looks).
static func of(crossing: Crossing) -> CrossingWeed:
	return crossing.get_node_or_null(^"Weed") as CrossingWeed if crossing != null else null


## A mat catches hull `index` at `time_s` (CrossingHits, at the beat's time).
func catch_on(index: int, time_s: float) -> void:
	var crossing := get_parent() as Crossing
	var count: int = _places(crossing).size()
	_held[index] = Vector2(time_s, time_s + crossing.tuning.sargassum_hold_s - LOOSE_S * count)
	_loose.erase(index)
	caught.emit(CrossingRide.hull_rect(crossing, index).get_center())


## Whether weed holds hull `index` now.
func holds(index: int) -> bool:
	var crossing := get_parent() as Crossing
	return _held.has(index) and crossing != null and crossing.elapsed_s < _held[index].x + crossing.tuning.sargassum_hold_s


## One frame: what has gone, and the hull's last step but one, which the tufts take.
func step() -> void:
	if _held.is_empty():
		return
	var crossing := get_parent() as Crossing
	for index: int in _held.keys():
		var last_s: float = _held[index].y + LOOSE_S * _places(crossing).size() + ASTERN_S
		var afloat: bool = index < (crossing.peers().size() if crossing.is_board_route() else 1) and _vessel(crossing, index).intact()
		if afloat and not _loose.has(index) and crossing.elapsed_s >= last_s - ASTERN_S - LOOSE_S:
			_loose[index] = true
			loosened.emit(CrossingRide.hull_rect(crossing, index).get_center())
		if not afloat or crossing.elapsed_s >= last_s or crossing.elapsed_s < _held[index].x - 1.0:
			_held.erase(index)
			let_go.emit(CrossingRide.hull_rect(crossing, index).get_center() if afloat else crossing.deck_center())
	var now: int = floori(crossing.elapsed_s / SeaThrows.STEP_S)
	if now == _step and not _held.is_empty():
		return
	_step = now
	for index: int in _held:
		_late[index] = _now.get(index, Vector2.ZERO)
		_now[index] = CrossingRide.at(crossing, CrossingRide.hull_rect(crossing, index).get_center())
	queue_redraw()
	if _under != null:
		_under.queue_redraw()


## The tufts drawn now, in session coordinates: {"kind", "frame", "at" (its frame's middle), "alpha", "loose"}.
func tufts() -> Array[Dictionary]:
	var crossing := get_parent() as Crossing
	var shown: Array[Dictionary] = []
	if crossing == null:
		return shown
	for index: int in _held:
		var rect: Rect2 = CrossingRide.drawn_rect(crossing, index)
		var places: Array[Vector3] = _places(crossing)
		for nth: int in places.size():
			if crossing.elapsed_s < _held[index].x + CATCH_S * nth:
				continue
			var at: Vector2 = rect.get_center() + Vector2(places[nth].y, places[nth].z) * rect.size / 2.0
			var loose: float = crossing.elapsed_s - _held[index].y - LOOSE_S * nth
			var alpha: float = 1.0
			if loose > 0.0:
				if loose >= ASTERN_S:
					continue
				at += Vector2(signf(places[nth].y) * minf(loose * 14.0, 7.0), loose * crossing.beat_speed_px())
				alpha = clampf(ceilf((1.0 - loose / ASTERN_S) * 8.0) / 4.0, 0.25, 1.0)
			else:
				at += _late.get(index, Vector2.ZERO)
			shown.append({"kind": int(places[nth].x), "frame": posmod(floori(crossing.elapsed_s / FRAME_S) + nth, FRAMES), "at": at.round(), "alpha": alpha, "loose": loose > 0.0})
	return shown


func _draw() -> void:
	_paint(self, false)


func _paint(canvas: Node2D, loose: bool) -> void:
	if texture == null:
		return
	var size := Vector2(texture.get_width() / float(KINDS * FRAMES), texture.get_height())
	for tuft: Dictionary in tufts():
		if bool(tuft["loose"]) != loose:
			continue
		var cell: int = int(tuft["kind"]) * FRAMES + int(tuft["frame"])
		canvas.draw_texture_rect_region(texture, Rect2((Vector2(tuft["at"]) - size / 2.0 - global_position).round(), size), Rect2(Vector2(cell * size.x, 0.0), size), Color(1.0, 1.0, 1.0, tuft["alpha"]))


static func _places(crossing: Crossing) -> Array[Vector3]:
	return ON_BOARD if crossing.is_board_route() else ON_DECK


static func _vessel(crossing: Crossing, index: int) -> VesselIntegrity:
	return crossing.vessel_of(crossing.peers()[index]) if crossing.is_board_route() else crossing.integrity
