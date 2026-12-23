class_name NightFall
extends RefCounted
## el-tiempo-se-ve-venir (weather-daynight "Night darkness"): how far the night's dark has come down, read
## from the clock alone, so a peer that joins at any second sees what the others see. It begins in the last
## seconds of the phase before the dark one, closes through the dark phase's first, and opens again after
## it. The dark it reaches and the circle it leaves are LightTuning's, as before. Never instantiated.
## Drawing only.


## The share of the night's darkness that is down now, 0 (day) to 1 (all of it).
static func share(clock: DayClock, tuning: LightTuning) -> float:
	var phase: int = clock.phase()
	var elapsed_s: float = clock.phase_elapsed_s()
	if tuning.dark_phases.has(phase):
		return lerpf(tuning.dusk_share, 1.0, _gone(elapsed_s, tuning.close_s))
	if tuning.dark_phases.has((phase + 1) % DayClock.PHASE_STARTS.size()):
		return tuning.dusk_share * _gone(elapsed_s - (_length_s(phase) - tuning.dusk_s), tuning.dusk_s)
	if tuning.dark_phases.has((phase + 3) % DayClock.PHASE_STARTS.size()):
		return 1.0 - _gone(elapsed_s, tuning.open_s)
	return 0.0


## Whether the night's dark is on its way up now: the first `open_s` seconds after it.
static func is_lifting(clock: DayClock, tuning: LightTuning) -> bool:
	return tuning.dark_phases.has((clock.phase() + 3) % DayClock.PHASE_STARTS.size()) and clock.phase_elapsed_s() < tuning.open_s


## How far the local player sees with no light at all now, in tiles, where the night leaves them
## `settled` of them: farther while it still closes in, as eyes get used to the dark. Whole pixels.
static func sight_tiles(clock: DayClock, tuning: LightTuning, settled: float, tile_px: float) -> float:
	var phase: int = clock.phase()
	var elapsed_s: float = clock.phase_elapsed_s()
	var from: float = maxf(tuning.dusk_sight_tiles, settled)
	var tiles: float = settled
	if tuning.dark_phases.has(phase):
		tiles = lerpf(from, settled, _gone(elapsed_s, tuning.close_s))
	elif tuning.dark_phases.has((phase + 1) % DayClock.PHASE_STARTS.size()):
		tiles = lerpf(from * 2.0, from, _gone(elapsed_s - (_length_s(phase) - tuning.dusk_s), tuning.dusk_s))
	return roundf(tiles * tile_px) / tile_px


static func _gone(elapsed_s: float, over_s: float) -> float:
	return clampf(elapsed_s / over_s, 0.0, 1.0) if over_s > 0.0 else (1.0 if elapsed_s >= 0.0 else 0.0)


static func _length_s(phase: int) -> float:
	var next: int = phase + 1
	return (DayClock.PHASE_STARTS[next] if next < DayClock.PHASE_STARTS.size() else DayClock.DAY_S) - DayClock.PHASE_STARTS[phase]
