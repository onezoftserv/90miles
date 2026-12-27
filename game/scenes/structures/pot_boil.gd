class_name PotBoil
extends Node2D
## la-candela-viva (art-pass "What cooks shows its heat"): what moves round a pot on a fire: the
## flames that come round its sides, drawn behind it, the bubbles on its broth and the steam over it, only while
## the fire burns and, for the last two, while there is something in it. A child of whatever draws the pot: the
## pot of a fire (Caldero) or the stove's at sea (StovePoint), which tells it what it shows (`show_state`).
## Drawing only.

## It came to the boil (true) or went off it.
signal boil_changed(boils: bool)

const FPS: float = 8.0
const LICKS_FPS: float = 6.0
## The pot's broth in its picture, from the pot's foot: where bubbles come up, and where the steam leaves.
const BUBBLES: Array[Vector2] = [
	Vector2(-3.0, -7.0), Vector2(2.0, -6.0), Vector2(-1.0, -7.0), Vector2(3.0, -7.0), Vector2(0.0, -6.0), Vector2(-4.0, -6.0),
]
const RIM_PX: float = 9.0
const STEAM: Vector3 = Vector3(15.0, 3.0, 1.3)
## Where a camp fire's own foot is from the pot's, and a stove's two flames.
const FIRE_LICKS: Vector2 = Vector2(0.0, 7.0)
const STOVE_LICKS: Array[Vector2] = [Vector2(-6.0, -1.0), Vector2(6.0, -1.0)]
## The same of a camp fire that burns low.
const LOW_LICKS: Array[Vector2] = [Vector2(-6.0, 5.0), Vector2(6.0, 5.0)]

## A camp fire is under it, wide; else a stove, whose flame shows at the pot's sides.
var wide: bool = true
## From this node to the pot's foot (the lowest row of its picture).
var foot: Vector2 = Vector2.ZERO
var steam: SmokeColumn = SmokeColumn.new()
var _licks: Node2D = Node2D.new()
var _lit: bool = false
var _content: int = 0
var _low: bool = false
var _clock_s: float = 0.0
var _step: int = -1


func _init() -> void:
	name = &"PotBoil"
	add_to_group(&"art_view")
	_licks.name = &"Licks"
	_licks.material = CandelaArt.bright()
	_licks.show_behind_parent = true
	_licks.draw.connect(_draw_licks)
	steam.tone = SmokeColumn.Tone.WHITE
	steam.height_px = STEAM.x
	steam.count = int(STEAM.y)
	steam.life_s = STEAM.z
	steam.thin = 2
	steam.feeding = false
	add_child(steam)


## Round the pot `keeper` draws, its foot `foot_at` from it, over a camp fire (`over_fire`) or a stove.
static func round_pot(keeper: Node2D, foot_at: Vector2, over_fire: bool) -> PotBoil:
	var boil := PotBoil.new()
	boil.wide = over_fire
	boil.foot = foot_at
	boil.steam.position = foot_at + Vector2(0.0, -RIM_PX)
	# The flames are the keeper's own children, so that they are behind the pot it draws.
	keeper.add_child(boil._licks)
	keeper.add_child(boil)
	return boil


## What the pot is now: over a fire that burns or not (never lit when it is not there at all), with `content`
## things in it, and `low` for a fire that burns low or that the rain is putting out.
func show_state(lit: bool, content: int, low: bool = false) -> void:
	if lit == _lit and content == _content and low == _low:
		return
	var before: bool = boils()
	_lit = lit
	_content = content
	_low = low
	steam.feeding = boils()
	if boils() != before:
		boil_changed.emit(boils())
	_step = -1


## Whether it bubbles and steams.
func boils() -> bool:
	return _lit and _content > 0


func _process(delta: float) -> void:
	_clock_s += delta
	_licks.position = position
	if not _lit and _step == 0:
		return
	var now: int = floori(_clock_s * FPS) + 1 if _lit else 0
	if now != _step:
		_step = now
		queue_redraw()
		_licks.queue_redraw()


# The broth's bubbles: two at a time, each a pixel that comes up, swells and is gone.
func _draw() -> void:
	if not boils():
		return
	for i: int in 2:
		var beat: float = _clock_s * 2.0 + float(i) * 0.5
		var at: Vector2 = foot + BUBBLES[CandelaArt.scatter(floori(beat) * 2 + i, BUBBLES.size())]
		var t: float = fposmod(beat, 1.0)
		if t < 0.75:
			draw_rect(Rect2(at, Vector2(2.0 if t > 0.3 and t < 0.6 else 1.0, 1.0)), Color("#ffffff") if t < 0.6 else Color("#cbdbfc"))


func _draw_licks() -> void:
	if not _lit:
		return
	var beat: int = floori(_clock_s * LICKS_FPS)
	if wide and not _low:
		CandelaArt.draw(_licks, &"flame_pot", posmod(beat, CandelaArt.frame_count(&"flame_pot")), foot + FIRE_LICKS)
		return
	var licks: Array[Vector2] = LOW_LICKS if wide else STOVE_LICKS
	for i: int in licks.size():
		CandelaArt.draw(_licks, &"wick", posmod(beat + i, 2), foot + licks[i], Vector2(1.0 - 2.0 * i, 1.0))
