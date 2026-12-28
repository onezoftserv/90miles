class_name SpeechBubble
extends Node2D
## A quick-chat phrase over its speaker (coop-networking "Quick chat"): a label above the
## player for SHOW_S, and the phrase's voice clip when one exists. Added as a child of the
## speaker's body by CoopSession, so it follows the player. Over a player it follows the head
## (art-pass "Head anchor"; design.md P6, P11): its label's bottom on the head anchor, or above the
## name tag's label while the tag shows, and 3 px above the hidden mark and the interact prompt
## when they show over the same player. Island signs speak through it too, at OFFSET.

const SHOW_S: float = 2.5
## Over a speaker that is not a player: the top of the 16×16 sign post.
const OFFSET: Vector2 = Vector2(0.0, -16.0)
## Space left above a mark or a prompt below it (HUD px).
const STACK_GAP_PX: float = 3.0
## The label is the HUD's own font, cream on a dark plate with a cream edge, so a spoken line reads
## over sand, sea and night alike (owner's playtest, 2026-12-11: the outlined 8 px text did not).
const PLATE: Color = Color(HudStyle.OUTLINE, 0.92)
const PLATE_EDGE: Color = HudStyle.CREAM
const PLATE_PAD: Vector2 = Vector2(3.0, 2.0)
## A line with no width of its own wraps at this many pixels.
const WRAP_PX: float = 160.0
## dos-a-la-vez: and at this many when its rows have no room anywhere: wider and lower.
const WIDE_PX: float = 256.0
## Room over the first row: a capital holds its accent inside its own row (letra-propia).
const TOP_ROOM_PX: float = 1.0
## lo-chiquito: room under the last row for the tails of its letters ("jaba"), clear of the plate's edge.
const FOOT_PX: float = 1.0
## A line stays at least this long for each glyph, so a long one can be read.
const READ_S_PER_GLYPH: float = 0.07
const READ_BASE_S: float = 1.5
## el-globo: the tail's rows under the plate, the pop-in's rise and time, and the fade at the end.
const TAIL_ROWS: int = 3
const POP_PX: float = 3.0
const POP_S: float = 0.1
const FADE_S: float = 0.25
## primera-vez: every bubble on screen, so a newer one can keep clear of the older ones.
const GROUP: StringName = &"speech_bubbles"
## lo-que-acaba-de-pasar: the meta of a bubble that says what to do about a danger: nothing covers it (AlbumKeeper).
const ORDER: StringName = &"order"
## primera-vez: the gap kept between two bubbles stacked on screen (screen px).
const CLEAR_GAP_PX: float = 2.0
## que-se-lea: the tail's room from the plate's side, when the plate has moved off a window.
const TAIL_ROOM_PX: float = 6.0
## lo-que-hace-el-de-al-lado: the most the plate goes up for the mark over somebody beside its speaker: a hold
## ring over a name tag, and the gaps between them.
const MARK_LIFT_PX: float = 28.0
## que-se-lea: under its speaker's feet the tail's tip is this far down (the speaker's own pixels), clear of
## the raft they stand on.
const UNDER_PX: float = 14.0
## que-se-lea: the side it hangs on is settled after this long; the HUD's pieces take a frame or two to
## find their own places. las-letras-en-su-sitio: and so are its rows, for as long as it lives: nobody reads a line
## that hops about its speaker and changes shape.
const SETTLE_S: float = 0.25
## las-letras-en-su-sitio: unless part of it could not be read for this long where it is, and all of it could on the
## other side.
const CUT_S: float = 0.5
## las-letras-en-su-sitio: over what hunts, and over a guard, the plate is this strong, and it goes there and back in
## so many steps of so many seconds.
const THIN: float = 0.3
const THIN_STEPS: int = 3
const THIN_STEP_S: float = 0.05
const THIN_OUTLINE_PX: int = 2
## la-pantalla-responde: a plate that has to move (the prompt came or went under it) walks at this speed,
## on its drawing only, and faster when the way is long, to be there in WALK_S.
const WALK_PX_PER_S: float = 240.0
const WALK_S: float = 0.1
## acaba-de-decirlo: the longest a line waits for the one before it to be read. Older news is not told.
const WAIT_MAX_S: float = 15.0
## acaba-de-decirlo: a line cut short after this much of its reading time was understood, and is not said again.
const MOSTLY_READ: float = 0.6
const LOOK_NAME: StringName = &"BodyLook"
const TAG_NAME: StringName = &"NameTag"


## acaba-de-decirlo: a line that waits until its speaker's bubble has been read.
class Waiting:
	extends RefCounted

	var text: String = ""
	var show_s: float = SHOW_S
	var left_s: float = WAIT_MAX_S
	## How long it was already up, before something cut it.
	var seen_s: float = 0.0
	## las-letras-en-su-sitio: it warns of a danger (the hurricane): no hunt holds it back.
	var warns: bool = false


## Set before the bubble enters the tree.
var text: String = ""
## The phrase's voice clip, or null while none has been recorded.
var voice: AudioStream = null
## Seconds it shows; a loudhailer line stays longer than a quick-chat phrase.
var show_s: float = SHOW_S
## acaba-de-decirlo: whether this line waited for its turn (CoopSession.say_in_turn): cut short, it is said again.
var in_turn: bool = false
## las-letras-en-su-sitio: whether it warns of a danger, and so is said again even with something hunting them.
var warns: bool = false
## acaba-de-decirlo: what its speaker says after it, the first asked first.
var after: Array[Waiting] = []
## acaba-de-decirlo: how long this same line was up before, when it is said again.
var seen_s: float = 0.0
var _left_s: float = SHOW_S
var _age_s: float = 0.0
## primera-vez: the order bubbles were made in; an older bubble keeps its place.
var _born: int = 0
static var _made: int = 0

## una-vuelta-mas: these are a friend's words, and there is no place on the picture to read them whole: the friend
## stands behind the meters, under the bag, or half off the view. Half a line read as litter, so none of it is
## drawn until there is room; its time runs meanwhile. A quick-chat phrase is then written beside them (PartyMarks).
var tucked: bool = false
## una-vuelta-mas: this player's own words, when the friends' that were up already leave them no room (four on a
## raft, all talking): they take their usual place, and the friends' move off them or go until there is room.
var first: bool = false
## lo-que-no-cupo: a phrase its speaker chose from the wheel ("¡Cuidao!"): it keeps its place against a thought.
var called: bool = false
## lo-que-no-cupo: called once the line has been on show here, whole, for long enough to be understood.
var when_read: Callable = Callable()

# que-se-lea: the plate hangs under the speaker, its tail up.
var _under: bool = false
# dos-a-la-vez: its rows are the wide ones; once they are, they stay.
var _wide: bool = false
var _most_px: float = WRAP_PX
# dos-a-la-vez: its usual height over the speaker, before it moves off anything.
var _over_y: float = 0.0
# la-pantalla-responde: where the plate was on the last frame, and how far behind its place it is drawn.
var _was_at: Vector2 = Vector2.INF
var _behind: Vector2 = Vector2.ZERO
var _walk_px_per_s: float = WALK_PX_PER_S
var _waits: bool = false
# primero-lo-que-pasa: something else has the word: it goes, read or not (`give_way`).
var _over: bool = false
# primero-lo-que-pasa: this peer's eyes are closed, closing or opening (RestKeeper.shuts_eyes), and for how long this
# line has waited for the light.
var _dark: bool = false
var _dark_s: float = 0.0
# lo-que-no-cupo: how long it has really been drawn here.
var _drawn_s: float = 0.0
# las-letras-en-su-sitio: how long part of it has not been readable where it stands; the steps it is see-through now,
# of THIN_STEPS, and the seconds since the last one.
var _cut_s: float = 0.0
var _loose: bool = false
# How far to the side of its speaker's middle it last found room.
var _aside_px: float = 0.0
var _thin: int = 0
var _thin_s: float = 0.0

@onready var label: Label = $Label
@onready var voice_player: AudioStreamPlayer2D = $Voice


func _ready() -> void:
	_made += 1
	_born = _made
	add_to_group(GROUP)
	position = OFFSET
	_left_s = maxf(show_s, read_s(text))
	Letra.dress(label)
	# que-se-lea: the night darkens the world, not what is said in it.
	var bright := CanvasItemMaterial.new()
	bright.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = bright
	label.use_parent_material = true
	label.add_theme_color_override(&"font_outline_color", HudStyle.OUTLINE)
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fit(WRAP_PX)
	_dark = RestKeeper.eyes_shut(CoopSession.of(self))
	refresh()
	_waits = ScreenFade.opens_over(self) or (_dark and _is_own())
	_come_up()


# It is seen and heard at once, or both wait (`_waits`).
func _come_up() -> void:
	visible = not _waits and not _dark and not tucked
	if not _waits and voice != null:
		voice_player.stream = voice
		voice_player.play()


## lo-justo: as wide as its words, in even rows at most `most_px` wide, centred over the speaker.
func fit(most_px: float) -> void:
	_most_px = most_px
	_wide = false
	_lay(most_px)


func _lay(most_px: float) -> void:
	var width: float = Letra.label_px(text, most_px)
	# The width first, so the label counts its rows at it before its height is set.
	label.size.x = width
	label.custom_minimum_size.x = width
	label.size = Vector2(width, _height_for(width))
	# Its last row stays where a short line's is: a long one grows upwards, off its speaker.
	label.position = Vector2(-roundf(width / 2.0), -label.size.y)


# la-mar-dibujada: as tall as its rows at `width` and no taller. The label itself only counts them a frame
# later, and would keep the height its words took at the scene's own, narrower width: empty rows on top.
func _height_for(width: float) -> float:
	var font: Font = label.get_theme_font(&"font")
	var font_size: int = label.get_theme_font_size(&"font_size")
	var breaks: int = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	var drawn: float = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, -1, breaks).y
	var rows: int = maxi(roundi(drawn / font.get_height(font_size)), 1)
	return rows * font.get_height(font_size) + (rows - 1) * label.get_theme_constant(&"line_spacing") + TOP_ROOM_PX


func _process(delta: float) -> void:
	# el-sueno-cunde: a dead host reads it while the living sleep and their world races.
	var real_s: float = EarClock.s(delta)
	_dark = RestKeeper.eyes_shut(CoopSession.of(self))
	if _dark and _is_own():
		_wait_for_the_light(real_s)
		return
	# de-una-pantalla-a-otra: a line said while the run's first picture is still coming in waits for it.
	if _waits:
		_waits = ScreenFade.opens_over(self)
		if not _waits:
			# primero-lo-que-pasa: what stands there now (the prompt) may have come while it waited.
			refresh()
		_come_up()
		return
	_age_s += real_s
	var under: bool = _under
	refresh()
	_mind_the_cut(real_s)
	if _under != under:
		# las-letras-en-su-sitio: on its speaker's other side it is there at once: on its way it would cross them.
		_was_at = Vector2.INF
		_behind = Vector2.ZERO
	_walk(real_s)
	if visible:
		_drawn_s += real_s
		if when_read.is_valid() and _drawn_s >= read_s(text) * MOSTLY_READ:
			when_read.call()
			when_read = Callable()
	_thin_out(real_s)
	_left_s -= real_s
	modulate.a = clampf(_left_s / FADE_S, 0.0, 1.0)
	for waiting: Waiting in after:
		waiting.left_s -= real_s
	after = after.filter(func(waiting: Waiting) -> bool: return waiting.left_s > 0.0)
	if not after.is_empty() and is_read():
		var session := CoopSession.of(self)
		if session != null:
			session.say_next(get_parent() as Node2D)
			return
	if _left_s <= 0.0:
		queue_free()


# primero-lo-que-pasa: over closed eyes, and in the dark that comes and goes with them, the sleeper and the lines over it
# are what is read: they were drawn through the words. What this player was saying as they lay down is over, unless it
# warns and nobody has understood it yet; that, and what they would say meanwhile, waits for the light, no longer than any
# line waits its turn. (A friend's words only go unseen: their time runs.)
func _wait_for_the_light(real_s: float) -> void:
	visible = false
	# With the light it is where it belongs by then, and walks there from nowhere.
	_was_at = Vector2.INF
	_behind = Vector2.ZERO
	_dark_s += real_s
	for waiting: Waiting in after:
		waiting.left_s -= real_s
	after = after.filter(func(waiting: Waiting) -> bool: return waiting.left_s > 0.0)
	var waits: bool = _waits or (warns and not is_understood())
	if waits and _dark_s < WAIT_MAX_S:
		return
	var session := CoopSession.of(self)
	if session != null and not after.is_empty():
		in_turn = false
		session.say_next(get_parent() as Node2D)
	if not is_queued_for_deletion():
		queue_free()


# The drawing goes to the plate's new place instead of jumping there. Steps as small as the head's own
# bob are closed in the frame they come. How far a friend is drawn from their body is no move of the plate's.
func _walk(delta: float) -> void:
	var speaker := get_parent() as PlayerBody
	var at: Vector2 = position + label.position - (PlayerLook.off_of(speaker) if speaker != null else Vector2.ZERO)
	if _was_at != Vector2.INF and _age_s > POP_S:
		var before: Vector2 = _behind
		_behind += _was_at - at
		if before == Vector2.ZERO or _behind.length() > before.length():
			_walk_px_per_s = maxf(WALK_PX_PER_S, _behind.length() / WALK_S)
		_behind = _behind.move_toward(Vector2.ZERO, _walk_px_per_s * delta)
	_was_at = at
	label.offset_transform_enabled = _behind.round() != Vector2.ZERO
	label.offset_transform_position = _behind.round()


## The seconds it takes to read `line`.
static func read_s(line: String) -> float:
	return READ_BASE_S + READ_S_PER_GLYPH * line.length()


## How long it has been up, with the times before it was cut.
func up_s() -> float:
	return seen_s + _age_s


## acaba-de-decirlo: whether it has been up long enough to be read (primero-lo-que-pasa: or has given way).
func is_read() -> bool:
	return _over or _age_s >= read_s(text)


## primero-lo-que-pasa: what is happening goes before this line: it fades now, and whatever has the word may be said at
## once. Returns what is still to be said for it: itself, if it waited its turn and nobody has understood it, and what
## waited behind it.
func give_way() -> Array[Waiting]:
	if in_turn and not is_understood():
		say_after(text, show_s, true, up_s(), warns)
	var still_to_say: Array[Waiting] = after
	after = []
	in_turn = false
	_over = true
	_left_s = minf(_left_s, FADE_S)
	return still_to_say


## acaba-de-decirlo: whether it has been up long enough, all its times together, to be understood.
func is_understood() -> bool:
	return up_s() >= read_s(text) * MOSTLY_READ


## acaba-de-decirlo: `line` is said once this one has been read. One that is said again (`first`) goes before the
## others, with how long it was already up.
func say_after(line: String, seconds: float, first: bool = false, seen: float = 0.0, warning: bool = false) -> void:
	var waiting := Waiting.new()
	waiting.seen_s = seen
	waiting.warns = warning
	waiting.text = line
	waiting.show_s = seconds
	if first:
		after.push_front(waiting)
	else:
		after.append(waiting)


## el-globo: pixels the bubble is still below its place as it pops in (POP_PX on its first frame,
## 0 after POP_S), in whole pixels.
func pop_px() -> float:
	return roundf(POP_PX * (1.0 - clampf(_age_s / POP_S, 0.0, 1.0)))


func _draw() -> void:
	if label == null or label.text.is_empty():
		return
	var plate: Rect2 = _plate()
	draw_set_transform(_behind.round())
	# lo-justo: its corners cut by a pixel, as the HUD's own windows are.
	var inner: Rect2 = plate.grow(-1.0)
	var fill := Color(PLATE, PLATE.a * thinness())
	draw_rect(inner, fill)
	for y: float in [plate.position.y, inner.end.y]:
		draw_rect(Rect2(inner.position.x, y, inner.size.x, 1.0), PLATE_EDGE)
	for x: float in [plate.position.x, inner.end.x]:
		draw_rect(Rect2(x, inner.position.y, 1.0, inner.size.y), PLATE_EDGE)
	# el-globo: a tail under the plate's middle points at the speaker (DST's speech sits over the
	# head; the tail says whose line it is when two players stand close). que-se-lea: it stays over the
	# speaker when the plate has moved aside.
	draw_set_transform(Vector2(0.0, roundf(_behind.y)))
	var edge: float = plate.position.y if _under else plate.end.y - 1.0
	var down: float = -1.0 if _under else 1.0
	for row: int in TAIL_ROWS:
		var half: float = float(TAIL_ROWS - 1 - row)
		draw_rect(Rect2(-half - 1.0, edge + down * row, half * 2.0 + 3.0, 1.0), PLATE_EDGE)
		draw_rect(Rect2(-half, edge + down * row, half * 2.0 + 1.0, 1.0), fill)
	draw_rect(Rect2(0.0, edge + down * TAIL_ROWS, 1.0, 1.0), PLATE_EDGE)


## las-letras-en-su-sitio: how strong the plate is drawn now, from 1 to THIN. The night is open behind its words, so in
## the dark it stays as strong as that is: what hunts is seen as well as it would be beside it, not in a window of day.
func thinness() -> float:
	if _thin == 0:
		return 1.0
	var night := NightDarkness.of(CoopSession.of(self))
	return lerpf(1.0, maxf(THIN, night.level if night != null else 0.0), float(_thin) / float(THIN_STEPS))


# las-letras-en-su-sitio: a line lies over the dog that is about to jump, and what it does is the one thing to see.
func _thin_out(delta: float) -> void:
	_thin_s += delta
	if _thin_s < THIN_STEP_S - 0.001:
		return
	_thin_s = 0.0
	_thin = clampi(_thin + (1 if covers_a_hunt() or covers_you() else -1), 0, THIN_STEPS)
	# With so little behind them the words need an edge of their own.
	label.add_theme_constant_override(&"outline_size", THIN_OUTLINE_PX if _thin > 0 else 0)


## las-letras-en-su-sitio: whether it is drawn over an animal in a hunt or over a guard now.
func covers_a_hunt() -> bool:
	return is_visible_in_tree() and Hunt.is_under(CoopSession.of(self), plate_rect())


## nada-te-tapa: whether a friend says it and it is drawn over this screen's own player, who works right under it: the
## words are read and the hands are seen.
func covers_you() -> bool:
	if not is_visible_in_tree() or not _is_a_friends():
		return false
	var hud: InteractPrompt = _hud_prompt()
	if not hud.body.is_visible_in_tree() or hud.body.left_island:
		return false
	var plate: Rect2 = plate_rect()
	var from: Vector2 = hud.to_hud.call(plate.position)
	return Rect2(from, (hud.to_hud.call(plate.end) as Vector2) - from).intersects(hud.body_rect(hud.body))


# las-letras-en-su-sitio: a plate that has settled keeps its side and its rows. Only one that has been cut for a while,
# by a window or the picture's edge, looks for a place on the other side, and takes it if all of it can be read there;
# with none there either, for one in fewer rows.
func _mind_the_cut(delta: float) -> void:
	if not _settled() or _is_whole():
		_cut_s = 0.0
		return
	_cut_s += delta
	if _cut_s < CUT_S:
		return
	_cut_s = 0.0
	if tucked:
		# It is not drawn: it looks for a place as a new one does.
		_loose = true
		_find_shape()
		_loose = false
		return
	var was_under: bool = _under
	var aside: float = _aside_px
	if _is_whole_on(not was_under) or _fits_in_fewer_rows():
		return
	_under = was_under
	_aside_px = aside
	_stand_clear()


func _is_whole_on(under: bool) -> bool:
	_under = under
	_stand_clear()
	return _is_whole()


# el-letrero-vacio: with large letters the sea's own line has two rows, and hung over the first row of what the rider
# said, with no room for as many rows on either side. In wider and fewer rows it is read: once, and it stays so.
func _fits_in_fewer_rows() -> bool:
	if _wide:
		return false
	var under: bool = not _under
	var tall: float = label.size.y
	_lay(maxf(_most_px, WIDE_PX))
	_wide = label.size.y < tall and (_is_whole_on(under) or _is_whole_on(not under))
	if _wide:
		# It is another shape: on its way there it would slide out of itself.
		_was_at = Vector2.INF
		_behind = Vector2.ZERO
	else:
		_lay(_most_px)
	return _wide


func _settled() -> bool:
	return _age_s > SETTLE_S and not _loose


## Places the bubble over its speaker now, then above any older bubble it would cover. dos-a-la-vez: where
## part of it would not be read, it tries again in wider and fewer rows, and keeps them if that is enough.
func refresh() -> void:
	queue_redraw()
	_find_place()
	# te-llevan-preso: whoever the guard is taking is not where their body waits. hasta-la-lancha: and in La captura's scene
	# what any player says is on a plate (PartyMarks), so the dead have no bubble there either.
	var speaker := get_parent() as PlayerBody
	tucked = (speaker != null and (speaker.led_away or _in_the_scene())) or (_is_a_friends() and not _is_whole())
	visible = not tucked and not _dark and not _waits


func _in_the_scene() -> bool:
	var session := CoopSession.of(self)
	return session != null and session.capture != null and session.capture.playing


func _find_place() -> void:
	_find_shape()
	if first or _is_whole() or not _is_own():
		return
	var friends: Array[SpeechBubble] = _older().filter(func(other: SpeechBubble) -> bool: return other._gives_way())
	if friends.is_empty():
		return
	first = true
	_find_shape()
	# They stood where this one stands now: they move in the same picture.
	for other: SpeechBubble in friends:
		other.refresh()


func _find_shape() -> void:
	_stand_clear()
	if _wide or _settled() or _is_whole():
		return
	var tall: float = label.size.y
	_lay(maxf(_most_px, WIDE_PX))
	if label.size.y < tall:
		_stand_clear()
		_wide = _is_whole()
	if not _wide:
		_lay(_most_px)
		_stand_clear()


func _stand_clear() -> void:
	_place()
	_over_y = position.y
	_clear_windows()
	_clear_older()
	_find_room()


## primera-vez: the plate (tail included) where it is drawn on screen.
func screen_rect() -> Rect2:
	var plate: Rect2 = _plate().grow_individual(0.0, TAIL_ROWS if _under else 0, 0.0, 0 if _under else TAIL_ROWS)
	return get_global_transform_with_canvas() * plate


## por-encima-de-lo-dicho: the plate alone where it is drawn on screen, without its tail's rows. las-letras-en-su-sitio:
## on its way to its place too (`_walk`): the night opens where this says.
func plate_rect() -> Rect2:
	var drawn: Rect2 = _plate()
	drawn.position += _behind.round()
	return get_global_transform_with_canvas() * drawn


## The tail on screen: its middle, where it leaves the plate, and how far it goes on (less than 0: up).
func tail_shape() -> Vector3:
	var drawn: Rect2 = plate_rect()
	var tail: Rect2 = get_global_transform_with_canvas() * Rect2(0.0, 0.0, 1.0, TAIL_ROWS)
	return Vector3(tail.get_center().x, drawn.position.y if _under else drawn.end.y, -tail.size.y if _under else tail.size.y)


# The plate round the words, without its tail, in the bubble's own pixels.
func _plate() -> Rect2:
	return Rect2(label.position, label.size).grow_individual(PLATE_PAD.x, PLATE_PAD.y, PLATE_PAD.x, PLATE_PAD.y + FOOT_PX)


# que-se-lea: near the map's edge the camera stops, the speaker walks on, and the plate went under the
# meters' window with the first words of the line; at sea it went under the crossing's bar and its line.
# The plate moves aside, clear of the HUD's windows and the picture's edge, as far as its tail can still
# stand over the speaker. With no room there it hangs under the speaker, and once there it stays while
# there is room; with none there either it keeps its usual place.
func _clear_windows() -> void:
	if label == null or not is_inside_tree():
		return
	label.position.x = -roundf(label.size.x / 2.0)
	var hud: InteractPrompt = _hud_prompt()
	if hud == null:
		return
	var windows: Array[Rect2] = hud.words_avoid.call()
	if _settled():
		# With no room beside the windows it stands where it did.
		var aside: float = _aside_px
		if _stand(hud, windows, _under):
			_aside_px = label.position.x + roundf(label.size.x / 2.0)
		else:
			label.position.x = aside - roundf(label.size.x / 2.0)
		return
	for under: bool in [false, true]:
		if _stand(hud, windows, under):
			_aside_px = label.position.x + roundf(label.size.x / 2.0)
			return
	_aside_px = 0.0
	_under = false
	position.y = _over_y


# dos-a-la-vez: two friends who speak at once at sea: the newer line went up, clear of the older one, and
# ended behind the crossing's bar and its line. Where the older ones have pushed the plate under a window
# or off the picture, it stands on the speaker's other side, clear of them all; with no room there either
# it stays where it was pushed.
func _find_room() -> void:
	if label == null or not is_inside_tree():
		return
	var older: Array[SpeechBubble] = _older()
	if older.is_empty() or _is_whole():
		return
	var hud: InteractPrompt = _hud_prompt()
	var windows: Array[Rect2] = hud.words_avoid.call()
	var was := Vector2(label.position.x, position.y)
	var was_under: bool = _under
	var said: Array[Rect2] = []
	for other: SpeechBubble in older:
		said.append(other._hud_rect(hud).grow(CLEAR_GAP_PX - 0.5))
	windows.append_array(said)
	# The prompt hangs under a rider too, and is drawn over what is said.
	var prompt: Rect2 = hud.prompt_rect() if hud.visible else Rect2()
	if prompt.has_area():
		said.append(prompt.grow(CLEAR_GAP_PX - 0.5))
	for under: bool in [not was_under, was_under]:
		if _stand(hud, windows, under) or (under and _go_below(hud, windows, said)):
			return
	_under = was_under
	label.position.x = was.x
	position.y = was.y


# lo-que-no-cupo: under the speaker somebody else's words hang already: it goes on below them, as a newer line goes up
# over the older ones; false with no room there.
func _go_below(hud: InteractPrompt, windows: Array[Rect2], said: Array[Rect2]) -> bool:
	var taken: Array[Rect2] = windows + said
	label.position.x = -roundf(label.size.x / 2.0)
	for _pass: int in said.size():
		var mine: Rect2 = _hud_rect(hud)
		var px: float = mine.size.x / (label.size.x + PLATE_PAD.x * 2.0)
		var foot: float = mine.position.y
		for theirs: Rect2 in said:
			if theirs.intersects(mine):
				foot = maxf(foot, theirs.end.y)
		if px <= 0.0 or foot <= mine.position.y:
			break
		position.y += ceilf((foot - mine.position.y) / px)
	return _step_aside(hud, taken)


# Said by a player who is not this HUD's own: this player's words, and what the people of the island say, stay.
func _is_a_friends() -> bool:
	var speaker: PlayerBody = _speaker()
	var hud: InteractPrompt = _hud_prompt() if speaker != null and is_inside_tree() else null
	return hud != null and is_instance_valid(hud.body) and hud.body != speaker


func _is_own() -> bool:
	var hud: InteractPrompt = _hud_prompt()
	return hud != null and is_instance_valid(hud.body) and hud.body == _speaker()


# Whether it makes room for this player's own words when both cannot be read.
func _gives_way() -> bool:
	return _is_a_friends() and not called


# Whose words these are: the player they stand over, or the dead one whose crab says them.
func _speaker() -> PlayerBody:
	var crab := get_parent() as CangrejoLook
	if crab != null:
		return crab.player if is_instance_valid(crab.player) else null
	return get_parent() as PlayerBody


# dos-a-la-vez: whether all of the plate is in the picture and clear of the HUD's windows, as it stands. True
# where there is no HUD.
func _is_whole() -> bool:
	var hud: InteractPrompt = _hud_prompt() if label != null and is_inside_tree() else null
	if hud == null:
		return true
	var mine: Rect2 = _hud_rect(hud)
	if not Rect2(Vector2.ZERO, hud.get_viewport_rect().size).grow(0.5).encloses(mine):
		return false
	var windows: Array[Rect2] = hud.words_avoid.call()
	return not windows.any(func(window: Rect2) -> bool: return window.intersects(mine))


# Stands the plate over its speaker, or hangs it under them, clear of `windows`; false with no room there.
# dos-a-la-vez: the interact prompt hangs under a rider too, and is drawn over what is said: a plate it
# would cover goes on below it.
func _stand(hud: InteractPrompt, windows: Array[Rect2], under: bool) -> bool:
	# las-letras-en-su-sitio: only `_mind_the_cut` takes a settled plate to its speaker's other side.
	if _settled() and under != _under:
		return false
	_under = under
	label.position.x = -roundf(label.size.x / 2.0)
	# camina-parejo: under the figure, not under the body (_over_y has it already).
	var speaker := get_parent() as PlayerBody
	var figure_y: float = PlayerLook.off_of(speaker).y if speaker != null else 0.0
	position.y = figure_y + UNDER_PX + TAIL_ROWS + PLATE_PAD.y - label.position.y if under else _over_y
	var prompt: Rect2 = hud.prompt_rect() if under and hud.visible else Rect2()
	if not prompt.has_area():
		return _step_aside(hud, windows)
	var taken: Array[Rect2] = windows.duplicate()
	taken.append(prompt)
	if _step_aside(hud, taken):
		return true
	var mine: Rect2 = _hud_rect(hud)
	var px: float = mine.size.x / (label.size.x + PLATE_PAD.x * 2.0)
	if px <= 0.0 or not mine.intersects(prompt):
		return false
	position.y += ceilf((prompt.end.y + CLEAR_GAP_PX - mine.position.y) / px)
	return _step_aside(hud, taken)


# Moves the plate sideways to the nearest place clear of `windows` and the picture's sides; false, and
# not moved, when there is none its tail can reach the speaker from.
func _step_aside(hud: InteractPrompt, windows: Array[Rect2]) -> bool:
	var view: Vector2 = hud.get_viewport_rect().size
	var mine: Rect2 = _hud_rect(hud)
	var px: float = mine.size.x / (label.size.x + PLATE_PAD.x * 2.0)
	if px <= 0.0:
		return true
	var most: float = label.size.x / 2.0 + PLATE_PAD.x - TAIL_ROOM_PX
	var ways: Array[float] = [0.0, -mine.position.x, view.x - mine.end.x]
	for window: Rect2 in windows:
		if window.position.y < mine.end.y and window.end.y > mine.position.y:
			ways.append(window.end.x + CLEAR_GAP_PX - mine.position.x)
			ways.append(window.position.x - CLEAR_GAP_PX - mine.end.x)
	ways.sort_custom(func(a: float, b: float) -> bool: return absf(a) < absf(b))
	for way: float in ways:
		if absf(way) / px > most:
			return false
		var there := Rect2(mine.position + Vector2(way, 0.0), mine.size)
		if there.position.x < -0.5 or there.end.x > view.x + 0.5 or there.position.y < -0.5 or there.end.y > view.y:
			continue
		if not windows.any(func(window: Rect2) -> bool: return window.intersects(there)):
			label.position.x += signf(way) * ceilf(absf(way) / px)
			return true
	return false


# The interact prompt of the HUD this bubble is seen under: it knows the windows and the world's place
# in them. Null without one (a bare test scene, a speaker outside a session).
func _hud_prompt() -> InteractPrompt:
	var mine: CoopSession = CoopSession.of(self)
	for node: Node in get_tree().get_nodes_in_group(InteractPrompt.GROUP):
		var prompt := node as InteractPrompt
		if prompt != null and mine != null and prompt.session == mine:
			return prompt
	return null


# The plate where the HUD draws it.
func _hud_rect(hud: InteractPrompt) -> Rect2:
	var drawn: Rect2 = screen_rect()
	var from: Vector2 = hud.to_hud.call(drawn.position)
	return Rect2(from, (hud.to_hud.call(drawn.end) as Vector2) - from)


# primera-vez (first-time player review, 2026-12-12): two speakers' lines drawn on top of each other
# could not be read (the player's thought over the coast guard's loudhailer). The newer bubble moves
# up, clear of every older one it covers; the older stays where it was, over its speaker.
func _clear_older() -> void:
	if label == null or not is_inside_tree():
		return
	var scale_y: float = absf(get_global_transform_with_canvas().get_scale().y)
	if scale_y <= 0.0:
		return
	var older: Array[SpeechBubble] = _older()
	# Each move can land on another older bubble, or under the prompt; a few passes settle any pile seen in play.
	for _pass: int in older.size() * 2:
		var moved: bool = false
		var mine: Rect2 = screen_rect()
		for other: SpeechBubble in older:
			var theirs: Rect2 = other.screen_rect()
			if mine.intersects(theirs):
				if _under:
					position.y += (theirs.end.y - mine.position.y + CLEAR_GAP_PX) / scale_y
				else:
					position.y -= (mine.end.y - theirs.position.y + CLEAR_GAP_PX) / scale_y
				mine = screen_rect()
				moved = true
		if not moved:
			return
		_over_prompt()


# dos-lineas: lifted clear of what a friend is saying, the plate can end under the prompt of something farther up (a
# palm behind them both): the prompt is drawn over the words, so they go on over it. lo-que-no-cupo: or on below it.
func _over_prompt() -> void:
	var hud: InteractPrompt = _hud_prompt()
	if hud == null or not hud.visible:
		return
	var mine: Rect2 = _hud_rect(hud)
	var prompt: Rect2 = hud.prompt_rect()
	var px: float = mine.size.x / (label.size.x + PLATE_PAD.x * 2.0)
	if px > 0.0 and mine.intersects(prompt):
		position.y += ceilf((prompt.end.y - mine.position.y + CLEAR_GAP_PX) / px) if _under else -ceilf((mine.end.y - prompt.position.y + CLEAR_GAP_PX) / px)


func _older() -> Array[SpeechBubble]:
	var others: Array[SpeechBubble] = []
	var own_first: bool = first
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other := node as SpeechBubble
		if other == null or other == self or other.label == null or not other.visible:
			continue
		others.append(other)
		own_first = own_first or other.first
	# One order for all, or three would chase each other round. While this player's own words are `first`, a friend's
	# thought comes after everything else: also after what the people of the island say (a guard's "¡Alto!" is a danger).
	return others.filter(func(other: SpeechBubble) -> bool:
		if own_first and other._gives_way() != _gives_way():
			return _gives_way()
		return other._born < _born)


func _place() -> void:
	var player := get_parent() as PlayerBody
	if player == null:
		# el-letrero-vacio: over a dead friend's crab, and over the name it wears: whose words they are.
		var crab := get_parent() as CangrejoLook
		position = Vector2(0.0, (crab.drawn_rect().position.y - TAIL_ROWS - FOOT_PX if crab != null else OFFSET.y) + pop_px())
		return
	var look := player.get_node_or_null(NodePath(LOOK_NAME)) as BodyLook
	# se-te-ve-en-el-cuerpo: over the figure of one who is dragged, or the tail pointed at whoever drags them.
	var off: Vector2 = PlayerLook.off_of(player)
	var bottom: float = (look.head_anchor_y() if look != null else OFFSET.y) + off.y
	var tag := player.get_node_or_null(NodePath(TAG_NAME)) as NameTag
	if tag != null and tag.visible and tag.label != null:
		bottom = minf(bottom, tag.position.y + tag.label.position.y)
	# The HUD's pieces over the same player, below the bubble (design.md P11).
	for node: Node in get_tree().get_nodes_in_group(BodyMarks.GROUP):
		var marks := node as BodyMarks
		if marks != null and marks.has_marker(player):
			bottom = minf(bottom, _from_hud(player, marks.to_hud, marks.marker_rect(player).position.y - STACK_GAP_PX))
	for node: Node in get_tree().get_nodes_in_group(InteractPrompt.GROUP):
		var prompt := node as InteractPrompt
		if prompt != null and prompt.visible and (prompt.over_player() == player or _in_the_way(player, prompt.to_hud, prompt.prompt_rect(), bottom)):
			bottom = minf(bottom, _from_hud(player, prompt.to_hud, prompt.prompt_rect().position.y - STACK_GAP_PX - PLATE_PAD.y))
	for node: Node in get_tree().get_nodes_in_group(BodyMarks.GROUP):
		if node is BodyMarks:
			bottom = _over_marks(player, node as BodyMarks, bottom)
	position = Vector2(off.x, bottom - TAIL_ROWS - FOOT_PX - (label.position.y + label.size.y) + pop_px())


# lo-que-hace-el-de-al-lado: the bubble's bottom, clear of the marks over whoever stands beside the speaker (a
# friend's hold ring was drawn on the words). One mark's height and no more: over somebody standing farther
# up the picture it would leave its own speaker.
func _over_marks(player: PlayerBody, marks: BodyMarks, bottom: float) -> float:
	var clear: float = bottom
	for rect: Rect2 in marks.marker_rects():
		var above: float = _from_hud(player, marks.to_hud, rect.position.y - STACK_GAP_PX - PLATE_PAD.y)
		if bottom - above <= MARK_LIFT_PX and _in_the_way(player, marks.to_hud, rect, bottom):
			clear = minf(clear, above)
	return clear


# Whether `rect`, a piece of the HUD over something else, lies where the bubble would be drawn with its
# bottom at `bottom` (the player's own pixels): the bubble then goes above it instead of under it.
func _in_the_way(player: PlayerBody, to_hud: Callable, rect: Rect2, bottom: float) -> bool:
	var canvas: Transform2D = player.get_global_transform_with_canvas()
	var centre: Vector2 = to_hud.call(canvas * Vector2(PlayerLook.off_of(player).x, bottom))
	var mine := Rect2(centre.x - label.size.x / 2.0 - PLATE_PAD.x, centre.y - label.size.y - PLATE_PAD.y - FOOT_PX, label.size.x + PLATE_PAD.x * 2.0, label.size.y + PLATE_PAD.y * 2.0 + FOOT_PX)
	return mine.intersects(rect)


# A HUD y as a y in `player`'s own pixels, through `to_hud` (the world view's mapping, which only
# moves and scales).
static func _from_hud(player: PlayerBody, to_hud: Callable, hud_y: float) -> float:
	var canvas: Transform2D = player.get_global_transform_with_canvas()
	var top: float = (to_hud.call(canvas * Vector2.ZERO) as Vector2).y
	var below: float = (to_hud.call(canvas * Vector2.DOWN) as Vector2).y
	if is_equal_approx(top, below):
		return hud_y - top
	return (hud_y - top) / (below - top)
