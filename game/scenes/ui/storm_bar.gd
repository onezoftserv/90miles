class_name StormBar
extends Control
## el-ciclon (ui-shell "Telling the hurricane"): the hurricane's bar while it blows, drawn as the
## tiger's boss bar is (its name, a bar, one line) under the top rows: "El ciclón", the share of its
## time still to blow, and whether the sea is rising or going down. It reads the island's keeper on
## this peer and changes nothing. la-cara-del-jefe: in the same window as a boss's (`BossPlate`), with the storm's
## own picture and a blue bar, because it is time and not health.
## la-pantalla-responde: it arrives and goes as the boss's bar does (BigBarCue).
## lo-que-el-ciclon-se-lleva: it does not open over what the storm is taking (StormTaken): it comes when that has gone.

const NODE_NAME: StringName = &"StormBar"

var session: CoopSession = null
## What is drawn now (tests read these).
var shown: bool = false
var share: float = 0.0
var line: String = ""
var title: String = ""
## The window it is drawn in.
var plate: BossPlate = BossPlate.new()
# The longest line it may have to say in this language.
var _longest: String = ""


func _init() -> void:
	name = NODE_NAME
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.theme_type_variation = BossPlate.TIME_BAR
	plate.cue.takes_blows = false
	add_child(plate)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_to_group(BossBar.GROUP)


func _process(delta: float) -> void:
	step()
	visible = plate.answer(delta, shown)


func bind(run_session: CoopSession) -> void:
	session = run_session
	step()


## Reads the keeper and redraws.
func step() -> void:
	var keeper: HurricaneKeeper = HurricaneKeeper.of(session) if is_instance_valid(session) else null
	var blowing: bool = keeper != null and keeper.tuning != null and keeper.is_blowing()
	shown = blowing
	visible = blowing
	if not blowing:
		share = 0.0
		return
	var locale: String = CoopSession.locale_of(session)
	share = keeper.left_share()
	title = keeper.tuning.bar_name(locale)
	var rising: bool = keeper.tuning.sea_rising(keeper.weather, keeper.elapsed_s())
	line = keeper.tuning.bar_line(rising, locale)
	plate.face = keeper.tuning.bar_face
	_longest = BossPlate.longest(PackedStringArray([keeper.tuning.bar_line(true, locale), keeper.tuning.bar_line(false, locale)]))
	draw_as(rising)
	if keeper.elapsed_s() < StormTaken.LONGEST_S and StormTaken.covered(self, plate.get_global_rect()):
		shown = false
		visible = false


## Its window with what it holds now. The sea takes minutes to come up, so its picture tells it and the window's
## edge stays as it is.
func draw_as(rising: bool) -> void:
	plate.say(title, line, share, BossPlate.Mood.ABOUT_TO_HURT if rising else BossPlate.Mood.CALM, false)
	BossBar.place(plate, _longest)


## Where the bar's window is on screen; an empty rect while it does not show.
func drawn_rect() -> Rect2:
	return plate.get_global_rect() if shown and is_visible_in_tree() else Rect2()
