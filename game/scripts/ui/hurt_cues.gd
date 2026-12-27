class_name HurtCues
extends RefCounted
## What every hit, drain and change cue shares (damage-feedback design D6, D8): the tuning, loaded
## once, and the "Reducir destellos" setting. The shell writes `reduce_flashes` when the settings
## load or change; it is per install, so one value per process is right. Tests that set it put it
## back. Feedback only.

const TUNING_PATH: String = "res://resources/hurt_cue_tuning.tres"

## With it on, nothing flashes, blinks or shakes: the blink is a steady tint, and the edge flash,
## the bar flash and the shake are gone. Slices, floats and the glow stay.
static var reduce_flashes: bool = false
## comodidad "Temblor de pantalla": the share of the camera's shake this screen shows (1, or 0 for none).
static var shake_share: float = 1.0

static var _tuning: HurtCueTuning = null


static func tuning() -> HurtCueTuning:
	if _tuning == null:
		_tuning = load(TUNING_PATH) as HurtCueTuning
	return _tuning


## se-te-ve-en-el-cuerpo: a watch over one body's Salud. The body, the bars and the ears ask the same one, so a
## blow that is seen is heard and the other way round.
static func health_watch() -> MeterWatch:
	var cues: HurtCueTuning = tuning()
	return MeterWatch.new(cues.change_margin, cues.steady_forget_s, cues.blow_margin, cues.rest_blow_margin)


## One frame of it: `meters` now.
static func sort_health(watch: MeterWatch, meters: SurvivalMeters, delta: float) -> MeterWatch.Change:
	var body := meters.get_parent() as PlayerBody
	return watch.observe(meters.health, meters.dead, delta, body != null and body.rest_state != 0)
