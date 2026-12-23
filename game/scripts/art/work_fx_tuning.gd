class_name WorkFxTuning
extends Resource
## work-wobble: the numbers and materials of the work tells (WorkFx), saved as
## res://resources/work_fx_tuning.tres. Drawing and sound only: nothing here is read by the
## simulation. Callers load STANDARD_PATH themselves (no static loader beside a typed rows array).

const STANDARD_PATH: String = "res://resources/work_fx_tuning.tres"

## The materials; work whose prompt id no row lists (talking, dragging, taking water) shows nothing.
@export var rows: Array[WorkFxRow] = []

@export_group("Ticks")
## Seconds of work before the first tick lands, and between ticks after it.
@export var first_tick_s: float = 0.12
@export var tick_every_s: float = 0.45
## A build counts as being worked for this long after its shared progress last rose (a client hears
## of the progress in steps).
@export var site_linger_s: float = 0.3

@export_group("Wobble")
## Pixels the worked thing's sprites shift sideways at a tick, and seconds until they are back.
@export var wobble_px: float = 1.0
@export var wobble_s: float = 0.14
## Pixels they dip for the first third of the wobble.
@export var squash_px: float = 1.0

@export_group("Chips")
@export var chips_min: int = 4
@export var chips_max: int = 6
## Pixels above the thing's origin the chips start from.
@export var chip_rise_px: float = 6.0
## Each chip leaves sideways at up to this speed and upward between the two rise speeds (px/s),
## then falls at the gravity (px/s2), lies where it lands while the work goes on (las-manos-en-la-obra) and
## is gone `chip_life_s` after it stops.
@export var chip_side_px_s: float = 34.0
@export var chip_up_min_px_s: float = 30.0
@export var chip_up_max_px_s: float = 60.0
@export var chip_gravity_px_s2: float = 260.0
@export var chip_life_s: float = 0.45
## At most this many chips on one peer, in the air or lying; past it the oldest lying one goes.
@export var chips_cap: int = 48

@export_group("Sound")
## Tiles from the viewer at which a tick is heard at `far_db` under its bank level; past
## `hear_tiles` it is not played.
@export var hear_tiles: float = 16.0
@export var far_db: float = -14.0
## A tick this many tiles to one side is fully to that side (`pan_max`).
@export var pan_full_tiles: float = 10.0
@export_range(0.0, 1.0, 0.01) var pan_max: float = 0.7


## The row whose prompt ids list `prompt_id`, or null.
func row_for(prompt_id: StringName) -> WorkFxRow:
	if prompt_id == &"":
		return null
	for row: WorkFxRow in rows:
		if row != null and row.prompt_ids.has(prompt_id):
			return row
	return null


## The tick's level in dB under its bank level for a viewer `gap_px` away, or INF when too far.
func level_db(gap_px: Vector2, tile_px: float) -> float:
	var tiles: float = gap_px.length() / maxf(tile_px, 1.0)
	if tiles > hear_tiles:
		return INF
	return far_db * clampf(tiles / maxf(hear_tiles, 0.001), 0.0, 1.0)


## The side the tick is heard from (-pan_max left to pan_max right).
func pan(gap_px: Vector2, tile_px: float) -> float:
	return clampf(gap_px.x / maxf(pan_full_tiles * tile_px, 1.0), -1.0, 1.0) * pan_max


## How many ticks land when a spell of work goes from `before_s` to `after_s` seconds.
func ticks_between(before_s: float, after_s: float) -> int:
	return ticks_by(after_s) - ticks_by(before_s)


## The ticks that have landed by `worked_s` seconds of a spell of work.
func ticks_by(worked_s: float) -> int:
	if worked_s < first_tick_s:
		return 0
	return 1 + floori((worked_s - first_tick_s) / maxf(tick_every_s, 0.01))


## What is wrong with the table, one line each; empty when it is sound.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	var seen: Dictionary[StringName, StringName] = {}
	if rows.is_empty():
		found.append("no material")
	for row: WorkFxRow in rows:
		if row == null or row.id == &"":
			found.append("a row has no id")
			continue
		if row.colours.is_empty():
			found.append("%s has no colour" % row.id)
		if row.prompt_ids.is_empty():
			found.append("%s lists no prompt id" % row.id)
		for prompt_id: StringName in row.prompt_ids:
			if seen.has(prompt_id):
				found.append("%s is listed by %s and %s" % [prompt_id, seen[prompt_id], row.id])
			seen[prompt_id] = row.id
	if first_tick_s < 0.0 or tick_every_s <= 0.0 or site_linger_s <= 0.0:
		found.append("the tick times must be positive")
	if chips_min < 0 or chips_max < chips_min:
		found.append("chips_max must be at least chips_min")
	if wobble_s <= 0.0 or chip_life_s <= 0.0:
		found.append("the wobble and the chips need a time")
	if wobble_px > 2.0 or squash_px > 2.0:
		found.append("the wobble is a pixel or two, never more")
	if hear_tiles <= 0.0 or far_db > 0.0:
		found.append("hear_tiles must be above 0 and far_db at most 0")
	return found
