class_name CrossingSwellLook
extends Node2D
## golpe-de-mar: how a coming swell is drawn (drawing only; it reads its parent crossing every
## frame, so a client and a late joiner draw what they hold). From its call to its landing a long
## crest runs down the sea, moving in from the side it comes from until it reaches the deck: a dark
## trough line, a foam line and broken white caps, with chevrons on the deck's rows pointing the
## way it will shove. Simple drawn shapes in the master palette until it has art.

## Over the sea and the hazards, under the deck.
const LOOK_Z: int = -25
const TROUGH: Color = Color("2a5578")
const FOAM: Color = Color("8fe0f0")
const CAP: Color = Color("ffffff")
const CAP_STEP_PX: float = 12.0
const CAP_LEN_PX: float = 6.0
const CHEVRON_PX: float = 4.0


func _init() -> void:
	z_index = LOOK_Z


func _process(_delta: float) -> void:
	queue_redraw()


## The crest's x now (session coordinates) for the coming swell, or NAN with none.
func crest_x() -> float:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished or crossing.swell == null:
		return NAN
	var beat: CrossingBeat = crossing.swell.coming(crossing)
	if beat == null:
		return NAN
	var east: bool = beat.side() == CrossingBeat.Side.EAST
	var sea: Rect2 = crossing.sea_rect()
	var span: Vector2 = crossing.vessel_span_tiles()
	var centre: float = crossing.deck_center().x + span.y * Crossing.TILE_PX
	var edge: float = centre + (span.x * Crossing.TILE_PX if east else -span.x * Crossing.TILE_PX)
	var from: float = sea.end.x if east else sea.position.x
	return lerpf(from, edge, crossing.swell.approach(crossing, beat))


func _draw() -> void:
	var x: float = crest_x()
	if is_nan(x):
		return
	var crossing := get_parent() as Crossing
	var beat: CrossingBeat = crossing.swell.coming(crossing)
	var east: bool = beat.side() == CrossingBeat.Side.EAST
	var way: float = -1.0 if east else 1.0
	var sea: Rect2 = crossing.sea_rect()
	var local_x: float = roundf(x - global_position.x)
	var top: float = sea.position.y - global_position.y
	var bottom: float = sea.end.y - global_position.y
	draw_rect(Rect2(local_x - way * 3.0 - 1.0, top, 3.0, bottom - top), TROUGH)
	draw_rect(Rect2(local_x - 1.0, top, 2.0, bottom - top), FOAM)
	var shift: float = fposmod(crossing.scroll_px(), CAP_STEP_PX)
	var y: float = top + shift
	while y < bottom - CAP_LEN_PX:
		draw_rect(Rect2(local_x + way * 1.0, y, 2.0, CAP_LEN_PX), CAP)
		y += CAP_STEP_PX
	var row: float = crossing.deck_center().y - global_position.y
	for step: int in 3:
		var tip := Vector2(local_x + way * (6.0 + step * 6.0), row)
		draw_line(tip, tip + Vector2(-way * CHEVRON_PX, -CHEVRON_PX), CAP, 1.0)
		draw_line(tip, tip + Vector2(-way * CHEVRON_PX, CHEVRON_PX), CAP, 1.0)
