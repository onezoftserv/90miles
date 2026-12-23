class_name CompanySoundTuning
extends Resource
## los-pasos-ajenos, entre-socios: the ids and numbers of everybody else's steps, of whoever sleeps and of what
## friends do together (CompanySounds), saved as res://resources/company_sounds.tres. Sound only: the simulation
## never reads it.

const STANDARD_PATH: String = "res://resources/company_sounds.tres"

@export_group("Steps")
## A soldier's boot on any ground.
@export var boot_id: StringName = &"boot_step"
## A dead friend who walks as a crab.
@export var crab_id: StringName = &"crab_feet"
## How far off a step is heard at all, in tiles, and how much quieter it is there than beside the listener.
@export var boot_tiles: float = 13.0
@export var friend_tiles: float = 8.0
@export_range(-40.0, 0.0) var far_db: float = -18.0
## Fully to one side at `boot_tiles`.
@export_range(0.0, 1.0, 0.01) var pan_max: float = 0.8
## A friend's step beside the listener's own.
@export_range(-24.0, 0.0) var friend_db: float = -7.0
## Tiles walked between two steps: a person's, and the crab's few quick ones.
@export var stride_tiles: float = 0.9
@export var crab_stride_tiles: float = 0.7
## Only the steps of the nearest few are heard.
@export var most_walkers: int = 4
## Farther than this in one frame nobody walked: they were put there.
@export var jump_tiles: float = 1.5

@export_group("Sleep")
@export var snore_id: StringName = &"snore"
## Seconds after somebody lies down before the first snore, and between two.
@export var snore_after_s: float = 4.0
@export var snore_gap_s: Vector2 = Vector2(5.0, 8.0)
## The listener's own.
@export_range(-24.0, 0.0) var own_snore_db: float = -5.0
## Each sleeper's own voice: the pitch of the first look and what the next adds, over four of them.
@export var snore_pitch: float = 0.88
@export var snore_pitch_step: float = 0.09

@export_group("Among friends")
## What two others do is this much softer than what the listener is part of.
@export_range(-24.0, 0.0) var others_db: float = -6.0
## Something thrown to a friend: the throw, the catch when it has flown there, and the bonk on whoever was busy, as
## long after as what fell is drawn in the air (WorldItem.FLY_S).
@export var throw_id: StringName = &"swing"
@export var caught_id: StringName = &"toss_caught"
@export var missed_id: StringName = &"toss_missed"
@export var missed_after_s: float = 0.35
## Rock, paper, scissors: the dare, the count of each round, the two hands, and who goes for the water, or nobody.
@export var dare_id: StringName = &"hand_dare"
@export var count_id: StringName = &"hand_count"
@export var shown_id: StringName = &"hand_shown"
@export var lost_id: StringName = &"hand_lost"
@export var draw_id: StringName = &"hand_draw"
## Somebody who joins a run already going: hidden aboard all along, or at the door.
@export var stowaway_id: StringName = &"stowaway"
@export var newcomer_id: StringName = &"tun_tun"


static func standard() -> CompanySoundTuning:
	return load(STANDARD_PATH) as CompanySoundTuning


## What a step `tiles` away loses, in dB, of one heard as far as `reach`; null out of hearing.
func distance_db(tiles: float, reach: float) -> Variant:
	if tiles > reach:
		return null
	return far_db * clampf(tiles / maxf(reach, 0.01), 0.0, 1.0)


## The side a step `gap_px` to the right of the listener is heard from.
func side(gap_px: float, tile_px: float) -> float:
	return clampf(gap_px / (boot_tiles * tile_px), -1.0, 1.0) * pan_max


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if boot_tiles <= 0.0 or friend_tiles <= 0.0 or stride_tiles <= 0.0 or crab_stride_tiles <= 0.0 or jump_tiles <= 0.0:
		found.append("its distances must be above 0")
	if most_walkers < 1:
		found.append("at least one walker is heard")
	if snore_after_s < 0.0 or snore_gap_s.x <= 0.0 or snore_gap_s.y < snore_gap_s.x:
		found.append("the pause between snores must be above 0 and rise")
	if missed_after_s < 0.0:
		found.append("nothing lands before it is thrown")
	return found
