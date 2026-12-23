class_name ClockStrip
extends HBoxContainer
## hud-clarity, ui-shell "Clock strip": the clock row inside the day phase window, left to right the
## day count ("Día 2"), the day strip with its marker (`strip`), the time left beside a moon mark (to
## dark) or a sun mark (to dawn, at night), cream and orange from dusk, and the phase word (RunHud's
## %Phase). It reads the session's climate, which the host's sky writes and every client's follows,
## so the row is the same on every peer to within one resync. Drawing only.
## la-pantalla-responde: the day's number turns, and the word of a new part of the day pops, orange for
## TURN_S at dusk and at night. At dawn, where the number already turns, the word only takes its colour.

## la-pantalla-responde: another part of the day began, `word` its name on the row. For a sound.
signal phase_turned(word: String)

## The 5×5 kit marks beside the time left (set in run_hud.tscn): the moon counts to dark, the sun to dawn.
@export var moon_mark: Texture2D = null
@export var sun_mark: Texture2D = null

## el-gallo (Don't Starve Together's clock, which marks the turn of each day): when the day count
## goes up, "Día N" shows in the sun yellow for NEW_DAY_S, then back to the row's cream. The first
## day shown (a run's start, a rebind, a joiner) is not a new day.
const NEW_DAY_S: float = 3.0
const TURN_S: float = 3.0

## Whether the time left counts to dawn (the sun mark) rather than to dark (the moon mark).
var counts_to_dawn: bool = false
## el-gallo: the day shown last (0: none yet), and the seconds its new-day colour has left.
var shown_day: int = 0
var new_day_left_s: float = 0.0
var _word_locale: String = ""

@onready var day_label: Label = $Words/Day
@onready var strip: DayStripView = $Strip
@onready var mark: TextureRect = $Left/Mark
@onready var left_label: Label = $Left/Time


## Shows `climate`'s day and time in `locale`, with the phase word in `phase_label`.
func show_climate(climate: ClimateState, text: HudText, locale: String, phase_label: Label) -> void:
	var seconds: float = climate.time_of_day_s
	var day_before: String = day_label.text
	var word_before: String = phase_label.text
	var new_day: bool = shown_day > 0 and climate.day > shown_day
	day_label.text = text.clock_word(&"day", locale) % climate.day
	if new_day:
		new_day_left_s = NEW_DAY_S
		# el-ambiente: the rooster crows the new day.
		AudioManager.play_sfx(&"rooster")
	shown_day = climate.day
	_paint_day()
	if new_day:
		DigitRoll.roll(day_label, day_before)
	strip.show_time(seconds)
	counts_to_dawn = DayStrip.counts_to_dawn(seconds)
	mark.texture = sun_mark if counts_to_dawn else moon_mark
	left_label.text = DayStrip.left_text(seconds, text, locale)
	left_label.add_theme_color_override(&"font_color", HudStyle.ORANGE if DayStrip.is_warning(seconds) else HudStyle.CREAM)
	phase_label.text = RunHud.phase_name(climate, locale)
	if phase_label.text != word_before and _word_locale == locale:
		var dark: bool = climate.phase == DataEnums.DayPhase.DUSK or climate.phase == DataEnums.DayPhase.NIGHT
		if new_day or dark:
			HudTint.hold(phase_label, HudStyle.SUN if new_day else HudStyle.ORANGE, TURN_S)
		else:
			HudTint.rest(phase_label)
		if not new_day:
			HudPop.play(phase_label, HudPop.POP, Vector2.DOWN)
		phase_turned.emit(phase_label.text)
	_word_locale = locale


func _process(delta: float) -> void:
	step(delta)


## el-gallo: ages the new day's colour by `delta`.
func step(delta: float) -> void:
	if new_day_left_s <= 0.0:
		return
	new_day_left_s = maxf(new_day_left_s - delta, 0.0)
	_paint_day()


## el-gallo: whether "Día N" shows in the new day's colour now.
func announcing_day() -> bool:
	return new_day_left_s > 0.0


func _paint_day() -> void:
	if announcing_day():
		day_label.add_theme_color_override(&"font_color", HudStyle.SUN)
	else:
		day_label.remove_theme_color_override(&"font_color")
