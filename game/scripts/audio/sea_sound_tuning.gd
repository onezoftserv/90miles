class_name SeaSoundTuning
extends Resource
## la-balsa-suena, lo-que-trae-la-mar: the ids and numbers of what a crossing is heard doing (SeaSounds) and of
## what the sea brings to it (SeaSigns), saved as res://resources/sea_sounds.tres. What a vessel sounds like by
## itself is on its own RouteData ("Sounds" group), and whoever comes by on their EncounterTuning. Sound only:
## the simulation never reads it.

const STANDARD_PATH: String = "res://resources/sea_sounds.tres"

@export_group("Leaving")
## A crossing first seen this young was just launched, and is heard leaving; an older one was joined.
@export var fresh_s: float = 1.5

@export_group("The hull")
## A hit by what struck it: anything else, floating sticks, a rock, and the big ones (a squall, a waterspout).
## A route's own `hit_sound_id` takes the place of the first three (the car's tin, the turtle's shell).
@export var hit_id: StringName = &"raft_hit"
@export var hit_sticks_id: StringName = &"hit_palos"
@export var hit_rock_id: StringName = &"hit_rock"
@export var hit_big_id: StringName = &"hit_big"
## What struck is the beat of the plan nearest in time, within this many seconds. cuando-toca-el-agua: and jaws that are
## drawn shut within as many of a death by them are the same bite.
@export var struck_within_s: float = 0.6
## A fall in integrity beyond what its open leaks explain, and over this, is a hit.
@export var hit_over: float = 0.6
## It comes apart, or dives when it is alive (La Vieja), it floats again, and a plank lashed on mends it.
@export var break_id: StringName = &"raft_break"
@export var dive_id: StringName = &"big_splash"
@export var refloat_id: StringName = &"raft_refloat"
@export var mend_id: StringName = &"lash_plank"

## con-el-oido-puesto: the vessel is nearly gone: once as what is left of it falls to this share, where its bar turns red
## (CrossingHud.ALERT_SHARE), and again only after it was mended to over the other. So long after the blow, whose own
## sound goes first.
@export var weak_id: StringName = &"hull_weary"
@export_range(0.0, 1.0, 0.01) var weak_share: float = 0.25
@export_range(0.0, 1.0, 0.01) var weak_rearm_share: float = 0.35
@export var weak_after_s: float = 0.6

@export_group("Leaks")
## A hole opens, runs until it is plugged (a loop, louder with each one open), and is plugged.
@export var leak_open_id: StringName = &"leak_spurt"
@export var leak_run_id: StringName = &"leak_run"
@export var leak_plug_id: StringName = &"plug_pop"
## The loop's level with one leak, and what each more adds.
@export_range(0.0, 1.0, 0.01) var leak_level: float = 0.55
@export_range(0.0, 1.0, 0.01) var leak_more: float = 0.2

@export_group("Riders")
## Somebody goes into the water, climbs back, is tied down and let loose.
@export var fall_id: StringName = &"fall_in"
## cuando-toca-el-agua: a fall is heard as the rider is seen to reach the water, or this long after they went when their
## drawing shows no fall.
@export_range(0.0, 2.0, 0.05) var splash_late_s: float = 0.6
@export var climb_id: StringName = &"climb_aboard"
@export var tie_id: StringName = &"rope_tie"
@export var untie_id: StringName = &"rope_slack"
## A teammate's fall, climb, ropes and strokes, against this player's own.
@export var mate_db: float = -4.0
## How far to its side a stroke is heard.
@export_range(0.0, 1.0, 0.01) var paddle_pan: float = 0.35

@export_group("Ropes and the tow")
## Hands on a rope of the raft take it in, a pull every so often, sooner with a second pair; it comes tight and is
## made fast; and tight ropes take part of a blow and go slack.
@export var rope_haul_id: StringName = &"rope_haul"
@export var haul_every_s: float = 1.3
@export var haul_together_s: float = 0.7
## la-mar-con-lo-suyo: a pull's pitch on a slack rope and on one nearly fast. With hands on two ropes at once the
## listener's own is the one heard as it is, or else the first, and any other is so much softer.
@export_range(0.5, 2.0, 0.01) var haul_slack_pitch: float = 0.92
@export_range(0.5, 2.0, 0.01) var haul_tight_pitch: float = 1.12
@export_range(-24.0, 0.0, 0.5) var haul_other_db: float = -3.0
@export var rope_tight_id: StringName = &"rope_tight"
@export var ropes_held_id: StringName = &"ropes_held"
## The rope of a raft in tow takes its weight: this long after leaving, and then after a gap within these.
@export var tow_id: StringName = &"tow_creak"
@export var tow_after_s: float = 3.0
@export var tow_gap_s: Vector2 = Vector2(7.0, 13.0)

@export_group("What to dodge")
## A waterspout on its way, and the water breaking on a rock the vessel is headed for: loops, from these levels
## when each is first called to full as it comes.
@export var spout_id: StringName = &"tromba"
@export_range(0.0, 1.0, 0.01) var spout_from: float = 0.12
@export var rock_ahead_id: StringName = &"rompe_cerca"
@export_range(0.0, 1.0, 0.01) var rock_from: float = 0.3
## la-mar-con-lo-suyo: the rock's first level in a squall, where the rain and the wind cover the other.
@export_range(0.0, 1.0, 0.01) var rock_from_squall: float = 0.65
## la-mar-con-lo-suyo: floating sticks the vessel is headed for, once for each lot, unless it is less than so many
## seconds before they hit.
@export var sticks_ahead_id: StringName = &"palos_cerca"
@export var sticks_least_s: float = 0.8
## A lane this many tiles off the vessel is heard fully from its side, at this pan.
@export var lane_tiles: float = 5.0
@export_range(0.0, 1.0, 0.01) var lane_pan: float = 0.7

@export_group("Fins and calls")
## A fin comes up (the tiger has her own sting), lunges as it is drawn to rush (cuando-toca-el-agua; this long before the
## pass lands where this peer draws no shark), or is shooed off.
@export var fin_id: StringName = &"fin_rise"
@export var boss_fin_id: StringName = &"boss_sting"
@export var lunge_id: StringName = &"shark_lunge"
@export var lunge_lead_s: float = 0.2
@export var shooed_id: StringName = &"shark_off"
## cuando-toca-el-agua: its jaws shut on somebody in the water, as they are drawn to (CrossingSharks.bit). A bite on the
## hull is the hull's own hit.
@export var bite_id: StringName = &"jaws_snap"
## The lookout at the bow whistles for whatever they saw before anybody: the castaway's whistle, higher.
@export var watch_id: StringName = &"silbido"
@export_range(0.5, 2.0, 0.01) var watch_pitch: float = 1.25
## A mat of sargassum takes hold, and the current starts to take the vessel past its line.
@export var mat_id: StringName = &"sargassum_grab"
@export var current_id: StringName = &"current_pull"
## a-su-tiempo: the last tuft of the mat lets go of the hull, and the water closes over a vessel that came apart, as
## each is drawn (CrossingWeed, CrossingWreck).
@export var mat_gone_id: StringName = &"weed_off"
@export var wreck_under_id: StringName = &"wreck_under"
## Whoever comes by and is not met is heard going, this much softer.
@export var away_db: float = -6.0
## recien-llegao: whoever speaks out there talks with their instrument, this much under a person ashore: at sea the
## calls come first.
@export var voice_db: float = -2.0

@export_group("The stern line")
## The line goes out, a fish runs with it (a loop), and it creaks as it loads: from this tension, every
## `creak_slow_s` at none and `creak_fast_s` at full, `creak_soft_db` softer at none. A fish gets away.
@export var line_throw_id: StringName = &"line_throw"
@export var line_run_id: StringName = &"line_run"
@export var line_creak_id: StringName = &"line_creak"
@export_range(0.0, 1.0, 0.01) var creak_from: float = 0.15
@export var creak_slow_s: float = 1.1
@export var creak_fast_s: float = 0.28
@export var creak_soft_db: float = -8.0
@export var line_away_id: StringName = &"line_away"

@export_group("On the deck")
## What a rider held as they fell in, this long after they went: their own splash comes first (cuando-toca-el-agua: it
## is a third of a second later than it was). What is thrown over, or had no room in a bag, is heard as it is seen to land
## (AdriftPoint.FLY_S). And it sinks for good.
@export var plop_id: StringName = &"drop_plop"
@export var plop_after_s: float = 0.6
@export var sink_id: StringName = &"sink_glug"
## A bottle with a note is opened, the stove is put out, and a plate is eaten.
@export var cork_id: StringName = &"cork_pop"
@export var stove_out_id: StringName = &"stove_hiss"
@export var eat_id: StringName = &"munch"

@export_group("The last lights")
## Florida far off (a loop, from this level when its lights show to full at the shore), and the false lights for
## whoever believes them.
@export var shore_id: StringName = &"florida_lejos"
@export_range(0.0, 1.0, 0.01) var shore_from: float = 0.15
@export var false_shore_id: StringName = &"neon_buzz"
## con-el-oido-puesto: the moment the true ones come up, once a run.
@export var shore_seen_id: StringName = &"look_out"
@export_range(-24.0, 0.0, 0.5) var shore_seen_db: float = -3.0

static var _standard: SeaSoundTuning = null


static func standard() -> SeaSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as SeaSoundTuning
	return _standard


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if fresh_s <= 0.0 or struck_within_s <= 0.0 or hit_over <= 0.0:
		found.append("its times and its least hit must be above 0")
	if lane_tiles <= 0.0 or creak_fast_s <= 0.0 or creak_slow_s < creak_fast_s or lunge_lead_s < 0.0 or plop_after_s < 0.0:
		found.append("its lanes, creaks and leads must run forward")
	if splash_late_s <= 0.0 or plop_after_s < splash_late_s:
		found.append("a splash that is not seen needs a time above 0, and what was in the hand is heard no sooner")
	if haul_every_s <= 0.0 or haul_together_s <= 0.0 or haul_together_s > haul_every_s:
		found.append("two pull a rope no slower than one")
	if haul_slack_pitch <= 0.0 or haul_tight_pitch <= haul_slack_pitch:
		found.append("a rope must be heard higher as it comes tight")
	if rock_from_squall < rock_from:
		found.append("a rock must start no softer in a squall")
	if sticks_least_s <= 0.0:
		found.append("the sticks must be told before they hit")
	if tow_after_s < 0.0 or tow_gap_s.x <= 0.0 or tow_gap_s.y < tow_gap_s.x:
		found.append("the pause between two creaks of the tow must be above 0 and rise")
	if weak_rearm_share <= weak_share or weak_share <= 0.0 or weak_after_s < 0.0:
		found.append("a hull nearly gone must arm again above where it is told")
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [shore_seen_id, weak_id, fall_id, plop_id, bite_id, sticks_ahead_id, rope_haul_id]:
		if bank.entry(id) == null:
			found.append("%s is not in the sound bank" % id)
	if haul_tight_pitch > haul_slack_pitch and bank.entry(rope_haul_id) != null and not _climbs(bank.entry(rope_haul_id).pitch_spread):
		found.append("a pull must never be heard lower than the one before it")
	return found


# la-mar-con-lo-suyo: the bank moves each pull up or down by chance, as far as `spread`. Whether the least that a rope
# climbs from one pull to the next is more than that, at the top of it, where a step is the smallest share.
func _climbs(spread: float) -> bool:
	var ropes := RopesTuning.standard()
	var share: float = minf(haul_every_s / ropes.alone_s, haul_together_s / ropes.together_s)
	var before: float = haul_tight_pitch - (haul_tight_pitch - haul_slack_pitch) * share
	return haul_tight_pitch * (1.0 - spread) > before * (1.0 + spread)
