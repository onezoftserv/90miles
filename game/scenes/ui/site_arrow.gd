class_name SiteArrow
extends Control
## hud-clarity, ui-shell "Raft-site arrow" and "When the raft-site arrow hides": while the level's raft
## site (or the raft built on it) has its centre off screen, one 9×9 arrow points at it from where the
## line from the view's centre to the site crosses `frame`, which keeps it off the HUD's windows, the
## horizon band and the bottom band. The art comes in two kit icons, a straight and a diagonal arrow,
## turned by quarter turns into eight directions: pixel art is never turned to any other angle. It
## reads the site by name and what the goal is about, never another build site or anything secret. Drawing only.
## la-pantalla-responde: when the site leaves the view the arrow nudges twice the way it points, and then
## stands still: not when a window that covered it goes, nor again within QUIET_MS.
## sin-fiarse-del-color: beside the arrow goes a little picture of what it leads to, on its inner side: the raft, or the
## flag of the goal's row where the goal leads elsewhere. A friend's arrow has the same shape and only another colour.

## la-pantalla-responde: the arrow came up because the site left the view. For a sound.
signal arrow_appeared

## The band the arrow's rect keeps to: under the top windows, above the bottom band.
const FRAME: Rect2 = Rect2(8.0, 96.0, 624.0, 204.0)
## la-jaba-en-la-mano: FRAME, or what a phone's buttons leave of it (PhoneFrame).
static var frame: Rect2 = FRAME
## The view, in HUD pixels, less a margin: a site centre outside it is off screen.
const VIEW: Rect2 = Rect2(4.0, 4.0, 632.0, 352.0)
const CENTRE: Vector2 = Vector2(320.0, 180.0)
const ARROW_SIZE: Vector2 = Vector2(9.0, 9.0)
## How far over the middle of its cell the arrow that marks a roof stands, and its octant: south.
const MARK_RISE: float = 10.0
const DOWN: int = 2
## The raft's picture with the dark line round it, and how far from the arrow it goes.
const PICTURE_SIZE: Vector2 = Vector2(9.0, 9.0)
const PICTURE_GAP_PX: float = 1.0
const SITE_NAMES: Array[NodePath] = [^"RaftSite", ^"Raft"]
## The eight directions, clockwise from east (y grows down), as unit steps.
const DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
]

## How far the arrow steps along the edge on a phone's glass to clear a window, and how many times each way.
const GLASS_STEP_PX: float = 11.0
const GLASS_TRIES: int = 12
## ni-la-flecha: and how many times each way, on any screen, to clear a name over a friend's head.
const NAME_TRIES: int = 6

## la-pantalla-responde: a nudge's step, and how long after one the arrow says nothing.
const NUDGE_STEP_S: float = 0.04
const QUIET_MS: int = 4000

## The two 9×9 kit arrows (set in run_hud.tscn): straight pointing east, diagonal pointing north-east.
@export var straight: Texture2D = null
@export var diagonal: Texture2D = null
## The raft's little picture, the one beside its number, and the flag of the goal's row, for whatever else the goal
## leads to.
@export var raft: Texture2D = null
@export var goal: Texture2D = null

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas into HUD pixels (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## Whether the HUD wants the arrow away (a screen, the crafting list or a sign note).
var held: bool = false
## no-ha-pasado: the goal leads somewhere else than the raft (a roof against the hurricane, la-otra-salida: another
## way off): the arrow points at `shelter` (session pixels made
## global), and at nothing when that is not finite: a pit to dig, or a player already under cover.
var sheltering: bool = false
var shelter: Vector2 = Vector2.INF
## techo-que-tape: the goal is a roof to run to, so with it on the screen the arrow stands over it and points down:
## a yard has a car, a shack and a house, and only one of them is meant.
var marks: bool = false
## The rects the arrow never covers (RunHud.panel_rects): where its place would touch one, as under
## the libreta's card while a page is on show, it stays away until the rect goes.
var avoid: Callable = func() -> Array[Rect2]: return []
## ni-la-flecha: the names over the friends' heads that are drawn (RunHud.name_rects). The arrow steps off them along its
## edge where it has a place to, and never goes for one.
var over_heads: Callable = func() -> Array[Rect2]: return []
## cada-flecha-su-nombre: and the strips of health under those names (RunHud.strip_rects), while there is a place without them.
var strips: Callable = func() -> Array[Rect2]: return []
## la-pantalla-responde: whether a fade is over the screen (RunHud.screen_covered): on a new island
## the nudge waits for a clear one, where it can be seen.
var covered: Callable = func() -> bool: return false

var _rect: Rect2 = Rect2()
var _picture: Rect2 = Rect2()
var _octant: int = -1
# la-pantalla-responde: what the arrow leads to was off screen last frame, the arrow has still to say so, and when it did.
var _away: bool = false
var _was_sheltering: bool = false
var _untold: bool = false
var _told_ms: int = -QUIET_MS


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Places the arrow for this frame, or hides it.
func tick() -> void:
	var rect := Rect2()
	var picture := Rect2()
	var octant: int = -1
	var target := site()
	var leads: bool = is_instance_valid(session) and (shelter.is_finite() if sheltering else target != null)
	var point := CENTRE
	if leads:
		point = to_hud.call(session.get_canvas_transform() * shelter if sheltering else target.get_global_transform_with_canvas().origin)
	_see_leave(leads and not VIEW.has_point(point))
	if not away() and leads:
		var over := Rect2((point - Vector2(ARROW_SIZE.x / 2.0, MARK_RISE + ARROW_SIZE.y)).floor(), ARROW_SIZE)
		var marked: bool = sheltering and marks and frame.encloses(over)
		# A roof behind the top windows is in the view and nobody sees it yet: the arrow still says which way.
		if not VIEW.has_point(point) or (sheltering and marks and not marked):
			rect = place(point)
			octant = octant_of(point)
		elif marked:
			rect = over
			octant = DOWN
		if marked:
			# Out of a window's way it would stand over something else.
			if (avoid.call() as Array).any(rect.intersects):
				rect = Rect2()
		elif octant >= 0:
			var places: Array[Rect2] = places_of(rect, octant)
			rect = places[0]
			picture = places[1]
		octant = octant if rect.has_area() else -1
	if rect != _rect or octant != _octant or picture != _picture:
		_rect = rect
		_picture = picture
		_octant = octant
		queue_redraw()
	if _untold and octant >= 0 and not covered.call():
		_untold = false
		_told_ms = Time.get_ticks_msec()
		HudPop.play(self, HudPop.NOD, Vector2(DIRECTIONS[octant]), NUDGE_STEP_S)
		arrow_appeared.emit()


## Whether no arrow shows wherever the site is: a list or a screen is open, or the player is at sea.
func away() -> bool:
	return held or (is_instance_valid(session) and session.has_left(local_peer))


## Where an arrow of octant `octant` whose own place is `usual` stands now, and its picture: both empty where a window or
## somebody's words take the arrow away, and the second where they take only that. cada-flecha-su-nombre: the false arrow
## of whoever sees things asks it too (AparecidosView), or it would say which of the two is false. That one steps off the
## `marks` at the edge as well, which know nothing of it, and with no place clear of them it is not there.
func places_of(usual: Rect2, octant: int, marks: Array[Rect2] = []) -> Array[Rect2]:
	var windows: Array[Rect2] = []
	windows.assign(avoid.call())
	var rect: Rect2 = usual
	if windows.any(rect.intersects):
		# On the glass the written sounds stand at the arrows' height: it steps aside, as a teammate's does.
		rect = TeammatePointers.clear_place(rect, windows, GLASS_STEP_PX, GLASS_TRIES) if TouchNames.glass() else Rect2()
	if not rect.has_area():
		return [Rect2(), Rect2()]
	var names: Array[Rect2] = []
	names.assign(over_heads.call())
	var health: Array[Rect2] = []
	health.assign(strips.call())
	var way: Vector2i = DIRECTIONS[octant]
	for read: Array[Rect2] in [names + health, names] as Array[Array]:
		var aside: Rect2 = _clear_of(read + marks, rect, way, windows)
		if aside.has_area():
			return [aside, picture_beside(aside, way, windows)]
	if marks.any(rect.intersects):
		return [Rect2(), Rect2()]
	return [rect, picture_beside(rect, way, windows + names + marks)]


# ni-la-flecha: the nearest place to `rect` along its edge, clear of `windows`, where neither the arrow that points `way`
# nor its picture lies on any of `read`; an empty rect where there is none, and the arrow stays: the way to the raft is
# worth more than a letter.
static func _clear_of(read: Array[Rect2], rect: Rect2, way: Vector2i, windows: Array[Rect2]) -> Rect2:
	for n: int in NAME_TRIES * 2 + 1:
		var moved: Rect2 = TeammatePointers.stepped(rect, n, GLASS_STEP_PX, frame)
		# In a corner the picture changes sides on the way.
		if moved.has_area() and not (windows + read).any(moved.intersects) and not read.any(picture_place(moved, way).intersects):
			return moved
	return Rect2()


func _see_leave(away: bool) -> void:
	# Another thing to point at is news, though both are off the screen.
	if away and (not _away or sheltering != _was_sheltering):
		_untold = Time.get_ticks_msec() - _told_ms >= QUIET_MS
	elif not away:
		_untold = false
	_away = away
	_was_sheltering = sheltering


## The level's raft site, or the raft built on it, or null.
func site() -> Node2D:
	if not is_instance_valid(session):
		return null
	for path: NodePath in SITE_NAMES:
		var found := session.get_node_or_null(path) as Node2D
		if found != null and not found.is_queued_for_deletion():
			return found
	return null


func shown() -> bool:
	return _octant >= 0


## The arrow's rect in HUD pixels, with its picture unless `whole` is false; empty while hidden.
func arrow_rect(whole: bool = true) -> Rect2:
	return _rect.merge(_picture) if whole and _picture.has_area() else _rect


## Where the arrow's picture is; empty while it has none.
func picture_rect() -> Rect2:
	return _picture


## The direction the arrow points, as a unit step (west is (-1, 0)); zero while hidden.
func direction() -> Vector2i:
	return DIRECTIONS[_octant] if _octant >= 0 else Vector2i.ZERO


## `band`, a sign's own, less what a phone's buttons take of the picture's two sides (`frame`).
static func free_of(band: Rect2) -> Rect2:
	return band.intersection(Rect2(frame.position.x, band.position.y, frame.size.x, band.size.y))


## The rect of an arrow of `size`, in whole pixels, centred where the line from CENTRE to `point` leaves `within`.
static func place(point: Vector2, within: Rect2 = frame, size: Vector2 = ARROW_SIZE) -> Rect2:
	var ray: Vector2 = point - CENTRE
	var reach: float = INF
	if ray.x > 0.0:
		reach = minf(reach, (within.end.x - CENTRE.x) / ray.x)
	elif ray.x < 0.0:
		reach = minf(reach, (within.position.x - CENTRE.x) / ray.x)
	if ray.y > 0.0:
		reach = minf(reach, (within.end.y - CENTRE.y) / ray.y)
	elif ray.y < 0.0:
		reach = minf(reach, (within.position.y - CENTRE.y) / ray.y)
	var exit: Vector2 = CENTRE + ray * (reach if is_finite(reach) else 0.0)
	var half: Vector2 = size / 2.0
	var centre: Vector2 = exit.clamp(within.position + half, within.end - half)
	return Rect2((centre - half).floor(), size)


## What the arrow leads to, in small.
func picture() -> Texture2D:
	return goal if sheltering else raft


## Where that goes beside an arrow at `rect` that points `direction`, or nowhere where it would touch one of
## `windows`: a window keeps the picture away and not the arrow.
static func picture_beside(rect: Rect2, direction: Vector2i, windows: Array[Rect2]) -> Rect2:
	var at: Rect2 = picture_place(rect, direction)
	return Rect2() if windows.any(at.intersects) else at


## Where the picture goes beside the arrow at `rect` that points `direction`: on its inner side.
static func picture_place(rect: Rect2, direction: Vector2i) -> Rect2:
	var at: Vector2 = rect.position
	if rect.position.x <= frame.position.x:
		at.x = rect.end.x + PICTURE_GAP_PX
	elif rect.end.x >= frame.end.x:
		at.x = rect.position.x - PICTURE_GAP_PX - PICTURE_SIZE.x
	else:
		# An arrow a little off due east or west stands on the top edge and still points to the side.
		var up: bool = direction.y < 0 or direction.y == 0 and rect.get_center().y < frame.get_center().y
		at.y = rect.end.y + PICTURE_GAP_PX if up else rect.position.y - PICTURE_GAP_PX - PICTURE_SIZE.y
	return Rect2(at, PICTURE_SIZE)


## Which of the eight directions points at `point` from CENTRE: 0 east, then clockwise.
static func octant_of(point: Vector2) -> int:
	var ray: Vector2 = point - CENTRE
	return posmod(roundi(ray.angle() / (PI / 4.0)), 8)


func _draw() -> void:
	if _octant >= 0 and straight != null and diagonal != null:
		draw_arrow(self, _octant, _rect.position + ARROW_SIZE / 2.0, straight, diagonal)
	if _picture.has_area():
		draw_picture(self, _picture, picture())


## Draws `picture` on `on` in `rect`, with a dark line round it, which the picture has none of.
static func draw_picture(on: CanvasItem, rect: Rect2, picture: Texture2D) -> void:
	if picture == null:
		return
	var at: Vector2 = rect.position + ((rect.size - picture.get_size()) / 2.0).floor()
	for step: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		on.draw_texture(picture, at + step, Color.BLACK)
	on.draw_texture(picture, at)


## Draws on `on` the arrow of octant `octant` with its middle at `at`: even octants are the straight one turned
## from east, odd ones the diagonal turned from north-east (octant 7), each by whole quarter turns.
static func draw_arrow(on: CanvasItem, octant: int, at: Vector2, east: Texture2D, north_east: Texture2D) -> void:
	var quarter_turns: int = octant / 2 if octant % 2 == 0 else ((octant + 1) / 2) % 4
	on.draw_set_transform(at, float(quarter_turns) * PI / 2.0, Vector2.ONE)
	on.draw_texture(east if octant % 2 == 0 else north_east, -ARROW_SIZE / 2.0)
	on.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
