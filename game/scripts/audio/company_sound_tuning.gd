class_name CompanySoundTuning
extends Resource
## los-pasos-ajenos, entre-socios, al-lado: the ids and numbers of everybody else's steps, of whoever sleeps, of what
## friends do together, a game of ball among it, and of what befalls the one beside you (CompanySounds), saved as
## res://resources/company_sounds.tres. Sound only: the simulation never reads it.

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
## con-el-oido-puesto: tiles a teammate swims between two strokes, the same as this peer's own (PatrolCueTuning), and how
## much softer a stroke is than `friend_db`: about as loud as their steps, which are never heard so often.
@export var swim_stride_tiles: float = 1.2
@export_range(-24.0, 0.0, 0.5) var swim_db: float = -5.0
## Only the steps of the nearest few are heard.
@export var most_walkers: int = 4
## Farther than this in one frame nobody walked: they were put there.
@export var jump_tiles: float = 1.5

@export_group("Sleep")
@export var snore_id: StringName = &"snore"
## Seconds after somebody lies down before the first snore, and between two. quien-toca-se-oye: and after one of the party
## dies or leaves, whoever sleeps: longer than the bells of a death.
@export var snore_after_s: float = 4.0
@export var snore_gap_s: Vector2 = Vector2(5.0, 8.0)
## quien-toca-se-oye: whoever lies with one eye open, waiting for a friend, does not hear themselves snore. This long after
## the last friend lies down they do, just after the dark has closed (RestTuning.close_eyes_s).
@export var eyes_shut_snore_s: float = 1.0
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
@export var throw_id: StringName = &"throw_out"
@export var caught_id: StringName = &"toss_caught"
@export var missed_id: StringName = &"toss_missed"
@export var missed_after_s: float = 0.35
## Rock, paper, scissors: the dare, the count of each round, the two hands, who lost, and a last draw.
@export var dare_id: StringName = &"hand_dare"
@export var count_id: StringName = &"hand_count"
@export var shown_id: StringName = &"hand_shown"
@export var lost_id: StringName = &"hand_lost"
@export var draw_id: StringName = &"hand_draw"
## Somebody who joins a run already going: hidden aboard all along, or at the door.
@export var stowaway_id: StringName = &"stowaway"
@export var newcomer_id: StringName = &"tun_tun"

## recien-llegao: what a dead friend's crab carried and puts down: seen lying no farther off than this, and no later.
@export var laid_id: StringName = &"put_down"
@export_range(-24.0, 0.0) var laid_db: float = -3.0
@export var laid_tiles: float = 2.0
@export var laid_within_s: float = 0.5

@export_group("A game of ball")
## a-la-pelota: a ball that is batted: far, for a hit; grazed, off to one side; and out of the cay, by itself. The pitch
## and the one that is let by are a throw and its catch.
@export var hit_id: StringName = &"bat_crack"
@export var foul_id: StringName = &"bat_foul"
@export var homer_id: StringName = &"bat_homer"
## Somebody catches what was batted, in place of a throw's catch; and the third strike.
@export var ball_out_id: StringName = &"ball_out"
@export var struck_out_id: StringName = &"strike_call"
## A ball that comes down with nobody under it, whichever of the three it is, and one that was missed. Not the
## coconut that falls off a palm, which is a warning and written as one.
@export var ball_falls_id: StringName = &"ball_down"
@export_range(-24.0, 0.0) var ball_falls_db: float = -6.0
## It is that ball when it lies no farther than this from where it was to come down (it may be laid beside a post), and
## it is waited for this long after it was due, in seconds: a guest is told of it a little late.
@export var ball_tiles: float = 2.5
@export var ball_late_s: float = 1.0

@export_group("A friend beside you")
## A blow a friend takes: the same margin as this player's own (HurtCues), and a sound that is not theirs. About 6 dB
## under one's own; a big one (HurtCueTuning.big_hit) is louder and lower.
@export var hurt_id: StringName = &"mate_hurt"
@export_range(-24.0, 12.0) var hurt_db: float = -2.0
@export_range(-24.0, 12.0) var hurt_big_db: float = 1.0
@export var hurt_big_pitch: float = 0.84
## A blow that takes the listener too, this close in seconds, is heard once: as their own.
@export var one_blow_s: float = 0.15
## A friend's is told this long after it is read, a little longer than two players' states can come to a guest apart
## (player.tscn, StateSync), for the listener's own may be the later of the two.
@export var blow_wait_s: float = 0.07
## The uses (ItemUseData.UseAction) that are a meal, a drink or a cure: heard as HandSoundTuning.use_ids has them.
@export var meal_actions: Array[int] = [0, 1, 2, 21]
## A friend who is better at once, and a thing gone from a bag, are one meal when no further apart than this, in
## seconds: the two may come over the network one after the other.
@export var meal_within_s: float = 0.3
## Seconds after a player is first seen before what befalls them is news.
@export var settle_s: float = 2.0

static var _standard: CompanySoundTuning = null


static func standard() -> CompanySoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as CompanySoundTuning
	return _standard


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
	if swim_stride_tiles < stride_tiles:
		found.append("a friend's strokes must not come more often than their steps")
	if most_walkers < 1:
		found.append("at least one walker is heard")
	if snore_after_s < 0.0 or snore_gap_s.x <= 0.0 or snore_gap_s.y < snore_gap_s.x:
		found.append("the pause between snores must be above 0 and rise")
	if eyes_shut_snore_s < RestTuning.standard().close_eyes_s:
		found.append("nobody snores before the dark has closed")
	if missed_after_s < 0.0:
		found.append("nothing lands before it is thrown")
	if laid_id.is_empty() or laid_tiles <= 0.0 or laid_within_s <= 0.0:
		found.append("what a crab puts down needs a sound, a reach and a time")
	if ball_tiles <= 0.0 or ball_late_s <= 0.0:
		found.append("a ball that comes down needs a reach and a time")
	if one_blow_s < 0.0 or blow_wait_s < 0.0 or meal_within_s <= 0.0 or settle_s < 0.0 or hurt_big_pitch <= 0.0:
		found.append("a friend's blow and meal need times and a pitch above 0")
	var hands: HandSoundTuning = HandSoundTuning.standard()
	for action: int in meal_actions:
		if not hands.use_ids.has(action):
			found.append("the use %d has no sound among the hands'" % action)
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [hurt_id, hit_id, foul_id, homer_id, ball_out_id, struck_out_id, ball_falls_id]:
		if bank.entry(id) == null:
			found.append("%s is not in the sound bank" % id)
	return found
