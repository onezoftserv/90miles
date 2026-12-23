class_name PartyMarks
extends Control
## mira-pa-lla (ui-shell "Marks from the party"): what teammates point at and say, where this player can
## see it. A pointed spot gets four corners in the pointer's clothing colour and a plate over it, "Papo:
## ¡Mira! Coco", naming what this peer sees there; it follows a creature that walks. Out of view, the
## plate stands at the frame's edge with an arrow. A phrase said out of view, whose bubble nobody here
## could read, gets the same plate and arrow, and so does (una-vuelta-mas) one said from behind the HUD's windows.
## One of each a player, the newest. It sends only this player's own pointing and changes nothing of the run.
## Solo has none.

## sin-llamada: a friend in another place said `line`, their name in it.
signal said_elsewhere(line: String)

## Seconds a mark stays, and a phrase from out of view.
const MARK_S: float = 6.0
const SHOUT_S: float = 4.0
const FADE_S: float = 0.4
const FONT_SIZE: int = 8
const PLATE_HEIGHT: float = 13.0
const PAD_PX: float = 3.0
const CORNER_PX: float = 8.0
const RISE_PX: float = 14.0
const SLIDE_STEP_PX: float = 8.0
const SLIDE_TRIES: int = 24
const CUE: StringName = &"ping_mark"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
var avoid: Callable = func() -> Array[Rect2]: return []
var held: bool = false
## con-ojos-frescos: what a plate over a spot also keeps off while there is another side for it: the names over the
## friends' heads, and this player's own figure. RunHud sets it.
var spare: Callable = func() -> Array[Rect2]: return []
## Whose arrow art the plates at the edge carry.
var arrows: TeammatePointers = null
var shouts: Array[Shout] = []

var _text: HudText = HudText.load_default()


## One mark or phrase on show.
class Shout:
	extends RefCounted

	var peer_id: int = 0
	## A pointed spot; otherwise a phrase, shown only while its speaker is out of view.
	var marks_spot: bool = false
	## The spot in session coordinates, and the thing there it follows (or the speaker).
	var at: Vector2 = Vector2.ZERO
	var follows: Node2D = null
	var text: String = ""
	var color: Color = HudStyle.CREAM
	var left_s: float = 0.0
	## Where it is drawn, in HUD pixels: the plate (empty: not shown), the spot and the arrow's octant.
	var plate: Rect2 = Rect2()
	var point: Vector2 = Vector2.ZERO
	var octant: int = -1
	## una-vuelta-mas: which side of its spot the plate took (an index of `_beside`'s), or -1 before it has one.
	var side: int = -1


func _init() -> void:
	name = &"PartyMarks"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


func bind(run_session: CoopSession, local_peer_id: int) -> void:
	session = run_session
	local_peer = local_peer_id
	session.party_pointed.connect(_on_pointed)
	session.quick_chat_shown.connect(_on_phrase)


## Whether a quick press would point now: ashore, alive and with a friend connected.
func can_point() -> bool:
	var body := session.body(local_peer) if is_instance_valid(session) else null
	if body == null or body.meters.dead or session.off_island(local_peer):
		return false
	return session.peer_ids().any(func(peer: int) -> bool: return peer != local_peer and not session.is_dropped(peer))


## This player points: at the mouse, or with a gamepad at the thing nearest where the walk stick leans
## (nearest the player with the stick at rest).
func point(device: InputLabels.Device) -> void:
	if not is_instance_valid(session):
		return
	if not can_point():
		return
	var body := session.body(local_peer)
	var at: Vector2 = session.to_local(body.get_global_mouse_position())
	if device != InputLabels.Device.KEYBOARD:
		var lean: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
		at = body.position + lean * PartyMark.LEAN_TILES * PartyMark.TILE_PX
		var near: Node2D = PartyMark.thing_near(session, at, PartyMark.LEAN_SNAP_TILES)
		if near != null:
			at = session.to_local(near.global_position)
	session.point_at(at)


## The mark (or, with `marks_spot` false, the phrase) of `peer_id` kept now, or null.
func shout_of(peer_id: int, marks_spot: bool = true) -> Shout:
	for shout: Shout in shouts:
		if shout.peer_id == peer_id and shout.marks_spot == marks_spot:
			return shout
	return null


func _on_pointed(peer_id: int, at: Vector2) -> void:
	var words: String = _text.line(&"party_mark", CoopSession.locale_of(session))
	var thing: Node2D = PartyMark.thing_near(session, at)
	var called: String = PartyMark.name_of(thing, session.body(local_peer), CoopSession.locale_of(session))
	if not called.is_empty():
		words = _text.line(&"party_mark_thing", CoopSession.locale_of(session)) % called
	var shout: Shout = _add(peer_id, true, words, MARK_S)
	if shout != null:
		shout.at = at
		shout.follows = thing
		PromiseMark.play_cue(CUE)


func _on_phrase(peer_id: int, _slot: int) -> void:
	if session.body(peer_id) == null:
		return
	# Whoever walks as a crab speaks from the crab, not from where they fell.
	var speaker: Node2D = Cangrejos.figure_of(session, peer_id)
	var bubble := speaker.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	if peer_id == local_peer or bubble == null:
		return
	# Somebody in another place (at sea, on the island left behind, waiting on the next shore) is heard with no
	# bubble in sight: whoever watches a friend sees with that friend's eyes.
	var eyes: int = session.peer_of(session.watched) if is_instance_valid(session.watched) else local_peer
	if not speaker.is_visible_in_tree() or session.off_island(peer_id) != session.off_island(eyes):
		said_elsewhere.emit("%s: %s" % [session.player_name(peer_id), bubble.text])
		return
	var shout: Shout = _add(peer_id, false, bubble.text, SHOUT_S)
	if shout != null:
		shout.follows = speaker


# A new one of its kind for `peer_id`, in place of the last; null when the two are not on one island.
func _add(peer_id: int, marks_spot: bool, words: String, seconds: float) -> Shout:
	if session.off_island(peer_id) or session.off_island(local_peer):
		return null
	shouts.erase(shout_of(peer_id, marks_spot))
	var shout := Shout.new()
	shout.peer_id = peer_id
	shout.marks_spot = marks_spot
	shout.text = words if peer_id == local_peer else "%s: %s" % [session.player_name(peer_id), words]
	shout.color = TeammateBlock.chip_color(session.body(peer_id).look_slot)
	shout.left_s = seconds
	shouts.append(shout)
	return shout


## Ages the shouts and places them for this frame.
func tick(delta: float = 0.0) -> void:
	if shouts.is_empty():
		return
	var kept: Array[Shout] = []
	var blocked: Array[Rect2] = []
	blocked.assign(avoid.call())
	var away: bool = held or not is_instance_valid(session) or session.off_island(local_peer)
	for shout: Shout in shouts:
		shout.left_s -= maxf(delta, 0.0)
		var lost: bool = not shout.marks_spot and not is_instance_valid(shout.follows)
		if shout.left_s <= 0.0 or lost:
			continue
		kept.append(shout)
		shout.plate = Rect2()
		if not away:
			_place(shout, blocked)
	shouts = kept
	queue_redraw()


func _place(shout: Shout, blocked: Array[Rect2]) -> void:
	if is_instance_valid(shout.follows) and shout.follows.is_inside_tree():
		shout.at = session.to_local(shout.follows.global_position)
	shout.point = to_hud.call(session.get_global_transform_with_canvas() * shout.at)
	var size := Vector2(ceilf(_width(shout.text)) + PAD_PX * 2.0, PLATE_HEIGHT)
	shout.octant = -1
	if SiteArrow.VIEW.has_point(shout.point) and not _is_tucked(shout):
		if shout.marks_spot:
			shout.plate = _beside(shout.point, size, blocked, shout)
		return
	shout.octant = SiteArrow.octant_of(shout.point)
	size.x += SiteArrow.ARROW_SIZE.x + PAD_PX
	var frame: Rect2 = SiteArrow.frame
	var from: Vector2 = SiteArrow.place(shout.point).get_center() - size / 2.0
	var rect := Rect2(from.clamp(frame.position, frame.end - size).floor(), size)
	shout.plate = TeammatePointers.clear_place(rect, blocked, SLIDE_STEP_PX, SLIDE_TRIES)
	if shout.plate.has_area():
		blocked.append(shout.plate)


# la-cara-del-jefe: a spot's words go over it, or under it, or to one side, wherever nobody's bubble and no window
# is in the way; over it when every side is taken. con-ojos-frescos: and clear of the friends' names and this
# player's figure (`spare`), if there is such a side. una-vuelta-mas: the side it has comes first: chosen anew every
# frame, the words jumped from one side to another each time somebody's name moved a pixel.
func _beside(point: Vector2, size: Vector2, blocked: Array[Rect2], shout: Shout = null) -> Rect2:
	var places: Array[Rect2] = []
	for from: Vector2 in [Vector2(-size.x / 2.0, -RISE_PX - size.y), Vector2(-size.x / 2.0, RISE_PX), Vector2(RISE_PX, -size.y / 2.0), Vector2(-RISE_PX - size.x, -size.y / 2.0)] as Array[Vector2]:
		places.append(Rect2((point + from).clamp(SiteArrow.VIEW.position, SiteArrow.VIEW.end - size).floor(), size))
	var order: Array[int] = []
	order.assign(range(places.size()))
	if shout != null and shout.side >= 0:
		order.erase(shout.side)
		order.push_front(shout.side)
	var free: Array[int] = order.filter(func(nth: int) -> bool: return not _touches(places[nth], blocked))
	var kept_off: Array[Rect2] = []
	kept_off.assign(spare.call())
	var clear: Array[int] = free.filter(func(nth: int) -> bool: return not _touches(places[nth], kept_off))
	var side: int = clear[0] if not clear.is_empty() else (free[0] if not free.is_empty() else 0)
	if shout != null:
		shout.side = side
	return places[side]


# una-vuelta-mas: whether a phrase's own bubble finds no room to be read (SpeechBubble.tucked).
func _is_tucked(shout: Shout) -> bool:
	if shout.marks_spot or not is_instance_valid(shout.follows):
		return false
	var bubble := shout.follows.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble != null and bubble.tucked


static func _touches(place: Rect2, taken: Array[Rect2]) -> bool:
	return taken.any(func(rect: Rect2) -> bool: return rect.intersects(place))


## The plates on show now.
func plate_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for shout: Shout in shouts:
		if shout.plate.has_area() and is_visible_in_tree():
			rects.append(shout.plate)
	return rects


func _width(words: String) -> float:
	return get_theme_default_font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x


func _draw() -> void:
	for shout: Shout in shouts:
		if not shout.plate.has_area():
			continue
		var alpha: float = clampf(shout.left_s / FADE_S, 0.0, 1.0)
		if shout.octant < 0:
			_draw_corners(shout.point.floor(), Color(shout.color, alpha), alpha)
		draw_rect(shout.plate, Color(HudStyle.OUTLINE, 0.92 * alpha))
		draw_rect(shout.plate.grow(-0.5), Color(shout.color, alpha), false, 1.0)
		var text_at := Vector2(shout.plate.position.x + PAD_PX, shout.plate.end.y - PAD_PX)
		if shout.octant >= 0:
			_draw_arrow(shout, alpha)
			text_at.x += SiteArrow.ARROW_SIZE.x + PAD_PX
		draw_string(get_theme_default_font(), text_at, shout.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, Color(HudStyle.CREAM, alpha))


# As SiteArrow: whole quarter turns of the straight or the diagonal arrow.
func _draw_arrow(shout: Shout, alpha: float) -> void:
	var even: bool = shout.octant % 2 == 0
	var texture: Texture2D = null if arrows == null else (arrows.straight if even else arrows.diagonal)
	if texture == null:
		return
	var turns: int = shout.octant / 2 if even else ((shout.octant + 1) / 2) % 4
	var centre := Vector2(shout.plate.position.x + PAD_PX + SiteArrow.ARROW_SIZE.x / 2.0, shout.plate.get_center().y)
	draw_set_transform(centre, float(turns) * PI / 2.0, Vector2.ONE)
	draw_texture(texture, -SiteArrow.ARROW_SIZE / 2.0, Color(1.0, 1.0, 1.0, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# Four corners round the spot, dark under the colour so they read on sand and on sea.
func _draw_corners(at: Vector2, color: Color, alpha: float) -> void:
	for pass_nth: int in 2:
		var ink: Color = Color(HudStyle.OUTLINE, alpha) if pass_nth == 0 else color
		var width: float = 3.0 if pass_nth == 0 else 1.0
		for side: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)] as Array[Vector2]:
			var corner: Vector2 = at + side * CORNER_PX
			draw_line(corner, corner - Vector2(side.x * 4.0, 0.0), ink, width)
			draw_line(corner, corner - Vector2(0.0, side.y * 4.0), ink, width)
