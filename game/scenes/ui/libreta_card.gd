class_name LibretaCard
extends Control
## The libreta's card on the HUD (la-travesia "The story: la libreta"): the cream paper of the sign
## note, as wide as its words, with a header ("Día 2 · Milla 20") over a rule and a line of the libreta
## under it. Ashore it
## sits under the objective row at UNDER_ROWS, so the miles and the goal stay in view while it is
## read (libreta-page design D6), and under the secret's note label while that shows; while the
## viewer is at sea it sits low, its bottom at SEA_BOTTOM_Y, so the water ahead stays in view
## (letra-clara; it kept the sign note's place over the rocks coming down before). It
## shows the run's promise and each island's line on this peer only. It never pauses or
## holds anything: the player moves and acts under it, and the interact prompt keeps clear of it. A
## page leaves by itself after its reading time (1 s plus 1 s per 15 characters), or at once on an
## interact press that has nothing else to do, which still reaches the game (la-primera-pagina: a press
## on what the prompt names, or that a note or a window takes, leaves the page). A page that `stays`
## leaves only by its reading time. Pages asked for while one shows wait their turn.
## la-pantalla-responde: the paper slides in from under the rows (at the foot of the screen, from below),
## a page that follows another is a sideways flick, and it slides out as a copy (HudGhost): the card
## itself is gone at once, as before.

signal page_shown(header: String, body: String)
## The last page left and nothing waits.
signal emptied

## The sign note's place: where the card sits at sea.
const POSITION: Vector2 = SignNote.POSITION
## letra-clara: at sea the card's bottom edge sits here, over the item card and effect lines.
const SEA_BOTTOM_Y: float = 300.0
## Ashore: under the objective row, which ends at y 42.
const UNDER_ROWS: Vector2 = Vector2(200.0, 44.0)
## The gap under the note label when the card sits below it.
const NOTE_GAP_PX: float = 2.0
## RunHud.AVOID_GROUP: what the interact prompt keeps clear of.
const AVOID_GROUP: StringName = &"hud_avoid"
const WIDTH: float = SignNote.WIDTH
const PADDING: Vector2 = SignNote.PADDING
const LINE_HEIGHT: float = SignNote.LINE_HEIGHT
## The gap between the header and the line, with the rule in it (lo-justo).
const GAP: float = 7.0
const RULE_DROP_PX: float = 2.0
const TEXT_WIDTH: float = SignNote.TEXT_WIDTH
## The most lines a page's text may take, so the card ends over the player's head; a data test holds every line to it.
const MAX_LINES: int = 7
const DISMISS_ACTION: StringName = &"interact"
## A press this soon after a page shows is the press that was already under way: it dismisses nothing.
const DISMISS_AFTER_S: float = 0.4
## la-pantalla-responde: the paper walks to a new place this near; a further one it leaves and enters.
const WALK_MAX_PX: float = 32.0

## en-alta-mar: while a cutter bears down (its HUD, asked by name) no page shows: the one on show steps
## aside with the time it has left, and comes back after.
## lo-justo: nor while a window the player opened lies where the page would be.
## la-primera-pagina: nor under a sign's note, wherever it lies: one paper at a time.
## primero-lo-que-pasa: nor over closed eyes, nor while they close or open.
var held: bool = false

# Pages waiting: {header, body, hold_s, low, stays, worded, headed}.
var _queue: Array[Dictionary] = []
var _showing: bool = false
var _left_s: float = 0.0
var _shown_s: float = 0.0
# The page showing sits at the foot of the screen (`show_page`).
var _low: bool = false
# la-primera-pagina: no press puts the page showing away.
var _stays: bool = false
# con-ojos-frescos: the words of the page on show as they came, before its rows were broken.
var _body: String = ""
# The run's first picture may still be on its way in; asked until it is not.
var _opening: bool = true
var _origin: Vector2 = UNDER_ROWS
# con-el-mando-en-la-mano: what writes the page on show again, and the device it was last written for.
var _worded: Callable = Callable()
# ultima-vuelta: and what writes its header again.
var _headed: Callable = Callable()
var _worded_for: InputLabels.Device = InputLabels.Device.KEYBOARD
## con-mando-y-teclas: a phone's glass and a real gamepad are one device with two names for its buttons.
var _worded_glass: bool = false
# lo-justo: the card's left edge, which follows its width.
var _left: float = UNDER_ROWS.x

@onready var card: PanelContainer = $Card
@onready var header_label: Label = $Header
@onready var rule: ColorRect = $Rule
@onready var text_label: Label = $Text


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_to_group(AVOID_GROUP)
	visible = false


## Shows `body` under `header` for its reading time (or `hold_s` when given), after any page
## already showing or waiting. `low` puts it at the foot of the screen, as at sea. `stays`: no press
## puts it away before that time. `worded`: writes the body again, for a page that names keys: it follows the
## player from the keyboard to the gamepad and back (con-el-mando-en-la-mano). ultima-vuelta: and to the language they
## choose, with `headed` for the header.
func show_page(header: String, body: String, hold_s: float = -1.0, low: bool = false, stays: bool = false, worded: Callable = Callable(), headed: Callable = Callable()) -> void:
	if body.is_empty():
		return
	_queue.append({"header": header, "body": body, "hold_s": hold_s if hold_s >= 0.0 else Libreta.reading_time(body), "low": low, "stays": stays, "worded": worded, "headed": headed})
	if not _showing:
		_next()


func is_showing() -> bool:
	return _showing


## The page on show: its header and its line ("" while hidden).
func header_shown() -> String:
	return header_label.text if _showing else ""


func text_shown() -> String:
	return _body if _showing else ""


## Seconds the page on show still has.
func time_left() -> float:
	return _left_s if _showing else 0.0


func waiting() -> int:
	return _queue.size()


func line_count() -> int:
	return text_label.get_line_count()


func card_rect() -> Rect2:
	return card.get_global_rect()


## The page on show leaves now; the next one, if any, shows.
func dismiss() -> void:
	if _showing:
		_next()


## ultima-vuelta: the player changed the language in the pause menu (RunHud.say_again): the page on show is written
## in the new one, and those waiting will be.
func say_again() -> void:
	if _showing:
		_lay_out(_header_now(header_label.text), _words_now(_body))


## Every page leaves: the one on show and those waiting (the run ended).
func clear() -> void:
	_queue.clear()
	if _showing:
		_next(false)


func _process(delta: float) -> void:
	if not _showing:
		return
	held = _is_held()
	var turned: bool = visible == held
	# primero-lo-que-pasa: before the dark it is gone at once: the picture that darkens would keep its copy half way.
	if turned and not (held and _is_dark()):
		_come_or_go(not held)
	visible = not held
	if held:
		return
	_shown_s += delta
	_left_s -= delta
	if _worded.is_valid() and (_worded_for != InputLabels.current or _worded_glass != TouchNames.glass()):
		_lay_out(header_label.text, _words_now(_body))
	_step_down()
	if _left_s <= 0.0:
		_next()
	elif origin() != _origin:
		_go_to_place(turned)


# la-pantalla-responde: the paper comes in from its side, or its copy leaves that way.
func _come_or_go(comes: bool) -> void:
	var side: Vector2 = Vector2.DOWN if _origin.y + card.size.y >= SEA_BOTTOM_Y - 0.5 else Vector2.UP
	if comes:
		HudPop.play(self, HudPop.SLIDE, side)
	else:
		HudGhost.leave(self, side)


# la-pantalla-responde: its place changed under it (the note label came over it, the bubble pushed it to
# the foot of the screen). `unseen`: it was not on show there, so it only comes in at the new one.
func _go_to_place(unseen: bool) -> void:
	var from: Vector2 = _origin
	var near: bool = from.distance_to(origin()) <= WALK_MAX_PX
	if not near and not unseen:
		_come_or_go(false)
	_lay_out(header_label.text, _body)
	if near and not unseen:
		HudPop.walk(self, HudPop.offset_of(self) + from - _origin)
	else:
		_come_or_go(true)


# The press is not taken: it still reaches the player, so the card never blocks play.
func _input(event: InputEvent) -> void:
	if not _showing or held or _stays or _shown_s < DISMISS_AFTER_S or event.is_echo() or not event.is_action_pressed(DISMISS_ACTION):
		return
	# primero-lo-que-pasa: nor is the press that got the player up, whoever heard it first.
	if not PlayerInput.woke_by(event) and not _press_is_taken():
		dismiss()


# la-primera-pagina: whether the press is for something else, which the HUD (asked by name) knows: the
# player worked, talked or closed a window, and was not done reading.
func _press_is_taken() -> bool:
	var hud: Node = get_parent()
	return hud != null and hud.has_method(&"press_is_taken") and hud.call(&"press_is_taken") == true


func _next(farewell: bool = true) -> void:
	var turned: bool = _showing and visible
	if _queue.is_empty():
		if farewell:
			_come_or_go(false)
		_showing = false
		visible = false
		emptied.emit()
		return
	var page: Dictionary = _queue.pop_front()
	_showing = true
	_left_s = page["hold_s"]
	_low = page["low"]
	_stays = page["stays"]
	_shown_s = 0.0
	_worded = page["worded"]
	_headed = page["headed"]
	var header: String = _header_now(page["header"])
	var body: String = _words_now(page["body"])
	_lay_out(header, body)
	_step_down()
	if origin() != _origin:
		_lay_out(header, body)
	held = _is_held()
	visible = not held
	if turned:
		HudPop.play(self, HudPop.POP, Vector2.RIGHT)
	else:
		_come_or_go(true)
	page_shown.emit(header, body)


# The page's words for the device in use now, in the language of now; `written` for a page nobody writes again.
func _words_now(written: String) -> String:
	_worded_for = InputLabels.current
	_worded_glass = TouchNames.glass()
	return _worded.call() as String if _worded.is_valid() else written


func _header_now(written: String) -> String:
	return _headed.call() as String if _headed.is_valid() else written


# dicho-a-tiempo: a page never covers what the player is saying: it goes to the foot of the screen the
# moment their bubble (the HUD's, asked by name) reaches it, and stays there until it leaves.
func _step_down() -> void:
	var hud: Node = get_parent()
	if _low or hud == null or not hud.has_method(&"local_bubble_rect"):
		return
	var bubble: Rect2 = hud.call(&"local_bubble_rect")
	_low = bubble.has_area() and bubble.intersects(card_rect())


# de-una-pantalla-a-otra: nor does one show while the run's first picture is still coming in.
func _is_held() -> bool:
	if _opening:
		_opening = ScreenFade.opens_over(self)
	if _opening:
		return true
	var hud: Node = get_parent()
	if hud == null:
		return false
	if hud.has_method(&"danger_called") and hud.call(&"danger_called") == true:
		return true
	if _is_dark():
		return true
	# lo-que-falta-por-decir: nor while the viewer lies on the ground or swims out at sea.
	if hud.has_method(&"viewer_in_trouble") and hud.call(&"viewer_in_trouble") == true:
		return true
	return hud.has_method(&"opened_over") and hud.call(&"opened_over", card_rect()) == true


# primero-lo-que-pasa: whether the viewer's eyes are closed or moving: a page is not drawn through who sleeps, and its
# time does not run with the night's.
func _is_dark() -> bool:
	var hud: Node = get_parent()
	return hud != null and hud.has_method(&"eyes_shut") and hud.call(&"eyes_shut") == true


## Where the card's top-left corner goes now: under the rows (and under the HUD's note label while
## that shows), or the sign note's place while the HUD it is on says the viewer rides a crossing
## (both asked by name).
func origin() -> Vector2:
	var hud: Node = get_parent()
	if hud == null:
		return Vector2(_left, under_y())
	if _low or hud.has_method(&"viewer_crossing_hud") and hud.call(&"viewer_crossing_hud") != null:
		# letra-clara: at sea what matters comes down from ahead, so the card sits low, its bottom
		# at SEA_BOTTOM_Y over the strip's lines, never over the water the rocks come through.
		# lo-justo: and over a notice that takes two rows.
		var bottom: float = SEA_BOTTOM_Y
		if hud.has_method(&"foot_y"):
			bottom = minf(bottom, float(hud.call(&"foot_y")) - NOTE_GAP_PX)
		return Vector2(_left, bottom - card.size.y)
	var label := hud.get(&"note_label") as Control
	if label != null and label.visible:
		return Vector2(_left, maxf(under_y(), label.get_global_rect().end.y + NOTE_GAP_PX))
	return Vector2(_left, under_y())


## The top of a page under the rows, with the letters of now.
static func under_y() -> float:
	return UNDER_ROWS.y + ObjectiveRow.drop_px()


# The header on one line, the text wrapped under it, the card as tall as both.
func _lay_out(header: String, body: String) -> void:
	_body = body
	var row: float = Letra.row_px()
	var wide: float = SignNote.snug_width(body, header)
	_left = SignNote.left_of(wide)
	Letra.dress(header_label)
	Letra.dress(text_label)
	header_label.text = header
	header_label.size = Vector2(wide, row)
	text_label.size = Vector2(wide, row)
	# con-ojos-frescos: a key's name is never broken ("[Palanca izq.]"), or it would not be drawn as a key.
	text_label.text = "\n".join(Letra.wrap(body, wide)) if body.contains("[") else body
	var text_height: float = Letra.text_px(maxi(text_label.get_line_count(), 1))
	card.size = Vector2(wide + 2.0 * PADDING.x, 2.0 * PADDING.y + row + GAP + text_height)
	# At sea the card stands on its bottom edge, so its place follows its height.
	_origin = origin()
	card.position = _origin
	header_label.position = _origin + PADDING
	rule.position = _origin + PADDING + Vector2(0.0, row + RULE_DROP_PX)
	rule.size = Vector2(wide, 1.0)
	text_label.size = Vector2(wide, text_height)
	text_label.position = _origin + PADDING + Vector2(0.0, row + GAP)
