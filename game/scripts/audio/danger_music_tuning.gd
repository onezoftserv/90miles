class_name DangerMusicTuning
extends Resource
## danger-music: the numbers of the music's danger state and its patrol layer, saved as
## res://resources/danger_music_tuning.tres. Sound only: nothing here is read by the simulation.
## A threat is named by its creature's behaviour and state, "<CreatureData.Behavior>.<state name>"
## (the brain's own names()), so a new creature or a new state needs no script.

const STANDARD_PATH: String = "res://resources/danger_music_tuning.tres"

@export_group("Stems")
## Sound bank loop ids. An id the bank does not list is asked for all the same and stays silent
## (AudioManager.set_music_level), so a missing stem never breaks a run.
@export var danger_id: StringName = &"music_danger"
@export var patrol_id: StringName = &"music_patrol"
## otra-conga: the others that take turns with each of them.
@export var danger_others: Array[StringName] = []
@export var patrol_others: Array[StringName] = []
## Loop levels (0 to 1, on top of each stem's bank level).
@export_range(0.0, 1.0, 0.01) var danger_level: float = 1.0
## el-ambiente: the boss stem, while a boss's bar shows for the viewer; it takes the danger stem's
## place (the danger and patrol stems are silent under it). Empty: no boss music.
@export var boss_id: StringName = &""
@export_range(0.0, 1.0, 0.01) var boss_level: float = 1.0

@export_group("What counts as a threat")
## A creature in one of these states is a threat while it is within `engage_tiles` of the viewer.
@export var near_states: Array[StringName] = []
## A creature in one of these states is a threat anywhere on the viewer's island (a raid wave out of
## its nest, a patrol boat on alert, soldiers ashore). Not read while the viewer rides a crossing.
@export var island_states: Array[StringName] = []
## Tiles within which a `near_states` creature starts the danger, and the wider reach within which
## it keeps a danger already playing (the distance hysteresis).
@export var engage_tiles: float = 7.0
@export var disengage_tiles: float = 11.0
## At sea a warned shark fin is a threat from its warning until this long after its strike time.
@export var shark_linger_s: float = 2.0
## con-otra-melodia: the states in which a creature at sea has bitten and waits to bite again. While anybody is in the water it
## is as much of a threat as in `near_states`.
@export var water_states: Array[StringName] = []

@export_group("People who look")
## otra-conga: what plays in place of the danger's tune while all there is to fear is people who look for somebody, and
## its level. Empty: the danger's tune then too.
@export var hunt_id: StringName = &""
@export_range(0.0, 1.0, 0.01) var hunt_level: float = 1.0
## The states of a threat in which it looks and has nobody.
@export var search_states: Array[StringName] = []
## And those in which it has somebody in sight. Nearer than `ease_beyond_tiles` that is the danger's tune, for it may be
## this player; farther off it is only the search to them.
@export var sight_states: Array[StringName] = []
## Seconds with nothing after anybody before the danger's tune gives way to the hunt. The other way it is at once.
@export var hunt_after_s: float = 10.0

@export_group("Hold times")
## Seconds a threat must last before the danger starts (a creature brushing a state for a frame).
@export var enter_after_s: float = 0.4
## Seconds the danger plays at least, whatever happens.
@export var min_danger_s: float = 8.0
## Seconds with no threat before the danger ends.
@export var calm_after_s: float = 10.0
## Seconds of calm at least before a new danger may start.
@export var min_calm_s: float = 3.0
## con-otra-melodia: on a crossing, the seconds with no threat before the danger ends, however short it was. A fin goes for
## good when it goes, and a chase on an island comes back.
@export var sea_calm_after_s: float = 3.0
## con-otra-melodia: and a danger that plays there goes on when the next fin is warned within this many seconds, for the tune
## would hardly be back.
@export var sea_next_fin_s: float = 8.0

@export_group("A danger that is far")
## que-la-musica-respire: a threat of the island's kind (`island_states`) farther than this from the viewer is far. After
## `ease_after_s` with nothing nearer the danger stem goes down to `ease_level` of its level, over `ease_over_s`; the
## first thing within reach brings it back at once.
@export var ease_beyond_tiles: float = 15.0
@export var ease_after_s: float = 75.0
@export var ease_over_s: float = 10.0
@export_range(0.0, 1.0, 0.01) var ease_level: float = 0.5

@export_group("Patrol layer")
## A boat in sight within `patrol_near_tiles` of the viewer plays the layer in full; it falls to
## nothing at `patrol_far_tiles`.
@export var patrol_near_tiles: float = 8.0
@export var patrol_far_tiles: float = 30.0
## The layer's level as a boat's horizon warning ends (it grows from 0 over the warning).
@export_range(0.0, 1.0, 0.01) var patrol_horizon_level: float = 0.5
## The layer's level while the squad's dinghy is out (rowing in, ashore, rowing out).
@export_range(0.0, 1.0, 0.01) var patrol_squad_level: float = 1.0
## con-otra-melodia: the layer's level while the cutter of a crossing looks for them, chases them and rams them. It grows
## up to it from 0 over the cutter's call.
@export_range(0.0, 1.0, 0.01) var patrol_cutter_level: float = 1.0
## The layer moves in this many equal steps, and changes step only when the raw level has moved
## more than `patrol_step_slack` of a step past the edge (so a boat at an edge does not flutter).
@export var patrol_steps: int = 4
@export_range(0.0, 0.49, 0.01) var patrol_step_slack: float = 0.25
## The layer's level is multiplied by this while the danger stem plays: 0 since la-banda, when both became
## whole pieces of music that cannot sound together.
@export_range(0.0, 1.0, 0.01) var patrol_level_in_danger: float = 0.0
## que-la-musica-respire: when the last boat is out of reach the layer stays at its lowest step if one will be heard
## again within this many seconds.
@export var patrol_hold_s: float = 12.0

# lo-mismo-con-menos: by behavior, the key of each of its states asked for so far.
static var _keys: Dictionary = {}


## otra-conga: the danger's tunes, in turn.
func danger_tunes() -> Array[StringName]:
	return ([danger_id] as Array[StringName]) + danger_others


## And the patrol's marches.
func patrol_tunes() -> Array[StringName]:
	return ([patrol_id] as Array[StringName]) + patrol_others


## que-la-musica-respire: the raw level from which the layer is heard, coming from nothing (DangerMusic.next_patrol_step).
func patrol_first_level() -> float:
	return (0.5 + patrol_step_slack) / float(maxi(patrol_steps, 1))


## And how near a boat in sight has that level.
func patrol_first_tiles() -> float:
	return lerpf(patrol_far_tiles, patrol_near_tiles, patrol_first_level())


## And how far into a horizon warning of `warning_s` seconds a boat has it: INF if it never does.
func patrol_first_s(warning_s: float) -> float:
	return warning_s * patrol_first_level() / patrol_horizon_level if patrol_horizon_level > patrol_first_level() else INF


## The key a creature's state is listed under. lo-mismo-con-menos: written out once and remembered, since the music and
## whoever is about to speak ask it of every creature in every frame.
static func state_key(behavior: CreatureData.Behavior, state_name: StringName) -> StringName:
	var known: Dictionary = _keys.get_or_add(behavior, {})
	if not known.has(state_name):
		known[state_name] = StringName("%s.%s" % [CreatureData.Behavior.find_key(behavior), state_name])
	return known[state_name]


## What is wrong with the numbers, one line each; empty when they are sound.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if danger_id == &"":
		found.append("danger_id is empty")
	if near_states.is_empty() and island_states.is_empty():
		found.append("no state is a threat")
	for key: StringName in near_states + water_states + island_states:
		var parts: PackedStringArray = String(key).split(".")
		if parts.size() != 2 or not CreatureData.Behavior.has(parts[0]) or parts[1].is_empty():
			found.append("%s is not <Behavior>.<STATE>" % key)
	if engage_tiles <= 0.0 or disengage_tiles < engage_tiles:
		found.append("disengage_tiles must be at least engage_tiles, both above 0")
	if enter_after_s < 0.0 or min_danger_s <= 0.0 or calm_after_s <= 0.0 or min_calm_s < 0.0 or sea_calm_after_s <= 0.0 or sea_next_fin_s < 0.0:
		found.append("the hold times must be positive")
	if patrol_far_tiles <= patrol_near_tiles:
		found.append("patrol_far_tiles must be beyond patrol_near_tiles")
	if patrol_steps < 1:
		found.append("patrol_steps must be at least 1")
	if patrol_hold_s < 0.0 or ease_after_s < 0.0 or ease_over_s <= 0.0:
		found.append("patrol_hold_s, ease_after_s and ease_over_s must run forward")
	if ease_beyond_tiles < disengage_tiles:
		found.append("ease_beyond_tiles must be at least disengage_tiles")
	if ease_level <= 0.0:
		found.append("ease_level must be above 0: a danger is always heard")
	var scores: Array[StringName] = danger_tunes() + patrol_tunes() + ([hunt_id, boss_id] as Array[StringName]).filter(func(id: StringName) -> bool: return not id.is_empty())
	for id: StringName in scores:
		if id.is_empty() or scores.count(id) > 1:
			found.append("each score plays for one thing, and has a name: '%s'" % id)
	for key: StringName in search_states + sight_states:
		if not island_states.has(key):
			found.append("%s is no threat of the island's kind" % key)
	if hunt_level <= 0.0 or hunt_after_s < 0.0:
		found.append("hunt_level must be above 0 and hunt_after_s not below it")
	return found
