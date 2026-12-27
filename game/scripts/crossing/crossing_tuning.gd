class_name CrossingTuning
extends Resource
## Every crossing number, only in res://resources/crossing_tuning.tres (the script has no
## defaults, like DayCycleTuning). Hits, holds and the squall's warning come from the specs and
## docs; the rest is provisional until the Milestone B playtest.

const STANDARD_PATH: String = "res://resources/crossing_tuning.tres"
## The flotsam table's id for a plank, which is lashed on at once instead of carried.
const PLANK_ID: StringName = &"plank"

static var _standard: CrossingTuning = null

## Vessel integrity lost to a squall (times the route's squall factor), a shark hit and a rock.
@export var squall_hit: float
@export var shark_hit: float
@export var rock_hit: float
## Energy a fall into the water costs.
@export var fall_in_energy: float
## la-borda: the seconds a rider must go on walking outward at the deck's edge before they step off it.
@export var edge_push_s: float = 0.8
## Energy per second a swimmer pays to keep up with the vessel (times the route's drain factor).
@export var pace_drain_per_s: float
## Health per second lost by a swimmer with no energy.
@export var drown_health_per_s: float
## el-salvavidas: when a raft breaks, this many riders in the water cling to its inner tubes for the
## rest of the crossing (the raft is lashed on 2), first in rider order. A rider who already wears
## a float keeps their own and takes none. 0 turns it off.
@export var wreck_floats: int = 0
## The float row a rider clinging to the wreck swims with (its drain and drown factors only).
@export var wreck_float_item: StringName = &"inner_tube"
## a-flote: a broken raft floats once more when a rider in the water lashes `refloat_count` of
## `refloat_item` into what is left of it with a hold of `refloat_hold_s` at its deck; it comes back
## at `refloat_integrity`. A raft that breaks a second time stays broken. 0 turns it off.
@export var refloat_item: StringName = &"driftwood"
@export var refloat_count: int = 0
@export var refloat_hold_s: float = 4.0
@export var refloat_integrity: float = 20.0
## Seconds of holding to tie down, pull a swimmer aboard and climb aboard alone.
@export var tie_hold_s: float
@export var pull_hold_s: float
@export var climb_hold_s: float
## How close, in tiles, a puller or a climber must be.
@export var reach_tiles: float
## A crossing launched during a running squall meets its hit this many seconds in.
@export var running_squall_grace_s: float
## Shark bite on a swimmer, and the energy below which a swimmer is the preferred prey.
@export var shark_swimmer_damage: float
@export var shark_energy_threshold: float
## Visual scroll of the sea, in tiles per second (times the route's speed factor).
@export var scroll_tiles_per_s: float
## Chance per crossing of a shark pass, by DataEnums.DistanceBand (times route factors).
@export var shark_chance: Dictionary[int, float]
## Events never fall in the first or last seconds of a crossing.
@export var event_margin_s: float
## At most this many rolled creatures ride along with one crossing; chance-1.0 ones are not counted
## (creature-perch-ride "Crossing creature roll").
@export var max_rolled_creatures: int

@export_group("Telegraphs")
## A rock, debris or flotsam shows at the sea's north edge this long before it reaches the deck.
@export var hazard_lead_s: float
## The shark's fin circles its side this long before it strikes.
@export var shark_lead_s: float
## la-jefa-avisa: the tiger's pass at sea (TigerPass) comes this many seconds into the crossing,
## and no rock, debris or flotsam comes within `boss_pass_clear_s` of it.
@export var boss_pass_at_s: float = 9.0
@export var boss_pass_clear_s: float = 2.0

@export_group("Paddling")
## Tiles per second one rider paddling moves the vessel, and two or more on the same side.
@export var paddle_tiles_per_s: float
@export var paddle_crew_tiles_per_s: float
## Tiles per second the current pulls an unpaddled vessel back to the line.
@export var pull_back_tiles_per_s: float
## The vessel stays within this many tiles of the line.
@export var max_offset_tiles: float

@export_group("Hazards")
## Widths in tiles: a rock, debris, and a shared vessel (raft, car).
@export var rock_width_tiles: float
## la-tromba: a waterspout's width in tiles, the integrity it takes when it hits, how long before it
## comes it is called, and its chance on a crossing with a squall (plus per stage).
@export var waterspout_width_tiles: float = 3.0
@export var waterspout_hit: float = 60.0
@export var waterspout_warn_s: float = 20.0
@export_range(0.0, 1.0) var waterspout_chance: float = 0.0
@export var waterspout_stage_chance: float = 0.0
## el-sargazo: a sargassum mat's width in tiles, how long paddling stays halved after it catches the
## vessel, the raw fish a rider aboard pulls from it, and its chance on a crossing.
@export var sargassum_width_tiles: float = 5.0
@export var sargassum_hold_s: float = 12.0
@export var sargassum_fish: int = 2
@export_range(0.0, 1.0) var sargassum_chance: float = 0.0
@export var debris_width_tiles: float
@export var vessel_width_tiles: float
## Integrity lost to debris, and what each open leak drains a second.
@export var debris_hit: float
@export var leak_drain_per_s: float
## Seconds of holding to plug a leak; at most this many leaks are open on one vessel.
@export var plug_hold_s: float
@export var max_leaks: int
## Integrity a plank lashed on gives back.
@export var plank_repair: float
## Health a swimmer loses to a rock passing over them (and starts bleeding), and to debris.
@export var rock_cut_health: float
@export var debris_cut_health: float

@export_group("Jobs")
## Seconds of holding to take a passing piece, and to shoo the shark's fin.
@export var grab_hold_s: float
@export var shoo_hold_s: float
## Picker priorities of the crossing's points (crossing "Which job a press takes"); paddles, the
## lashing and climb points keep 0, a perched creature's shoo −1.
@export var shoo_priority: int
@export var pull_priority: int
@export var grab_priority: int
@export var plug_priority: int

@export_group("Stations")
## coop-hands "Vigía": a rider aboard, untied and not paddling, who has stood within
## `vigia_reach_tiles` of their deck's bow spot for `vigia_stand_s` is the lookout; while there is
## one, every fin, rock and debris is warned `vigia_lead_s` earlier and so are the squall's lines.
@export var vigia_stand_s: float
@export var vigia_lead_s: float
@export var vigia_reach_tiles: float
## lo-que-dice-la-mar: in the light's phases a raft with the lamp fitted sees every rock and debris this
## many seconds before its usual warning (the longer of this and the vigía's lead, never both).
@export var lamp_lead_s: float
## coop-hands "Achicador": a rider who plugged a leak plugs the next one within `achique_window_s`
## in `achique_hold_factor` of the plug hold.
@export var achique_window_s: float
@export var achique_hold_factor: float

@export_group("Squall")
## The squall's blow: the seconds after its hit when paddling slows and no beat is rolled.
@export var squall_blow_s: float
@export var blow_paddle_factor: float
## A rock or debris falls in the `pre_squall_window_s` before a squall's hit at
## `pre_squall_min_hit_s` or later; one is put `pre_squall_s` before the hit when none falls there.
@export var pre_squall_window_s: float
@export var pre_squall_s: Vector2
@export var pre_squall_min_hit_s: float

@export_group("Pacing")
## No beat is rolled before this time; the first falls within the spread after it.
@export var calm_start_s: float
@export var first_beat_spread_s: float
## The aimed-for gap between beats, how far each may be moved, and the hard limits; the gaps
## shrink by `rider_gap_factor` for each rider past the first (the minimum does not).
@export var target_gap_s: float
@export var gap_jitter_s: float
@export var max_gap_s: float
@export var min_gap_s: float
@export var rider_gap_factor: float
## el-hoyo-azul (crossing "The outboard on the raft"): a fitted outboard's push never leaves a crossing
## shorter than this (the boatman's tow's floor); one already this short loses its worst beat instead.
@export var motor_min_left_s: float = 20.0
## The reef line comes this long before the end: two rocks this many tiles either side of its
## gap, the gap's lane within ±`reef_gap_lane_max`.
@export var reef_before_end_s: float
@export var reef_half_gap_tiles: int
@export var reef_gap_lane_max: int
## Weights of a beat being a rock, debris or flotsam, by DataEnums.DistanceBand (rock and debris
## times the route's threat factor).
@export var rock_weight: Dictionary[int, float]
@export var debris_weight: Dictionary[int, float]
@export var flotsam_weight: Dictionary[int, float]
## Lanes: hazards within ±`hazard_lane_max`, flotsam `flotsam_lanes.x`–`.y` tiles either side.
@export var hazard_lane_max: int
@export var flotsam_lanes: Vector2i

@export_group("Ramp")
## la-travesia "The ramp": what one Journey.stage adds to a crossing. Seconds on its length (never
## past `max_length_s`; the final crossing starts from the route's longest roll), and steps on the beat weights and the
## shark chance of band COAST (the weights never below 0, the chance never past 1).
@export var stage_length_s: float
@export var max_length_s: float
@export var stage_rock_weight: float
@export var stage_debris_weight: float
@export var stage_flotsam_weight: float
@export var stage_shark_chance: float

@export_group("Lashings")
## la-travesia "Las amarras": integrity a beached raft loses on every arrival, plus the step for each
## Journey.stage of the island left; a raft's launch warns under `launch_warn_below` and is refused
## under `launch_refuse_below` (absolute integrity, whatever its fittings).
@export var lashing_wear: float
@export var lashing_wear_per_stage: float
## amarras-que-aguantan: the landing wear never takes a raft that set out whole below this (0: it
## may lose it).
@export var lashing_wear_floor: float = 0.0
## The share of its maximum a raft must set out with to count as whole (0: none does).
@export var lashing_hold_fraction: float = 0.0
@export var launch_warn_below: float
@export var launch_refuse_below: float
## aviso-a-tiempo: a launch prompt warns a player with less energy than this: a fall takes
## `fall_in_energy` and what is left is under `shark_energy_threshold`.
@export var launch_tired_below: float
## los-restos: what a raft that came ashore but was worn to 0 by the landing leaves on the next
## island's raft site, as inputs already in (item id: units; never past what the site asks). Empty:
## such a raft leaves nothing.
@export var salvage: Dictionary[StringName, int] = {}

@export_group("Flotsam")
## What drifts by, and how often: item ids (PLANK_ID for a plank) with their weights. The bottle
## (BottleTuning.PIECE_ID, botella-al-mar), the encounters' pieces and el-fardo's bale (FardoTuning)
## keep weight 0: the paced roll never draws them; the plan adds each by its own tuning's chance.
@export var flotsam_items: Array[StringName]
@export var flotsam_weights: Array[float]
## crossing-encounters: what is met on the water (a castaway, a turtle in a net), each with its piece
## in `flotsam_items`. Rolled in this order after the bottle.
@export var encounters: Array[EncounterTuning] = []


## una-sola-lectura: read from disk once and kept, for it is asked for many times a second.
static func standard() -> CrossingTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as CrossingTuning
	return _standard


## The weight of `kind` (ROCK, DEBRIS or FLOTSAM) on `band` at ramp `stage`, never below 0.
func beat_weight(kind: CrossingBeat.Kind, band: DataEnums.DistanceBand, stage: int = 0) -> float:
	var steps: int = maxi(stage, 0)
	match kind:
		CrossingBeat.Kind.ROCK:
			return maxf(rock_weight.get(band, 0.0) + stage_rock_weight * steps, 0.0)
		CrossingBeat.Kind.DEBRIS:
			return maxf(debris_weight.get(band, 0.0) + stage_debris_weight * steps, 0.0)
		CrossingBeat.Kind.FLOTSAM:
			return maxf(flotsam_weight.get(band, 0.0) + stage_flotsam_weight * steps, 0.0)
	return 0.0


## The chance of a shark pass on `band` at ramp `stage`, before the route's factors: at most 1.
func shark_chance_at(band: DataEnums.DistanceBand, stage: int = 0) -> float:
	return clampf(shark_chance.get(band, 0.0) + stage_shark_chance * maxi(stage, 0), 0.0, 1.0)


## How long a crossing rolled at `rolled_s` lasts at ramp `stage`: longer by the stage's seconds,
## never past the maximum (a route whose own roll is longer keeps it). The final crossing runs the
## top: the route's longest roll, `top_s`, with the stage's seconds, under the same maximum.
func length_at(rolled_s: float, stage: int = 0, final: bool = false, top_s: float = 0.0) -> float:
	var from: float = maxf(rolled_s, top_s) if final else rolled_s
	if stage <= 0:
		return from
	return minf(from + stage_length_s * stage, maxf(max_length_s, from))


## What an arrival takes off a beached raft that left an island of ramp `stage`.
func wear_at(stage: int) -> float:
	return lashing_wear + lashing_wear_per_stage * maxi(stage, 0)


## `integrity` after that wear, never below 0 (a raft at 0 is lost: nothing is beached). A raft that
## set out whole, at `lashing_hold_fraction` of its `maximum` or more (`launched`), is never lost to
## the wear alone (amarras-que-aguantan): the wear stops at `lashing_wear_floor`, or at what the sea
## left when that is less.
func worn(integrity: float, stage: int, launched: float = 0.0, maximum: float = 0.0, wear_factor: float = 1.0) -> float:
	var floor_at: float = 0.0
	if held_whole(launched, maximum):
		floor_at = minf(maxf(integrity, 0.0), lashing_wear_floor)
	return maxf(integrity - wear_at(stage) * wear_factor, floor_at)


## True when a raft that set out at `launched` of `maximum` keeps its lashings through the wear.
func held_whole(launched: float, maximum: float) -> bool:
	return lashing_wear_floor > 0.0 and lashing_hold_fraction > 0.0 and maximum > 0.0 and launched >= maximum * lashing_hold_fraction - 0.0001


## The flotsam piece at `index`, or &"" outside the table.
func flotsam_piece(index: int) -> StringName:
	return flotsam_items[index] if index >= 0 and index < flotsam_items.size() else &""
