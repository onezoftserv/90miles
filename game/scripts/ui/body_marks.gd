class_name BodyMarks
extends Control
## inventory-hud "Hidden mark" (design D1, D9): a 7×5 px closed eye over every player of the run
## whose stealth state is hidden, the local player included, on every peer. It is drawn in the HUD
## layer, so the night tint and the Suave filter, which apply to the world view only, leave its
## colours alone. Each frame a mark is placed from its body's canvas position mapped into the HUD:
## centred over the body at whole pixels, its bottom edge 3 px above the drawn head (BodyLook), or
## above the name tag's label while the tag shows. A submerged diver gets none, and nothing is drawn
## while a screen is over the run or for a body that has left the island or is gone.
## guardacostas-stealth "Patrol cues", as art-guardacostas D7 draws it: an open eye over every player whose
## shown spot fraction (`PlayerBody.spot_shown`, the host's net_spot) is above 0 and who is not hidden
## (the closed eye wins), placed the same way: the kit's 11×7 `eye_open_plate` (a cream almond with a dark
## iris on a dark plate) and under it a bar sharing the plate's bottom row, 11×11 in all. The bar's 9 inner
## cells fill from the left with the fraction (`bar_cells`), cream below half, orange from half and the
## alert red from three quarters (`bar_color`), on the empty track's blue.
## faena-ajena "A teammate's hold ring": the prompt's 10×10 hold ring (HudRing) over every teammate whose
## timed hold is under way (`PlayerBody.work_fraction`: the hold itself on the host, the host's net_work on
## a client), filled as far as the hold has gone, placed the same way. Never over this peer's own player,
## whose ring is its prompt's; the rope, the closed eye and the open eye win over it.
## guardacostas-capture "Capture cues": a 7×5 px rope mark over every captive (`PlayerBody.captive`, the
## host's net_capture), the local player included, placed the same way; it wins over both eyes. A taken
## captive is out of play and gets none.

const MARK_SIZE: Vector2 = Vector2(7.0, 5.0)
## Space between the mark's bottom edge and the head or the name tag.
const HEAD_GAP_PX: float = 3.0
## The 1 px outline and the eye's ground: the HUD panels' dark blue.
const OUTLINE_COLOR: Color = HudStyle.OUTLINE
## The eye: the HUD's cream.
const EYE_COLOR: Color = HudStyle.CREAM
## A closed eye in the 5×3 inside the outline: the lid's curve and two lashes, by pixel.
const EYE_PIXELS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(4, 0),
	Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
	Vector2i(1, 2), Vector2i(3, 2),
]
## The open eye with its bar: the 11×7 plate and the bar in its frame, sharing its bottom row (que-se-vea-de-lejos: the
## bar is 3 px tall, not 1).
const EYE_SIZE: Vector2 = Vector2(11.0, 11.0)
const BAR_PX: float = 3.0
## The plate's height; the bar's frame starts on its last row.
const PLATE_HEIGHT: int = 7
## The bar's inner cells, filled from the left.
const BAR_CELLS: int = 9
## The bar's empty cells: the HUD's track blue.
const BAR_TRACK: Color = HudStyle.TRACK
## The plate's icon in the theme (`HudMarks/icons/eye_open_plate`), so the art rules find it in use.
const PLATE_ICON: StringName = &"eye_open_plate"
const ICON_TYPE: StringName = &"HudMarks"
## The rope in the 5×3 inside the outline: a braid, by pixel.
const ROPE_PIXELS: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(2, 0), Vector2i(4, 0),
	Vector2i(1, 1), Vector2i(3, 1),
	Vector2i(0, 2), Vector2i(2, 2), Vector2i(4, 2),
]
const ROPE_COLOR: Color = HudStyle.CREAM
const TAG_NAME: StringName = &"NameTag"
## empapao: the shoulders sit at this share of the head's height over the feet.
const SHOULDER_SHARE: float = 0.65
## A drip: 1 px wide, 2 px tall.
const DRIP_SIZE: Vector2 = Vector2(1.0, 2.0)
## faena-ajena: a teammate's hold ring, the prompt's own.
const RING_SIZE: Vector2 = HudRing.SIZE
## Every mark layer, so a speech bubble over a player can sit above its mark (design.md P11).
const GROUP: StringName = &"body_marks"

## The run's session (its players), or null.
var session: CoopSession = null
## The peer whose player this is: it gets no teammate's ring (its own ring is its prompt's).
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas (the world view's own pixels, camera applied) into the HUD.
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## Nothing is drawn while a screen is shown over the run.
var screen_shown: bool = false
# Each marked body's rect in HUD pixels, in the session's peer order.
var _marked: Array[Node] = []
var _rects: Array[Rect2] = []
# The same for the open eyes.
var _eyed: Array[Node] = []
var _eye_rects: Array[Rect2] = []
# The same for the rope marks.
var _roped: Array[Node] = []
var _rope_rects: Array[Rect2] = []
# The same for the teammates' hold rings, with how full each is.
var _ringed: Array[Node] = []
var _ring_rects: Array[Rect2] = []
var _ring_fills: Array[float] = []
## empapao "Drips on the figure": the numbers of the drips, and the drips' own clock.
var soak_tuning: SoakTuning = SoakTuning.standard()
var soak_clock_s: float = 0.0
# The soaked bodies out of the water, and each one's shoulders in HUD pixels.
var _soaked: Array[Node] = []
var _soak_points: Array[Vector2] = []
# telefono-humilde: whether the last picture had anything of this: nothing after nothing is not drawn again.
var _drew: bool = false


func _ready() -> void:
	add_to_group(GROUP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


func _process(_delta: float) -> void:
	soak_clock_s += maxf(_delta, 0.0)
	tick()


## Follows the players of `run_session` from now on, as `peer_id`'s peer.
func bind(run_session: CoopSession, peer_id: int = CoopSession.HOST_ID) -> void:
	session = run_session
	local_peer = peer_id
	tick()


## Places the marks for this frame.
func tick() -> void:
	_marked.clear()
	_rects.clear()
	_eyed.clear()
	_eye_rects.clear()
	_roped.clear()
	_rope_rects.clear()
	_ringed.clear()
	_ring_rects.clear()
	_ring_fills.clear()
	_soaked.clear()
	_soak_points.clear()
	if not screen_shown and is_instance_valid(session):
		for peer_id: int in session.peer_ids():
			var player := session.body(peer_id)
			if _dripping(player):
				_soaked.append(player)
				_soak_points.append(_shoulders(player))
			if _captive(player):
				_roped.append(player)
				_rope_rects.append(_place(player))
			elif _hidden(player):
				_marked.append(player)
				_rects.append(_place(player))
			elif _spotted(player):
				_eyed.append(player)
				_eye_rects.append(_place(player, EYE_SIZE))
			elif peer_id != local_peer and _working(player):
				_ringed.append(player)
				_ring_rects.append(_place(player, RING_SIZE))
				_ring_fills.append(player.work_fraction())
	var draws: bool = not (_soak_points.is_empty() and _rects.is_empty() and _eye_rects.is_empty() and _ring_rects.is_empty() and _rope_rects.is_empty())
	if draws or _drew:
		queue_redraw()
	_drew = draws


func has_mark(player: PlayerBody) -> bool:
	return _marked.has(player)


## True when the rope mark shows over `player` (a captive).
func has_rope(player: PlayerBody) -> bool:
	return _roped.has(player)


## The rope mark's rect over `player` in HUD pixels, or an empty rect without one.
func rope_rect(player: PlayerBody) -> Rect2:
	var index: int = _roped.find(player)
	return _rope_rects[index] if index >= 0 else Rect2()


## True when an open eye shows over `player`: a spot fraction above 0 and not hidden.
func has_open_eye(player: PlayerBody) -> bool:
	return _eyed.has(player)


## The open eye's rect over `player` in HUD pixels, or an empty rect without one.
func eye_rect(player: PlayerBody) -> Rect2:
	var index: int = _eyed.find(player)
	return _eye_rects[index] if index >= 0 else Rect2()


## How full the open eye over `player` is, 0 to 1 (0 without one).
func eye_fill(player: PlayerBody) -> float:
	return clampf(player.spot_shown, 0.0, 1.0) if has_open_eye(player) else 0.0


## How many of the bar's BAR_CELLS are filled for a fill of `fraction`: round(9 × fraction).
static func bar_cells(fraction: float) -> int:
	return clampi(roundi(BAR_CELLS * fraction), 0, BAR_CELLS)


## The bar's fill colour for `fraction`: cream below half, orange from half, the alert red from three
## quarters.
static func bar_color(fraction: float) -> Color:
	if fraction >= 0.75:
		return HudStyle.ALERT
	if fraction >= 0.5:
		return HudStyle.ORANGE
	return HudStyle.CREAM


## The plate's texture, from the theme.
func plate_texture() -> Texture2D:
	return get_theme_icon(PLATE_ICON, ICON_TYPE)


## faena-ajena: true when a teammate's hold ring shows over `player`.
func has_ring(player: PlayerBody) -> bool:
	return _ringed.has(player)


## The hold ring's rect over `player` in HUD pixels, or an empty rect without one.
func ring_rect(player: PlayerBody) -> Rect2:
	var index: int = _ringed.find(player)
	return _ring_rects[index] if index >= 0 else Rect2()


## How full the hold ring over `player` is, 0 to 1 (0 without one).
func ring_fill(player: PlayerBody) -> float:
	var index: int = _ringed.find(player)
	return _ring_fills[index] if index >= 0 else 0.0


## True when anything is marked over `player`: the closed eye, the open one, the rope or a teammate's
## hold ring (what a speech bubble or the interact prompt stacks over).
func has_marker(player: PlayerBody) -> bool:
	return has_mark(player) or has_open_eye(player) or has_rope(player) or has_ring(player)


## The rect of whichever mark shows over `player` (an empty rect without one).
func marker_rect(player: PlayerBody) -> Rect2:
	if has_rope(player):
		return rope_rect(player)
	if has_ring(player):
		return ring_rect(player)
	return mark_rect(player) if has_mark(player) else eye_rect(player)


## lo-que-hace-el-de-al-lado: every mark of whichever kind on show, in HUD pixels.
func marker_rects() -> Array[Rect2]:
	return _rects + _eye_rects + _rope_rects + _ring_rects


## The mark's rect over `player` in HUD pixels, or an empty rect without one.
func mark_rect(player: PlayerBody) -> Rect2:
	var index: int = _marked.find(player)
	return _rects[index] if index >= 0 else Rect2()


## Every mark on show, in HUD pixels.
func mark_rects() -> Array[Rect2]:
	return _rects.duplicate()


## empapao: true when drips are drawn beside `player` (soaked, out of the water, on the island).
func has_drips(player: PlayerBody) -> bool:
	return _soaked.has(player)


## empapao: the top-left pixel of each drip beside `player` now, in HUD pixels (empty without any).
func drip_points(player: PlayerBody) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var index: int = _soaked.find(player)
	if index < 0 or soak_tuning == null:
		return points
	for drip: int in maxi(soak_tuning.drip_count, 0):
		points.append(_soak_points[index] + SoakLook.drip_offset(drip, soak_clock_s, soak_tuning, HurtCues.reduce_flashes))
	return points


## The colours a mark is drawn in: the outline, then the eye.
func mark_colors() -> PackedColorArray:
	return PackedColorArray([OUTLINE_COLOR, EYE_COLOR])


# Lit and not hidden: a shown spot fraction above 0 on a body still on the island.
func _spotted(player: PlayerBody) -> bool:
	if not is_instance_valid(player) or not player.is_inside_tree() or player.left_island:
		return false
	return player.spot_shown > 0.0 and player.stealth_state != MovementStep.Stealth.HIDDEN


# faena-ajena: a teammate on the island, on their feet, with a timed hold under way.
func _working(player: PlayerBody) -> bool:
	if not is_instance_valid(player) or not player.is_inside_tree() or player.left_island or player.downed:
		return false
	return player.work_fraction() >= 0.0


# A captive still on the island (led, in the dinghy or aboard the boat).
func _captive(player: PlayerBody) -> bool:
	if not is_instance_valid(player) or not player.is_inside_tree() or player.left_island:
		return false
	return player.captive


# empapao: soaked (the synced status), out of the water and still on the island.
func _dripping(player: PlayerBody) -> bool:
	if soak_tuning == null or not is_instance_valid(player) or not player.is_inside_tree() or player.left_island:
		return false
	if player.meters == null or player.meters.dead or not player.meters.has_status(DataEnums.Status.SOAKED):
		return false
	return player.movement_state != MovementStep.Move.SWIM and player.movement_state != MovementStep.Move.DIVE


# The middle of the figure's shoulders, in whole HUD pixels.
func _shoulders(player: PlayerBody) -> Vector2:
	var look := player.get_node_or_null(^"BodyLook") as BodyLook
	var head: float = look.head_y() if look != null else 0.0
	var at: Vector2 = to_hud.call(player.get_global_transform_with_canvas() * (Vector2(0.0, head * SHOULDER_SHARE) + PlayerLook.off_of(player)))
	return at.round()


func _hidden(player: PlayerBody) -> bool:
	if not is_instance_valid(player) or not player.is_inside_tree() or player.left_island:
		return false
	return player.stealth_state == MovementStep.Stealth.HIDDEN


# Centred over the body, its bottom HEAD_GAP_PX above the head or the shown name tag.
func _place(player: PlayerBody, mark_size: Vector2 = MARK_SIZE) -> Rect2:
	var canvas: Transform2D = player.get_global_transform_with_canvas()
	var anchor: Vector2 = to_hud.call(canvas * Vector2(PlayerLook.off_of(player).x, 0.0))
	var head: Vector2 = to_hud.call(canvas * Vector2(0.0, _top_of(player)))
	var bottom: float = roundf(head.y) - HEAD_GAP_PX
	return Rect2(Vector2(roundf(anchor.x - mark_size.x / 2.0), bottom - mark_size.y), mark_size)


# The topmost drawn point over the body's origin, in its own pixels: the name tag's label while the
# tag shows, else the head.
func _top_of(player: PlayerBody) -> float:
	var look := player.get_node_or_null(^"BodyLook") as BodyLook
	var top: float = (look.head_y() if look != null else 0.0) + PlayerLook.off_of(player).y
	var tag := player.get_node_or_null(NodePath(TAG_NAME)) as NameTag
	if tag != null and tag.visible and tag.label != null:
		top = minf(top, tag.position.y + tag.label.position.y)
	return top


func _draw() -> void:
	if soak_tuning != null:
		for index: int in _soak_points.size():
			for drip: int in maxi(soak_tuning.drip_count, 0):
				var offset: Vector2 = SoakLook.drip_offset(drip, soak_clock_s, soak_tuning, HurtCues.reduce_flashes)
				draw_rect(Rect2(_soak_points[index] + offset, DRIP_SIZE), soak_tuning.drip_color)
	for rect: Rect2 in _rects:
		draw_rect(rect, OUTLINE_COLOR)
		var inside: Vector2 = rect.position + Vector2.ONE
		for pixel: Vector2i in EYE_PIXELS:
			draw_rect(Rect2(inside + Vector2(pixel), Vector2.ONE), EYE_COLOR)
	for i: int in _eye_rects.size():
		_draw_open_eye(_eye_rects[i], clampf((_eyed[i] as PlayerBody).spot_shown, 0.0, 1.0))
	for i: int in _ring_rects.size():
		HudRing.draw_on(self, _ring_rects[i].position, _ring_fills[i])
	for rect: Rect2 in _rope_rects:
		draw_rect(rect, OUTLINE_COLOR)
		var inside: Vector2 = rect.position + Vector2.ONE
		for pixel: Vector2i in ROPE_PIXELS:
			draw_rect(Rect2(inside + Vector2(pixel), Vector2.ONE), ROPE_COLOR)


# The kit's plate, then the bar sharing its bottom row: a dark frame with cut bottom corners round 9 cells,
# `bar_cells` of them in `bar_color`, the rest the track.
func _draw_open_eye(rect: Rect2, fraction: float) -> void:
	var plate: Texture2D = plate_texture()
	if plate != null:
		draw_texture(plate, rect.position)
	var top: Vector2 = rect.position + Vector2(0.0, PLATE_HEIGHT - 1)
	draw_rect(Rect2(top, Vector2(EYE_SIZE.x, BAR_PX + 1.0)), OUTLINE_COLOR)
	draw_rect(Rect2(top + Vector2(1.0, BAR_PX + 1.0), Vector2(EYE_SIZE.x - 2.0, 1.0)), OUTLINE_COLOR)
	var filled: int = bar_cells(fraction)
	var color: Color = bar_color(fraction)
	for cell: int in BAR_CELLS:
		draw_rect(Rect2(top + Vector2(1.0 + cell, 1.0), Vector2(1.0, BAR_PX)), color if cell < filled else BAR_TRACK)
