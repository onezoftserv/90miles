class_name CrossingSwellLook
extends Node2D
## golpe-de-mar: how a coming swell is drawn (drawing only; it reads its parent crossing every
## frame, so a client and a late joiner draw what they hold). From its call to its landing a long
## crest runs down the sea, moving in from the side it comes from until it reaches the deck, with
## chevrons on the deck's rows pointing the way it will shove. el-golpe-dibujado: the crest is a breaking
## wave (`sea/golpe_de_mar.png`, its face to the east, mirrored for one from the east), and once it has
## landed it rolls on under the vessel. por-donde-viene-la-ola: it comes from outside the picture and runs on, thinner
## past the vessel, until it is outside it again. Its z in crossing.tscn is over the sea and the
## hazards, under the deck.

const CAP: Color = Color("cbdbfc")
## The sheet's frames, a frame's size, and the column of a frame where the crest breaks.
const FRAMES: int = 4
const FRAME_SIZE: Vector2 = Vector2(48.0, 96.0)
const LIP_PX: float = 32.0
const FPS: float = 6.0
## por-donde-viene-la-ola: how much of it is left past the vessel and further on, so that a rock behind it shows, each
## after this many px of its way.
const THIN: PackedFloat32Array = [1.0, 0.75, 0.5]
const THIN_EVERY_PX: float = 96.0
const CHEVRON_PX: float = 4.0
## The first chevron stands this far ahead of the crest, clear of its face, and each other this far ahead of it.
const CHEVRON_AHEAD_PX: float = 20.0
const CHEVRON_APART_PX: float = 6.0
const CHEVRONS: int = 3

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
	return _x_of(crossing, beat) if beat != null else NAN


## el-golpe-dibujado: the crests drawn now, each {"x" (session coordinates), "way" (1 going east, -1 going
## west), "landed", "alpha"}: a coming swell's, and those of the landed ones that are still in the picture.
func crests() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished or crossing.swell == null or crossing.plan == null:
		return found
	var coming: CrossingBeat = crossing.swell.coming(crossing)
	for item: RefCounted in crossing.plan.events:
		var beat := item as CrossingBeat
		if beat.kind != CrossingBeat.Kind.SWELL:
			continue
		var since: float = crossing.elapsed_s - beat.time_s
		var landed: bool = since >= -Crossing.EPSILON_S
		var x: float = _x_of(crossing, beat)
		var way: float = _way(beat)
		if (not landed and beat != coming) or (landed and _is_past(crossing, x, way)):
			continue
		var past: float = maxf(since * speed_px(crossing, beat) - crossing.vessel_span_tiles().x * 2.0 * Crossing.TILE_PX, 0.0)
		found.append({"x": x, "way": way, "landed": landed, "alpha": THIN[mini(ceili(past / THIN_EVERY_PX), THIN.size() - 1)]})
	return found


## The frame of the sheet drawn at `elapsed_s`.
static func frame_at(elapsed_s: float) -> int:
	return posmod(floori(elapsed_s * FPS), FRAMES)


func _draw() -> void:
	for now: Dictionary in crests():
		_draw_crest(get_parent() as Crossing, now)


func _draw_crest(crossing: Crossing, now: Dictionary) -> void:
	var picture: Rect2 = CrossingArt.picture(crossing)
	var way: float = now["way"]
	var local_x: float = roundf(float(now["x"]) - global_position.x)
	var top: float = floorf(picture.position.y) - global_position.y
	var bottom: float = picture.end.y - global_position.y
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
	for step: int in CHEVRONS:
		var tip := Vector2(local_x + way * (CHEVRON_AHEAD_PX + step * CHEVRON_APART_PX), row)
		draw_line(tip, tip + Vector2(-way * CHEVRON_PX, -CHEVRON_PX), CAP, 1.0)
		draw_line(tip, tip + Vector2(-way * CHEVRON_PX, CHEVRON_PX), CAP, 1.0)


## la-balsa-se-mece: how fast the crest of `beat` runs over the sea, in px a second. por-donde-viene-la-ola: it is as
## far outside the picture as its chevrons reach when a swell with no lookout is called, and keeps that pace all its
## way: a rider who takes up the watch or leaves it hears of it sooner or later and does not move it.
static func speed_px(crossing: Crossing, beat: CrossingBeat) -> float:
	var ahead: float = CHEVRON_AHEAD_PX + (CHEVRONS - 1) * CHEVRON_APART_PX + 1.0
	var picture: Rect2 = CrossingArt.picture(crossing)
	var near: float = _near_side(crossing, beat)
	var way_px: float = near - picture.position.x if _way(beat) > 0.0 else picture.end.x - near
	return maxf((way_px + ahead) / maxf(crossing.swell.tuning.lead_s, 0.01), 1.0)


static func _way(beat: CrossingBeat) -> float:
	return -1.0 if beat.side() == CrossingBeat.Side.EAST else 1.0


# por-donde-viene-la-ola: whether the crest at `x`, foam and all, has left the picture the way it goes.
static func _is_past(crossing: Crossing, x: float, way: float) -> bool:
	var picture: Rect2 = CrossingArt.picture(crossing)
	return x - LIP_PX >= picture.end.x if way > 0.0 else x + LIP_PX <= picture.position.x


# The x of the deck's side that the crest of `beat` reaches as it lands.
static func _near_side(crossing: Crossing, beat: CrossingBeat) -> float:
	var span: Vector2 = crossing.vessel_span_tiles()
	return crossing.deck_center().x + (span.y - _way(beat) * span.x) * Crossing.TILE_PX


# Where the crest of `beat` stands now: at the deck's near side as it lands, on its way there before, past it after.
static func _x_of(crossing: Crossing, beat: CrossingBeat) -> float:
	return _near_side(crossing, beat) + _way(beat) * speed_px(crossing, beat) * (crossing.elapsed_s - beat.time_s)
