class_name PhoneDoor
extends Control
## se-ve-que-abre: the first thing a phone draws. Making the game ready is work for the processor, a few seconds on a
## good phone and half a minute on a cheap one, and for all of them the phone showed our raft and nothing moved: a
## player takes that for a game that hangs. This small scene goes on showing the raft where the phone had it, with a
## smaller one that sails its ninety miles under it, while the game is made ready on another thread; then the game's
## own frame takes its place.
## It names nothing heavy, and neither may the services that are always there: one name of a class of the island
## in one of them and the whole game is made ready before the first picture again (test_se_ve_que_abre).

const GAME: String = "res://scenes/phone/phone_frame.tscn"
## How long it took the last time, so that the small raft gets there with the game.
const KEPT: String = "user://puerta.cfg"
const SETTINGS: String = "user://settings.cfg"
## The first time nobody knows.
const GUESS_S: float = 12.0
const ICON: Texture2D = preload("res://assets/art/ui/app_icon.png")
const RAFT: Texture2D = preload("res://assets/art/ui/journey_raft.png")
## The icon's side in the start that the phone draws, in its units of 1/160 of an inch (tools/art/phone_icon.py).
const ICON_DP: float = 144.0
## Spanish, English.
const LINES: Array[Array] = [
	["Un momentico, que estoy inflando las gomas", "One sec, I'm pumping up the inner tubes"],
	["Ya casi: falta un nudo y la bendición", "Almost there: one more knot and a blessing"],
	["Con calma, que noventa millas no se hacen en un minuto", "Easy, nobody does ninety miles in a minute"],
	["Ya va llegando, que el teléfono también rema", "Nearly there, the phone is rowing too"],
]
const LINE_S: float = 6.0
const BEAT_S: float = 0.35
## A mark every ten miles, in the picture's pixels, as the rest: how far apart, how wide, and what is between them.
const MARKS: int = 9
const MARK_GAP: float = 22.0
const MARK: Vector2 = Vector2(6.0, 2.0)
const UNDER_ICON: float = 28.0
const UNDER_RAFT: float = 24.0
const NOT_YET: Color = HudStyle.TRACK
## The rest of the processor is for the game that is being made ready.
const PICTURES_A_SECOND: int = 30

## When this phone drew its first picture, in milliseconds since the program began; 0 where there was no door.
static var shown_ms: int = 0

var game: String = GAME
var kept: String = KEPT
var settings: String = SETTINGS
## Takes the game's scene when it is ready.
var go: Callable = func(scene: PackedScene) -> void: get_tree().change_scene_to_packed(scene)
var expected_s: float = GUESS_S
var _passed_s: float = 0.0
var _began_ms: int = 0
var _beat: int = -1
# The clock went on while nobody saw it: that time says nothing of how long the way is.
var _left: bool = false
var _language: String = "es"
var _before: Dictionary[StringName, Variant] = {}


## How far the small raft is, 0 to 1, `passed_s` after it left when the way takes `expected`: there on time, and a
## little slower for ever when it takes longer.
static func way(passed_s: float, expected: float) -> float:
	var part: float = passed_s / maxf(0.1, expected)
	return part * 0.9 if part < 1.0 else 1.0 - 0.1 * exp(1.0 - part)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_before = {&"scale": get_window().content_scale_mode, &"fps": Engine.max_fps, &"back": get_tree().quit_on_go_back}
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	Engine.max_fps = PICTURES_A_SECOND
	# The program could not close before the other thread is done.
	get_tree().quit_on_go_back = false
	var config := ConfigFile.new()
	if config.load(kept) == OK:
		expected_s = clampf(float(config.get_value("door", "seconds", GUESS_S)), 0.5, 120.0)
	config = ConfigFile.new()
	if config.load(settings) == OK and str(config.get_value("text", "language", "es")) == "en":
		_language = "en"
	_began_ms = Time.get_ticks_msec()
	ResourceLoader.load_threaded_request(game, "PackedScene")


func _exit_tree() -> void:
	get_window().content_scale_mode = _before[&"scale"]
	Engine.max_fps = _before[&"fps"]
	get_tree().quit_on_go_back = _before[&"back"]


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_left = true


func _process(_delta: float) -> void:
	if shown_ms == 0:
		shown_ms = Time.get_ticks_msec()
	_passed_s = (Time.get_ticks_msec() - _began_ms) / 1000.0
	if int(_passed_s / BEAT_S) != _beat:
		_beat = int(_passed_s / BEAT_S)
		queue_redraw()
	if ResourceLoader.load_threaded_get_status(game) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_open()


func _open() -> void:
	set_process(false)
	var scene := ResourceLoader.load_threaded_get(game) as PackedScene
	if not _left:
		var config := ConfigFile.new()
		config.set_value("door", "seconds", snappedf(_passed_s, 0.1))
		config.save(kept)
	go.call(scene if scene != null else load(game))


## What is said now.
func line() -> String:
	return LINES[int(_passed_s / LINE_S) % LINES.size()][Habla.LOCALES.find(_language)]


## Where the raft of the phone's own start is on a screen of `glass` pixels with `dpi` of them to the inch.
static func icon_on(glass: Vector2, dpi: int) -> Rect2:
	var side: float = roundf(ICON_DP * dpi / 160.0)
	return Rect2(((glass - Vector2(side, side)) / 2.0).round(), Vector2(side, side))


func _draw() -> void:
	var icon: Rect2 = icon_on(size, DisplayServer.screen_get_dpi())
	draw_texture_rect(ICON, icon, false)
	var unit: float = maxf(1.0, floorf(PhoneFit.best_scale(size)))
	var letters: int = int(Letra.LARGE_FONT_PX * unit)
	var sea: float = minf(icon.end.y + UNDER_ICON * unit, size.y - (UNDER_RAFT + 8.0) * unit)
	var from: float = roundf(size.x / 2.0 - (MARKS - 1) * MARK_GAP * unit / 2.0)
	var sailed: float = way(_passed_s, expected_s) * (MARKS - 1)
	for i: int in MARKS:
		draw_rect(Rect2(Vector2(from + (i * MARK_GAP - MARK.x / 2.0) * unit, sea), MARK * unit), HudStyle.CREAM if i <= sailed else NOT_YET)
	var raft: Vector2 = RAFT.get_size() * unit
	draw_texture_rect(RAFT, Rect2(Vector2(roundf(from + sailed * MARK_GAP * unit - raft.x / 2.0), sea - raft.y + (unit if _beat % 2 == 1 else 0.0)), raft), false)
	draw_string(Letra.MENU_FONT, Vector2(0.0, sea + UNDER_RAFT * unit), line(), HORIZONTAL_ALIGNMENT_CENTER, size.x, letters, HudStyle.CREAM)
