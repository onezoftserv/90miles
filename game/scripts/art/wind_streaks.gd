class_name WindStreaks
extends RefCounted
## el-tiempo-se-ve-venir: the wind seen: pale lines that fly west across the view, falling a pixel every
## few, bright at the head and thin at the tail. They fly in bunches where a gust is (WindGust), and one or
## two alone between gusts, so there is a moment when the wind hits. A line draws itself out as it sets off
## and is drawn in as it ends. Every place is a hash of its slot of time, never a roll. Never
## instantiated. Drawing only.

## Lines in a bunch, how many rows apart they fly, and how far one may lag behind another.
const BUNCH: int = 5
const APART_PX: int = 7
const LAG_PX: int = 46
## The first lines fly alone, gust or not.
const LOOSE: int = 2
## The gust a bunch needs where its head is.
const GUST_FROM: float = 0.35
## A line's length, as shares of the longest.
const LENGTHS: PackedFloat32Array = [1.0, 0.6, 0.8, 0.4]
## A line's parts from the head back: their share of its length, and of its colour's alpha.
const PARTS: Array[Vector2] = [Vector2(0.4, 1.0), Vector2(0.3, 0.6), Vector2(0.3, 0.3)]


## Draws up to `count` lines over `view` on `on`: `time_s` is the overlay's clock, `day_s` the sky's.
static func draw(on: CanvasItem, view: Rect2, count: int, time_s: float, day_s: float, storm: StormRampTuning) -> void:
	for line: Vector3 in lines(view, count, time_s, day_s, storm):
		_draw_line(on, Vector2(line.x, line.y), int(line.z), storm)


## The lines that fly now, at most `count`: each its head (whole pixels, in the view's coordinates) and its
## length. The first LOOSE fly alone, the rest in bunches where a gust is.
static func lines(view: Rect2, count: int, time_s: float, day_s: float, storm: StormRampTuning) -> Array[Vector3]:
	var found: Array[Vector3] = []
	if count <= 0 or storm == null or storm.streak_s <= 0.0 or not view.has_area():
		return found
	var loose: int = mini(count, LOOSE)
	var bunches: int = loose + ceili(float(count - loose) / BUNCH)
	for bunch: int in bunches:
		var clock: float = time_s / storm.streak_s + float(bunch) / float(bunches)
		var slot: int = floori(clock)
		var along: float = clock - float(slot)
		var place: int = TerrainArt.mix32(slot * 0x9e3779b1 + bunch * 0x85ebca77 + 0x51ed270b)
		var flown: float = along * storm.streak_px_s * storm.streak_s
		# A bunch starts anywhere from the view's left third to a little past its right edge.
		var x: float = view.position.x + view.size.x * 0.3 + float(place % maxi(int(view.size.x * 0.85), 1)) - flown
		var y: float = view.position.y + float((place >> 10) % maxi(int(view.size.y), 1)) + flown / maxf(storm.streak_slant, 1.0)
		var alone: bool = bunch < loose
		if not alone and WindGust.share(day_s, x, storm.gust_period_s, storm.gust_px_s) < GUST_FROM:
			continue
		# Drawn out of its start, drawn into its end.
		var most: float = minf(flown, (1.0 - along) * storm.streak_px_s * storm.streak_s)
		var members: int = 1 if alone else mini(BUNCH, count - loose - (bunch - loose) * BUNCH)
		for member: int in members:
			var own: int = (place >> (member * 3)) + member * 13
			var length: int = roundi(minf(storm.streak_px * LENGTHS[own % LENGTHS.size()], most))
			if length >= 3:
				found.append(Vector3(floorf(x) + own * 7 % LAG_PX, floorf(y) + member * APART_PX + own % 3, length))
	return found


static func _draw_line(on: CanvasItem, head: Vector2, length: int, storm: StormRampTuning) -> void:
	var climb: float = -1.0 / maxf(storm.streak_slant, 1.0)
	var from: Vector2 = head + Vector2(0.5, 0.5)
	var done: float = 0.0
	for part: Vector2 in PARTS:
		var to: float = minf(done + ceilf(length * part.x), length)
		# The thinnest line there is: one whole pixel a column.
		on.draw_line(from + Vector2(done, done * climb), from + Vector2(to, to * climb), Color(storm.streak_color, storm.streak_color.a * part.y))
		done = to
