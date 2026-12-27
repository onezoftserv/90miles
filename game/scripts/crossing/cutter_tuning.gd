class_name CutterTuning
extends Resource
## el-guardacostas (crossing "The cutter closes the coast"): game/resources/cutter_tuning.tres.
## Every number and every line of the cutter's pass lives there. Lanes are tiles across the sea,
## measured from the vessel's line toward the cutter's side (positive) or away from it (negative).

const PATH: String = "res://resources/cutter_tuning.tres"
## la-avioneta (crossing "The American cutter"): the American cutter's own numbers and lines.
const AMERICAN_PATH: String = "res://resources/cutter_us_tuning.tres"

## la-avioneta: this is the American cutter: its beats carry CrossingBeat.CUTTER_AMERICAN and it shows
## its own hull.
@export var american: bool = false
## la-avioneta: the scene a whole party it takes plays (DialogueData), empty for `la_captura`.
@export var capture_dialogue_id: StringName = &""

## The acts (0-based, Journey.act) whose closing crossing meets the cutter.
@export var acts: PackedInt32Array = PackedInt32Array([0])
## la-lancha-de-las-seis (crossing "The radio brings the cutter"): run flags that radio the cutter (a
## passing boat's report, PatrolData.report_flag). The next crossing launched while one is set meets
## the cutter whatever act it closes, and that launch spends them all.
@export var radio_flags: Array[StringName] = []
## Where in the crossing the sweep would rather start, as a share of its length; the nearest time
## whose window fits is taken.
@export_range(0.0, 1.0) var at_share: float = 0.45
## The cutter shows (its light, the loudhailer) this many seconds before the sweep.
@export var lead_s: float = 8.0
## How long the beam sweeps.
@export var sweep_s: float = 10.0
## How long a spotted vessel is chased before the ram.
@export var chase_s: float = 5.0
## Seconds after the chase's end the window still keeps clear of beats (the outcome's line); at least
## every beat's own lead, so nothing new is drawn or called before the chase is over.
@export var after_s: float = 6.0
## The beam's half width in tiles.
@export var beam_half_tiles: float = 1.5
## The beam's centre swings between these lanes (toward the cutter's side, and the far end).
@export var beam_near_lane: float = 7.0
@export var beam_far_lane: float = -0.5
## Seconds of one back-and-forth of the beam; it starts at the near end.
@export var sweep_period_s: float = 5.0
## Seconds lit that spot the vessel.
@export var spot_s: float = 0.6
## How long each line shows, and how often the loudhailer's line changes during the sweep.
@export var line_s: float = 3.0

@export_group("Sounds")
## lo-que-trae-la-mar: its engine's loop and its siren as it spots the vessel. Sound only (RunSounds).
@export var motor_sound_id: StringName = &"patrol_motor"
@export var siren_sound_id: StringName = &"cutter_siren"

@export_group("Lines")
## Spanish then English. The riders talk Cuban; the loudhailer speaks formal Spanish.
## When the crossing that meets the cutter starts.
@export var warn_start: PackedStringArray = PackedStringArray()
## lo-que-dice-la-mar: the same to riders on boards of their own, who tie to nothing, and to swimmers;
## empty where the warning does not say how to hide.
@export var warn_start_board: PackedStringArray = PackedStringArray()
@export var warn_start_swim: PackedStringArray = PackedStringArray()
## When the cutter shows, from the west and from the east.
@export var called_west: PackedStringArray = PackedStringArray()
@export var called_east: PackedStringArray = PackedStringArray()
@export var called_board_west: PackedStringArray = PackedStringArray()
@export var called_board_east: PackedStringArray = PackedStringArray()
## a-su-hora: the warning and the shouts in fog, which its light does not get through: nobody hides from it.
@export var warn_fog: PackedStringArray = PackedStringArray()
@export var called_fog_west: PackedStringArray = PackedStringArray()
@export var called_fog_east: PackedStringArray = PackedStringArray()
## atencion-atencion: what the loudhailer says, and how a pass ends, has several ways: pairs, Spanish then
## English, flattened, the plain one first (add at the end: each player's game remembers which it has shown).
## The riders' own orders (above, and `spotted`) have one wording, read at a glance.
## The loudhailer during the sweep, in turn.
@export var loudhailer: PackedStringArray = PackedStringArray()
## Spotted (the chase starts), and the loudhailer in the chase.
@export var spotted: PackedStringArray = PackedStringArray()
@export var chase_hail: PackedStringArray = PackedStringArray()
## The sweep ended with nobody seen; the chase lost the vessel in the dark; the ram.
@export var passed: PackedStringArray = PackedStringArray()
@export var lost: PackedStringArray = PackedStringArray()
@export var caught: PackedStringArray = PackedStringArray()
## A squall kept the cutter in port.
@export var in_port: PackedStringArray = PackedStringArray()

static var _standard: CutterTuning = null
static var _american: CutterTuning = null


## The game's tuning, loaded once.
static func standard() -> CutterTuning:
	if _standard == null:
		_standard = load(PATH) as CutterTuning
		if _standard == null:
			_standard = CutterTuning.new()
	return _standard


## la-avioneta: the American cutter's tuning, loaded once.
static func of_americans() -> CutterTuning:
	if _american == null:
		_american = load(AMERICAN_PATH) as CutterTuning
		if _american == null:
			_american = CutterTuning.new()
			_american.american = true
	return _american


## la-avioneta: the tuning of the cutter `beat` brings.
static func of_beat(beat: CrossingBeat) -> CutterTuning:
	return of_americans() if beat != null and beat.is_american() else standard()


## la-lancha-de-las-seis: whether `record` holds a report that radios the cutter.
func radioed(record: RunRecord) -> bool:
	if record == null:
		return false
	for id: StringName in radio_flags:
		if record.has_flag(id):
			return true
	return false


## Host, la-lancha-de-las-seis: a crossing launched, so every report is spent.
func spend_radio(record: RunRecord) -> void:
	if record == null:
		return
	for id: StringName in radio_flags:
		record.clear_flag(id)


## Seconds the cutter's window spans: from its warning to after the chase.
func window_s() -> float:
	return lead_s + sweep_s + chase_s + after_s
