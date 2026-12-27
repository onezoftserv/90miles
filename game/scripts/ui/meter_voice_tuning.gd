class_name MeterVoiceTuning
extends Resource
## The numbers of the spoken meter lines (meter-voices design D2 to D5), in
## game/resources/meter_voice_tuning.tres so tuning them needs no script edit. Feedback only: none
## of them changes the simulation.

## The steps a meter's wellness falls below to be spoken about, highest first. Wellness is the
## meter's value, or 100 less the value for Calor, which rises.
@export var thresholds: PackedInt32Array = PackedInt32Array([50, 25])
## How far above a step the wellness must climb before the step can be spoken again.
@export var rearm_margin: float = 8.0
## Seconds between any two lines of one player.
@export var cooldown_s: float = 20.0
## Seconds before one player says the same step of the same meter again.
@export var repeat_s: float = 90.0
## Seconds a watched player's first values only set where each step starts (a join, a rebind).
@export var settle_s: float = 1.0
## Seconds a line stays over its speaker.
@export var show_s: float = 4.0
## de-uno-en-uno: a friend waits with their line while somebody this near, in tiles, is speaking.
@export var turn_tiles: float = 7.0
## The line's width in pixels before it wraps.
@export var wrap_px: float = 112.0
## la-ultima-mirada: who goes over the side of a vessel says nothing of their own for this long: the fall, the splash and
## what it cost are seen first.
@export var overboard_s: float = 1.5
## agua-dulce (ui-shell "Spoken water know-how"): thirst (its wellness) under this is thirsty enough
## for the still's and the pot's lines.
@export var hint_thirst: float = 50.0
## How near a lit fire, in tiles, the pot's line is said.
@export var hint_fire_tiles: float = 3.0
## bajo-techo (ui-shell "A palm is no roof"): how near a palm, in tiles, a hot player speaks of its shade.
@export var palm_tiles: float = 2.5
