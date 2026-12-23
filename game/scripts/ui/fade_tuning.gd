class_name FadeTuning
extends Resource
## The numbers of the screen fade (travel-fade), in game/resources/fade_tuning.tres so tuning them
## needs no script edit. Drawing only: none of them changes the simulation or what peers send.

@export_group("Times")
## Seconds a travel or ending fade takes to cover the screen.
@export var out_s: float = 0.4
## Seconds it takes to clear again.
@export var in_s: float = 0.4
## Seconds the covered screen holds while it shows a libreta line.
@export var line_hold_s: float = 1.5
## Seconds it holds with no line to read.
@export var bare_hold_s: float = 0.15
## Seconds the fade takes to clear after a press skipped it.
@export var skip_in_s: float = 0.2
## A press this soon after the fade began is the press already under way: it skips nothing.
@export var skip_after_s: float = 0.25
## de-una-pantalla-a-otra: a run that ended with no landing: seconds the still of its last moment is held
## before the dark, and seconds the dark then takes.
@export var breath_s: float = 0.35
@export var ending_out_s: float = 0.8
## de-una-pantalla-a-otra: a run that ended on a death seen on this screen. Seconds the game stays in view as it is,
## with no press to skip it; seconds the dark takes to close round whoever fell last, seconds it then leaves them in
## view, and seconds it takes to shut. All but the first are whole pictures of the circle's (12 a second).
@export var still_s: float = 0.6
@export var close_s: float = 0.75
@export var rest_s: float = 0.75
@export var shut_s: float = 0.16
## The radius it rests at, in pixels of the 640x360 picture: they, and what got them if it stands beside them.
@export var rest_px: float = 44.0
## The longest the screen may stay anything but clear before the fade clears itself.
@export var safety_s: float = 5.0
## The longest step one frame may move the fade, so the frame that builds an island does not
## swallow the fade whole. The safety time counts whole frames all the same.
@export var max_step_s: float = 0.1

@export_group("Colours")
## Leaving an island, a crossing's end and the next island.
@export var travel_color: Color = Color(0.0, 0.0, 0.0)
## The landing at the journey's end.
@export var landing_color: Color = Color(1.0, 1.0, 1.0)
## The landing's colour with "Reducir destellos" on: no full-screen white.
@export var soft_landing_color: Color = Color(0.5, 0.47, 0.4)
## Every other ending: death, the cutter.
@export var ending_color: Color = Color(0.0, 0.0, 0.0)
## The libreta line on the covered screen, and its header.
@export var line_color: Color = Color(1.0, 0.93, 0.87)
@export var header_color: Color = Color(0.72, 0.66, 0.58)
## una-vuelta-mas: how dark the screen is when its words begin to show, and when they are gone: sooner than that
## they stood over what people were still saying on it.
@export_range(0.0, 0.95) var words_from: float = 0.7

@export_group("Picture")
## Whether the fade out starts from a still of the last frame drawn (the game under it has
## already moved on).
@export var freeze_frame: bool = true
