class_name AlarmSoundTuning
extends Resource
## los-avisos: the ids and numbers of what a player should not have to look at a bar to know (AlarmSounds): the
## body in trouble or better, a friend down, night near, and what goes right. Saved as
## res://resources/alarm_sounds.tres. Sound only: the simulation never reads it.

const STANDARD_PATH: String = "res://resources/alarm_sounds.tres"

@export_group("Down and up")
## This peer's own player falls; a teammate falls (heard wherever they are); a player dies; one gets up.
@export var self_down_id: StringName = &"self_down"
@export var mate_down_id: StringName = &"mate_down"
@export var died_id: StringName = &"died"
@export var up_id: StringName = &"back_up"
## The seconds a player with nobody to help them has left to save themselves: a loop. recien-llegao: with the whole
## party on the ground there are many of them, so it is `last_stand_far` as loud until the last `last_stand_loud_s`.
@export var last_stand_id: StringName = &"last_stand"
@export_range(0.0, 1.0) var last_stand_far: float = 0.4
@export var last_stand_loud_s: float = 15.0
## A teammate's, against this player's own.
@export var mate_db: float = -3.0
## al-lado: a friend's signal is lost, silent first or gone at once, and is back; for a guest, the host's too.
@export var signal_gone_id: StringName = &"signal_gone"
@export var signal_back_id: StringName = &"signal_back"
## con-el-oido-puesto: a guest's own line must have been good this long before it is back.
@export var signal_good_s: float = 0.8

@export_group("The meters")
## Falling to `low_at` plays it once, and it can play again once the meter has been over `rearm_above`.
## un-no-tambien-se-oye: thirst waits its turn like the rest, at steps of its own: where the Sed bar starts to pulse
## (MeterBar.CRITICAL_LOW), and a cup over it.
@export var thirst_id: StringName = &"thirst_low"
@export var thirst_low_at: float = 25.0
@export var thirst_rearm_above: float = 30.0
@export var hunger_id: StringName = &"hunger_low"
@export var health_id: StringName = &"health_low"
@export var tired_id: StringName = &"tired_low"
@export var low_at: float = 25.0
@export var rearm_above: float = 35.0
@export var sunstroke_id: StringName = &"sun_dizzy"
## Out of breath, swimming off an island; un-no-tambien-se-oye: and in the water of a crossing with `drown_lead_s` of
## strength left (CrossingText: the row says so then too), once each time they are in it, before what waits its turn.
@export var winded_id: StringName = &"out_of_breath"
## un-no-tambien-se-oye: whoever falls in or climbs out is heard to do it first: no word of their strength before this.
@export var splash_s: float = 0.8
## Two warnings are never closer than this, in seconds: a bad moment is not a drum roll.
@export var gap_s: float = 1.4

@export_group("Wounds")
## DataEnums.Status -> what its start sounds like (one not listed has a sound of its own already).
@export var status_ids: Dictionary[int, StringName] = {}
## The wounds whose end is heard.
@export var cured: Array[int] = []
@export var better_id: StringName = &"all_better"

@export_group("The run")
@export var robbed_id: StringName = &"robbed"
## la-guardia-y-los-bichos: the thieves (creature ids) that have a sound of their own for it.
@export var robbers: Dictionary[StringName, StringName] = {}
@export var night_near_id: StringName = &"night_near"
## lo-callado: food in this player's own bag has turned (Spoilage.State): pasado, and lower, a fatter fly, podrido.
@export var turned_id: StringName = &"fly_visit"
@export var rotten_pitch: float = 0.78
## Seconds from one such visit to the next: a bag of fish turns all at once.
@export var turned_gap_s: float = 60.0
@export var taken_away_id: StringName = &"take_away"

@export_group("What goes right")
@export var skill_id: StringName = &"skill_up"
## que-la-musica-respire: a level that a landing gave is told this long after the name of the act it opened came up.
@export var skill_after_act_s: float = 3.0
@export var recipe_id: StringName = &"recipe_new"
## lo-callado: the party knows what a plant is now: something learnt, like a recipe.
@export var plant_id: StringName = &"recipe_new"
@export var animal_id: StringName = &"album_new"
## con-el-oido-puesto: this long after the player's own word on it, which is heard first (AlbumKeeper.first_seen).
@export var animal_after_s: float = 1.5
@export var way_id: StringName = &"way_found"
@export var page_id: StringName = &"fresh_page"
## con-el-oido-puesto: the note on an animal being watched (ApuntesKeeper) gets on: the first stroke of the pencil so many
## seconds in, then one every so many, and none in its last seconds, where the page comes.
@export var note_id: StringName = &"pencil_line"
@export_range(-24.0, 0.0, 0.5) var note_db: float = -8.0
@export var note_after_s: float = 1.5
@export var note_every_s: float = 3.0
@export var note_end_s: float = 1.0
@export var favour_id: StringName = &"favour_done"
@export var joined_id: StringName = &"party_join"
@export var lost_id: StringName = &"party_gone"
@export var feat_id: StringName = &"feat_done"
## The feats that are a boss beaten, and what those sound like.
@export var boss_feats: Array[StringName] = []
@export var boss_id: StringName = &"boss_won"
## recien-llegao: the run has done all that a closed keepsake asks for: soft, `record_after_s` after the deed or after what
## kept it waiting, whose own sounds go first; nothing when a feat, a boss or a favour was celebrated for it, nor from
## `mourn_s` after a death on. Looked for every `record_every_s`.
@export var record_id: StringName = &"feat_done"
@export_range(-24.0, 0.0, 0.5) var record_db: float = -5.0
@export var record_after_s: float = 2.0
@export var record_every_s: float = 0.5
@export var mourn_s: float = 10.0
## Seconds of a run before news counts as news: a run gone on with, or joined, tells what it already had.
@export var settle_s: float = 2.0

static var _standard: AlarmSoundTuning = null


static func standard() -> AlarmSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as AlarmSoundTuning
	return _standard


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if rearm_above <= low_at or thirst_rearm_above <= thirst_low_at:
		found.append("a warning must arm again above where it plays")
	if turned_id.is_empty() or plant_id.is_empty():
		found.append("food that turns and a plant that is named need a sound")
	if rotten_pitch <= 0.0 or turned_gap_s < 0.0:
		found.append("a fly's pitch must be above 0, and its gap not below")
	if last_stand_far <= 0.0 or last_stand_loud_s <= 0.0:
		found.append("the seconds of a whole party on the ground must be heard, and louder at the end")
	if record_id.is_empty() or record_after_s <= record_every_s or record_every_s <= 0.0:
		found.append("a keepsake's record needs a sound, looked for sooner than it is told")
	if mourn_s < 0.0:
		found.append("nobody cheers just after a death")
	if skill_after_act_s < 0.0 or skill_after_act_s >= JourneyRow.ACT_SHOW_S:
		found.append("a level is told while the name of the act is still up")
	if gap_s < 0.0 or settle_s < 0.0 or splash_s < 0.0 or splash_s >= CrossingText.standard().drown_lead_s:
		found.append("its times must not be below 0")
	for key: StringName in boss_feats:
		if not FeatLines.standard().has_feat(key):
			found.append("%s is no feat" % key)
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	if signal_good_s <= 0.0 or animal_after_s < 0.0 or note_after_s <= 0.0 or note_every_s <= 0.0 or note_end_s < 0.0:
		found.append("a line that holds, a new animal and a note need times that run forward")
	for id: StringName in [signal_gone_id, signal_back_id, animal_id, note_id, thirst_id, winded_id]:
		if bank.entry(id) == null:
			found.append("%s is not in the sound bank" % id)
	return found
