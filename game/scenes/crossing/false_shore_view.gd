class_name FalseShoreView
extends Node2D
## fe-en-la-orilla (crossing "False lights"): the lights on the horizon of the last crossing, drawn
## for this peer's own player. The true shore: a low dark line with steady warm lights, dead ahead
## on the line the vessel sails; every rider sees it. The false one: brighter lights off to one
## side that flicker, drawn only while this peer's player sees them (FalseShore.believes), so a
## teammate without the effect sees the true ones alone. A small course mark sits under the lights
## this player trusts: under the false ones for a believer, under the true ones for anyone else.
## When the vessel has followed the false lights for a while, one line says so to every rider.
## It reads its parent crossing every frame and changes nothing. Drawing only.

const NODE_NAME: StringName = &"FalseShoreView"
## Over the sea and the hazards, under the deck.
const Z: int = -28
const HORIZON_INSET_PX: float = 6.0
const SHORE: Color = Color("#222034")
const TRUE_LIGHT: Color = Color("#eec39a")
const FALSE_LIGHT: Color = Color("#fbf236")
const FALSE_GLOW: Color = Color("#ffffff")
const MARK: Color = Color("#ffedde")
const LINE_SIZE: Vector2 = Vector2(320.0, 10.0)
const LINE_DROP_PX: float = 14.0

## The peer whose view this is; the session's own by default (tests set it).
var local_peer: int = 0
## Seconds this view has run: the false lights' flicker reads it, so peers need not agree on it.
var clock_s: float = 0.0

var _line: Label = Label.new()


static func create() -> FalseShoreView:
	var view := FalseShoreView.new()
	view.name = NODE_NAME
	view.z_as_relative = false
	view.z_index = Z
	return view


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	_line.name = &"Line"
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.add_theme_color_override(&"font_color", MARK)
	_line.add_theme_color_override(&"font_outline_color", SHORE)
	_line.add_theme_constant_override(&"outline_size", 2)
	_line.size = LINE_SIZE
	_line.visible = false
	add_child(_line)


func _process(delta: float) -> void:
	clock_s += delta
	var crossing := get_parent() as Crossing
	var said: String = line_text()
	if _line.visible != (not said.is_empty()):
		_line.visible = not said.is_empty()
	if _line.visible and crossing != null:
		_line.text = said
		_line.position = true_center(crossing) - global_position + Vector2(-LINE_SIZE.x * 0.5, LINE_DROP_PX)
	queue_redraw()


## Whether this peer's player sees the true lights now, and the false ones.
func shows_true() -> bool:
	var crossing := get_parent() as Crossing
	return crossing != null and crossing.fe.true_shown(crossing) and crossing.peers().has(_viewer())


func shows_false() -> bool:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true() or not crossing.fe.false_shown(crossing):
		return false
	return crossing.fe.believes(_viewer_meters(crossing))


## Where the course mark leans for this peer's player: FalseShore.WEST or EAST toward the false
## lights, 0 straight on.
func lean() -> int:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true():
		return 0
	return crossing.fe.lean(crossing, _viewer_meters(crossing))


## The line every rider reads once the vessel has followed the false lights a while, or "".
func line_text() -> String:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true() or not crossing.fe.noticed():
		return ""
	var session: CoopSession = crossing.session()
	return crossing.fe.tuning.notice(CoopSession.locale_of(session) if is_instance_valid(session) else CoopSession.DEFAULT_LOCALE)


## The middle of the true shore's lights and of the false ones, in session coordinates: on the
## sea's north edge, over their lane beside the vessel's lateral position, kept inside the sea.
func true_center(crossing: Crossing) -> Vector2:
	return _on_horizon(crossing, 0.0)


func false_center(crossing: Crossing) -> Vector2:
	return _on_horizon(crossing, crossing.fe.false_lane(crossing))


## Which of the false lights are lit at this view's clock: `lights` flags, changing `flicker_hz`
## times a second. The true lights are always all lit. la-candela-viva: with "Reducir destellos" they do not
## blink: once a second one of them goes out and the one before comes back, so they are still told apart.
func false_lit(tuning: FeTuning) -> Array[bool]:
	var flags: Array[bool] = []
	if HurtCues.reduce_flashes:
		for nth: int in maxi(tuning.lights, 0):
			flags.append(nth != posmod(floori(clock_s) * 2, maxi(tuning.lights, 1)))
		return flags
	var tick: int = int(floorf(clock_s * tuning.flicker_hz))
	for nth: int in maxi(tuning.lights, 0):
		var roll: float = float(hash(Vector2i(tick, nth)) & 0xffff) / 65536.0
		flags.append(roll < tuning.flicker_lit_share)
	return flags


## mar-de-luna: the lights this peer's player sees, glinting through the night's dark (drawing only),
## in world px as (x, y, radius): the true shore's while shown, the false ones' while believed, each
## its span's half plus `extra_px`.
func glints(extra_px: float) -> Array[Vector3]:
	var found: Array[Vector3] = []
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true():
		return found
	var to_world: Transform2D = (crossing.get_parent() as Node2D).global_transform if crossing.get_parent() is Node2D else Transform2D.IDENTITY
	var tuning: FeTuning = crossing.fe.tuning
	var radius: float = float(maxi(tuning.lights - 1, 0)) * tuning.light_gap_px * 0.5 + extra_px
	var centers: Array[Vector2] = [true_center(crossing)]
	if shows_false():
		centers.append(false_center(crossing))
	for center: Vector2 in centers:
		var at: Vector2 = to_world * center
		found.append(Vector3(at.x, at.y, radius))
	return found


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or not shows_true():
		return
	var tuning: FeTuning = crossing.fe.tuning
	var span: float = float(maxi(tuning.lights - 1, 0)) * tuning.light_gap_px
	var here: Vector2 = true_center(crossing) - global_position
	draw_rect(Rect2(here.x - span * 0.5 - 4.0, here.y + 1.0, span + 8.0, 1.0), SHORE)
	for nth: int in maxi(tuning.lights, 0):
		draw_rect(Rect2(here.x - span * 0.5 + float(nth) * tuning.light_gap_px, here.y, 1.0, 1.0), TRUE_LIGHT)
	var trusted: Vector2 = here
	if shows_false():
		var there: Vector2 = false_center(crossing) - global_position
		var lit: Array[bool] = false_lit(tuning)
		for nth: int in lit.size():
			if not lit[nth]:
				continue
			var x: float = there.x - span * 0.5 + float(nth) * tuning.light_gap_px
			draw_rect(Rect2(x - 1.0, there.y - 1.0, 2.0, 2.0), FALSE_LIGHT)
			draw_rect(Rect2(x, there.y - 1.0, 1.0, 1.0), FALSE_GLOW)
		trusted = there
	# The course mark: a small caret under the lights this player trusts.
	draw_rect(Rect2(trusted.x, trusted.y + 4.0, 1.0, 1.0), MARK)
	draw_rect(Rect2(trusted.x - 1.0, trusted.y + 5.0, 3.0, 1.0), MARK)


func _on_horizon(crossing: Crossing, lane: float) -> Vector2:
	var sea: Rect2 = crossing.sea_rect()
	var x: float = crossing.deck_center().x + (lane - crossing.steer.position) * Crossing.TILE_PX + CrossingRide.slip_px(crossing)
	return Vector2(clampf(x, sea.position.x + 24.0, sea.end.x - 24.0), sea.position.y + HORIZON_INSET_PX)


func _viewer() -> int:
	if local_peer != 0:
		return local_peer
	var crossing := get_parent() as Crossing
	var session: CoopSession = crossing.session() if crossing != null else null
	return session.multiplayer.get_unique_id() if is_instance_valid(session) else 1


func _viewer_meters(crossing: Crossing) -> SurvivalMeters:
	var body: PlayerBody = crossing.body_of(_viewer())
	return body.meters if is_instance_valid(body) else null
