class_name BodyTells
extends Control
## body-tells: the HUD's side of the tells, one full-screen layer under the HUD's windows, made
## and bound by RunHud.
## - ui-shell "Death moment": it watches every player of the session; when one goes down or dies
##   the mix ducks for the hold (MixDuck), and for a teammate who went down the "go get them" cue
##   runs: their off-screen pointer is emphasised through TeammatePointers.emphasise, and while
##   they are in view a red chevron bobs over them (steady with reduce flashes on). In co-op the
##   local player's view stays on their own body for `view_hold_s` after they die, before they
##   watch a teammate. Alone there is no teammate: the fall, the hold and the duck are the same and
##   no cue is drawn. Solemn: no word, no count.
## - ui-shell "Heat haze steps": the HeatHaze child follows the meters the meters window shows.
## - ui-shell "Leak count by the raft chip": at sea, one drop per open leak of the viewer's vessel
##   in a row right of the raft chip.
## It reads the states every peer already has and writes nothing to the simulation.

## A player went down (`dead` false) or died (`dead` true) in front of this peer.
signal moment_started(peer_id: int, dead: bool)

## The chevron over a downed teammate: this far over the head, 7 px wide.
const CUE_RISE_PX: float = 12.0
## The chevron with its outline: this far either side of its tip, this tall over it, and its bob under it.
const CHEVRON_HALF_PX: float = 4.0
const CHEVRON_TALL_PX: float = 9.0
const CHEVRON_BOB_PX: float = 1.0
## The drops start this far right of the raft chip.
const LEAK_GAP_PX: float = 3.0

var hud: RunHud = null
var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var solo: bool = true
var tuning: BodyTellTuning = BodyTellTuning.standard()
var haze: HeatHaze = HeatHaze.new()
var duck: MixDuck = null

# Each body's state when last seen, by instance id (never the body: a removal frees it):
# 0 on their feet, 1 downed, 2 dead.
var _states: Dictionary[int, int] = {}
# Seconds left of the cue over each downed teammate, by peer id.
var _cues: Dictionary[int, float] = {}
var _view_hold_left_s: float = 0.0
var _clock_s: float = 0.0
var _open_leaks: int = 0
var _marks: Control = Control.new()
var _drawn_key: String = ""


func _init() -> void:
	name = &"BodyTells"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(haze)
	_marks.name = &"Marks"
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marks.draw.connect(_draw_marks)
	add_child(_marks)


func bind(run_hud: RunHud, run_session: CoopSession, local_peer_id: int, is_solo: bool) -> void:
	hud = run_hud
	session = run_session
	local_peer = local_peer_id
	solo = is_solo
	duck = MixDuck.new(tuning)
	haze.tuning = tuning
	_states.clear()
	_cues.clear()
	_view_hold_left_s = 0.0
	watch()


func _exit_tree() -> void:
	# The buses outlive the run: never leave them ducked.
	if duck != null:
		duck.clear()


func _process(delta: float) -> void:
	step(delta)


## One frame.
func step(delta: float) -> void:
	if tuning == null or not is_instance_valid(session) or not is_instance_valid(hud):
		return
	var by: float = maxf(delta, 0.0)
	_clock_s += by
	watch()
	_view_hold_left_s = maxf(_view_hold_left_s - by, 0.0)
	if duck != null:
		duck.step(by)
	for peer_id: int in _cues.keys():
		_cues[peer_id] -= by
		var body := session.body(peer_id)
		if _cues[peer_id] <= 0.0 or body == null or body.meters == null or not body.meters.downed:
			_cues.erase(peer_id)
	# The HUD can outlive its player (the host-lost screen): a gone body's meters are nobody's.
	var found: Variant = hud.meters.shown() if is_instance_valid(hud.meters) else null
	var shown: SurvivalMeters = found as SurvivalMeters if is_instance_valid(found) else null
	haze.step(shown, hud.screen_shown, by)
	_open_leaks = _read_leaks()
	var key: String = "%d|%s|%s" % [_open_leaks, cue_points(), leak_start()]
	if key != _drawn_key:
		_drawn_key = key
		_marks.queue_redraw()


## Sees every player's state now and starts a moment for each one who went down or died since the
## last look. A body first seen down or dead (a late joiner's view, a rejoin) starts none.
func watch() -> void:
	if tuning == null or not is_instance_valid(session):
		return
	var seen: Dictionary[int, int] = {}
	for peer_id: int in session.peer_ids():
		var body := session.body(peer_id)
		if body == null or body.meters == null:
			continue
		var state: int = 2 if body.meters.dead else (1 if body.meters.downed else 0)
		var id: int = body.get_instance_id()
		var before: int = _states.get(id, -1)
		seen[id] = state
		if before >= 0 and state > before:
			_start_moment(peer_id, state == 2)
	_states = seen


## Co-op: whether the local player's view still rests on their own body after they died. RunHud
## asks before it turns to a teammate; it looks first, so the frame of the death already holds.
func holds_view() -> bool:
	watch()
	return _view_hold_left_s > 0.0


## Whether the "go get them" cue runs for `peer_id` now.
func cue_on(peer_id: int) -> bool:
	return _cues.has(peer_id)


## The open leaks counted beside the raft chip now.
func open_leaks() -> int:
	return _open_leaks


## How many drops are drawn beside the raft chip now.
func leak_drops() -> int:
	return LeakMarks.shown_count(_open_leaks, tuning.leak_marks_max) if tuning != null and leak_start() != Vector2.INF else 0


## The top left of the first drop beside the raft chip, or Vector2.INF while none is drawn.
func leak_start() -> Vector2:
	if _open_leaks <= 0 or not is_instance_valid(hud) or hud.raft_chip == null or not hud.raft_chip.visible:
		return Vector2.INF
	var chip: Rect2 = hud.raft_chip.get_rect()
	return Vector2(chip.end.x + LEAK_GAP_PX, chip.position.y + floorf((chip.size.y - LeakMarks.SIZE.y) / 2.0))


## Where the chevron over each downed teammate in view points now (its tip, in HUD pixels), by
## peer id order. Empty alone, under a screen and for teammates out of view (their pointer says it).
## la-mano-al-que-cayo: over what is written there (a speech bubble, the interact prompt, a name), never on it. It goes
## with the figure of one who is dragged, which lies a little behind the body's place. hasta-la-lancha: none over the
## beach where the body of one waits whom the guard has rowed away.
func cue_points() -> Array[Vector2]:
	var points: Array[Vector2] = []
	if solo or not is_instance_valid(hud) or not is_instance_valid(session) or hud.screen_shown:
		return points
	var peers: Array[int] = []
	peers.assign(_cues.keys())
	peers.sort()
	var bob: float = 0.0
	if tuning != null and not HurtCues.reduce_flashes:
		bob = float(floori(_clock_s * tuning.cue_hz * 2.0) % 2)
	for peer_id: int in peers:
		var body := session.body(peer_id)
		if body == null or body.left_island or not body.is_inside_tree() or not body.is_visible_in_tree():
			continue
		var look := body.get_node_or_null(^"BodyLook") as BodyLook
		var head_y: float = look.head_y() if look != null else 0.0
		var point: Vector2 = hud.world_to_hud(body.get_global_transform_with_canvas() * (Vector2(0.0, head_y - CUE_RISE_PX) + PlayerLook.off_of(body)))
		if SiteArrow.VIEW.has_point(point):
			points.append(_over_written(point.round()) + Vector2(0.0, bob))
	return points


# `tip` moved up over the plates the chevron would be drawn on; where it was when there is no room over them.
func _over_written(tip: Vector2) -> Vector2:
	var plates: Array[Rect2] = hud.name_rects()
	if is_instance_valid(hud.floats):
		plates.append_array(hud.floats.written())
	var at: Vector2 = tip
	# Over one of them the next may be in the way.
	for _pass: int in plates.size():
		var mark := Rect2(at - Vector2(CHEVRON_HALF_PX, CHEVRON_TALL_PX), Vector2(CHEVRON_HALF_PX * 2.0 + 1.0, CHEVRON_TALL_PX + CHEVRON_BOB_PX))
		var covered: Array[Rect2] = plates.filter(func(plate: Rect2) -> bool: return plate.intersects(mark))
		if covered.is_empty():
			break
		for plate: Rect2 in covered:
			at.y = minf(at.y, floorf(plate.position.y) - CHEVRON_BOB_PX - 1.0)
	return at if at.y - CHEVRON_TALL_PX >= SiteArrow.VIEW.position.y else tip


func _start_moment(peer_id: int, dead: bool) -> void:
	if duck != null:
		duck.start()
	if not solo and peer_id == local_peer and dead:
		_view_hold_left_s = tuning.view_hold_s
	if not solo and peer_id != local_peer and not dead:
		_cues[peer_id] = tuning.cue_s
		if is_instance_valid(hud) and hud.teammate_pointers != null:
			hud.teammate_pointers.emphasise(peer_id, tuning.cue_s, tuning.cue_scale)
	moment_started.emit(peer_id, dead)


# The open leaks of the vessel the raft chip shows, asked of its crossing HUD by name (this HUD
# never loads the crossing's scripts).
func _read_leaks() -> int:
	if not is_instance_valid(hud) or hud.raft_chip == null or not hud.raft_chip.visible:
		return 0
	var source: Node = hud.raft_chip.sea_source
	if not is_instance_valid(source) or not source.has_method(&"open_leaks"):
		return 0
	return int(source.call(&"open_leaks"))


func _draw_marks() -> void:
	if tuning == null:
		return
	var start: Vector2 = leak_start()
	if start != Vector2.INF:
		for index: int in leak_drops():
			LeakMarks.draw_drop(_marks, LeakMarks.place(start, index), tuning.leak_drop_color)
	for tip: Vector2 in cue_points():
		_draw_chevron(tip)


# A chevron pointing down at `tip`: alert red on the dark outline, two rows thick.
func _draw_chevron(tip: Vector2) -> void:
	for pass_index: int in 2:
		for row: int in 4:
			var half: float = float(row)
			var y: float = tip.y - float(row) * 2.0 - 2.0
			var rect := Rect2(tip.x - half, y, half * 2.0 + 1.0, 2.0)
			if pass_index == 0:
				_marks.draw_rect(rect.grow(1.0), HudStyle.OUTLINE)
			else:
				_marks.draw_rect(rect, HudStyle.ALERT)
