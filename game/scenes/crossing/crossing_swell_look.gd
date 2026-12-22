class_name CrossingSwellLook
extends Node2D
## golpe-de-mar: how a coming swell is drawn (drawing only; it reads its parent crossing every
## frame, so a client and a late joiner draw what they hold). From its call to its landing a long
## crest runs down the sea, moving in from the side it comes from until it reaches the deck, with
## chevrons on the deck's rows pointing the way it will shove. el-golpe-dibujado: the crest is a breaking
## wave (`sea/golpe_de_mar.png`, its face to the east, mirrored for one from the east), and once it has
## landed it rolls on under the vessel and dies away. Its z in crossing.tscn is over the sea and the
## hazards, under the deck.

const CAP: Color = Color("cbdbfc")
## The sheet's frames, a frame's size, and the column of a frame where the crest breaks.
const FRAMES: int = 4
const FRAME_SIZE: Vector2 = Vector2(48.0, 96.0)
const LIP_PX: float = 32.0
const FPS: float = 6.0
## Seconds a landed swell rolls on, and the share of them after which it thins out.
const ROLL_S: float = 1.8
const THIN_FROM: float = 0.5
const CHEVRON_PX: float = 4.0
## The first chevron stands this far ahead of the crest, clear of its face.
const CHEVRON_AHEAD_PX: float = 20.0

## The breaking wave's sheet.
@export var texture: Texture2D


func _process(_delta: float) -> void:
	queue_redraw()


## The crest's x now (session coordinates) for the coming swell, or NAN with none.
func crest_x() -> float:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished or crossing.swell == null:
		return NAN
	var beat: CrossingBeat = crossing.swell.coming(crossing)
	return _x_of(crossing, beat, crossing.swell.approach(crossing, beat)) if beat != null else NAN


## el-golpe-dibujado: the crest drawn now: {"x" (session coordinates), "way" (1 going east, -1 going
## west), "landed", "alpha"}, a coming swell's or one's that landed less than ROLL_S ago. Empty with none.
func crest() -> Dictionary:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished or crossing.swell == null or crossing.plan == null:
		return {}
	var beat: CrossingBeat = crossing.swell.coming(crossing)
	if beat != null:
		return {"x": crest_x(), "way": _way(beat), "landed": false, "alpha": 1.0}
	for item: RefCounted in crossing.plan.events:
		var gone := item as CrossingBeat
		var since: float = crossing.elapsed_s - gone.time_s
		if gone.kind == CrossingBeat.Kind.SWELL and since >= -Crossing.EPSILON_S and since < ROLL_S:
			var left: float = 1.0 - clampf((since / ROLL_S - THIN_FROM) / (1.0 - THIN_FROM), 0.0, 1.0)
			return {"x": _x_of(crossing, gone, 1.0 + since / crossing.swell.lead_s(crossing)), "way": _way(gone), "landed": true, "alpha": ceilf(left * 4.0) / 4.0}
	return {}


## The frame of the sheet drawn at `elapsed_s`.
static func frame_at(elapsed_s: float) -> int:
	return posmod(floori(elapsed_s * FPS), FRAMES)


func _draw() -> void:
	var now: Dictionary = crest()
	if now.is_empty():
		return
	var crossing := get_parent() as Crossing
	var sea: Rect2 = crossing.sea_rect()
	var way: float = now["way"]
	var local_x: float = roundf(float(now["x"]) - global_position.x)
	var top: float = sea.position.y - global_position.y
	var bottom: float = sea.end.y - global_position.y
	var frame := Vector2(frame_at(crossing.elapsed_s) * FRAME_SIZE.x, 0.0)
	draw_set_transform(Vector2(local_x, 0.0), 0.0, Vector2(way, 1.0))
	var y: float = roundf(top + fposmod(crossing.scroll_px(), FRAME_SIZE.y) - FRAME_SIZE.y)
	while y < bottom:
		draw_texture_rect_region(texture, Rect2(Vector2(-LIP_PX, y), FRAME_SIZE), Rect2(frame, FRAME_SIZE), Color(1.0, 1.0, 1.0, float(now["alpha"])))
		y += FRAME_SIZE.y
	draw_set_transform(Vector2.ZERO)
	if now["landed"]:
		return
	var row: float = crossing.deck_center().y - global_position.y
	for step: int in 3:
		var tip := Vector2(local_x + way * (CHEVRON_AHEAD_PX + step * 6.0), row)
		draw_line(tip, tip + Vector2(-way * CHEVRON_PX, -CHEVRON_PX), CAP, 1.0)
		draw_line(tip, tip + Vector2(-way * CHEVRON_PX, CHEVRON_PX), CAP, 1.0)


## la-balsa-se-mece: how fast the crest of `beat` runs over the sea, in px a second.
static func speed_px(crossing: Crossing, beat: CrossingBeat) -> float:
	return maxf(absf(_x_of(crossing, beat, 1.0) - _x_of(crossing, beat, 0.0)) / maxf(crossing.swell.lead_s(crossing), 0.01), 1.0)


static func _way(beat: CrossingBeat) -> float:
	return -1.0 if beat.side() == CrossingBeat.Side.EAST else 1.0


# Where the crest of `beat` stands at `share` of its way: 0 the sea's edge, 1 the deck's near side, more
# once it rolls on under it.
static func _x_of(crossing: Crossing, beat: CrossingBeat, share: float) -> float:
	var east: bool = beat.side() == CrossingBeat.Side.EAST
	var sea: Rect2 = crossing.sea_rect()
	var span: Vector2 = crossing.vessel_span_tiles()
	var centre: float = crossing.deck_center().x + span.y * Crossing.TILE_PX
	var edge: float = centre + (span.x * Crossing.TILE_PX if east else -span.x * Crossing.TILE_PX)
	return lerpf(sea.end.x if east else sea.position.x, edge, share)
