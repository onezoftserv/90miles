class_name PracticaTuning
extends Resource
## la-practica: game/resources/practica_tuning.tres. Every number and word of the skills that grow
## with use inside a run lives there; the script has no defaults (like CrossingTuning), so a missing
## file gives skills that never grow and change nothing.

const PATH: String = "res://resources/practica_tuning.tres"

## The practice events (`event_xp` keys). BUILDING: a bench or ground craft, a vessel built, a mend
## or fitting finished. FISHING: a net cast that brought something up, a fish landed on the stern
## line, la nasa's catch collected, a trap's catch harvested. MEDICINE: a medicine used, a teammate
## (or oneself, solo) stood up. NAVIGATION: a crossing finished alive.
const CRAFT: StringName = &"craft"
const VESSEL_BUILT: StringName = &"vessel_built"
const MEND: StringName = &"mend"
const CAST_CATCH: StringName = &"cast_catch"
const LINE_CATCH: StringName = &"line_catch"
const NASA_CATCH: StringName = &"nasa_catch"
const TRAP_CATCH: StringName = &"trap_catch"
const HEAL: StringName = &"heal"
const REVIVE: StringName = &"revive"
const CROSSING: StringName = &"crossing"
const EVENTS: Array[StringName] = [CRAFT, VESSEL_BUILT, MEND, CAST_CATCH, LINE_CATCH, NASA_CATCH, TRAP_CATCH, HEAL, REVIVE, CROSSING]
const SECONDS_PER_MINUTE: float = 60.0

## The skills that grow in this change, in the order the run menu's row lists them.
@export var skills: Array[DataEnums.Skill] = []
## Total XP at which each level is reached: entry 0 is level 1, entry 1 is level 2, and so on.
@export var level_xp: PackedInt32Array = PackedInt32Array()
## XP one practice event gives (EVENTS).
@export var event_xp: Dictionary[StringName, int] = {}
## XP a finished crossing adds for each whole minute of its length, on top of `crossing`.
@export var crossing_xp_per_min: int
## What one level gives, per skill, as a fraction: BUILDING works that much faster, FISHING casts
## that much faster and la nasa's odds are that much better, MEDICINE gives that much more health
## from a medicine, NAVIGATION divides the energy a fall into the water costs.
@export var effect_per_level: Dictionary[DataEnums.Skill, float] = {}
## The highest level of a background's own skill, and of any other.
@export var own_cap: int
@export var other_cap: int
## The level a background's own skill starts a run at.
@export var own_start_level: int
## Pick-ups that count as a trap emptied when they are taken with a harvest hold (the lobster out
## of its trap).
@export var trap_catches: Array[StringName] = []
## los-nombretes: which of them came out of the water (the snare's hutía and crab did not).
@export var water_catches: Array[StringName] = []
## Spanish then English: the skill's name in standard menu Spanish, and its short form on the run
## menu's row.
@export var skill_names: Dictionary[DataEnums.Skill, PackedStringArray] = {}
@export var short_names: Dictionary[DataEnums.Skill, PackedStringArray] = {}
## Spanish then English: the notice a player reads when a level is gained ("%s %d": the skill's
## name, the level), and the one for the last level they can reach, in ways (la-ultima-lectura; add at the end):
## what a run carries over stops short of that level, so many a run reads it again.
@export var level_line: PackedStringArray = PackedStringArray()
@export var top_line: PackedStringArray = PackedStringArray()
## lo-que-ya-sabes: what the levels give now, under the notice, Spanish then English ("%d%%" where the skill
## has a share to tell), and Navegación's from the level that holds the course against the Gulf Stream.
@export var gives_lines: Dictionary[DataEnums.Skill, PackedStringArray] = {}
@export var stream_line: PackedStringArray = PackedStringArray()
## How long the notice shows.
@export var line_s: float
## What joins the entries of the run menu's row, and one entry ("%s %d": short name, level).
@export var row_separator: String
@export var row_entry: String

static var _standard: PracticaTuning = null


## The game's tuning, loaded once.
static func standard() -> PracticaTuning:
	if _standard == null:
		_standard = load(PATH) as PracticaTuning
		if _standard == null:
			_standard = PracticaTuning.new()
	return _standard


## The highest level any skill can reach.
func max_level() -> int:
	return mini(maxi(own_cap, other_cap), level_xp.size())


## The level `xp` is worth, at most `cap`.
func level_for(xp: int, cap: int) -> int:
	var level: int = 0
	for needed: int in level_xp:
		if xp < needed:
			break
		level += 1
	return clampi(level, 0, mini(cap, level_xp.size()))


## The total XP level `level` starts at; 0 for level 0 or less.
func xp_for(level: int) -> int:
	if level <= 0 or level_xp.is_empty():
		return 0
	return level_xp[mini(level, level_xp.size()) - 1]


## XP of the practice event `event`; a crossing adds its minutes.
func xp_of(event: StringName, length_s: float = 0.0) -> int:
	var xp: int = maxi(event_xp.get(event, 0), 0)
	if event == CROSSING and length_s > 0.0:
		xp += int(length_s / SECONDS_PER_MINUTE) * maxi(crossing_xp_per_min, 0)
	return xp


## How many times as much (or as fast) `level` levels of `skill` give: 1 + the skill's share per level.
func factor(skill: DataEnums.Skill, level: int) -> float:
	return 1.0 + maxf(effect_per_level.get(skill, 0.0), 0.0) * float(maxi(level, 0))


func skill_name(skill: DataEnums.Skill, locale: String) -> String:
	return HudText.pick(skill_names.get(skill, PackedStringArray()), locale)


func short_name(skill: DataEnums.Skill, locale: String) -> String:
	return HudText.pick(short_names.get(skill, PackedStringArray()), locale)


## The notice for `skill` reaching `level`; `top` for the last level this player can reach, in its way number `way`.
func gained_line(skill: DataEnums.Skill, level: int, top: bool, locale: String, way: int = 0) -> String:
	var format: String = LineWays.way(top_line, way, locale) if top else HudText.pick(level_line, locale)
	if format.is_empty() or skill_name(skill, locale).is_empty():
		return ""
	return format % [skill_name(skill, locale), level]


## lo-que-ya-sabes: what `level` levels of `skill` give, in words: the whole share over a player with none.
## un-texto-a-la-vez: the course held against the Stream is given once, by the rise that reaches its level (from
## level `from`: a lesson lifts two at a time).
func gives_line(skill: DataEnums.Skill, level: int, locale: String, from: int = level - 1) -> String:
	var holds: int = DriftTuning.standard().navigator_skill_level
	if skill == DataEnums.Skill.NAVIGATION and level >= holds and from < holds:
		return HudText.pick(stream_line, locale)
	var line: String = HudText.pick(gives_lines.get(skill, PackedStringArray()), locale)
	return line % roundi((factor(skill, level) - 1.0) * 100.0) if line.contains("%d") else line


## What is wrong with the numbers and words; empty when they are sound.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if skills.is_empty():
		found.append("no skill grows")
	if own_cap < other_cap or other_cap <= 0 or own_cap > level_xp.size():
		found.append("the caps do not fit the levels")
	if own_start_level < 0 or own_start_level > own_cap:
		found.append("the starting level is outside the cap")
	var last: int = 0
	for needed: int in level_xp:
		if needed <= last:
			found.append("the XP of the levels must rise")
		last = needed
	for event: StringName in EVENTS:
		if event_xp.get(event, 0) <= 0:
			found.append("%s gives no XP" % event)
	for skill: DataEnums.Skill in skills:
		var share: float = effect_per_level.get(skill, 0.0)
		if share <= 0.0 or share > 0.1:
			found.append("skill %d: a level gives nothing or more than a tenth" % skill)
		for names: Dictionary[DataEnums.Skill, PackedStringArray] in [skill_names, short_names]:
			var pair: PackedStringArray = names.get(skill, PackedStringArray())
			if pair.size() < 2 or pair[0].is_empty() or pair[1].is_empty():
				found.append("skill %d: a name is missing" % skill)
		var gives: PackedStringArray = gives_lines.get(skill, PackedStringArray())
		if gives.size() < 2 or gives[0].is_empty() or gives[1].is_empty():
			found.append("skill %d: nothing says what a level gives" % skill)
	if stream_line.size() < 2:
		found.append("nothing says what a navigator's level gives")
	for ways: PackedStringArray in [level_line, top_line]:
		if ways.size() < 2 or ways.size() % 2 != 0 or Array(ways).any(func(text: String) -> bool: return text.count("%") != 2):
			found.append("a notice line is missing or takes no name and level")
	if line_s <= 0.0 or row_entry.count("%") != 2:
		found.append("the notice has no time or the row no entry")
	return found
