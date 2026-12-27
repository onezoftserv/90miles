class_name CreatureSoundTuning
extends Resource
## la-bulla: the numbers and ids of the world's placed cues (CreatureSounds), saved as
## res://resources/creature_sounds.tres. What each creature says is on its own CreatureData
## ("Sounds" group); this file holds what is not a creature's: the swing, the death puff, the boss
## bar, the sightings, the turtle's care, the raft stove and the noises with a sound (la-botija); and
## (el-griterio, read by WorldSounds) the swell, the boatman's motor, the rite, the smouldering scrub
## and a trade; and (el-repunte, read by WorldSounds) the tide. What a person says when they call out
## is on their own NpcData ("Sounds" group).
## Sound only: the simulation never reads it.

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
## Every swing (SwingArc), landed or not, and the styles (SwingArc.Style) that go through the air another way: a spear
## thrust, a bare fist, a thing thrown. Heard this long before the arm crosses, for a whoosh swells to its loudest.
@export var swing_id: StringName = &"swing"
@export var swing_ids: Dictionary[int, StringName] = {}
@export_range(0.0, 0.2, 0.005) var swing_lead_s: float = 0.05
## Every death puff (DeathPuff).
@export var death_puff_id: StringName = &"creature_death"
## los-rincones: what a player took down coming apart, and the same while one of these weathers blows: the
## hurricane took it.
@export var take_apart_id: StringName = &"take_apart"
@export var washed_off_id: StringName = &"washed_off"
@export var storm_ids: Array[StringName] = [&"huracan"]
## A creature that vanished this close to a puff, this many seconds before or after it, is the one
## that died there: its data's death sound plays too.
@export var death_match_px: float = 24.0
@export var death_match_s: float = 1.0

## el-ambiente: every build puff (BuildPuff), a build finished (quien-cae-suelta: not one that is `half`).
@export var build_done_id: StringName = &"build_done"

@export_group("Moves")
## a-su-tiempo: what an animal's drawing tells (CreatureLook): a bird that leaves the ground, comes down on it, or goes
## into the water after a fish; and a dead one that comes down on the ground or turns over in the
## water (FallenLook.fell). A big one's end has its own splash.
@export var take_off_id: StringName = &"wings_up"
@export var touch_down_id: StringName = &"wings_down"
@export var dive_splash_id: StringName = &"bird_splash"
@export var fall_id: StringName = &"body_fall"
@export var fall_in_water_id: StringName = &"drop_plop"
## cuando-toca-el-agua: a shark that hunts a swimmer (HunterSwim) as it is seen to rush; and how long after its strike its
## jaws (CreatureData.bite_sound_id) are heard when they were not seen to shut.
@export var lunge_id: StringName = &"shark_lunge"
@export_range(0.0, 1.0, 0.05) var bite_late_s: float = 0.25

@export_group("Boss")
## When a boss's bar first shows for this peer, and when it turns enraged.
@export var boss_sting_id: StringName = &"boss_sting"
@export var boss_rage_id: StringName = &"boss_rage"
## con-el-oido-puesto: seconds a boss's bar must have been away before it comes in with its sting again: whoever walks
## the edge of its ground has met it already.
@export var boss_again_s: float = 60.0

@export_group("Asleep")
## con-el-oido-puesto: a creature put to sleep whose data names a snore (CreatureData.asleep_sound_id): the first so many
## seconds after it nods off, and then one every so many, and how much softer than a player's.
@export var asleep_after_s: float = 1.0
@export var asleep_every_s: float = 9.0
@export_range(-24.0, 0.0, 0.5) var asleep_db: float = -2.0

@export_group("Sightings and care")
## Route id -> the cue its carrier makes as it shows off the beach (RouteSighting.shown()).
@export var sighting_sound_ids: Dictionary[StringName, StringName] = {}
## A tended carrier cut free of its net, and fed one item.
@export var carrier_freed_id: StringName = &"net_cut"
@export var carrier_fed_id: StringName = &"munch"
## las-manos-suenan: a step done on a boat or a car being repaired.
@export var repair_step_id: StringName = &"care_done"
## con-el-corazon-en-la-boca: one tied down against the hurricane (RouteData.storm_tie), and how long after the storm came
## in one that was not is heard to go (`washed_off_id`): longer than the bank keeps that sound from coming twice, for the
## camp goes with it, and shorter than the card that tells of the boat waits for it (MenuSoundTuning.card_wait_s). What is
## told of a carrier so soon after it was first seen was so before.
@export var carrier_tied_id: StringName = &"rope_tight"
@export_range(0.0, 2.0, 0.05) var carrier_lost_after_s: float = 0.15
@export var care_settle_s: float = 2.0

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

@export_group("Crossing")
## el-griterio: a swell called (CrossingSwell.coming turning to a beat), and landing on the vessel.
## Both are heard from the side the swell comes from, at `swell_pan`.
@export var swell_call_id: StringName = &"swell_call"
@export var swell_crash_id: StringName = &"swell_crash"
@export_range(0.0, 1.0, 0.01) var swell_pan: float = 0.6
## This peer's own player swept off the deck by the swell. cuando-toca-el-agua: heard as they are seen to reach the water,
## or this long after the wave when their drawing shows no fall.
@export var swell_swept_id: StringName = &"big_splash"
@export_range(0.0, 2.0, 0.05) var splash_late_s: float = 0.6
## el-palo-arde: the tarp sail set or furled, torn off its yard, and crackling every `mast_crackle_s` while
## it burns there; and a bolt of the squall falling in the sea.
@export var sail_cloth_id: StringName = &"sail_cloth"
@export var sail_rip_id: StringName = &"sail_rip"
@export var mast_fire_id: StringName = &"smoke_crackle"
@export var mast_crackle_s: float = 1.1
@export var bolt_splash_id: StringName = &"big_splash"
@export var bolt_splash_db: float = -4.0
## lo-que-trae-la-mar: and the sea hisses where it went in.
@export var bolt_hiss_id: StringName = &"stove_hiss"

@export_group("People")
## con-el-oido-puesto: whoever calls out while the shell's fade is over the picture is heard once it is gone, or this
## long after: as long as the window with their words waits (CallWindows.COVER_WAIT_S).
@export var call_cover_wait_s: float = 3.0
## el-griterio: a boatman's motor fixed (BoatmanKeeper.fixed_of turning true): it catches.
@export var motor_catch_id: StringName = &"motor_catch"
## lo-callado: he leaves the island (BoatmanKeeper.left), from where he was last seen: on the motor somebody mended,
## or rowing: so many pulls, a pull every so many seconds, each softer than the last by so many dB.
## He goes as the dusk begins, and the bell that warns of the night (AlarmSounds) is at that very moment: he is heard
## so many seconds later, once it has rung out.
@export var away_after_s: float = 1.6
@export var motor_away_id: StringName = &"motor_away"
@export var row_away_id: StringName = &"oar_pull"
@export var row_away_pulls: int = 4
@export var row_away_every_s: float = 1.2
@export_range(-24.0, 0.0, 0.5) var row_away_step_db: float = -3.5
## A rite held at a rite point (a flower cast or a cross planted).
@export var rite_id: StringName = &"rite_bell"
## The midday smouldering scrub as it starts, and again, louder by `smoke_flare_db`, as it flares.
@export var smoke_id: StringName = &"smoke_crackle"
@export var smoke_flare_db: float = 3.0
## This peer's own trade taken (a deal or a gift), and refused. Its panel, so not placed.
@export var trade_done_id: StringName = &"trade_done"
@export var trade_refused_id: StringName = &"refuse"

## la-candela-y-el-ciclon: a generator's cough as it stops, runs dry or is cut, against its cough as it catches.
@export var cough_stop_pitch: float = 0.72

@export_group("Tide")
## el-repunte: the island's tide turning on this peer (TideKeeper.low): coming in, and going out.
## Placed at the tidal ground nearest the listener (the band, the cave's chamber, the mangrove's rim,
## the tide pools), so an island with none, or a listener far inland, hears nothing. cuando-toca-el-agua:
## what comes in is heard as the water is seen to start (TideCreep.TURN_S before the turn), and what was
## told answers for the turn until this long after the water was last on its way.
@export var tide_flood_id: StringName = &"tide_flood"
@export var tide_ebb_id: StringName = &"tide_ebb"
@export_range(0.1, 10.0, 0.1) var tide_told_s: float = 2.0
## While the water comes, seconds between two questions of how it goes: the answer names every cell.
@export_range(0.0, 1.0, 0.05) var tide_ask_s: float = 0.25
## The sea rising over the land: the king tide coming in (placed at its nearest flooded cell; going
## out it ebbs), each step of the last tide on the final bar and each rise of the hurricane's surge
## (not placed: the sea is all round; the surge ebbs when it is gone). The last tide's last step is
## `tide_last_db` louder.
@export var tide_surge_id: StringName = &"tide_surge"
@export var tide_last_db: float = 3.0
## This peer's own player standing in the cave's chamber as the tide floods it.
@export var tide_caught_id: StringName = &"big_splash"

@export_group("Boats and lines")
## lo-que-no-suena: the smugglers' go-fast boat coming ashore or putting out again
## (SmugglersKeeper.is_ashore turning), from where their crew stands.
@export var gofast_id: StringName = &"gofast_motor"
## The stern line of the crossing this peer's player rides (Crossing.troll): a fish taking it, the
## line parting, and a fish landed.
@export var line_bite_id: StringName = &"line_bite"
@export var line_snap_id: StringName = &"line_snap"
@export var line_landed_id: StringName = &"hit_fish"

static var _standard: CreatureSoundTuning = null


static func standard() -> CreatureSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as CreatureSoundTuning
	return _standard


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if call_cover_wait_s < 0.0:
		found.append("a voice under the fade cannot wait less than nothing")
	if boss_again_s <= 0.0 or asleep_after_s < 0.0 or asleep_every_s <= 0.0:
		found.append("a boss's sting and a sleeper's snores need times above 0")
	if tide_ask_s >= tide_told_s:
		found.append("the tide is asked for less often than what was told of it lasts")
	if splash_late_s <= 0.0 or bite_late_s <= 0.0 or tide_told_s <= 0.0:
		found.append("what waits to be seen needs a time above 0 to be heard without")
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [boss_sting_id, boss_rage_id, carrier_freed_id, carrier_fed_id, repair_step_id, carrier_tied_id, washed_off_id,
			lunge_id, swell_swept_id, tide_flood_id, tide_ebb_id, tide_surge_id, tide_caught_id]:
		if bank.entry(id) == null:
			found.append("%s is not in the sound bank" % id)
	return found


## How a cue at `at` is heard by a listener at `ear` (global pixels): x the dB offset, y the side
## (-1 left to 1 right). Null beyond `hear_tiles`.
func placement(at: Vector2, ear: Vector2) -> Variant:
	var tiles: float = at.distance_to(ear) / CreatureSounds.TILE_PX
	if tiles > hear_tiles:
		return null
	var fade: float = clampf(inverse_lerp(near_tiles, hear_tiles, tiles), 0.0, 1.0) if hear_tiles > near_tiles else 0.0
	return Vector2(far_db * fade, side(at, ear))


## The side `at` lies on for a listener at `ear`, at any distance (-1 left to 1 right).
func side(at: Vector2, ear: Vector2) -> float:
	return clampf((at.x - ear.x) / CreatureSounds.TILE_PX / maxf(pan_tiles, 0.01), -1.0, 1.0) * pan_max
