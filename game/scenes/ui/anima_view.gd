class_name AnimaView
extends Node2D
## anima (ui-shell "Ánima marks"): what the living see of a dead teammate's help, drawn in the
## world on every peer from the session's `anima_shown`: a faint pale ring where they point, a
## cold gust of pale streaks blowing from a threat across the spot they warn at (with a quiet
## cue), and a small puff where a nudged item came to rest. al-lado: a point and a nudge have a soft
## cue of their own, from where the mark is. Each fades in a couple of seconds. It
## also draws the local dead player's own cursor, which nobody else sees. It lives under the
## session, reads only what the host sent, and changes nothing. Drawing only.

const NODE_NAME: StringName = &"AnimaView"
const PALE: Color = Color("#cbdbfc")
## desde-la-otra-orilla: the edge under every line, so that a pale mark shows on pale sand.
const EDGE: Color = Color("#222034")
const COLD: Color = Color("#5fcde4")
const RING_PX: float = 6.0
const GUST_PX: float = 18.0
const STREAKS: int = 3
## Above the ground and the bodies, under the HUD.
const Z: int = 50

var tuning: AnimaTuning = AnimaTuning.standard()
## The marks on show: {act, at, to, age_s}.
var marks: Array[Dictionary] = []
## The local dead player's cursor (session coordinates) while `cursor_shown`.
var cursor_at: Vector2 = Vector2.ZERO
var cursor_shown: bool = false

## Plays the two marks that have a place, around this peer's player.
var out := CueOut.new()

var _session: CoopSession = null


## The view of `session`, made and added under it the first time.
static func of(session: CoopSession) -> AnimaView:
	if session == null or not is_instance_valid(session):
		return null
	var view := session.get_node_or_null(NodePath(NODE_NAME)) as AnimaView
	if view == null:
		view = AnimaView.new()
		view.name = NODE_NAME
		view.z_index = Z
		view._session = session
		view.out.bind(session, session.multiplayer.get_unique_id())
		session.add_child(view)
		session.anima_shown.connect(view.show_mark)
	return view


## A mark for `act` at `at` (`to`: see CoopSession.anima_shown) from now on.
func show_mark(_peer_id: int, act: int, at: Vector2, to: Vector2) -> void:
	if not Anima.is_act(act):
		return
	marks.append({"act": act, "at": at, "to": to, "age_s": 0.0})
	if act == Anima.Act.WARN:
		PromiseMark.play_cue(tuning.gust_cue)
	elif act == Anima.Act.POINT:
		out.place(tuning.point_cue, _session.to_global(at))
	elif act == Anima.Act.NUDGE:
		# Where the thing came to rest, which is where the puff is drawn.
		out.place(tuning.nudge_cue, _session.to_global(to))
	queue_redraw()


func _process(delta: float) -> void:
	step(delta)


## Ages the marks by `delta` and drops the ones whose time is up.
func step(delta: float) -> void:
	if marks.is_empty() and not cursor_shown:
		return
	var kept: Array[Dictionary] = []
	for mark: Dictionary in marks:
		mark["age_s"] = float(mark["age_s"]) + delta
		if mark["age_s"] < tuning.mark_s:
			kept.append(mark)
	marks = kept
	queue_redraw()


## The alpha of a mark of `age_s` seconds: strongest at once, gone at `mark_s`.
func alpha_at(age_s: float) -> float:
	if tuning.mark_s <= 0.0:
		return 0.0
	return tuning.mark_alpha * clampf(1.0 - age_s / tuning.mark_s, 0.0, 1.0)


func _draw() -> void:
	if cursor_shown:
		_ring(cursor_at, RING_PX - 2.0, tuning.mark_alpha * 0.6)
	for mark: Dictionary in marks:
		var alpha: float = alpha_at(mark["age_s"])
		var at: Vector2 = mark["at"]
		var to: Vector2 = mark["to"]
		match int(mark["act"]):
			Anima.Act.POINT:
				_ring(at, RING_PX, alpha)
				draw_rect(Rect2(at - Vector2.ONE, Vector2(2.0, 2.0)), Color(PALE, alpha))
			Anima.Act.WARN:
				_draw_gust(at, to, float(mark["age_s"]), alpha)
			Anima.Act.NUDGE:
				_ring(to, 3.0 + float(mark["age_s"]) * 3.0, alpha)


func _ring(at: Vector2, radius: float, alpha: float) -> void:
	draw_arc(at, radius, 0.0, TAU, 20, Color(EDGE, alpha), 3.0)
	draw_arc(at, radius, 0.0, TAU, 20, Color(PALE, alpha), 1.0)


# Pale streaks blowing from the threat's side across the spot, sliding as the mark ages.
func _draw_gust(at: Vector2, from: Vector2, age_s: float, alpha: float) -> void:
	var along: Vector2 = (at - from).normalized() if not at.is_equal_approx(from) else Vector2.RIGHT
	var across: Vector2 = along.orthogonal()
	var slide: float = age_s / maxf(tuning.mark_s, 0.001) * GUST_PX
	for nth: int in STREAKS:
		var start: Vector2 = at + across * (float(nth) - 1.0) * 5.0 + along * (slide - GUST_PX * 0.5 - float(nth) * 3.0)
		draw_line(start, start + along * (GUST_PX * 0.5), Color(EDGE, alpha), 3.0)
		draw_line(start, start + along * (GUST_PX * 0.5), Color(COLD if nth == 1 else PALE, alpha), 1.0)
