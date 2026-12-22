class_name BoltArt
extends RefCounted
## el-tiempo-se-ve-venir: the shapes of a bolt that falls near (LightningView draws them): the crackle that
## closes on the spot through the tell, the two strokes of the bolt, its branches, the glow that breaks up
## after it and what it throws up at its foot. Every place is a hash of the strike and the step, never a
## roll, so every peer sees the same. `calm` is "Reducir destellos": one steady pale shape in place of
## whatever jumps or blinks. Never instantiated. Drawing only.

const WHITE := Color("#ffffff")
const PALE := Color("#cbdbfc")
const SPARK := Color("#fbf236")
const EARTH := Color("#d9a066")
const EARTH_DARK := Color("#8a6f30")

## The tell in three stages: the sparks, the ring they jump on (how wide; it lies on the ground, so it is
## `FLAT` as tall), and the lit patch under them.
const STAGE_ARCS: PackedInt32Array = [3, 5, 7]
const STAGE_RING_PX: PackedFloat32Array = [10.0, 8.0, 6.0]
const STAGE_PATCH: Array[Vector2i] = [Vector2i.ZERO, Vector2i(5, 3), Vector2i(9, 5)]
const FLAT: float = 0.6
const PATCH_ALPHA: float = 0.5
## A spark's length and how far its middle bends, and the last stage's leaders that climb from the spot.
const ARC_PX := Vector2i(4, 7)
const LEADERS: int = 2
const LEADER_PX := Vector2i(8, 13)
## The calm tell: a ring this wide that closes to this wide.
const CALM_FROM := Vector2(13.0, 7.0)
const CALM_TO := Vector2(7.0, 4.0)

## The bolt's shares of its time: the first stroke ends, then a dark gap, then the thin second stroke.
const FIRST_SHARE: float = 0.35
const GAP_SHARE: float = 0.5
## Pixels a jag's middle is thrown aside, and one jag in this many is left straight.
const KINK_PX := Vector2i(2, 5)
const STRAIGHT_IN: int = 4
## Where the branches leave the trunk, in jags from the foot, and how they go.
const BRANCH_FROM: Array[Vector2i] = [Vector2i(5, 11), Vector2i(14, 22), Vector2i(26, 34)]
const BRANCH_JAGS := Vector2i(4, 6)
const BRANCH_ACROSS_PX := Vector2i(3, 7)
const BRANCH_DOWN_PX := Vector2i(4, 8)

## The specks thrown up at the foot, and for how long.
const SPECKS: int = 7
const RING_FROM_S: float = 0.07
const RING_S: float = 0.16
const SPECKS_FROM_S: float = 0.05
const SPECKS_S: float = 0.4
const STEP_S: float = 1.0 / 12.0


## Which third of a tell of `tell_s` seconds `age_s` is in.
static func stage(age_s: float, tell_s: float) -> int:
	return clampi(floori(age_s / maxf(tell_s, 0.01) * STAGE_ARCS.size()), 0, STAGE_ARCS.size() - 1)


## The sparks of strike `strike` at step `step` of stage `of_stage`, each three points from the spot (whole
## pixels). In the last stage the first ones are the leaders, that climb.
static func arcs(strike: int, step: int, of_stage: int) -> Array[PackedVector2Array]:
	var found: Array[PackedVector2Array] = []
	var ring: float = STAGE_RING_PX[of_stage]
	var last: bool = of_stage == STAGE_ARCS.size() - 1
	for index: int in STAGE_ARCS[of_stage]:
		var mixed: int = TerrainArt.mix32(strike * 0x7feb352d + step * 0x846ca68b + index * 0x5bd1e995 + 17)
		if last and index < LEADERS:
			var tall: int = _between(LEADER_PX, mixed)
			var x: float = -2.0 if index == 0 else 2.0
			var kink: float = float((mixed >> 8) % 5) - 2.0
			found.append(PackedVector2Array([Vector2(x, 0.0), Vector2(x + kink, -roundf(tall * 0.5)), Vector2(x - signf(kink), -tall)]))
			continue
		var angle: float = TAU * (float(index) + float(mixed % 64) / 64.0) / STAGE_ARCS[of_stage]
		var from := (Vector2(cos(angle), sin(angle) * FLAT) * ring).round()
		var long: float = float(_between(ARC_PX, mixed >> 8))
		var turn: float = angle + (PI * 0.5 if (mixed >> 14) % 2 == 0 else -PI * 0.5)
		var to := (from + Vector2(cos(turn), sin(turn) * FLAT) * long).round()
		var middle := ((from + to) * 0.5 + Vector2(cos(angle), sin(angle)) * (2.0 if (mixed >> 15) % 2 == 0 else -2.0)).round()
		found.append(PackedVector2Array([from, middle, to]))
	return found


## Draws the tell of `strike` at `at`: `age_s` into `tell_s` seconds, the sparks jumping every `step_s`.
static func draw_mark(on: CanvasItem, at: Vector2, strike: int, age_s: float, tell_s: float, step_s: float, calm: bool) -> void:
	if calm:
		_draw_ring(on, at, CALM_FROM.lerp(CALM_TO, clampf(age_s / maxf(tell_s, 0.01), 0.0, 1.0)), SPARK)
		return
	var now: int = stage(age_s, tell_s)
	_draw_patch(on, at, STAGE_PATCH[now], Color(PALE, PATCH_ALPHA))
	var step: int = floori(age_s / maxf(step_s, 0.01))
	var lines: Array[PackedVector2Array] = arcs(strike, step, now)
	for index: int in lines.size():
		var white: bool = (index + step) % 3 == 0 or (now == STAGE_ARCS.size() - 1 and index < LEADERS)
		on.draw_polyline(_moved(lines[index], at), WHITE if white else SPARK, 1.0)


## `line` (a bolt's jags, the foot last) with the middle of every jag thrown aside, so it is crooked and not
## bent. Counted from the foot, so a taller view draws the same bolt.
static func crooked(line: PackedVector2Array, strike: int) -> PackedVector2Array:
	var found := PackedVector2Array()
	for index: int in range(line.size() - 1, 0, -1):
		var from_foot: int = line.size() - 1 - index
		var mixed: int = TerrainArt.mix32(strike * 0x2545f491 + from_foot * 0x7feb352d + 5)
		var side: float = 1.0 if (mixed >> 20) % 5 < 3 == (from_foot % 2 == 0) else -1.0
		var aside: float = 0.0 if (mixed >> 24) % STRAIGHT_IN == 0 else side * _between(KINK_PX, mixed)
		found.append(line[index])
		found.append(((line[index] + line[index - 1]) * 0.5 + Vector2(aside, 0.0)).round())
	if not line.is_empty():
		found.append(line[0])
	found.reverse()
	return found


## The branches of `strike` off its jags `line`: thin lines that leave the trunk and go down beside it.
static func branches(line: PackedVector2Array, strike: int) -> Array[PackedVector2Array]:
	var found: Array[PackedVector2Array] = []
	for index: int in BRANCH_FROM.size():
		var mixed: int = TerrainArt.mix32(strike * 0x9e3779b1 + index * 0x5bd1e995 + 29)
		var at: int = line.size() - 1 - _between(BRANCH_FROM[index], mixed)
		if at <= 0:
			continue
		var side: float = 1.0 if (mixed >> 9) % 2 == index % 2 else -1.0
		var point: Vector2 = line[at]
		var branch := PackedVector2Array([point])
		for jag: int in _between(BRANCH_JAGS, mixed >> 11):
			var turn: int = TerrainArt.mix32(mixed + jag * 0x846ca68b)
			point += Vector2(side * _between(BRANCH_ACROSS_PX, turn), _between(BRANCH_DOWN_PX, turn >> 8))
			branch.append(point)
		found.append(branch)
	return found


## Draws the bolt down `line` at `share` of its time: a thick forked stroke, a dark gap, a thin one.
static func draw_bolt(on: CanvasItem, line: PackedVector2Array, strike: int, share: float, calm: bool) -> void:
	# A bolt that falls above the top of the view has no jags on it (a lone point).
	if line.size() < 2 or (not calm and share >= FIRST_SHARE and share < GAP_SHARE):
		return
	var trunk: PackedVector2Array = _moved(crooked(line, strike), Vector2.ZERO)
	if not calm and share >= GAP_SHARE:
		on.draw_polyline(trunk, WHITE, 1.0)
		return
	on.draw_polyline(trunk, Color(PALE, 0.5) if not calm else PALE, 5.0 if not calm else 1.0)
	for branch: PackedVector2Array in branches(line, strike):
		on.draw_polyline(_moved(branch, Vector2.ZERO), PALE, 1.0)
		if not calm:
			on.draw_polyline(_moved(branch.slice(0, 3), Vector2.ZERO), WHITE, 2.0)
	on.draw_polyline(trunk, PALE if calm else WHITE, 3.0)


## Draws the glow left in the air after the bolt, at `share` of its time: the trunk broken in dashes, every
## second jag and then every fourth.
static func draw_glow(on: CanvasItem, line: PackedVector2Array, strike: int, share: float) -> void:
	var trunk: PackedVector2Array = crooked(line, strike)
	var every: int = 2 if share < 0.5 else 4
	var shift := Vector2(0.5, 0.5)
	for index: int in range(trunk.size() - 1, 0, -1):
		if (trunk.size() - 1 - index) % every == 0:
			on.draw_line(trunk[index] + shift, trunk[index - 1] + shift, Color(PALE, 0.75 if share < 0.5 else 0.5), 1.0)


## Draws what the bolt throws up at its foot `at`, `age_s` after it fell: a burst, a ring that opens and,
## on land, specks of earth that jump and fall back.
static func draw_foot(on: CanvasItem, at: Vector2, strike: int, age_s: float, on_land: bool) -> void:
	if age_s < RING_FROM_S:
		_draw_patch(on, at, Vector2i(9, 5), PALE)
		_draw_patch(on, at, Vector2i(7, 3), WHITE)
	elif age_s < RING_FROM_S + RING_S:
		var open: bool = age_s >= RING_FROM_S + RING_S * 0.5
		_draw_ring(on, at, Vector2(15.0, 8.0) if open else Vector2(11.0, 6.0), Color(PALE, 0.5) if open else PALE)
	if not on_land or age_s < SPECKS_FROM_S or age_s >= SPECKS_FROM_S + SPECKS_S:
		return
	var step: float = floorf((age_s - SPECKS_FROM_S) / STEP_S)
	var part: float = (step + 0.5) * STEP_S / SPECKS_S
	for index: int in SPECKS:
		var mixed: int = TerrainArt.mix32(strike * 0x5bd1e995 + index * 0x7feb352d + 41)
		var away := Vector2(float(index * 2 - SPECKS + 1) * 1.5, float(mixed % 5) - 2.0)
		var high: float = 5.0 + float((mixed >> 5) % 6)
		var place := (at + away * part + Vector2(0.0, -4.0 * high * part * (1.0 - part))).round()
		on.draw_rect(Rect2(place, Vector2(2.0, 1.0) if index % 3 == 0 else Vector2.ONE), EARTH if index % 2 == 0 else EARTH_DARK)


# A whole number of `span`, both ends included, from the hash `mixed`.
static func _between(span: Vector2i, mixed: int) -> int:
	return span.x + (mixed & 0xffff) % (span.y - span.x + 1)


# `line` moved by `by`, through the middle of its pixels.
static func _moved(line: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var found := PackedVector2Array()
	for point: Vector2 in line:
		found.append(point + by.round() + Vector2(0.5, 0.5))
	return found


# A flat spot of `size` pixels round `at`, its corners cut.
static func _draw_patch(on: CanvasItem, at: Vector2, size: Vector2i, colour: Color) -> void:
	if size.x <= 0:
		return
	var middle: Vector2 = at.round()
	var half: int = floori(size.y / 2.0)
	for row: int in range(-half, half + 1):
		var wide: int = size.x - 2 * absi(row)
		on.draw_rect(Rect2(middle.x - floorf(wide / 2.0), middle.y + row, wide, 1.0), colour)


# The outline of a flat ring `size` pixels wide and tall round `at`, dot by dot.
static func _draw_ring(on: CanvasItem, at: Vector2, size: Vector2, colour: Color) -> void:
	var middle: Vector2 = at.round()
	var done: Dictionary[Vector2, bool] = {}
	for index: int in 40:
		var angle: float = TAU * index / 40.0
		var dot := (middle + Vector2(cos(angle) * size.x, sin(angle) * size.y) * 0.5).round()
		if not done.has(dot):
			done[dot] = true
			on.draw_rect(Rect2(dot, Vector2.ONE), colour)
