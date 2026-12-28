class_name CaptureStage
extends Control
## art-guardacostas D9 and D13 (specs "Capture staging", "Confiscation notice"): La captura staged on
## every peer. When the session's CaptureScene starts, two black bars BAR_PX tall slide in at the top and
## bottom over SLIDE_S, the run HUD hides everything but the scene panel (`RunHud.set_staged`), and this
## peer's camera eases over FRAME_S to frame the patrol boat in sight nearest its held player, or the
## midpoint of that boat and its landing while its squad is ashore; with no boat in sight it stays. When
## the scene ends it all goes back the same way. Then, when the host reports what this peer's own player
## lost (`CaptureScene.confiscation_shown`), the notice row shows "Te quitaron: …" with the items' names
## for NOTICE_S. View only: the camera offset is this peer's own and is never synced, and nothing here
## writes game state.
## en-alta-mar: a scene that follows a ram at sea stands before the open sea and the cutter that rammed the
## vessel (CaptureSea, behind the bars), not the island the crossing left; the camera stays.
## te-llevan-preso: the camera is a child of the body, and the host sets that body down in a boat: so what is kept here is
## a place of the world (`view_px`), and the offset is worked out from wherever the body is, every frame. That place is
## the boat's (`framed_px`), brought back towards this peer's own captive for as long as the boat is too far off to show
## both. A friend rowed away while the others play on is followed to the launch the same way, with no bars; then the view
## turns to a teammate behind a short fade. A party set down where it was caught comes out of the dark standing there.
## hasta-la-lancha: the boat is the one that has somebody, found again when a better one shows, and only a captive holds
## the view.

const BAR_PX: float = 28.0
const BAR_COLOR: Color = Color(0.0, 0.0, 0.0, 1.0)
const SLIDE_S: float = 0.5
const FRAME_S: float = 0.6
const NOTICE_S: float = 5.0
## The view's open middle while staged lies between the top bar and the scene panel (y 28 to about 272),
## 30 px above the view's centre: the framed point is put there.
const FRAME_LIFT_PX: float = 30.0
const VIEW: Vector2 = Vector2(640.0, 360.0)
## te-llevan-preso: how far from the middle of the view this peer's own captive may be before the view goes with them:
## to either side, up (under the top bar) and down (over the scene panel).
const KEEP_SIDE_PX: float = 230.0
const KEEP_UP_PX: float = 108.0
const KEEP_DOWN_PX: float = 74.0
## The framed place jumping farther than this in a frame is another place: the view eases there.
const JUMP_PX: float = 24.0

var hud: RunHud = null
var session: CoopSession = null
var scene: CaptureScene = null
## True from the scene's start to its end.
var staged: bool = false
## How far the bars are in, 0 to 1.
var bars_in: float = 0.0
## The camera offset aimed at (the last one worked out), and how the view gets there.
var frame_target: Vector2 = Vector2.ZERO
var _frame_t: float = 1.0
var _easing: bool = false
## te-llevan-preso: the middle of the view now, in the world (INF while the camera is left alone), where it eased from,
## and what it framed last.
var view_px: Vector2 = Vector2.INF
var _view_from: Vector2 = Vector2.ZERO
var _framed_px: Vector2 = Vector2.INF
# What is framed was chosen with the boat's squad out: it stays when they are aboard again, with the launch in it.
var _with_landing: bool = false
# Whether this peer's own player is taken and watches nobody yet.
var _rides: bool = false
var _was_out: bool = false
# Whether the host has set this peer's own captive down in a boat, and the middle of the view as it was last drawn.
var _seated: bool = false
var _last_view: Vector2 = Vector2.INF
var _seen_own: bool = false
# hasta-la-lancha: whether this peer's own captive holds the view.
var _holds: bool = false
var _boat: Creature = null
var _text: HudText = HudText.load_default()
var _sea: CaptureSea = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	position = Vector2.ZERO
	size = VIEW
	# After every body has its place of this frame, and the shake of a hit has written the offset.
	process_priority = 2
	_sea = CaptureSea.new()
	_sea.name = &"Sea"
	add_child(_sea)


func _process(delta: float) -> void:
	tick(delta)


## Stages `run_session`'s capture scene in `run_hud` from now on.
func bind(run_hud: RunHud, run_session: CoopSession) -> void:
	hud = run_hud
	session = run_session
	scene = run_session.capture if run_session != null else null
	if scene == null:
		return
	scene.scene_started.connect(_on_started)
	scene.scene_ended.connect(_on_ended)
	scene.confiscation_shown.connect(_on_confiscated)
	scene.released_here.connect(_on_released)


## Slides the bars and eases the camera `delta` seconds on.
func tick(delta: float) -> void:
	var goal: float = 1.0 if staged else 0.0
	var was_in: float = bars_in
	bars_in = move_toward(bars_in, goal, delta / SLIDE_S)
	_watch_own()
	if not staged and (_easing or bars_in > 0.0) and _is_dark():
		# Nobody sees it go: whoever comes out of the dark is somewhere else.
		bars_in = 0.0
		_frame_t = 1.0
	if _sea != null:
		_sea.show_share(roundf(bars_in * ScreenFade.SHADE_STEPS) / ScreenFade.SHADE_STEPS)
	# The camera is written only while it eases or the view is held; otherwise it is left alone.
	if staged or _rides or _easing:
		_hold_view(delta)
	var camera: Camera2D = _local_camera()
	_last_view = _base_of(camera) + camera.offset if camera != null else Vector2.INF
	if bars_in != was_in:
		queue_redraw()


## The bars' rects in HUD pixels as they are drawn now. de-una-pantalla-a-otra: they come in fast and
## settle, whole pixels, in the same SLIDE_S.
func bar_rects() -> Array[Rect2]:
	var height: float = roundf(BAR_PX * (1.0 - (1.0 - bars_in) * (1.0 - bars_in)))
	return [Rect2(0.0, 0.0, VIEW.x, height), Rect2(0.0, VIEW.y - height, VIEW.x, height)] as Array[Rect2]


## The patrol boat in a sight state nearest `body`, or null. te-llevan-preso: the one that has them, or their party,
## goes before one that only sails by nearer.
static func nearest_boat(run_session: CoopSession, body: PlayerBody) -> Creature:
	if run_session == null or body == null or run_session.entities == null:
		return null
	var best: Creature = null
	for node: Node in run_session.entities.get_children():
		var boat := node as Creature
		if boat == null or boat.is_queued_for_deletion() or not boat.is_patrol():
			continue
		if not PatrolRoute.is_in_sight_state(boat.state_id):
			continue
		var claim: int = _claim(run_session, boat, body)
		var best_claim: int = _claim(run_session, best, body) if best != null else -1
		if claim > best_claim or (claim == best_claim and boat.position.distance_to(body.global_position) < best.position.distance_to(body.global_position)):
			best = boat
	return best


# te-llevan-preso: how much `boat` has to do with the capture. Whoever was hauled aboard is where their own boat is.
# hasta-la-lancha: their own boat before any; then the one whose squad has somebody, the one with somebody on its deck, and
# last the one whose squad is out and has nobody.
static func _claim(run_session: CoopSession, boat: Creature, body: PlayerBody) -> int:
	var rider := BoatRider.of(body)
	if rider != null and boat.is_ancestor_of(rider):
		return 4
	if body.captive_aboard:
		return 0
	var out: bool = boat.squad_state != PatrolRoute.Squad.NONE
	if out and _squad_has_somebody(run_session, boat):
		return 3
	var deck := boat.get_node_or_null(^"PatrolLook") as PatrolLook
	if deck != null and not deck.riders.is_empty():
		return 2
	return 1 if out else 0


# hasta-la-lancha: whether the squad of `boat`, the only one ashore, leads somebody or has them in its dinghy.
static func _squad_has_somebody(run_session: CoopSession, boat: Creature) -> bool:
	var squad := boat.get_node_or_null(^"SquadLook") as SquadLook
	if squad != null and squad.dinghy != null and not squad.dinghy.riders.is_empty():
		return true
	return run_session.peer_ids().any(func(peer_id: int) -> bool:
		var caught := run_session.body(peer_id)
		return caught != null and caught.captive and not caught.captive_aboard and BoatRider.of(caught) == null)


## What the scene frames of `boat`: itself, or the middle of it and its landing while its squad is out.
static func framed_px(boat: Creature) -> Vector2:
	if boat.squad_state != PatrolRoute.Squad.NONE and boat.landing.x >= 0:
		return (boat.global_position + IslandLayout.cell_center(boat.landing)) / 2.0
	return boat.global_position


## "Te quitaron: " and the items' names in `locale`, joined with ", ", cut with "…" at the notice row.
static func confiscation_text(ids: PackedStringArray, locale: String, text: HudText) -> String:
	var names := PackedStringArray()
	for id: String in ids:
		names.append(HudText.item_name(StringName(id), locale))
	var line: String = text.line(&"confiscated", locale) % ", ".join(names)
	return HudStyle.cut(line, HudNotice.TEXT_PX)


func _on_started() -> void:
	staged = true
	if hud != null:
		hud.set_staged(true)
	if _sea != null:
		_sea.cutter = scene.backdrop
	_frame_anew()


func _on_ended() -> void:
	staged = false
	if hud != null:
		hud.set_staged(false)
	_ease_on()


## te-llevan-preso: the party is set down where it was caught: the picture closes on what they saw last and opens on the
## beach.
func _on_released() -> void:
	_cover()


func _on_confiscated(ids: PackedStringArray) -> void:
	if ids.is_empty() or hud == null or hud.notice == null:
		return
	hud.notice.show_line(confiscation_text(ids, CoopSession.locale_of(session), _text), NOTICE_S, HudNotice.Priority.ALERT)


# --- the view (te-llevan-preso) --------------------------------------------------------------------

# A boat and a place of its own for what is shown from now on.
func _frame_anew() -> void:
	_boat = null
	_framed_px = Vector2.INF
	_with_landing = false
	_ease_on()


# The view eases to where it belongs now, from where it is.
func _ease_on() -> void:
	var camera: Camera2D = _local_camera()
	if camera != null:
		_view_from = _base_of(camera) + camera.offset
	_frame_t = 0.0
	_easing = true


# Holds the middle of the view on its place of the world, or brings it back to the body's own.
func _hold_view(delta: float) -> void:
	var camera: Camera2D = _local_camera()
	if camera == null:
		_easing = false
		return
	var base: Vector2 = _base_of(camera)
	var goal: Vector2 = _goal(base)
	if _frame_t < 1.0:
		_frame_t = minf(1.0, _frame_t + delta / FRAME_S)
	view_px = _view_from.lerp(goal, _ease(_frame_t))
	frame_target = goal - base
	camera.offset = (view_px - base).round()
	_easing = _frame_t < 1.0
	if not _easing and not staged and not _rides:
		camera.offset = Vector2.ZERO
		frame_target = Vector2.ZERO
		view_px = Vector2.INF


# The middle of the view to come to: the framed place, with this peer's own captive kept in the open middle.
func _goal(base: Vector2) -> Vector2:
	var body: PlayerBody = _local_body()
	if body == null or not (staged or _rides) or (staged and scene.backdrop != CaptureScene.Backdrop.ISLAND):
		return base
	if not is_instance_valid(_boat) or _boat.is_queued_for_deletion() or not PatrolRoute.is_in_sight_state(_boat.state_id):
		_boat = nearest_boat(session, body)
		_with_landing = false
	if _boat == null:
		return base
	# hasta-la-lancha: a guest hears that somebody was caught after the scene has begun, and by whom.
	var better: Creature = nearest_boat(session, body)
	if better != _boat and _claim(session, better, body) > _claim(session, _boat, body):
		_boat = better
		_with_landing = false
	var framed: Vector2 = framed_px(_boat) + Vector2(0.0, FRAME_LIFT_PX)
	if _boat.squad_state != PatrolRoute.Squad.NONE:
		_with_landing = true
	elif _with_landing and _framed_px.is_finite():
		framed = _framed_px
	if _framed_px.is_finite() and framed.distance_to(_framed_px) > JUMP_PX:
		_view_from = view_px if view_px.is_finite() else base
		_frame_t = 0.0
	_framed_px = framed
	var own: Vector2 = body.global_position + DragLook.off_of(body)
	var rider := BoatRider.of(body)
	# hasta-la-lancha: nobody takes who is only down there with the party, nor the dead: their body lies wherever it fell.
	var holds: bool = rider != null or (body.led_away and (body.captive or body.taken) and body.is_visible_in_tree())
	if holds != _holds:
		_holds = holds
		if view_px.is_finite():
			_view_from = view_px
			_frame_t = 0.0
	if not holds:
		return framed
	if rider != null:
		own = rider.global_position
	return Vector2(clampf(framed.x, own.x - KEEP_SIDE_PX, own.x + KEEP_SIDE_PX), clampf(framed.y, own.y - KEEP_DOWN_PX, own.y + KEEP_UP_PX))


# The middle of the view `camera` would show with no offset: its own place kept inside its limits, as the engine does it.
static func _base_of(camera: Camera2D) -> Vector2:
	var corner: Vector2 = camera.global_position - VIEW / 2.0
	if camera.limit_enabled:
		corner.x = minf(maxf(corner.x, camera.limit_left), camera.limit_right - VIEW.x)
		corner.y = maxf(minf(corner.y, camera.limit_bottom - VIEW.y), camera.limit_top)
	return corner + VIEW / 2.0


# This peer's own player, taken while the others play on: the view stays with the boat they sit in, and when it is at
# the launch, or they were on it already, it turns to a teammate behind the fade of a journey.
func _watch_own() -> void:
	var body: PlayerBody = _local_body()
	var seated: bool = body != null and body.captive and (body.captive_aboard or CaptiveLook.in_boat(body))
	if seated != _seated and _last_view.is_finite() and not staged and not _rides:
		_view_from = _last_view
		_frame_t = 0.0
		_easing = true
	_seated = seated
	var out: bool = body != null and body.taken and body.left_island
	var rides: bool = out and body.led_away and not staged
	if rides and not _rides:
		_frame_anew()
	elif _rides and not rides and not staged:
		var camera: Camera2D = _local_camera()
		if camera != null:
			camera.offset = Vector2.ZERO
		view_px = Vector2.INF
		_easing = false
		_frame_t = 1.0
	_rides = rides
	var watches: bool = out and not body.led_away and not staged
	if watches and not _was_out and _seen_own:
		_cover()
	_was_out = watches
	_seen_own = body != null


func _cover() -> void:
	var fade := ScreenFade.over(self) if is_inside_tree() else null
	if fade != null:
		fade.cover(fade.tuning.travel_color)


func _is_dark() -> bool:
	if not is_inside_tree():
		return false
	var fade := ScreenFade.over(self)
	return fade != null and fade.draws and fade.is_dark()


func _local_body() -> PlayerBody:
	if session == null or hud == null:
		return null
	return session.body(hud.local_peer)


func _local_camera() -> Camera2D:
	var body: PlayerBody = _local_body()
	if body == null or not is_instance_valid(body):
		return null
	return body.camera


static func _ease(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)


func _draw() -> void:
	if bars_in <= 0.0:
		return
	for rect: Rect2 in bar_rects():
		draw_rect(rect, BAR_COLOR)
