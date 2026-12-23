class_name SailCloth
extends RefCounted
## la-balsa-se-mece (art-pass "The sail is cloth"): how the tarp sail's still picture is drawn alive. It moves
## pieces of the picture by whole pixels and paints nothing: the belly breathes while the sail pulls, the whole
## cloth ripples when a squall has taken its wind, it hangs in air that stands still, it goes up to the yard and
## comes down in steps, and torn rags stir. Which look it is (set, furled, ripped, burnt) stays SailPoint's to
## say. A change this player sees happen is played; whoever comes in later finds it done. Drawing only.
## la-balsa-de-verdad: the picture of the yard and its cloth is the look's name with CLOTH after it, 64x72 with
## the mast's foot at its bottom middle; the mast is a picture of its own, which SailPoint draws over the crew.

const STEP_S: float = 1.0 / 12.0
## The frame of a look's cloth is that look's name with this after it.
const CLOTH: String = "_cloth"
## The pieces of the 64x72 picture (tools/art/rafts.py): the yard's rows, the cloth's under them, the arched
## hem's from HEM_ROW to HEM_END, and the ropes' from there down, on each side of the cloth's columns.
const PICTURE: Vector2 = Vector2(64.0, 72.0)
const YARD_ROWS: int = 13
const HEM_ROW: int = 34
const HEM_END: int = 41
const CLOTH_X: Vector2i = Vector2i(6, 58)
const ROPE_PX: int = 10
const STRIP_PX: int = 2
## The hem's place in each step of the furling: rows short of its own.
const FURL_ROWS: Array[int] = [7, 13, 18]
## How far the hem's middle hangs lower as the belly fills: a light air, then a wind.
const LIGHT: Array[int] = [0, 0, 1, 1, 1, 0]
const FULL: Array[int] = [2, 2, 3, 3, 2, 3]
## Steps of the clock that each of those lasts.
const LIGHT_HOLD: int = 6
const FULL_HOLD: int = 3
## The strips from each edge that a sail with no wind in it loses in its folds.
const FOLDS: Array[int] = [4, 9]
## Where torn rags begin to stir, and where they hang to.
const RAGS_ROW: int = 19
const RAGS_END: int = 34
## A change in a sail this new to the player is one that happened before they came.
const SETTLE_S: float = 1.2
const SCRAPS: int = 9
const SCRAP_S: float = 0.75
const SCRAP_COLORS: Array[Color] = [Color("5b6ee1"), Color("639bff"), Color("3f3f74")]

enum Air { STILL, LIGHT, FULL, LUFFING }

var air: Air = Air.LIGHT
## How far the yard sways from the mast's foot, in px.
var sway: int = 0

var _age_s: float = 0.0
var _look: StringName = &""
var _from: StringName = &""
var _since_s: float = INF
var _drawn: Array = []


## The air there is on the sail of `crossing`: none of use from a squall's warning to the end of its blow, a wind
## in a weather or a norte that has the sea up or that fills a sail, none in a weather whose air stands still
## (RideTuning.still_air), a light one otherwise.
static func air_of(crossing: Crossing) -> Air:
	if crossing.sail.in_squall_window(crossing):
		return Air.LUFFING
	var ride := CrossingRide.of(crossing)
	var sky: WorldSky = WeatherManager.sky
	var weather: WeatherData = sky.weather.current if sky != null and sky.weather != null else null
	if (ride != null and ride.windy(crossing)) or (weather != null and weather.sails_work):
		return Air.FULL
	return Air.STILL if weather != null and RideTuning.standard().still_air.has(weather.id) else Air.LIGHT


## One frame: the sail's `look`, the air on it, the roll of the hull it stands on. True when it is drawn
## otherwise than before.
func step(delta: float, look: StringName, now_air: Air, roll: int) -> bool:
	_age_s += delta
	_since_s += delta
	if look != _look:
		_from = _look if _age_s > SETTLE_S else &""
		_since_s = 0.0 if _from != &"" else INF
		_look = look
	air = now_air
	sway = clampi(-roll, -1, 1) if absi(roll) >= 2 else 0
	var now: Array = pose()
	if now == _drawn:
		return false
	_drawn = now
	return true


## How the cloth hangs now, as plain values: [the look drawn, the hem's rows short, the drop of each strip, how
## far its sides are drawn in, the sway, the step of what flies off].
func pose() -> Array:
	var tick: int = floori(_age_s / STEP_S)
	var since: int = floori(minf(_since_s, 60.0) / STEP_S)
	var short: int = 0
	var shown: StringName = _look
	if _from == &"set" and _look == &"furled" and since < FURL_ROWS.size():
		shown = &"set"
		short = FURL_ROWS[since]
	elif _from == &"furled" and _look == &"set" and since < FURL_ROWS.size():
		short = FURL_ROWS[FURL_ROWS.size() - 1 - since]
	elif _from == &"set" and _look == &"ripped" and since < 2:
		shown = &"set"
		short = -1 - since
	var drops: PackedInt32Array = PackedInt32Array()
	if shown == &"set":
		for strip: int in _strips():
			drops.append(_drop(strip, tick, short))
	elif shown == &"ripped":
		var slow: int = 2 if air == Air.LUFFING else 5
		drops = PackedInt32Array([posmod(tick / slow, 2), posmod(tick / slow + 1 + tick / (slow * 3), 2)])
	var flying: int = floori(_since_s / STEP_S) if _look == &"ripped" and _from == &"set" and _since_s < SCRAP_S else -1
	return [shown, short, drops, 2 if shown == &"set" and air == Air.STILL and short == 0 else 0, sway, flying]


## Draws the yard and its cloth on `canvas`, the mast's foot at `foot`.
func draw(canvas: CanvasItem, frames: SpriteFrames, foot: Vector2) -> void:
	var now: Array = pose()
	var texture: Texture2D = PropLook.frame_of(frames, StringName(String(now[0]) + CLOTH))
	if texture == null:
		return
	var at: Vector2 = PropLook.top_left(texture.get_size(), 0.0, foot)
	match now[0] as StringName:
		&"set":
			_draw_set(canvas, texture, at, now)
		&"ripped":
			_draw_rags(canvas, texture, at, now[2])
		_:
			_piece(canvas, texture, at, Rect2(Vector2.ZERO, texture.get_size()), Vector2(sway, 0))
	if int(now[5]) >= 0 and not HurtCues.reduce_flashes:
		_draw_scraps(canvas, at + Vector2(32.0, 24.0), int(now[5]) * STEP_S)


## What the yard and cloth of `look` cover, from the mast's foot: down to the hem, or to the rags' ends, or the
## yard alone.
static func rect_of(look: StringName) -> Rect2:
	var rows: int = HEM_END if look == &"set" else (RAGS_END if look == &"ripped" else RAGS_ROW)
	return Rect2(CLOTH_X.x - PICTURE.x / 2.0, -PICTURE.y, CLOTH_X.y - CLOTH_X.x, rows)


static func _strips() -> int:
	return (CLOTH_X.y - CLOTH_X.x) / STRIP_PX


# How much lower than its place the hem of strip `strip` hangs.
func _drop(strip: int, tick: int, short: int) -> int:
	if short > 0:
		return 0
	var share: float = absf((strip + 0.5) / _strips() * 2.0 - 1.0)
	if short < 0:
		# Tearing: every strip goes its own way.
		return posmod(strip * 5 + short * 3, 4) * short
	match air:
		Air.STILL:
			return 0 if share < 0.6 else (1 if share < 0.85 else 2)
		Air.LUFFING:
			return roundi(2.4 * sin(TAU * (strip / 12.0 - tick / 6.0)))
		Air.FULL:
			return _bulge(FULL[posmod(tick / FULL_HOLD, FULL.size())], share)
	return _bulge(LIGHT[posmod(tick / LIGHT_HOLD, LIGHT.size())], share)


static func _bulge(fill: int, share: float) -> int:
	return maxi(fill - (0 if share < 0.4 else (1 if share < 0.75 else 2)), 0)


func _draw_set(canvas: CanvasItem, texture: Texture2D, at: Vector2, now: Array) -> void:
	var short: int = now[1]
	var drops: PackedInt32Array = now[2]
	var drawn_in: int = now[3]
	var size: Vector2 = texture.get_size()
	# The ropes from its lower corners, slack as the corner lifts.
	if short <= 0:
		var ropes: float = size.y - HEM_END
		_piece(canvas, texture, at, Rect2(0, HEM_END, ROPE_PX, ropes), Vector2(drawn_in * FOLDS.size(), mini(drops[0], 0)))
		_piece(canvas, texture, at, Rect2(size.x - ROPE_PX, HEM_END, ROPE_PX, ropes), Vector2(-drawn_in * FOLDS.size(), mini(drops[-1], 0)))
	for strip: int in drops.size():
		var x: int = CLOTH_X.x + strip * STRIP_PX
		# A sail with no wind in it hangs narrower: some of it is lost in its folds.
		var from_edge: int = mini(strip, drops.size() - 1 - strip)
		var aside: int = 0
		if drawn_in > 0:
			if FOLDS.has(from_edge):
				continue
			for fold: int in FOLDS:
				aside += drawn_in if from_edge < fold else 0
			aside *= 1 if strip < drops.size() / 2 else -1
		var hem: int = HEM_ROW - short + drops[strip]
		var body: int = mini(hem, HEM_ROW)
		_piece(canvas, texture, at, Rect2(x, YARD_ROWS, STRIP_PX, body - YARD_ROWS), Vector2(sway + aside, 0))
		if hem > HEM_ROW:
			canvas.draw_texture_rect_region(texture, Rect2(at + Vector2(x + sway + aside, HEM_ROW), Vector2(STRIP_PX, hem - HEM_ROW)), Rect2(x, HEM_ROW - 1, STRIP_PX, 1))
		_piece(canvas, texture, at, Rect2(x, HEM_ROW, STRIP_PX, HEM_END - HEM_ROW), Vector2(sway + aside, hem - HEM_ROW))
	_piece(canvas, texture, at, Rect2(0, 0, size.x, YARD_ROWS), Vector2(sway, 0))


# Torn rags: what hangs under the yard on each side of the mast stirs to leeward, its ends the most.
func _draw_rags(canvas: CanvasItem, texture: Texture2D, at: Vector2, stirs: PackedInt32Array) -> void:
	var half: float = texture.get_size().x / 2.0
	_piece(canvas, texture, at, Rect2(0, 0, half * 2.0, RAGS_ROW), Vector2(sway, 0))
	_piece(canvas, texture, at, Rect2(0, RAGS_ROW, half, RAGS_END - RAGS_ROW), Vector2(sway - stirs[0], 0))
	_piece(canvas, texture, at, Rect2(half, RAGS_ROW, half, RAGS_END - RAGS_ROW), Vector2(sway + stirs[1], 0))


# Bits of tarp blown to leeward as the sail goes.
static func _draw_scraps(canvas: CanvasItem, from: Vector2, age_s: float) -> void:
	for index: int in SCRAPS:
		var speed := Vector2(lerpf(38.0, 96.0, SeaThrows.share_of(3, index, 0)), lerpf(-46.0, 4.0, SeaThrows.share_of(3, index, 1)))
		var at: Vector2 = from + Vector2(index * 5.0 - 20.0, (index % 3) * 5.0 - 6.0) + speed * age_s + Vector2(0.0, 40.0 * age_s * age_s)
		var turned: bool = posmod(floori(age_s / STEP_S) + index, 2) == 0
		var size := Vector2(5.0, 3.0) if turned else Vector2(3.0, 4.0)
		canvas.draw_rect(Rect2(at.round(), size), SCRAP_COLORS[index % SCRAP_COLORS.size()])


static func _piece(canvas: CanvasItem, texture: Texture2D, at: Vector2, region: Rect2, moved: Vector2) -> void:
	if region.size.x > 0.0 and region.size.y > 0.0:
		canvas.draw_texture_rect_region(texture, Rect2(at + region.position + moved, region.size), region)
