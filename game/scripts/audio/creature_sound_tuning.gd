class_name CreatureSoundTuning
extends Resource
## la-bulla: the numbers and ids of the world's placed cues (CreatureSounds), saved as
## res://resources/creature_sounds.tres. What each creature says is on its own CreatureData
## ("Sounds" group); this file holds what is not a creature's: the swing, the death puff, the boss
## bar, the sightings, the turtle's care, the raft stove and the noises with a sound (la-botija). Sound
## only: the simulation never reads it.

const STANDARD_PATH: String = "res://resources/creature_sounds.tres"

@export_group("Hearing")
## Within this many tiles of the listener a cue plays at its bank level.
@export var near_tiles: float = 6.0
## At this many tiles it has faded to `far_db`; beyond it nothing plays.
@export var hear_tiles: float = 22.0
@export var far_db: float = -16.0
## A cue this many tiles to one side is heard fully from that side (at `pan_max`).
@export var pan_tiles: float = 18.0
@export_range(0.0, 1.0, 0.01) var pan_max: float = 0.8

@export_group("Combat")
## A creature struck whose data names no hurt sound plays this.
@export var default_hurt_id: StringName = &"hit_flesh"
## Every swing (SwingArc), landed or not.
@export var swing_id: StringName = &"swing"
## Every death puff (DeathPuff).
@export var death_puff_id: StringName = &"creature_death"
## A creature that vanished this close to a puff, this many seconds before or after it, is the one
## that died there: its data's death sound plays too.
@export var death_match_px: float = 24.0
@export var death_match_s: float = 1.0

## el-ambiente: every build puff (BuildPuff), a build finished.
@export var build_done_id: StringName = &"build_done"

@export_group("Boss")
## When a boss's bar first shows for this peer, and when it turns enraged.
@export var boss_sting_id: StringName = &"boss_sting"
@export var boss_rage_id: StringName = &"boss_rage"

@export_group("Sightings and care")
## Route id -> the cue its carrier makes as it shows off the beach (RouteSighting.shown()).
@export var sighting_sound_ids: Dictionary[StringName, StringName] = {}
## A tended carrier cut free of its net, and fed one item.
@export var carrier_freed_id: StringName = &"net_cut"
@export var carrier_fed_id: StringName = &"munch"

@export_group("Noises")
## la-botija: a noise source on the host's bus -> the one-shot every peer near it hears (the session
## tells each peer of a noise this map names, CoopSession.noise_heard; any other noise is told to
## nobody).
@export var noise_sound_ids: Dictionary[StringName, StringName] = {}

@export_group("Raft")
## A raft stove lit (RaftStove.lit turning true).
@export var stove_lit_id: StringName = &"fire_light"
## Seconds between two looks for raft stoves.
@export var stove_scan_s: float = 0.5


static func standard() -> CreatureSoundTuning:
	return load(STANDARD_PATH) as CreatureSoundTuning


## How a cue at `at` is heard by a listener at `ear` (global pixels): x the dB offset, y the side
## (-1 left to 1 right). Null beyond `hear_tiles`.
func placement(at: Vector2, ear: Vector2) -> Variant:
	var tiles: float = at.distance_to(ear) / CreatureSounds.TILE_PX
	if tiles > hear_tiles:
		return null
	var fade: float = clampf(inverse_lerp(near_tiles, hear_tiles, tiles), 0.0, 1.0) if hear_tiles > near_tiles else 0.0
	var side: float = clampf((at.x - ear.x) / CreatureSounds.TILE_PX / maxf(pan_tiles, 0.01), -1.0, 1.0) * pan_max
	return Vector2(far_db * fade, side)
