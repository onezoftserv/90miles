class_name TeammatePointerTuning
extends Resource
## The numbers of the off-screen teammate pointers (teammate-pointers design D3 to D5), in
## game/resources/teammate_pointer_tuning.tres. Drawing only.

## The tint over the kit's yellow arrow for a teammate on their feet (gives the health green).
@export var tint: Color = Color(0.42, 0.78, 1.0)
## The tint for a downed teammate (gives the alert red), and their name's colour.
@export var downed_tint: Color = Color(0.87, 0.36, 1.0)
@export var downed_name_color: Color = Color(0.85098039, 0.34117647, 0.38823529)
## Blinks per second of a downed teammate's arrow, between its tint and the kit's plain yellow.
@export var blink_hz: float = 3.0
## Pixels between the arrow and the downed teammate's name.
@export var name_gap_px: float = 2.0
## The most glyphs of a name shown.
@export var name_glyphs: int = 12
## por-donde-anda: the most glyphs of the name of a teammate on their feet, shown while there are two or
## more to tell apart, and how far their crew list colour goes towards white so it reads over the sea.
@export var standing_glyphs: int = 8
@export_range(0.0, 1.0) var name_lighten: float = 0.6
## How far a pointer steps along the frame's edge to get clear of a window, the raft-site arrow or
## another pointer, and how many steps each way it tries before staying away.
@export var slide_step_px: float = 11.0
@export var slide_tries: int = 6
