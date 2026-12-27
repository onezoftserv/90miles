class_name ThreatTuning
extends Resource
## The numbers of the night raid (island-threats "La cangrejera"), res://resources/threat_tuning.tres:
## which creature raids and which is its nest, when a raid comes, how long its warning lasts, how big
## the wave is for a party and a ramp stage, how the nest grows and what kicking it in costs. Every
## peer loads the same file; only the host rolls with it. Retuning the raid edits only that file.

const STANDARD_PATH: String = "res://resources/threat_tuning.tres"

@export_group("Who")
## CreatureData id of the raider (its behavior is NIGHT_RAID).
@export var raid_creature_id: StringName = &"raid_crab"
## CreatureData id of the nest the raid comes out of (its behavior is NEST).
@export var nest_creature_id: StringName = &"crab_nest"

@export_group("When")
## The first island of the run (1-based) that has a nest and a raid: earlier islands are a grace.
@export var first_raid_index: int = 2
## The day phases a raid may start in.
@export var raid_phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.NIGHT]
## Seconds into the night before the warning starts: rolled between x and y from the run's stream.
@export var night_delay_s: Vector2 = Vector2(20.0, 60.0)
## landing-grace: a warning never starts sooner than this after the island was set up for the
## party (their landing), so a party that lands at night has time to drink and light a fire. 0: none.
@export var landing_grace_s: float = 0.0
## Seconds of warning before the wave leaves the nest, at ramp stage 0.
@export var warning_s: float = 24.0
## Seconds the warning shortens per ramp stage.
@export var warning_less_per_stage_s: float = 3.0
## The warning is never shorter than this.
@export var warning_min_s: float = 12.0
## Seconds after the wave leaves the nest at which every raider still out goes home.
@export var raid_length_s: float = 90.0
## ni-los-cangrejos: weathers that keep the crabs in their nest: no raid starts while one blows, and one that is
## out goes home.
@export var den_weather_ids: Array[StringName] = []

@export_group("Wave")
## Raiders per player at ramp stage 0 (the token raid of the first raided island).
@export var wave_token: int = 2
## Raiders per player from ramp stage 1 on, before `wave_per_stage`.
@export var wave_base: int = 3
## More raiders per player for each ramp stage.
@export var wave_per_stage: int = 1
## A player with a living teammate within `group_radius_tiles` draws this share of a wave.
@export var group_discount: float = 0.75
## Tiles within which two players stand together.
@export var group_radius_tiles: float = 5.0
## No wave is larger than this, the nest's growth included.
@export var wave_max: int = 24

@export_group("Raider")
## Bites one raider gives in a raid before it goes home.
@export var bites_per_raider: int = 2
## tuning-pass-1: pinches one land crab (NightThief) gives in its life, one night, before it runs off
## and leaves players alone. 3 × 5 health × the 6 crabs of a beach is 90: a full-health player who
## never moves cannot be killed by a beach's land crabs alone.
@export var thief_bites: int = 3
## los-cangrejos-hacen-cola: pinches all the thieves of a kind on an island give one player, however
## many beaches they came out on: 6 crabs × 3, a beach's worth.
@export var thief_bites_per_player: int = 18
## A player standing anywhere on a beached raft, or within this many tiles of the cell she sails from, is out of
## the raiders' reach, and no raider steps there (CreatureWorld.on_raft).
@export var raft_safe_tiles: float = 1.25
## la-chismosa: a lit lamp, torch or flare holds raiders out of its own crab radius (LightKind), as
## a lit fire holds them out of its light. false: raiders ignore lamps.
@export var lights_hold_raiders: bool = true

@export_group("Nest")
## Terrains a nest may be dug in, in order of preference.
@export var nest_terrain: Array[DataEnums.Terrain] = [DataEnums.Terrain.SCRUB, DataEnums.Terrain.DUNE, DataEnums.Terrain.BEACH]
## The nest is at least this many walked tiles from the landing.
@export var nest_min_landing_tiles: int = 8
## Of the cells that far, the one whose walked distance is nearest this is picked.
@export var nest_landing_tiles: int = 14
## Raiders each night spent on the island adds to the next wave.
@export var growth_per_night: int = 2
## The nest stops growing after this many nights.
@export var growth_max_nights: int = 3
## Energy kicking the nest in costs; with less the kick is refused.
@export var kick_energy: float = 15.0
## More of the nest's loot per night it had grown.
@export var kick_loot_per_night: int = 1

@export_group("Warning")
## The line every player reads on the HUD's notice row during the warning.
@export var warning_es: String = "¡Ahí vienen los cangrejos!"
@export var warning_en: String = "Here come the crabs!"
## lo-que-acaba-de-pasar: its other ways, in pairs, Spanish then English: a run hears one every night.
@export var warning_more: PackedStringArray = []
## The line as the wave leaves the nest.
@export var raid_es: String = "¡Los cangrejos, caballero! Pa'l agua o pa' la candela."
@export var raid_en: String = "Crabs! Into the water or by the fire."
## la-ultima-lectura: the same, Spanish then English, under a weather that puts every fire out, and in the hurricane,
## when nobody is sent into the sea either.
@export var raid_rain_line: PackedStringArray = []
@export var raid_storm_line: PackedStringArray = []
## Seconds the raid line shows.
@export var raid_line_s: float = 4.0
## SoundBank id played as the warning starts and as the wave leaves; empty plays nothing.
@export var warning_sound_id: StringName = &"raid_near"
## los-avisos: and the end of it: the last of the wave is dead or back in the sand.
@export var over_sound_id: StringName = &"raid_over"

static var _standard: ThreatTuning = null


## The one the game ships: what every peer reads.
static func standard() -> ThreatTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as ThreatTuning
	return _standard


## Whether island `index` (1-based) of the run has a nest and a raid.
func has_raid(index: int) -> bool:
	return index >= first_raid_index


## Seconds of warning at ramp `stage`.
func warning_for(stage: int) -> float:
	return maxf(warning_min_s, warning_s - warning_less_per_stage_s * float(maxi(stage, 0)))


## Raiders one lone player draws at ramp `stage`.
func wave_for_one(stage: int) -> int:
	if stage <= 0:
		return wave_token
	return wave_base + wave_per_stage * stage


## Raiders the nest adds after `nights` nights of growing.
func growth(nights: int) -> int:
	return growth_per_night * clampi(nights, 0, growth_max_nights)


## The wave at ramp `stage` for a party: `grouped` has one entry per living player, true for a player
## standing with a teammate. One player is the base number; the nest's `nights` are added after.
func wave(stage: int, grouped: Array[bool], nights: int = 0) -> int:
	var one: float = float(wave_for_one(stage))
	var total: float = 0.0
	for together: bool in grouped:
		total += one * (group_discount if together else 1.0)
	if grouped.is_empty():
		return 0
	return mini(wave_max, roundi(total) + growth(nights))


## For each of `positions` (pixels), whether another one is within the group radius.
func grouped_flags(positions: Array[Vector2]) -> Array[bool]:
	var flags: Array[bool] = []
	var reach: float = group_radius_tiles * CreatureNav.TILE
	for i: int in positions.size():
		var together: bool = false
		for j: int in positions.size():
			together = together or (i != j and positions[i].distance_to(positions[j]) <= reach)
		flags.append(together)
	return flags


## The warning line in `locale`, in its way number `way` (0 the plain one).
func warning_line(locale: String = Habla.locale, way: int = 0) -> String:
	var ways: PackedStringArray = warning_ways()
	var at: int = posmod(way, warning_way_count()) * 2
	return Habla.both(ways[at], ways[at + 1], locale)


## How many ways the warning has.
func warning_way_count() -> int:
	return floori(warning_ways().size() / 2.0)


## Every way of the warning, in pairs, the plain one first.
func warning_ways() -> PackedStringArray:
	return PackedStringArray([warning_es, warning_en]) + warning_more


## The line as the wave leaves, in `locale`.
func raid_line(locale: String = Habla.locale) -> String:
	return Habla.both(raid_es, raid_en, locale)
