class_name MenuSoundTuning
extends Resource
## los-avisos: the ids of what the menus and the small windows are heard doing (MenuSounds), saved as
## res://resources/menu_sounds.tres. Sound only.

const STANDARD_PATH: String = "res://resources/menu_sounds.tres"

## What a screen says that no button of its own does (MenuSounds.say): it can't be done, nobody answers the join,
## the run is kept, the host's line drops, the host calls everybody to another trip, whoever was waited for has gone,
## something asked for came true, a key is taken, and never mind.
## cada-cosa-a-su-hora: whoever was still reading how it went goes to the boat.
## quien-toca-se-oye: somebody is at the door of the lobby and cannot come in.
enum Said { REFUSED, NO_ANSWER, KEPT, DROPPED, CALLED, LEFT, DONE, TAKEN, BACK, ABOARD, KNOCKED }

@export_group("Buttons")
## The highlight goes to another button; a button, a switch, a step of a slider; and back or cancel.
@export var move_id: StringName = &"ui_move"
@export var press_id: StringName = &"ui_press"
@export var toggle_id: StringName = &"ui_toggle"
@export var slide_id: StringName = &"ui_slide"
@export var back_id: StringName = &"ui_back"
## Buttons with a sound of their own, by node name (every screen calls its back button "Back"), or by "Screen/Name"
## where another screen has one of the same name. An empty id is a button that opens something heard by itself.
@export var by_name: Dictionary[StringName, StringName] = {}
## Sounds the screens play for themselves: in the frame one of these is heard, a press says nothing.
@export var spoken_for: Array[StringName] = []
## The highlight only ticks this soon after a key, a stick or the mouse moved it (a screen that opens on its first
## button says nothing).
@export var move_within_s: float = 0.12
## And with a direction held, no more often than this.
@export var move_gap_s: float = 0.08

@export_group("Paper")
@export var map_open_id: StringName = &"map_open"
@export var map_close_id: StringName = &"map_close"
@export var page_id: StringName = &"page_turn"
## A sign or a note is put down; another line is written on the landing card.
@export var note_shut_id: StringName = &"note_shut"
@export var line_id: StringName = &"pencil_line"
## The storyteller's card comes up on the HUD: heard `card_wait_s` after it, and only if nothing with a caption, nor
## any of `card_spoken_for`, was heard since `card_news_s` before it.
@export var card_id: StringName = &"card_in"
@export var card_wait_s: float = 0.25
@export var card_news_s: float = 0.4
@export var card_spoken_for: Array[StringName] = []

@export_group("Windows of the run")
## A window of choices opens on the HUD (a talk that asks, a trade, a lock).
@export var choice_id: StringName = &"choice_open"

@export_group("The party")
## A friend sits down in the lobby, or leaves it; the trip begins.
@export var seat_in_id: StringName = &"seat_in"
@export var seat_out_id: StringName = &"seat_out"
@export var begin_id: StringName = &"begin_trip"
## A friend who changes their look says a syllable, this long after they settle on it.
@export var look_after_s: float = 0.6
## The host's call brings everybody's name at once, also of whoever still reads how it went, and that they do is told a
## round trip later: in a rematch the host hears sit down who still stands there this long after their name came.
@export var seat_after_s: float = 0.5

@export_group("What the screens say")
@export var refused_id: StringName = &"refuse"
@export var no_answer_id: StringName = &"no_answer"
@export var kept_id: StringName = &"run_kept"
@export var dropped_id: StringName = &"line_dropped"
@export var called_id: StringName = &"guamo"
@export var done_id: StringName = &"keepsake_pick"
## quien-toca-se-oye: a knock at the lobby's door, and the seconds between two: whoever cannot come in tries again.
@export var knocked_id: StringName = &"tun_tun"
@export var knock_gap_s: float = 3.0
## "Sonido": what each volume is heard by as it is turned, by GameSettings' names; one that is not here has the
## button's own. The voices are the player's own instrument. In `only_waiting` the run's own is frozen with it, and
## over the title there is no need.
@export var samples: Dictionary[StringName, StringName] = {}
@export var voices_part: StringName = &"voices"
@export var only_waiting: Array[StringName] = []

@export_group("The summary")
## Each thing won as the summary brings it out, each the next note of a scale; and the big one, for an ending read for the
## first time, a new oficio and the last of a kind (recien-llegao: every cay, every way off).
@export var prize_id: StringName = &"prize"
@export var prize_big_id: StringName = &"prize_big"
## A higher level, one step up from the last small prize: only a lost run raises it, so it is no feast.
@export var level_id: StringName = &"prize"
## The tune a lost run closes on, this long after the last thing it told; and after a big one, whose chord is another.
@export var lost_id: StringName = &"lost_tune"
@export var lost_after_s: float = 0.9
@export var lost_after_big_s: float = 2.0
## Seconds between two that come out one by one, and after the last before the level's.
@export var prize_gap_s: float = 0.28
@export var level_after_s: float = 0.7
## a-tono: how high each small one is, in semitones over the first: five notes that never rub, and the last is where it
## stays.
@export var prize_steps: PackedFloat32Array = [0.0, 2.0, 4.0, 7.0, 9.0, 12.0]
## Several that come out in one look (a press for all of them, "Reducir destellos") are one strum, a pluck each this far
## apart: more than the bank's own repeat interval for `prize_id`.
@export var strum_gap_s: float = 0.12
## The big one's chord rings this long: another before that is a small one.
@export var prize_big_s: float = 1.8

static var _standard: MenuSoundTuning = null


static func standard() -> MenuSoundTuning:
	if _standard == null:
		_standard = load(STANDARD_PATH) as MenuSoundTuning
	return _standard


## The sound of `prize` coming out.
func sound_of(prize: RunPrize) -> StringName:
	return prize_big_id if prize.completes or prize.kind == RunPrize.Kind.ENDING or prize.kind == RunPrize.Kind.OFICIO else prize_id


## The pitch of a small prize with `before` others before it.
func prize_pitch(before: int) -> float:
	return pow(2.0, prize_steps[clampi(before, 0, prize_steps.size() - 1)] / 12.0) if not prize_steps.is_empty() else 1.0


## The sound of what a screen says.
func said_id(what: Said) -> StringName:
	match what:
		Said.REFUSED:
			return refused_id
		Said.NO_ANSWER:
			return no_answer_id
		Said.KEPT:
			return kept_id
		Said.DROPPED:
			return dropped_id
		Said.CALLED:
			return called_id
		Said.LEFT:
			return seat_out_id
		Said.DONE:
			return done_id
		Said.TAKEN:
			return toggle_id
		Said.ABOARD:
			return seat_in_id
		Said.KNOCKED:
			return knocked_id
	return back_id


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	var times: Array[float] = [move_gap_s, card_wait_s, card_news_s, look_after_s, seat_after_s, knock_gap_s, level_after_s, lost_after_s, lost_after_big_s, prize_big_s]
	if times.min() < 0.0 or move_within_s <= 0.0 or prize_gap_s <= 0.0 or strum_gap_s <= 0.0:
		found.append("its times must not be below 0")
	if prize_steps.is_empty() or prize_steps[0] != 0.0:
		found.append("the prizes' steps do not start at 0")
	for i: int in range(1, prize_steps.size()):
		if prize_steps[i] <= prize_steps[i - 1]:
			found.append("the prizes' step %d is not over step %d" % [i, i - 1])
	return found
