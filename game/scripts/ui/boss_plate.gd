class_name BossPlate
extends Control
## la-cara-del-jefe (ui-shell "A boss's window"): the window a boss's bar and the hurricane's are drawn in, one
## of the HUD's own: its face, its name, its bar and one line of what it does now. While it is about to hurt, the
## window's edge turns red and the face shows it, so a warning is seen before it is read (Shattered Pixel
## Dungeon's boss bar has a pane for the boss's sprite, which reddens as it bleeds).
## Drawing only: whoever owns it tells it what to say (`say`) and where it stands.
## la-pantalla-responde: and, once a frame, whether it is on (`answer`): the window grows from its middle, what is
## in it comes after it, a blow's part of the bar drains, and the window thins out as it goes (BigBarCue).

## One cell of a face's sheet (tools/art/bosses.py): 0 most of the time, 1 about to hurt, 2 out of the fight.
const CELL: Vector2 = Vector2(34.0, 26.0)
enum Mood { CALM, ABOUT_TO_HURT, OUT }

## The shortest the bar is; it is as long as the longest line it may have to say.
const BAR_SIZE: Vector2 = Vector2(166.0, 8.0)
## The window: the face in its corner, then a column with the name, the bar and the line.
const HEIGHT: float = 34.0
const FACE_AT: Vector2 = Vector2(4.0, 4.0)
const COLUMN_X: float = 43.0
const END_PAD: float = 6.0
const TITLE_BASE_Y: float = 11.0
const BAR_Y: float = 13.0
const LINE_BASE_Y: float = 30.0
## que-se-vea-de-lejos: the same with large letters.
const LARGE_HEIGHT: float = 45.0
const LARGE_FACE_AT: Vector2 = Vector2(4.0, 9.0)
const LARGE_TITLE_BASE_Y: float = 18.0
const LARGE_BAR_Y: float = 18.0
const LARGE_LINE_BASE_Y: float = 43.0
## How far a notch stands out over the bar; never under it, where it would read as an accent on the line.
const NOTCH_PX: float = 1.0
const WINDOW: StringName = &"HudPanel"
const WINDOW_WARNED: StringName = &"HudWarned"
## Whose bar it is, by the theme's colours: health in red, the time a storm has left in blue.
const HEALTH_BAR: StringName = &"HudBossBar"
const TIME_BAR: StringName = &"HudStormBar"
## las-letras-en-su-sitio: what is left of its way to a new place, a step every GIVE_STEP_S: a quarter of a second, with
## its largest steps in the middle, so the eye goes with a window that gives way to a card.
const GIVE_WAY: PackedFloat32Array = [0.85, 0.6, 0.35, 0.15, 0.05]
const GIVE_STEP_S: float = HudGhost.STEP_S

var face: Texture2D = null
var title: String = ""
var line: String = ""
var share: float = 1.0
var mood: Mood = Mood.CALM
## The line is drawn in the warning colour.
var warned: bool = false
## A mark on the bar where something changes (a tiger furious under half its health); none below 0.
var notch: float = -1.0
## la-pantalla-responde: how it comes, takes a blow and goes; one that is never asked to `answer` stands whole.
var cue: BigBarCue = BigBarCue.new()
var _moving: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## The longest of `lines`: a window is as wide as that from the first, so it never jumps as its line changes.
static func longest(lines: PackedStringArray) -> String:
	var found: String = ""
	for text: String in lines:
		if Letra.width_px(text) > Letra.width_px(found) or found.is_empty():
			found = text
	return found


## How large the window is with room for `text` under its bar.
static func size_of(text: String) -> Vector2:
	return Vector2(COLUMN_X + maxf(BAR_SIZE.x, Letra.width_px(text)) + END_PAD, LARGE_HEIGHT if Letra.is_large() else HEIGHT)


## What it says now, drawn again only when it changed.
func say(new_title: String, new_line: String, new_share: float, new_mood: Mood, new_warned: bool) -> void:
	if title == new_title and line == new_line and share == new_share and mood == new_mood and warned == new_warned:
		return
	var was: Mood = mood
	title = new_title
	line = new_line
	share = new_share
	mood = new_mood
	warned = new_warned
	if mood == Mood.ABOUT_TO_HURT and was != mood:
		cue.lunge()
	queue_redraw()


## las-letras-en-su-sitio: its place is `at` from now on, and one that was on show goes there step by step: the drawing
## alone, so whatever keeps clear of it does so from the first frame. Up, it lets the paper that stood there leave first
## (HudGhost).
func stand(at: Rect2) -> void:
	var way: float = position.y + HudPop.offset_of(self).y - at.position.y
	var moved: bool = position.y != at.position.y
	position = at.position
	size = at.size
	if not moved or not cue.is_drawn():
		return
	var left: PackedFloat32Array = GIVE_WAY.duplicate()
	if way > 0.0:
		for _step: int in HudGhost.MOVES.size():
			left.insert(0, 1.0)
	HudPop.play(self, left, Vector2(0.0, way), GIVE_STEP_S)


## la-pantalla-responde: another window that goes on from what this one shows, for a boss that is no more.
func twin() -> BossPlate:
	var other := BossPlate.new()
	other.theme_type_variation = theme_type_variation
	other.position = position
	other.size = size
	other.face = face
	other.notch = notch
	other.title = title
	other.line = line
	other.share = share
	other.mood = mood
	other.warned = warned
	other.cue = cue
	cue = BigBarCue.new()
	return other


## la-pantalla-responde: one frame of the window's coming and going, `on` while its owner shows it. Whether
## anything is drawn. By its own alpha: the HUD takes a staged scene's pieces away by their `modulate`.
func answer(delta: float, on: bool) -> bool:
	visible = cue.step(delta, on, share, line)
	self_modulate.a = cue.alpha()
	var moves: bool = cue.is_moving()
	if moves or _moving:
		queue_redraw()
	_moving = moves
	return visible


## How much of a bar `width` wide is lit: any share above 0 is one whole pixel at least, so a sliver never reads
## as empty.
static func lit_px(of_all: float, width: float) -> float:
	return 0.0 if of_all <= 0.0 else clampf(roundf(width * of_all), 1.0, width)


## Whether the window's edge is red: a blow is coming this moment.
func alarmed() -> bool:
	return warned and mood == Mood.ABOUT_TO_HURT


## Which cell of the face shows: a sheet without the mood's shows its first.
func cell() -> int:
	if face == null or CELL.x * (mood + 1) > face.get_width():
		return 0
	return mood


func _draw() -> void:
	draw_style_box(get_theme_stylebox(&"panel", WINDOW_WARNED if alarmed() else WINDOW), cue.grown(Rect2(Vector2.ZERO, size)))
	if not cue.words():
		return
	var large: bool = Letra.is_large()
	if face != null:
		var at: Vector2 = (LARGE_FACE_AT if large else FACE_AT) + Vector2(cue.face_px(), 0.0)
		draw_rect(Rect2(at, CELL).grow(1.0), HudStyle.TRACK)
		draw_texture_rect_region(face, Rect2(at, CELL), Rect2(Vector2(CELL.x * cell(), 0.0), CELL))
	_words(LARGE_TITLE_BASE_Y if large else TITLE_BASE_Y, title, HudStyle.CREAM)
	_bar(Rect2(COLUMN_X, LARGE_BAR_Y if large else BAR_Y, size.x - COLUMN_X - END_PAD, BAR_SIZE.y))
	_words((LARGE_LINE_BASE_Y if large else LINE_BASE_Y) + cue.line_rise(), line, HudStyle.SUN if warned else HudStyle.CREAM)


func _bar(box: Rect2) -> void:
	draw_rect(box, get_theme_color(&"edge"))
	var inside: Rect2 = box.grow(-1.0)
	draw_rect(inside, get_theme_color(&"unlit"))
	var lit: float = lit_px(share, inside.size.x)
	if lit > 0.0:
		draw_rect(Rect2(inside.position, Vector2(lit, inside.size.y)), get_theme_color(&"lit"))
		draw_rect(Rect2(inside.position, Vector2(lit, 1.0)), get_theme_color(&"glint"))
		draw_rect(Rect2(inside.position + Vector2(0.0, inside.size.y - 2.0), Vector2(lit, 2.0)), get_theme_color(&"shade"))
	cue.draw_lost(self, inside, share)
	if notch >= 0.0:
		var x: float = inside.position.x + roundf(inside.size.x * notch)
		draw_rect(Rect2(x, inside.position.y, 1.0, inside.size.y), get_theme_color(&"edge"))
		draw_rect(Rect2(x - 1.0, box.position.y - NOTCH_PX, 3.0, NOTCH_PX), HudStyle.ORANGE)


func _words(base_y: float, text: String, colour: Color) -> void:
	draw_string(Letra.font(), Vector2(COLUMN_X, base_y), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letra.font_px(), colour)
