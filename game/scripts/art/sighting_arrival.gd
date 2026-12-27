class_name SightingArrival
extends RefCounted
## la-tierra-viva: how a carrier comes to where it waits and leaves it (RouteSightingLook), instead of
## being there from one frame to the next: a boat slides in from farther out and slides off again, in whole
## pixels, and is only as solid at the far end as something far off. Drawing only: it can be used from the
## moment its window opens, and not after it shuts, wherever it is drawn.
## lo-que-el-ciclon-se-lleva: one that the hurricane tears off goes the same way in a second and a half, over the
## waves, twelve steps a second.

const FAR_PX: float = 96.0
const IN_S: float = 5.0
const OUT_S: float = 4.0
## Seconds over which it turns solid at the far end, in steps.
const FADE_S: float = 1.0
const FADES: int = 4
const TORN_S: float = 1.5
const TORN_FADE_S: float = 0.5
const TORN_STEP_S: float = 1.0 / 12.0
## How high it rides on each step of a wave.
const HEAVE: Array[int] = [0, 1, 3, 3, 1, 0]
## The ways tried, bow first: it comes from behind its bow (its picture looks east) and leaves before it.
const FROM: Array[Vector2] = [Vector2(-1.0, 0.0), Vector2(-0.8, 0.6), Vector2(-0.8, -0.6), Vector2(0.0, 1.0), Vector2(0.0, -1.0), Vector2(0.8, 0.6), Vector2(0.8, -0.6), Vector2(1.0, 0.0)]

## 1 coming, -1 leaving, 0 in its place.
var going: int = 0
var way: Vector2 = Vector2.ZERO
var clock_s: float = 0.0
## Whether it was torn off its mooring.
var torn: bool = false


func come(from: Vector2) -> void:
	going = 1
	torn = false
	way = from
	clock_s = 0.0


func leave(to: Vector2) -> void:
	# One that has not arrived yet turns back from where it is.
	var short: float = away_px()
	going = -1
	clock_s = OUT_S * sqrt(clampf(short / FAR_PX, 0.0, 1.0))
	way = to if short <= 0.0 else way


func tear_off(to: Vector2) -> void:
	going = -1
	torn = true
	clock_s = 0.0
	way = to


func advance(delta: float) -> void:
	if going == 0:
		return
	clock_s += delta
	if going > 0 and clock_s >= IN_S:
		going = 0


## Whether it has gone.
func over() -> bool:
	return going < 0 and clock_s >= (TORN_S if torn else OUT_S)


func away_px() -> float:
	if going > 0:
		return FAR_PX * pow(1.0 - clampf(clock_s / IN_S, 0.0, 1.0), 2.0)
	if torn:
		return FAR_PX * pow(clampf(floorf(clock_s / TORN_STEP_S) * TORN_STEP_S / TORN_S, 0.0, 1.0), 2.0)
	if going < 0:
		return FAR_PX * pow(clampf(clock_s / OUT_S, 0.0, 1.0), 2.0)
	return 0.0


func offset() -> Vector2:
	var up: int = HEAVE[floori(clock_s / TORN_STEP_S) % HEAVE.size()] if torn else 0
	return (way * away_px()).round() - Vector2(0.0, up)


## How solid it is, in steps.
func alpha() -> float:
	if torn:
		return clampf(ceilf((TORN_S - clock_s) / TORN_FADE_S * float(FADES)) / float(FADES), 0.0, 1.0)
	var left_s: float = clock_s if going > 0 else (OUT_S - clock_s if going < 0 else FADE_S)
	return clampf(ceilf(left_s / FADE_S * float(FADES)) / float(FADES), 0.0, 1.0)


## The first of `ways` along which what of a carrier lies on water, `lies` (SightingArt.afloat_rect in its
## place), stays on the water of `terrain` all the way out, else the one with least of it ashore.
static func open_way(ways: Array[Vector2], lies: Rect2, terrain: TerrainQuery) -> Vector2:
	var best: Vector2 = ways[0]
	var least: int = -1
	for one: Vector2 in ways:
		var ashore: int = 0
		for step: int in range(1, 7):
			ashore += SightingArt._ashore(Rect2((lies.position + one * FAR_PX * float(step) / 6.0).round(), lies.size), terrain)
		if ashore == 0:
			return one
		if least < 0 or ashore < least:
			least = ashore
			best = one
	return best
