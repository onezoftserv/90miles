class_name HurtCueTuning
extends Resource
## The numbers of the hit, drain and change cues (damage-feedback design D3 to D10), in
## game/resources/hurt_cue_tuning.tres so tuning them needs no script edit. Feedback only: none of
## them changes the simulation.

@export_group("Watch")
## How far past the steady change a change must go to count as at once (a hit or a jump).
@export var change_margin: float = 3.0
## Seconds without a change in one direction before its steady rate is forgotten.
@export var steady_forget_s: float = 1.0
## se-te-ve-en-el-cuerpo: the same margin for Salud lost: under the least any creature takes at once (an ant's 2, less
## what a wound closes meanwhile), over what the drains take together between two of the host's updates.
@export var blow_margin: float = 1.5
## And while the body rests, when each of those updates holds a second of the night.
@export var rest_blow_margin: float = 2.6

@export_group("Body blink")
## How long the hurt blink lasts.
@export var blink_s: float = 0.6
## Blinks per second (each one hidden then shown).
@export var blink_hz: float = 10.0
## The steady tint that stands in for the blink with reduce flashes on.
@export var tint_color: Color = Color(1.0, 0.35, 0.3)

@export_group("Edge flash")
## Seconds the screen-edge flash takes to fade.
@export var flash_s: float = 0.4
## The strength of the smallest hit's flash, from 0 to 1.
@export var flash_floor: float = 0.5
## A hit this big or bigger flashes at full strength and asks for the big hurt sound.
@export var big_hit: float = 25.0
## The edge's alpha at full strength.
@export var flash_alpha: float = 0.45
## A hit sooner than this after the last flash only raises it.
@export var flash_min_gap_s: float = 0.33
## How deep the red band reaches in from each edge, in HUD pixels.
@export var edge_px: float = 24.0
@export var flash_color: Color = Color(0.85, 0.08, 0.08)

@export_group("Brink")
## en-un-hilo: the edges stay red from this Salud down, and from this one while a drain is taking it.
@export var brink_at: float = 25.0
@export var brink_drain_at: float = 40.0
## The edge's alpha where it starts and with no Salud left.
@export var brink_alpha: Vector2 = Vector2(0.22, 0.6)
## How deep it reaches in, in HUD pixels.
@export var brink_edge_px: float = 40.0
## It breathes: this share of its alpha goes and comes back this often. Steady with reduce flashes on.
@export var brink_breath: float = 0.35
@export var brink_breath_s: float = 1.6
## Alpha it gains or loses in a second.
@export var brink_rate: float = 0.8

@export_group("Heart")
## con-el-corazon-en-la-boca: a heart beats at the breath of the red edge, which is as red as it gets then. While
## something takes Salud, it is heard only if at this pace nothing would be left in `heart_left_s` seconds: thirst
## empties a player in seconds, a wound or hunger takes minutes, and a heart heard for minutes is an alarm clock.
@export var heart_id: StringName = &"hurt_drain"
@export var heart_left_s: float = 25.0
## Over `brink_at`, one beat every so many breaths, this much under the bank's level. A laptop's speaker keeps little of a
## heart: 4 dB under is as soft as it can be and still be heard there (tools/audio/test_mix.py).
@export var heart_far_breaths: int = 2
@export_range(-24.0, 0.0, 0.5) var heart_far_db: float = -4.0
## From `brink_at` down, one every breath: how loud there, and with nothing left.
@export var heart_db: Vector2 = Vector2(-3.0, 0.0)
## Hurt and with nothing that takes the rest in seconds, so many beats, so long after Salud came down to `brink_at`
## (what warns of it speaks first), and then silence; and again only after Salud was over `heart_rearm_above`.
@export var heart_rest_beats: int = 3
@export var heart_rest_after_s: float = 3.0
@export_range(-24.0, 0.0, 0.5) var heart_rest_db: float = -4.0
@export var heart_rearm_above: float = 30.0
## A beat within so long of one of these is left out: the body has just said something else.
@export var heart_after_s: float = 1.3
@export var heart_waits_for: Array[StringName] = []

@export_group("Heart lifted")
## con-el-corazon-en-la-boca: Ánimo that climbs into a better tier by itself, beside a fire or a friend, is heard as a
## jump of it is, with at least so many seconds between two.
@export var animo_up_gap_s: float = 60.0

@export_group("Bars")
## A lost slice holds this long, then shrinks over loss_drain_s.
@export var loss_hold_s: float = 0.4
@export var loss_drain_s: float = 0.5
@export var loss_color: Color = Color(1.0, 0.62, 0.58)
## A hit shakes the health bar sideways this far for this long.
@export var shake_px: float = 1.0
@export var shake_s: float = 0.2
## The drain glow stays this long after the last loss.
@export var glow_linger_s: float = 1.0
## los-rincones: a drain that goes on (a wound left open loses blood by the second) is heard again at most this often.
@export var drain_sound_gap_s: float = 12.0
## aviso-a-tiempo: the part of the Salud fill the drains on the body will still take.
@export var owed_color: Color = Color(0.27, 0.16, 0.24)
@export var glow_color: Color = Color(0.75, 0.12, 0.1, 0.85)
## A gained slice holds this long, then blends into the fill over gain_fade_s.
@export var gain_hold_s: float = 0.6
@export var gain_fade_s: float = 0.4
## How long a bar flashes when its meter jumps up.
@export var gain_flash_s: float = 0.1
## How much a gained slice lightens its bar's colour, 0 to 1.
@export var gain_lighten: float = 0.55

@export_group("Floats")
@export var float_s: float = 1.0
@export var float_rise_px: float = 12.0
## The gap between floats made at once over one body.
@export var float_stack_px: float = 9.0
## Each meter's float colour (DataEnums.Meter → Color), equal to its HUD bar's fill colour.
@export var meter_colors: Dictionary[int, Color] = {}
## A cure's float colour.
@export var cure_color: Color = HudStyle.CREAM


## con-el-corazon-en-la-boca: what is wrong with the heart, one line each.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	if heart_left_s <= 0.0 or heart_far_breaths < 1 or heart_after_s < 0.0 or heart_after_s >= brink_breath_s:
		found.append("a heart needs seconds to live, breaths to beat at, and less silence than a breath")
	if heart_rest_beats < 0 or heart_rearm_above < brink_at or animo_up_gap_s < 0.0:
		found.append("the beats of a hurt player cannot be fewer than none, nor come again before they are better")
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in [heart_id] + heart_waits_for:
		if bank.entry(id) == null:
			found.append("%s is not in the sound bank" % id)
	return found
