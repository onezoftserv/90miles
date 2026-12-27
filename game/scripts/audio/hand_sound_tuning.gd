class_name HandSoundTuning
extends Resource
## las-manos-suenan: the ids and numbers of what players' hands are heard doing (HandSounds), saved as
## res://resources/hand_sounds.tres. Sound only: the simulation never reads it.

const STANDARD_PATH: String = "res://resources/hand_sounds.tres"

@export_group("Holds")
@export var holds: Array[HoldSound] = []
## A hold that goes this near its end was done, not let go. A teammate's comes over the network, so it is given more.
@export var done_within_s: float = 0.2
@export var mate_done_within_s: float = 0.45

@export_group("Uses")
## What this peer's own player is heard doing with an item, by its action (ItemUseData.UseAction).
@export var use_ids: Dictionary[int, StringName] = {}

@export_group("Fishing from the shore")
## The holds that fish, what a fish on the sand sounds like, and a try that brought up nothing.
@export var fishing_prompts: Array[StringName] = []
@export var landed_id: StringName = &"fish_landed"
@export var nothing_id: StringName = &"empty_try"
## a-su-tiempo: the float goes under at a nibble, and the line leaves the water (FishingLook).
@export var dip_id: StringName = &"float_dip"
@export var line_out_id: StringName = &"float_plop"
## A fish in the bag this soon after such a hold came from it.
@export var landed_within_s: float = 1.5

@export_group("Things in hand")
## A tool that wore out; a thing set down, handed over, or that would not fit; the hat the wind takes.
@export var broke_id: StringName = &"tool_break"
@export var set_down_id: StringName = &"put_down"
@export var hand_over_id: StringName = &"hand_over"
@export var no_room_id: StringName = &"bag_full"
## un-no-tambien-se-oye: what a friend holds out to somebody with a full bag is drunk there (CoopSession.item_sipped): it
## is heard as the cup gets to their hands, and one thrown from further than a hand reaches leaves the thrower's first.
@export var sip_id: StringName = &"drink_gulp"
@export var thrown_id: StringName = &"throw_out"
@export var hat_id: StringName = &"hat_off"
## lo-callado: the prompts that put what is in the hand away for good or bad (a pit, an open bundle, the cooler): a
## tool that goes there on its last use did not break.
@export var stow_prompts: Array[StringName] = []
## lo-callado: what does not fit in the bag lands at somebody's feet: the sound of a thing set down, this much softer.
@export_range(-24.0, 0.0, 0.5) var fell_db: float = -3.0
## lo-callado: the light in the hand runs dry, a lamp does where it was set down, and a thrown flare burns out.
@export var light_out_id: StringName = &"stove_hiss"
## The empty lamp may reach a guest this long after the lit one is gone from the ground.
@export var lamp_gone_s: float = 0.5

## con-el-oido-puesto: the taps that hand an animal what it eats (Feeding), heard as its own data says
## (CreatureData.fed_sound_id) once that has left the bag, which a guest's does no later than this, in seconds.
@export var fed_prompts: Array[StringName] = []
@export var fed_within_s: float = 1.0

@export_group("The body")
## Under the water and out of it again; down to sleep; and al-lado: up from it.
@export var dive_id: StringName = &"dive_under"
@export var surface_id: StringName = &"come_up"
## cuando-toca-el-agua: off a cliff into the sea, as they are seen to reach it, or this long after they went when their
## drawing shows no fall.
@export var fall_in_id: StringName = &"fall_in"
@export_range(0.0, 2.0, 0.05) var splash_late_s: float = 0.6
@export var lie_down_id: StringName = &"lie_down"
@export var get_up_id: StringName = &"get_up"
## They are heard this long after they stop resting: longer than the host's next state takes to a guest
## (player.tscn, StateSync), for only that one says what woke them.
@export var get_up_after_s: float = 0.15
## Whoever a blow took no longer than this before they stopped resting makes no other sound getting up.
@export var struck_within_s: float = 0.4
## al-lado: a pull at a creature's grip. How often it is heard at most is the sound's own gap.
@export var tug_id: StringName = &"grip_tug"
## al-lado: a body dragged by the arms, every so many pixels (`drag_jump_px` holds for it too).
@export var haul_id: StringName = &"body_drag"
@export var haul_step_px: float = 18.0
## lo-callado: asked to lie down, or to deal the dominoes, where or when nobody can; and the lines (RestKeeper.Note)
## that say no. Every other line only tells how a rest ended.
@export var no_rest_id: StringName = &"refuse"
@export var no_rest_notes: Array[int] = []
## A teammate's, against this player's own.
@export var mate_db: float = -4.0

@export_group("A no")
## un-no-tambien-se-oye: a press that does nothing, whatever says so on the screen (the notice row, the prompt); and the
## seconds from one such no to the next.
@export var no_id: StringName = &"refuse"
@export var no_gap_s: float = 1.0
## The prompts that only say what is missing or being waited for: a press on them does nothing.
@export var idle_prompts: Array[StringName] = []
## What whoever helps from afar asks for (Anima.Act: the dead, and who waits on the next shore) is answered on every
## screen, or not at all: too soon, too far or with nothing there. After so many seconds with no answer it was a no, this
## much softer than the no to a press of one's own hands.
@export var asked_wait_s: float = 0.5
@export_range(-24.0, 0.0, 0.5) var asked_no_db: float = -6.0

@export_group("Heavy finds")
@export var lift_id: StringName = &"heavy_lift"
@export var drag_id: StringName = &"heavy_drag"
@export var drop_id: StringName = &"heavy_drop"
## Dragged this many pixels, it scrapes again; a jump further than `drag_jump_px` in a frame is not a drag.
@export var drag_step_px: float = 14.0
@export var drag_jump_px: float = 40.0

@export_group("Builds")
## quien-toca-se-oye: what goes in a build or a raft's job is heard as a thing set down (`set_down_id`), and a heavy find
## with its weight (`drop_id`). A friend's materials no more often than this, in seconds.
@export var fed_gap_s: float = 0.4
## What went in no longer than this ago by this player's own hands was heard already.
@export var own_fed_s: float = 0.5
## A guest is told that a build has more in it, and then whose it was: a friend's is heard this much later. And that a heavy
## find is used up, and then, no later than this, that a boatman has it.
@export var fed_after_s: float = 0.1

@export_group("Around")
## A branch cut in the mangrove, a flare thrown, a net over an animal.
@export var cut_id: StringName = &"machete_cut"
@export var flare_id: StringName = &"flare_throw"
@export var net_id: StringName = &"net_over"
## The dominoes box: a dial turned, a wrong try, and the lock giving in.
@export var dial_id: StringName = &"dial_tick"
@export var wrong_id: StringName = &"lock_wrong"
@export var open_id: StringName = &"lock_give"
## Seconds after a player is first seen before a change in them is news: whoever joins a run, or goes on with one,
## learns how everybody is a moment after seeing them.
@export var settle_s: float = 2.0

# The row of each prompt id, built on the first ask.
var _by_prompt: Dictionary[StringName, HoldSound] = {}

static var _standard: HandSoundTuning = null


static func standard() -> HandSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as HandSoundTuning
	return _standard


## The row that lists `prompt_id`, or null.
func hold_for(prompt_id: StringName) -> HoldSound:
	if _by_prompt.is_empty():
		for row: HoldSound in holds:
			if row != null:
				for id: StringName in row.prompt_ids:
					_by_prompt[id] = row
	return _by_prompt.get(prompt_id)


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	var seen: Dictionary[StringName, bool] = {}
	for row: HoldSound in holds:
		if row == null or row.prompt_ids.is_empty():
			found.append("a hold names no prompt")
			continue
		if row.start_id.is_empty() and row.tick_id.is_empty() and row.done_id.is_empty():
			found.append("the hold of %s makes no sound" % row.prompt_ids[0])
		if row.tick_every_s <= 0.0:
			found.append("the hold of %s never ticks" % row.prompt_ids[0])
		for id: StringName in row.prompt_ids:
			if seen.has(id):
				found.append("%s is listed twice" % id)
			seen[id] = true
	if done_within_s <= 0.0 or mate_done_within_s <= 0.0 or landed_within_s <= 0.0 or drag_step_px <= 0.0 or drag_jump_px <= drag_step_px or settle_s < 0.0:
		found.append("its times and steps must be above 0, and a jump longer than a drag's step")
	if struck_within_s < 0.0 or get_up_after_s < 0.0 or haul_step_px <= 0.0 or drag_jump_px <= haul_step_px:
		found.append("getting up needs times not below 0, and a drag steps above 0 and shorter than a jump")
	if splash_late_s <= 0.0:
		found.append("a splash that is not seen needs a time above 0")
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [get_up_id, tug_id, haul_id, landed_id, fall_in_id]:
		if bank.entry(id) == null:
			found.append("%s is not in the sound bank" % id)
	if fed_prompts.is_empty() or fed_within_s <= 0.0:
		found.append("what is handed to an animal needs its prompts and a time to be taken")
	if light_out_id.is_empty() or no_rest_id.is_empty():
		found.append("a light that dies and a rest refused need a sound")
	if lamp_gone_s <= 0.0:
		found.append("an empty lamp is given no time to come")
	if fed_gap_s < 0.0 or fed_after_s < 0.0 or own_fed_s <= fed_after_s:
		found.append("one's own materials must be known for longer than a friend's wait")
	if no_id.is_empty() or no_gap_s < 0.0 or asked_wait_s <= 0.0 or idle_prompts.is_empty():
		found.append("a no needs a sound, its prompts and times that run forward")
	for id: StringName in [no_id, sip_id, thrown_id]:
		if bank.entry(id) == null:
			found.append("%s is not in the sound bank" % id)
	for note: int in no_rest_notes:
		if not RestKeeper.NOTE_KEYS.has(note):
			found.append("%d is no line of a rest" % note)
	return found
