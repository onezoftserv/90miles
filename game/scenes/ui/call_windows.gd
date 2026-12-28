class_name CallWindows
extends Control
## art-guardacostas D6 (spec "Call windows"): the loudhailer's lines and the squad's calls, each in a
## small dark window of the HUD over its speaker, in the letters the player asked for (Letra). The session's `call_shown`
## signal brings each call; a window holds at most MAX_ROWS rows of TEXT_PX pixels, wrapped at
## words, and stays `show_s` seconds. Each frame a window is placed from its speaker's canvas position
## mapped into the HUD (`to_hud`): its bottom TAIL_PX over the speaker's top, centred, at whole pixels;
## kept EDGE_PX inside the view and above the bottom band (BOTTOM_Y); moved down under a top HUD window
## or up over the prompt or the local player's figure it would cover (`avoid`); stacked above an earlier window it would overlap. A
## 3 px tail points at the speaker, from the nearest edge when the speaker is off screen. A new call
## from the same speaker replaces its old one; a freed speaker's call goes. The window uses its own
## theme variation (VARIATION), not one of RunHud.HUD_PANELS, so the interact prompt never dodges a
## call. It reads the speakers' positions and draws; it never writes game state. Quick chat and signs
## keep their world speech bubbles.
## letra-entera: a player away from the island (at sea, or waiting on the next shore) gets no window of a
## speaker on it, and those on show close as they leave. lo-que-hay-aqui: but for a companion's: whoever stays
## behind calls out as the party puts to sea, and that is read whole, where it was, with no tail.
## se-habla-a-bordo: a companion aboard a crossing is heard by its riders alone (`hears`), and its window
## goes under the vessel (`place_under`), out to the side it sits on, with the tail up: whatever comes at
## the riders comes from the north and the sides, and the words never cover it, nor what the prompt says.
## las-letras-en-su-sitio: a window over the island keeps off the players, the guards and their boats too (`bodies`):
## over its speaker, beside or under them, whichever is nearest and covers nobody (`place_off`), and it keeps that
## place beside its speaker for as long as it covers nobody there. The call of a speaker who is off the screen has one
## place, at the top in the middle under the rows (`place_far`), so nothing that happens at an edge is under it.

enum Side { BOTTOM, TOP, LEFT, RIGHT, NONE }

## The window's theme variation: the `window_thin` stylebox with content margins 4/1/4/1.
const VARIATION: StringName = &"HudCall"
const TEXT_PX: float = 160.0
## tambien-en-grande: the same with large letters, half as wide again.
const LARGE_TEXT_PX: float = 240.0
const MAX_ROWS: int = 4
## The space between the window and its speaker, which the tail fills.
const TAIL_PX: float = 3.0
## How far inside the view a window stays.
const EDGE_PX: float = 2.0
## A window's bottom never goes below this (the bottom band starts under it).
const BOTTOM_Y: float = 326.0
const VIEW: Vector2 = Vector2(640.0, 360.0)
## A rect whose middle is above this is a top window: a window it covers moves down under it; any other
## (the prompt, the local player's figure) it moves up over.
const TOP_BAND_Y: float = 120.0
## A call stays at least this long.
const MIN_S: float = 3.0
## la-voz-espera: a call said while the shell's fade covers this peer's picture starts its time when the
## picture is back, or this long after it was said: whoever sleeps through it wakes to no old news.
const COVER_WAIT_S: float = 3.0
## Characters read per second, after the first second.
const READ_CHARS_PER_S: float = 15.0
## The tail's colour: the window's own dark fill (#222034).
const TAIL_COLOR: Color = HudStyle.OUTLINE
## se-habla-a-bordo: how far in from the speaker's middle a window at sea starts.
const SEA_REACH_PX: float = 8.0
## The node that draws the companions aboard a crossing (CrossingCompanionsLook), found by its group.
const SEA_SPEAKERS_GROUP: StringName = &"sea_speakers"
## las-letras-en-su-sitio: the height of the place of whoever is off the screen: a boss's bar's, under the rows.
const FAR_Y: float = BossBar.TOP_PX
## A speaker is off the screen this far out of it, and back on it this far in, so its window never goes to and fro.
const FAR_OUT_PX: float = 4.0
const FAR_IN_PX: float = 12.0
## How far from its speaker's middle the near edge of a window beside them is.
const BESIDE_PX: float = 8.0
## A window that covers somebody wherever it goes looks for a better place this often.
const LOOK_AGAIN_S: float = 0.25
## A speaker's top over its origin when its look gives none.
const DEFAULT_TOP_Y: float = -16.0

## The run's session, or null.
var session: CoopSession = null
## The peer whose HUD this is (0: the session's own).
var local_peer: int = 0
## Maps a point of the world's canvas (the world view's own pixels, camera applied) into the HUD.
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## The HUD rects a window keeps clear of: the top windows and the prompt.
var avoid: Callable = func() -> Array[Rect2]: return []
## las-letras-en-su-sitio: the HUD rects of whom a window keeps off while there is a place without them: the players,
## the guards and their boats.
var bodies: Callable = func() -> Array[Rect2]: return []
## Whether the shell's fade is over this peer's picture.
var covered: Callable = func() -> bool: return false
## Nothing is drawn while a screen is shown over the run.
var screen_shown: bool = false
## How many calls have been shown.
var calls_shown: int = 0

var _calls: Array[Shown] = []
# telefono-humilde: whether the last picture had anything of this: nothing after nothing is not drawn again.
var _drew: bool = false


## One call on show.
class Shown extends RefCounted:
	var speaker: Node2D
	var text: String
	var left_s: float
	var wait_s: float = 0.0
	var panel: PanelContainer
	var rect: Rect2
	var anchor: Vector2
	var side: int = 0
	## las-letras-en-su-sitio: its speaker is off the screen; where it stands from the speaker's top (INF: nowhere yet);
	## and until when it bears with covering somebody.
	var far: bool = false
	var off: Vector2 = Vector2.INF
	var bear_s: float = 0.0
	## lo-que-hay-aqui: a companion's; whether the viewer has put to sea with it still on show; and whether it has
	## waited for the picture that a launch covers.
	var of_friend: bool = false
	var parted: bool = false
	var waited: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


func _process(delta: float) -> void:
	tick(delta)


## Shows the calls of `run_session` from now on, to `peer_id`'s player (0: the session's own).
func bind(run_session: CoopSession, peer_id: int = 0) -> void:
	session = run_session
	local_peer = peer_id
	session.call_shown.connect(show_call)


## letra-entera: true while the viewing player is away from the island its speakers stand on.
func away() -> bool:
	if not is_instance_valid(session):
		return false
	return session.off_island(local_peer if local_peer != 0 else session.multiplayer.get_unique_id())


# lo-que-hay-aqui: whether the viewing player left the island by a route. A captive held off it did not.
func _has_sailed() -> bool:
	return is_instance_valid(session) and session.has_left(local_peer if local_peer != 0 else session.multiplayer.get_unique_id())


## se-habla-a-bordo: whether the viewing player hears `speaker`: one aboard a crossing if they ride it, any
## other while they are on the island.
func hears(speaker: Node2D) -> bool:
	var aboard := sea_look_of(speaker)
	if aboard == null:
		return not away()
	if not is_instance_valid(session):
		return false
	return aboard.call(&"heard_by", local_peer if local_peer != 0 else session.multiplayer.get_unique_id())


## The node that draws `speaker` aboard a crossing, or null for one ashore.
static func sea_look_of(speaker: Node2D) -> Node:
	var drawn_by: Node = speaker.get_parent() if is_instance_valid(speaker) else null
	return drawn_by if drawn_by != null and drawn_by.is_in_group(SEA_SPEAKERS_GROUP) else null


## The widest a row of a call is drawn.
static func text_px() -> float:
	return LARGE_TEXT_PX if Letra.is_large() else TEXT_PX


## `text` split into even rows of at most `text_px` pixels at its spaces (a longer word is cut).
static func rows(text: String) -> PackedStringArray:
	return Letra.balance(text, text_px())


## How long a call of `text` stays: 1 s plus 1 s per 15 characters, at least MIN_S.
static func show_s(text: String) -> float:
	return maxf(MIN_S, 1.0 + text.length() / READ_CHARS_PER_S)


## The window's rect for a speaker whose top is at `anchor` (HUD pixels), of `size`, clear of `avoid`
## and of the windows already `taken`.
static func place(anchor: Vector2, size: Vector2, avoid_rects: Array[Rect2], taken: Array[Rect2]) -> Rect2:
	var spot := Vector2(roundf(anchor.x) - floorf(size.x / 2.0), roundf(anchor.y) - TAIL_PX - size.y)
	spot = _inside(spot, size)
	# Twice, so a move off one rect that lands on another is caught.
	for _pass: int in 2:
		for other: Rect2 in avoid_rects:
			if Rect2(spot, size).intersects(other):
				if other.get_center().y < TOP_BAND_Y:
					spot.y = other.end.y + 1.0
				else:
					spot.y = other.position.y - 1.0 - size.y
				spot = _inside(spot, size)
	for other: Rect2 in taken:
		if Rect2(spot, size).intersects(other):
			spot.y = other.position.y - 1.0 - size.y
			spot = _inside(spot, size)
	return Rect2(_clear_spot(spot, size, avoid_rects + taken), size)


## se-habla-a-bordo: the window's rect for a speaker at sea whose words start at `anchor` (HUD pixels): under
## it and out to the `west` or the east, pushed further out past any of `others` it would cover, and up or
## down past them with no room left on that side.
static func place_under(anchor: Vector2, size: Vector2, others: Array[Rect2], west: bool) -> Rect2:
	var from := Vector2(roundf(anchor.x) + SEA_REACH_PX - size.x if west else roundf(anchor.x) - SEA_REACH_PX, roundf(anchor.y) + TAIL_PX)
	var spot := from
	for _pass: int in others.size():
		for other: Rect2 in others:
			if Rect2(spot, size).intersects(other):
				spot.x = other.position.x - 1.0 - size.x if west else other.end.x + 1.0
	if _inside(spot, size) == spot and _is_clear(spot, size, others):
		return Rect2(spot, size)
	spot = _clear_spot(_inside(from, size), size, others)
	return Rect2(spot, size) if _is_clear(spot, size, others) else _aside(Rect2(_inside(from, size), size), others)


## las-letras-en-su-sitio: the window's rect for a speaker on the screen whose top is at `anchor`: `usual`, or the
## nearest place over, beside or under `others` (the bodies it keeps off) that covers least of them. It is always clear
## of `kept_clear`, what a window may never cover; with no such place it is `usual`. la-carta-entera: with no height free
## over or under them (a letter above and words below), beside whatever is in the way.
static func place_off(anchor: Vector2, size: Vector2, usual: Rect2, kept_clear: Array[Rect2], others: Array[Rect2]) -> Rect2:
	var clear: bool = _is_clear(usual.position, size, kept_clear)
	if clear and covered_px(usual, others) <= 0.0:
		return usual
	var xs: PackedFloat32Array = [usual.position.x, roundf(anchor.x) + BESIDE_PX - size.x, roundf(anchor.x) - BESIDE_PX]
	var ys: PackedFloat32Array = [usual.position.y]
	var room: Rect2 = usual.grow_individual(size.x, size.y, size.x, size.y)
	for other: Rect2 in others + kept_clear:
		if other.intersects(room):
			ys.append(roundf(other.position.y) - TAIL_PX - size.y)
			ys.append(roundf(other.end.y) + TAIL_PX)
	for other: Rect2 in others if clear else others + kept_clear:
		if other.intersects(room):
			xs.append(roundf(other.position.x) - TAIL_PX - size.x)
			xs.append(roundf(other.end.x) + TAIL_PX)
	var best: Rect2 = usual
	var best_cost: float = covered_px(usual, others) if clear else INF
	for y: float in ys:
		for x: float in xs:
			var tried := Rect2(_inside(Vector2(x, y), size), size)
			# A place is worth its way there: what it covers counts for much more than that.
			var cost: float = absf(tried.position.x - usual.position.x) + absf(tried.position.y - usual.position.y)
			if cost >= best_cost:
				continue
			cost += covered_px(tried, others)
			if cost < best_cost and _is_clear(tried.position, size, kept_clear):
				best = tried
				best_cost = cost
	return best


## How much of `others` lies under `rect`, in pixels.
static func covered_px(rect: Rect2, others: Array[Rect2]) -> float:
	var sum: float = 0.0
	for other: Rect2 in others:
		sum += rect.intersection(other).get_area()
	return sum


## las-letras-en-su-sitio: the one place of whoever is off the screen: at the top, in the middle, under the rows and
## what hangs from them (`kept_clear`). la-carta-entera: with the middle full down to the bottom, beside what fills it.
static func place_far(size: Vector2, kept_clear: Array[Rect2]) -> Rect2:
	var spot := Vector2(roundf((VIEW.x - size.x) / 2.0), FAR_Y)
	for _pass: int in kept_clear.size():
		for other: Rect2 in kept_clear:
			if Rect2(spot, size).intersects(other):
				spot.y = ceilf(other.end.y) + 1.0
	spot = _inside(spot, size)
	return Rect2(spot, size) if _is_clear(spot, size, kept_clear) else _aside(Rect2(Vector2(spot.x, FAR_Y), size), kept_clear)


## la-carta-entera: the nearest place to `usual` a tail's length from the sides of what is in the way (`kept_clear`), and
## clear of all of it; `usual`, kept inside, with no such place on the picture.
static func _aside(usual: Rect2, kept_clear: Array[Rect2]) -> Rect2:
	var size: Vector2 = usual.size
	var xs: PackedFloat32Array = [usual.position.x]
	var ys: PackedFloat32Array = [usual.position.y]
	for other: Rect2 in kept_clear:
		xs.append(floorf(other.position.x) - TAIL_PX - size.x)
		xs.append(ceilf(other.end.x) + TAIL_PX)
		ys.append(floorf(other.position.y) - TAIL_PX - size.y)
		ys.append(ceilf(other.end.y) + TAIL_PX)
	var best := Rect2(_inside(usual.position, size), size)
	var best_way: float = INF
	for y: float in ys:
		for x: float in xs:
			var tried: Vector2 = _inside(Vector2(x, y), size)
			var way: float = absf(tried.x - usual.position.x) + absf(tried.y - usual.position.y)
			if way < best_way and _is_clear(tried, size, kept_clear):
				best = Rect2(tried, size)
				best_way = way
	return best


## lo-que-se-lee-entero: `spot`, or, when a window of `size` there still covers one of `others` (a second
## call stacked up into the top windows), the nearest height over or under one of them that covers none.
## With no such height it stays.
static func _clear_spot(spot: Vector2, size: Vector2, others: Array[Rect2]) -> Vector2:
	if _is_clear(spot, size, others):
		return spot
	var best: Vector2 = spot
	var best_off: float = INF
	for other: Rect2 in others:
		for y: float in [other.position.y - 1.0 - size.y, other.end.y + 1.0]:
			var tried: Vector2 = _inside(Vector2(spot.x, y), size)
			var off: float = absf(tried.y - spot.y)
			if off < best_off and _is_clear(tried, size, others):
				best = tried
				best_off = off
	return best


static func _is_clear(spot: Vector2, size: Vector2, others: Array[Rect2]) -> bool:
	for other: Rect2 in others:
		if Rect2(spot, size).intersects(other):
			return false
	return true


## Which edge of `rect` the tail leaves from to point at a speaker whose top is at `anchor`.
static func tail_side(anchor: Vector2, rect: Rect2) -> int:
	if anchor.x > rect.end.x:
		return Side.RIGHT
	if anchor.x < rect.position.x:
		return Side.LEFT
	if anchor.y < rect.position.y:
		return Side.TOP
	return Side.BOTTOM


## The top of `speaker`'s drawn look over its origin, in its own pixels.
static func top_of(speaker: Node2D) -> float:
	var creature := speaker as Creature
	if creature != null and creature.is_patrol():
		return PatrolLook.top_y()
	if creature != null and creature.is_in_group(FreeHandle.SOLDIER_GROUP):
		return SquadLook.soldier_top_y()
	return DEFAULT_TOP_Y


## Shows `text` over `speaker`, replacing that speaker's call on show.
func show_call(speaker: Node2D, text: String) -> void:
	if speaker == null or text.is_empty() or not hears(speaker):
		return
	var shown: Shown = null
	for each: Shown in _calls:
		if each.speaker == speaker:
			shown = each
	if shown == null:
		shown = Shown.new()
		shown.speaker = speaker
		shown.panel = _make_panel()
		add_child(shown.panel)
		_calls.append(shown)
	else:
		# A replaced call is the latest: it stacks over the others.
		_calls.erase(shown)
		_calls.append(shown)
	shown.of_friend = speaker is CompanionBody and sea_look_of(speaker) == null
	shown.parted = false
	shown.waited = false
	shown.text = text
	shown.off = Vector2.INF
	shown.far = false
	shown.left_s = show_s(text)
	shown.wait_s = COVER_WAIT_S if covered.call() else 0.0
	calls_shown += 1
	var label := shown.panel.get_child(0) as Label
	Letra.dress(label)
	label.text = "\n".join(rows(text))
	shown.panel.reset_size()
	tick(0.0)


## How many calls are on show.
func count() -> int:
	return _calls.size()


func speaker_of(index: int) -> Node2D:
	return _calls[index].speaker


func text_of(index: int) -> String:
	return _calls[index].text


func panel_of(index: int) -> PanelContainer:
	return _calls[index].panel


## The window's rect in HUD pixels, as placed by the last tick.
func rect_of(index: int) -> Rect2:
	return _calls[index].rect


## The edge the window's tail leaves from.
func side_of(index: int) -> int:
	return _calls[index].side


## Runs the calls' clocks `delta` seconds on and places the windows for this frame.
func tick(delta: float) -> void:
	var under_fade: bool = covered.call()
	var sailed: bool = _has_sailed()
	for shown: Shown in _calls.duplicate():
		var here: bool = is_instance_valid(shown.speaker) and shown.speaker.is_inside_tree() and hears(shown.speaker)
		shown.parted = not here and shown.of_friend and sailed
		if shown.parted and under_fade and not shown.waited:
			shown.waited = true
			shown.wait_s = COVER_WAIT_S
		if under_fade and shown.wait_s > 0.0:
			shown.wait_s -= delta
		else:
			shown.wait_s = 0.0
			shown.left_s -= delta
		if shown.left_s <= 0.0 or not (here or shown.parted):
			_calls.erase(shown)
			shown.panel.queue_free()
			shown.panel.visible = false
	var avoid_rects: Array[Rect2] = []
	var body_rects: Array[Rect2] = []
	if not _calls.is_empty():
		avoid_rects.assign(avoid.call())
		body_rects.assign(bodies.call())
	var taken: Array[Rect2] = []
	for shown: Shown in _calls:
		shown.panel.visible = not screen_shown
		var size: Vector2 = shown.panel.get_combined_minimum_size()
		shown.panel.size = size
		if shown.parted:
			shown.rect = place(Vector2(shown.rect.position.x + floorf(size.x / 2.0), shown.rect.end.y + TAIL_PX), size, avoid_rects, taken)
			shown.side = Side.NONE
			shown.panel.position = shown.rect.position
			taken.append(shown.rect)
			continue
		var canvas: Transform2D = shown.speaker.get_global_transform_with_canvas()
		var aboard := sea_look_of(shown.speaker)
		var from: Vector2 = aboard.call(&"words_from", shown.speaker) if aboard != null else Vector2(0.0, top_of(shown.speaker))
		# se-ve-al-preso: over the figure, where that is drawn off its place.
		var off: Vector2 = CreatureLook.offset_of(shown.speaker) if aboard == null else Vector2.ZERO
		shown.anchor = (to_hud.call(canvas * (Vector2(0.0, from.y) + off)) as Vector2).round()
		if aboard != null:
			shown.rect = place_under(shown.anchor, size, avoid_rects + taken, from.x < 0.0)
		else:
			_put(shown, size, avoid_rects, taken, body_rects, delta)
		shown.side = tail_side(shown.anchor, shown.rect) if aboard == null else Side.TOP
		shown.panel.position = shown.rect.position
		taken.append(shown.rect)
	if not _calls.is_empty() or _drew:
		queue_redraw()
	_drew = not _calls.is_empty()


# las-letras-en-su-sitio: a window of the island's, in its place. One that stands well stays there: it only follows its
# speaker. One that has to go elsewhere is seen going.
func _put(shown: Shown, size: Vector2, avoid_rects: Array[Rect2], taken: Array[Rect2], body_rects: Array[Rect2], delta: float) -> void:
	var was: Rect2 = shown.rect
	var stood: bool = shown.far or shown.off != Vector2.INF
	shown.far = not Rect2(Vector2.ZERO, VIEW).grow(-FAR_IN_PX if shown.far else FAR_OUT_PX).has_point(shown.anchor)
	shown.bear_s = maxf(shown.bear_s - delta, 0.0)
	if shown.far:
		shown.off = Vector2.INF
		shown.rect = place_far(size, avoid_rects + taken)
	else:
		if shown.off != Vector2.INF:
			var stays := Rect2(_inside(shown.anchor + shown.off, size), size)
			if _is_clear(stays.position, size, avoid_rects + taken) and (shown.bear_s > 0.0 or covered_px(stays, body_rects) <= 0.0):
				shown.rect = stays
				return
		shown.rect = place_off(shown.anchor, size, place(shown.anchor, size, avoid_rects, taken), avoid_rects + taken, body_rects)
		shown.off = shown.rect.position - shown.anchor
		shown.bear_s = LOOK_AGAIN_S
	var way: Vector2 = was.position - shown.rect.position
	if not stood or way.length() <= FAR_OUT_PX:
		return
	if way.length() <= LibretaCard.WALK_MAX_PX:
		HudPop.walk(shown.panel, HudPop.offset_of(shown.panel) + way)
	else:
		HudGhost.leave(shown.panel)
		HudPop.play(shown.panel, HudPop.SLIDE, Vector2.UP)


func _draw() -> void:
	if screen_shown:
		return
	for shown: Shown in _calls:
		_draw_tail(shown)


# A 3 px tail of 5, 3 and 1 pixels from the window's edge toward the speaker.
func _draw_tail(shown: Shown) -> void:
	var rect := Rect2(shown.rect.position + HudPop.offset_of(shown.panel), shown.rect.size)
	for step: int in int(TAIL_PX):
		var half: int = 2 - step
		match shown.side:
			Side.BOTTOM, Side.TOP:
				var x: float = clampf(shown.anchor.x, rect.position.x + 3.0, rect.end.x - 4.0)
				var y: float = rect.end.y + step if shown.side == Side.BOTTOM else rect.position.y - 1.0 - step
				draw_rect(Rect2(x - half, y, 2 * half + 1, 1.0), TAIL_COLOR)
			Side.LEFT, Side.RIGHT:
				var y: float = clampf(shown.anchor.y, rect.position.y + 3.0, rect.end.y - 4.0)
				var x: float = rect.end.x + step if shown.side == Side.RIGHT else rect.position.x - 1.0 - step
				draw_rect(Rect2(x, y - half, 1.0, 2 * half + 1), TAIL_COLOR)


func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = VARIATION
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(label)
	return panel


static func _inside(spot: Vector2, size: Vector2) -> Vector2:
	return Vector2(
		clampf(spot.x, EDGE_PX, VIEW.x - EDGE_PX - size.x),
		clampf(spot.y, EDGE_PX, BOTTOM_Y - size.y),
	)
