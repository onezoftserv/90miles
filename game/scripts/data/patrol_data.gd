class_name PatrolData
extends DataPart
## Guardacostas parameters (loop, searchlight, spotting, chase, squad, search, capture).
## Embedded in CreatureData.patrol on PATROL-tagged creatures; where patrols spawn is
## CreatureSpawnRuleData. Sources: guardacostas-stealth spec, BESTIARY patrol entries.

## What chase_speed_mult multiplies.
enum SpeedRef {
	SELF,
	SWIMMER,
	VESSEL,
}

## One step of the squad's search priority.
enum SearchTarget {
	FIRE,
	LAST_KNOWN_POSITION,
	RANDOM_WALK,
}

## la-vigilancia: a level's away cut never leaves the boat less than this many seconds out of sight.
const VIGIL_MIN_AWAY_S: float = 10.0
const VIGIL_EPSILON: float = 0.000001

@export_group("Sound")
## lo-que-no-suena: the sound bank loop this patrol's motor is heard on (RunSounds): the boats chug on
## patrol_motor, the jet-ski whines on its own loop.
@export var motor_sound_id: StringName = &"patrol_motor"

@export_group("Route")
## Loop period in seconds before Experiencia (code adds +10 s per level); 0 means no loop.
@export var route_period_s: float = 0.0
## la-moto: the name of this patrol's own dice stream on an island (its chance, count and spots),
## seeded from the run seed, the island and this name. Empty shares the island's patrol stream (the
## coast guard launch's), so a patrol added later never shifts the launch's rolls.
@export var dice_stream: StringName = &""
## Seconds it is visible on the horizon before passing.
@export var horizon_warning_s: float = 0.0

@export_group("Spotting")
## Seconds an unhidden player must stay seen to be spotted (Stealth adds time player-side).
@export var spot_time_s: float = 2.0
## Searchlight cone angle in degrees; 0 means no searchlight.
@export var searchlight_cone_deg: float = 0.0
## Searchlight cone length in tiles.
@export var searchlight_range_tiles: float = 0.0
## Searchlight sweep speed in degrees/s.
@export var searchlight_sweep_deg_s: float = 0.0
## Day phases when the searchlight is on.
@export var searchlight_phases: Array[DataEnums.DayPhase] = []
## A swimmer within this radius in tiles is spotted.
@export var water_spot_radius_tiles: float = 0.0
## Spots the vessel automatically after this many seconds of the crossing; 0 means off.
@export var auto_spot_after_s: float = 0.0
## A night fire within this many tiles of open shore raises a smoke alert.
@export var smoke_shore_tiles_night: float = 2.0
## A day fire within this many tiles of the shoreline raises a smoke alert.
@export var smoke_shore_tiles_day: float = 6.0
## Shore noise events with at least this radius in tiles raise an alert.
@export var noise_alert_min_radius_tiles: float = 8.0

@export_group("Chase")
## Multiplier applied to the speed chase_speed_ref names (2.0 = twice swim speed).
@export var chase_speed_mult: float = 1.0
## Which speed chase_speed_mult applies to.
@export var chase_speed_ref: SpeedRef = SpeedRef.SELF

@export_group("Squad and search")
## CreatureData id landed when the party is spotted on land (shore_soldier).
@export var squad_creature_id: StringName = &""
## Squad members landed.
@export var squad_size: int = 0
## How long the squad searches, in seconds.
@export var search_duration_s: float = 0.0
## Search priority, in order.
@export var search_order: Array[SearchTarget] = []

@export_group("Capture")
## Continuous touch time in seconds needed to capture a player.
@export var capture_touch_s: float = 0.0
## A captive can be freed only when no guard is within this radius in tiles.
@export var free_guard_radius_tiles: float = 0.0
## Seconds captives are held before the boat leaves. Unused: under guardacostas-capture decision 7a
## the squad leaves after search_duration_s and capture_grace_s instead. Kept, because saved data
## never loses a field.
@export var captive_hold_s: float = 0.0
## DialogueData played on a full-party capture (beat_la_captura); its states hold the outcomes.
@export var capture_dialogue_id: StringName = &""
## NpcData id aboard (rodriguez); NpcSpawnRuleData WITH_PATROL reads this field.
@export var commander_npc_id: StringName = &""

@export_group("Loop and light (guardacostas-stealth)")
## Seconds the boat spends on its visible lap (the period is route_period_s + 10 s per Experiencia level).
@export var route_lap_s: float = 0.0
## Tiles the loop keeps from the island's convex hull.
@export var route_offshore_tiles: float = 4.0
## la-moto: the hull the patrol look draws (`move` and `idle`); null draws the coast guard launch of
## GuardacostasArt. Art only: it never changes the simulation.
@export var hull_frames: SpriteFrames = null
## barcos-de-verdad: the pixel of those frames on the creature's position (bow toward +x, not mirrored),
## the middle of the hull and not of its riders, and the row the sea comes up to. (0, 0) centres the frame.
@export var hull_middle_px: Vector2i = Vector2i.ZERO
@export var hull_water_row: int = 0
## del-agua-a-la-balsa: the same in its pictures from the stern (`_up`) and from the bow (`_down`): the pixel on the
## creature's position (x, y) and the row the sea comes up to (z).
@export var hull_up_px: Vector3i = Vector3i.ZERO
@export var hull_down_px: Vector3i = Vector3i.ZERO
## Range in degrees over which the beam's centre swings (+/- half of it) round the island.
@export var searchlight_arc_deg: float = 0.0
## Spot meter seconds gained per second while lit and not hidden.
@export var spot_fill_per_s: float = 1.0
## Spot meter seconds lost per second otherwise.
@export var spot_drain_per_s: float = 0.5

## por-que-vinieron: what a boat's alert can be about, as PatrolRoute reports it. The first is none.
const ALERT_CAUSES: Array[StringName] = [&"", &"sight", &"water", &"launch", &"smoke", &"noise", &"flare", &"sweep", &"crew"]
## atencion-atencion: a boat's `alert_cause` as it gives up with somebody it caught aboard.
const TAKEN: int = -1
## candela-lejos: the causes a squad comes ashore for without having seen anybody.
const LURE_CAUSES: Array[StringName] = [&"smoke", &"noise"]

@export_group("Alert (guardacostas-stealth)")
## Seconds an alert lasts with nobody locked.
@export var alert_s: float = 0.0
## Degrees either side of the aim the beam swings while searching.
@export var alert_sweep_deg: float = 0.0
## Loudhailer lines at the start of an alert (formal Spanish, picked by alert_serial mod size).
@export var alert_lines_es: PackedStringArray = PackedStringArray()
## The same lines in English.
@export var alert_lines_en: PackedStringArray = PackedStringArray()
## por-que-vinieron: the alert line for each cause (an ALERT_CAUSES id), said instead of the lines above,
## which stay for a cause with none here.
@export var cause_lines_es: Dictionary[StringName, String] = {}
## The same lines in English.
@export var cause_lines_en: Dictionary[StringName, String] = {}
## atencion-atencion: the other ways of the line for each cause, and the same in English. Add at the end:
## each player's game remembers by its place which ones it has called.
@export var cause_more_es: Dictionary[StringName, PackedStringArray] = {}
@export var cause_more_en: Dictionary[StringName, PackedStringArray] = {}
## Loudhailer lines when the boat gives up. la-lancha-de-las-seis: for a boat that passes by (it never
## alerts), the radio report it calls as it goes on after a sighting.
@export var give_up_lines_es: PackedStringArray = PackedStringArray()
## The same lines in English.
@export var give_up_lines_en: PackedStringArray = PackedStringArray()
## atencion-atencion: what it says instead when it goes on its way with somebody it caught aboard (empty: the
## lines above).
@export var taken_lines_es: PackedStringArray = PackedStringArray()
## The same lines in English.
@export var taken_lines_en: PackedStringArray = PackedStringArray()

@export_group("Chase at sea (guardacostas-capture)")
## A chased swimmer within this many tiles of the boat is being hauled aboard.
@export var haul_tiles: float = 1.0
## Seconds within haul_tiles, without a break, that haul a swimmer aboard (a captive).
@export var haul_s: float = 2.0
## sin-gasolina: seconds a swimmer hauled aboard is held on the boat before being taken; 0: until the boat
## leaves sight.
@export var haul_hold_s: float = 0.0
## The chase breaks when the swimmer is more than this many tiles from the boat.
@export var chase_break_tiles: float = 10.0

@export_group("Squad (guardacostas-capture)")
## Tiles per second the dinghy rows between the boat and the landing beach.
@export var landing_speed_tiles_s: float = 2.0
## Seconds a soldier stands on a search point (a fire or a last known position).
@export var point_search_s: float = 3.0
## A soldier searching a point finds any hidden player within this many tiles of it.
@export var point_search_tiles: float = 2.0
## el-rastro (DCSS's foe memory): a soldier that searched the place it lost a player and found
## nobody reads their tracks: if that player stands on land within this many tiles of the place, the
## spot they stand on becomes its next place to search. Water keeps no tracks. 0 turns it off.
@export var track_tiles: float = 0.0
## How many times in a row one lost player's tracks are read before the soldier gives them up.
@export var track_reads: int = 0
## The squad never leaves sooner than this many seconds after its latest capture.
@export var capture_grace_s: float = 60.0
## islas-grandes: for this many seconds after the party lands on an island, a sight, water or noise
## alert lands no squad (smoke still does), so a party that has just waded ashore has time to reach
## cover. 0 turns it off.
@export var landing_squad_grace_s: float = 0.0
## el-acta: seconds this patrol's boats stay in port after a whole-party capture: on the island the
## capture sent the party to (from its landing), or on the island where a second capture of one visit
## set the party down (from that capture's end). Meanwhile no boat of this patrol is on the island, so
## nothing laps, lands a squad or sees a launch; then each comes back with its horizon warning. 0 turns
## it off.
@export var capture_standoff_s: float = 0.0
## The soldiers' sight cone by day: its full width in degrees and its length in tiles.
@export var soldier_day_sight_deg: float = 120.0
@export var soldier_day_sight_tiles: float = 6.0
## Their flashlight at night (the phases the boat's searchlight is on).
@export var soldier_night_sight_deg: float = 60.0
@export var soldier_night_sight_tiles: float = 5.0
## A soldier runs at a spotted player at this many tiles per second (it walks at its speed_tiles_s).
@export var soldier_chase_tiles_s: float = 5.0
## A soldier touching a player within this many tiles for capture_touch_s captures them.
@export var capture_touch_tiles: float = 1.0
## Seconds a free player holds interact on a captive to free them.
@export var free_hold_s: float = 1.0
## The squad's calls (formal Spanish: on duty), picked by the boat's squad_serial mod size, with the
## same lines in English: when it lands, when a soldier spots a player, and when it leaves.
@export var squad_land_lines_es: PackedStringArray = PackedStringArray()
@export var squad_land_lines_en: PackedStringArray = PackedStringArray()
@export var squad_spot_lines_es: PackedStringArray = PackedStringArray()
@export var squad_spot_lines_en: PackedStringArray = PackedStringArray()
@export var squad_leave_lines_es: PackedStringArray = PackedStringArray()
@export var squad_leave_lines_en: PackedStringArray = PackedStringArray()

@export_group("Lights and decoys (la-chismosa, bengala)")
## A boat in sight makes out, without its beam, a player standing in a lit lamp's pool in the dark
## from the lamp's own seen_tiles (LightKind) times this; 0: lamps give nobody away to this patrol.
@export var light_sight_factor: float = 0.0
## The same for a soldier ashore, from any side (a glow needs no cone).
@export var soldier_light_sight_factor: float = 0.0
## A boat in sight goes to look at a burning flare within this many tiles, once per flare, and
## spots nobody while that flare burns; 0: it never falls for one.
@export var decoy_sight_tiles: float = 0.0
## candela-lejos: while a squad is ashore for the players' own smoke or noise and has spotted nobody, no
## boat sees a launch farther than this many tiles from what it came for; 0: it always watches the sea.
@export var lure_beyond_tiles: float = 0.0


@export_group("Passing by (la-lancha-de-las-seis)")
## The boat passes by once a day and never stops. Its loop is the day: the period is DayClock.DAY_S
## whatever the Experiencia level (route_period_s must say 720), and its clock is the time since its
## pass hour on the sky's clock. From that hour it is on the horizon for horizon_warning_s, then laps once
## and is away until the same hour the next day; entered or back from port inside its lap, it misses that
## pass. A spot, the water rule, smoke, a noise or a seen launch is a report, not an alert: at most once
## a pass, its loudhailer calls a give-up line and report_flag is set. Away, it sees no launch.
@export var passes_by: bool = false
## Seconds after dawn at which its horizon warning starts (0: at 06:00).
@export var pass_at_s: float = 0.0
## The run flag a report sets on the host (the radio: CutterTuning.radio_flags brings the cutter).
@export var report_flag: StringName = &""


@export_group("Vigilancia (la-vigilancia)")
## Seconds the party has been on the island (CreatureWorld.stay_s) at which each vigilance level
## begins: entry 0 starts level 1, entry 1 level 2, rising. Empty: the watch never tightens. No level
## begins inside the landing grace (landing_squad_grace_s of island_age_s).
@export var vigil_after_s: Array[float] = []
## Per level (entry 0 is level 1): seconds cut from the boat's away stretch, so it laps more often.
## The away stretch never drops under VIGIL_MIN_AWAY_S.
@export var vigil_away_cut_s: Array[float] = []
## Per level: tiles added to the searchlight's reach (searchlight_range_tiles).
@export var vigil_range_add_tiles: Array[float] = []
## Per level: seconds added to the squad's search (search_duration_s), fixed when it beaches.
@export var vigil_search_add_s: Array[float] = []
## Per level: what spot_fill_per_s is multiplied by (1.0 keeps it).
@export var vigil_spot_fill_mult: Array[float] = []
## The level from which the boat, the first time it is on its lap at that level, lands its squad to
## comb the island with no alert (a sweep, cause `sweep`: no last known position, so the squad searches
## the fires and then walks at random). 0: never.
@export var vigil_sweep_level: int = 0
## How many hiding places (scrub and mangrove) a sweep's squad combs, nearest its landing first and
## spaced twice `point_search_tiles` apart, before its random walk. 0: the sweep only walks.
@export var vigil_sweep_points: int = 0
## Per level: the loudhailer line the boat calls the first time it is in sight at that level (formal
## Spanish: an official notice), and the same lines in English.
@export var vigil_lines_es: PackedStringArray = PackedStringArray()
@export var vigil_lines_en: PackedStringArray = PackedStringArray()
## atencion-atencion: the other ways of each level's line, and the same in English (add at the end).
@export var vigil_more_es: Array[PackedStringArray] = []
@export var vigil_more_en: Array[PackedStringArray] = []
## un-texto-a-la-vez: what a second boat says, once an island, of a level another boat has called.
@export var vigil_echo_es: String = ""
@export var vigil_echo_en: String = ""

## True when this patrol lands a squad on a land alert (it names a squad creature and a size). A
## patrol with no squad keeps the stealth slice's plain alert.
func has_squad() -> bool:
	return squad_size > 0 and not squad_creature_id.is_empty()


## The chase speed in tiles per second: chase_speed_mult times the speed chase_speed_ref names (the
## base swim speed for SWIMMER; `own_speed_tiles_s`, the boat's own, otherwise). 0 means no chase.
func chase_speed_tiles_s(own_speed_tiles_s: float) -> float:
	var base: float = MovementModel.SWIM_SPEED if chase_speed_ref == SpeedRef.SWIMMER else own_speed_tiles_s
	return maxf(chase_speed_mult * base, 0.0)


## la-vigilancia: the vigilance level after `stay_s` seconds on the island, `age_s` seconds since its
## landing (island_age_s; INF where nobody landed): how many vigil_after_s entries have passed, 0
## inside the landing grace.
func vigil_level(stay_s: float, age_s: float = INF) -> int:
	if age_s < landing_squad_grace_s:
		return 0
	var level: int = 0
	for after: float in vigil_after_s:
		if stay_s + VIGIL_EPSILON >= after:
			level += 1
	return level


## The highest level this patrol's data reaches.
func vigil_max_level() -> int:
	return vigil_after_s.size()


## The loop's period at `level`: `base_s` (route_period_s, or PatrolLoop.period_s with the run's
## Experiencia seconds; a data class reads no run state) with the level's away cut, never leaving less
## than VIGIL_MIN_AWAY_S out of sight.
func vigil_period_s(level: int, base_s: float = -1.0) -> float:
	var period: float = base_s if base_s >= 0.0 else route_period_s
	var cut: float = _per_level(vigil_away_cut_s, level, 0.0)
	if cut <= 0.0:
		return period
	var floor_s: float = horizon_warning_s + route_lap_s + VIGIL_MIN_AWAY_S
	return maxf(period - cut, minf(floor_s, period))


## The searchlight's reach in tiles at `level`.
func vigil_range_tiles(level: int) -> float:
	return searchlight_range_tiles + maxf(_per_level(vigil_range_add_tiles, level, 0.0), 0.0)


## The squad's search in seconds at `level`.
func vigil_search_s(level: int) -> float:
	return search_duration_s + maxf(_per_level(vigil_search_add_s, level, 0.0), 0.0)


## Spot meter seconds gained per lit second at `level`.
func vigil_fill_per_s(level: int) -> float:
	return spot_fill_per_s * maxf(_per_level(vigil_spot_fill_mult, level, 1.0), 0.0)


## candela-lejos: whether an alert for `cause` takes this boat's eyes off the sea while its squad looks.
func lures_with(cause: StringName) -> bool:
	return lure_beyond_tiles > 0.0 and LURE_CAUSES.has(cause)


## The loudhailer line that names alert cause number `cause` (ALERT_CAUSES), in `locale`; "" without one.
func cause_line(cause: int, locale: String) -> String:
	if cause < 0 or cause >= ALERT_CAUSES.size():
		return ""
	var lines: Dictionary[StringName, String] = cause_lines_es if locale == "es" else cause_lines_en
	return lines.get(ALERT_CAUSES[cause], "")


## atencion-atencion: every way of the line for alert cause number `cause`, in `locale`, the plain one first;
## empty without one.
func cause_ways(cause: int, locale: String) -> PackedStringArray:
	var ways := PackedStringArray()
	if not cause_line(cause, locale).is_empty():
		ways.append(cause_line(cause, locale))
		ways.append_array((cause_more_es if locale == "es" else cause_more_en).get(ALERT_CAUSES[cause], PackedStringArray()))
	return ways


## The loudhailer line for reaching `level`, in `locale` ("es", else English); "" without one.
func vigil_line(level: int, locale: String) -> String:
	var lines: PackedStringArray = vigil_lines_es if locale == "es" else vigil_lines_en
	if level < 1 or level > lines.size():
		return ""
	return lines[level - 1]


## atencion-atencion: every way of the line for reaching `level`, in `locale`, the plain one first; empty
## without one.
func vigil_ways(level: int, locale: String) -> PackedStringArray:
	var ways := PackedStringArray()
	if vigil_line(level, locale).is_empty():
		return ways
	ways.append(vigil_line(level, locale))
	var more: Array[PackedStringArray] = vigil_more_es if locale == "es" else vigil_more_en
	if level <= more.size():
		ways.append_array(more[level - 1])
	return ways


## un-texto-a-la-vez: what a second boat says of a level another has called, in `locale`; "" for nothing.
func vigil_echo(locale: String) -> String:
	return Habla.both(vigil_echo_es, vigil_echo_en, locale)


# Entry level - 1 of `values`; `fallback` at level 0, and the last entry past the end.
static func _per_level(values: Array[float], level: int, fallback: float) -> float:
	if level < 1 or values.is_empty():
		return fallback
	return values[mini(level, values.size()) - 1]

func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {
		&"squad_creature_id": &"creatures",
		&"capture_dialogue_id": &"dialogue",
		&"commander_npc_id": &"npcs",
	}
