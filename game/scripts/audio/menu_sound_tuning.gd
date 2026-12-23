class_name MenuSoundTuning
extends Resource
## los-avisos: the ids of what the menus and the small windows are heard doing (MenuSounds), saved as
## res://resources/menu_sounds.tres. Sound only.

const STANDARD_PATH: String = "res://resources/menu_sounds.tres"

@export_group("Buttons")
## The highlight goes to another button; a button, a switch, a step of a slider; and back or cancel.
@export var move_id: StringName = &"ui_move"
@export var press_id: StringName = &"ui_press"
@export var toggle_id: StringName = &"ui_toggle"
@export var slide_id: StringName = &"ui_slide"
@export var back_id: StringName = &"ui_back"
## Buttons with a sound of their own, by node name (every screen calls its back button "Back"). An empty id is a
## button that opens something heard by itself.
@export var by_name: Dictionary[StringName, StringName] = {}
## Sounds the screens play for themselves: in the frame one of these is heard, a press says nothing.
@export var spoken_for: Array[StringName] = []
## The highlight only ticks this soon after a key, a stick or the mouse moved it (a screen that opens on its first
## button says nothing).
@export var move_within_s: float = 0.12

@export_group("Paper")
@export var map_open_id: StringName = &"map_open"
@export var map_close_id: StringName = &"map_close"
@export var page_id: StringName = &"page_turn"

@export_group("Windows of the run")
## A window of choices opens on the HUD (a talk that asks, a trade, a lock).
@export var choice_id: StringName = &"choice_open"

@export_group("The party")
## A friend sits down in the lobby, or leaves it; the trip begins.
@export var seat_in_id: StringName = &"seat_in"
@export var seat_out_id: StringName = &"seat_out"
@export var begin_id: StringName = &"begin_trip"

@export_group("The summary")
## Each thing won as the summary brings it out, each a little higher; and the big one, for an ending read for the
## first time, a new oficio and a higher level.
@export var prize_id: StringName = &"prize"
@export var prize_big_id: StringName = &"prize_big"
## Seconds between two (they may all come out at once), and after the last before the level's.
@export var prize_gap_s: float = 0.28
@export var level_after_s: float = 0.7
@export var prize_step: float = 0.06


static func standard() -> MenuSoundTuning:
	return load(STANDARD_PATH) as MenuSoundTuning


## The sound of `prize` coming out.
func sound_of(prize: RunPrize) -> StringName:
	return prize_big_id if prize.kind == RunPrize.Kind.ENDING or prize.kind == RunPrize.Kind.OFICIO else prize_id


## What is wrong with it, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if move_within_s <= 0.0 or level_after_s < 0.0 or prize_gap_s <= 0.0 or prize_step < 0.0:
		found.append("its times and steps must not be below 0")
	return found
