class_name PartyMarks
extends Control
## mira-pa-lla (ui-shell "Marks from the party"): what teammates point at and say, where this player can
## see it. A pointed spot gets four corners in the pointer's clothing colour and a plate over it, "Papo:
## ¡Mira! Coco", naming what this peer sees there; it follows a creature that walks. Out of view, the
## plate stands at the frame's edge with an arrow. A phrase said out of view, whose bubble nobody here
## could read, gets the same plate and arrow. una-vuelta-mas, lo-que-no-cupo: one said in view whose bubble found no
## room gets them at the nearest place that is free. Phrases are told at sea too, and with a list or a sign open.
## como-lo-traes: in La captura's scene, where no bubble is, they stand over the window of who speaks.
## One of each a player, the newest. It sends only this player's own pointing and changes nothing of the run.
## Solo has none.

## sin-llamada: a friend in another place said `line`, their name in it.
signal said_elsewhere(line: String)

## Seconds a mark stays, and a phrase from out of view.
const MARK_S: float = 6.0
const SHOUT_S: float = 4.0
const FADE_S: float = 0.4
const PLATE_HEIGHT: float = 13.0
const PAD_PX: float = 3.0
const CORNER_PX: float = 8.0
const RISE_PX: float = 14.0
const SLIDE_STEP_PX: float = 8.0
const SLIDE_TRIES: int = 24
const NEAR_GAP_PX: float = 2.0
## como-lo-traes: where people are when it is no island and no crossing (those have the crossing's own id): on the
## island, before La captura's scene, or waiting on the next shore, which is together with nobody.
const ASHORE: int = 0
const IN_THE_SCENE: int = -1
const NOWHERE: int = -2
## The middle of the scene window's top: a phrase said in the scene goes to the free place nearest it.
const SCENE_SPOT: Vector2 = Vector2(320.0, 272.0)
const CUE: StringName = &"ping_mark"

var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
var avoid: Callable = func() -> Array[Rect2]: return []
## A screen, a list, a trade or a sign is open: no spot is marked.
var held: bool = false
## lo-que-no-cupo: a screen covers the run: no phrase either.
var screen_shown: bool = false
## con-ojos-frescos: what a plate over a spot also keeps off while there is another side for it: the names over the
## friends' heads, and the players' figures. RunHud sets it.
var spare: Callable = func() -> Array[Rect2]: return []
## Whose arrow art the plates at the edge carry.
var arrows: TeammatePointers = null
var shouts: Array[Shout] = []

var _text: HudText = HudText.load_default()


## One mark or phrase on show.
class Shout:
	extends RefCounted

	var peer_id: int = 0
	## A pointed spot; otherwise a phrase, shown only while its speaker is out of view or its bubble had no room.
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
	## lo-que-no-cupo: a phrase's own bubble, and whether it had no room when last seen: the plate outlives it.
	var bubble: SpeechBubble = null
	var tucked: bool = false
	## como-lo-traes: the place it was said in (`_place_of`).
	var place: int = ASHORE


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
	# One's own words are over one's head, but in La captura's scene nobody's are (SpeechBubble).
	if bubble == null or (peer_id == local_peer and not _in_the_scene()):
		return
	# Somebody in another place (at sea, on the island left behind, waiting on the next shore) is heard with no
	# bubble in sight.
	if not _together(peer_id) or not (speaker.is_visible_in_tree() or _in_the_scene()):
		said_elsewhere.emit("%s: %s" % [session.player_name(peer_id), bubble.text])
		return
	var shout: Shout = _add(peer_id, false, bubble.text, SHOUT_S)
	if shout != null:
		shout.follows = speaker
		shout.bubble = bubble


# lo-que-no-cupo: whose eyes this player sees with: a friend's while they watch one, their own as a crab.
func _eyes() -> int:
	return local_peer if Cangrejos.of(session).has(local_peer) else EarSpot.peer(session, local_peer)


# A crab is always ashore, beside somebody living.
func _is_ashore(peer_id: int) -> bool:
	return Cangrejos.of(session).has(peer_id) or not session.off_island(peer_id)


# como-lo-traes: La captura's scene holds every player out of play, on every peer: no bubble is drawn, and everybody
# watches the same window.
func _in_the_scene() -> bool:
	return session.capture != null and session.capture.playing


# The place `peer_id`'s player is in: ASHORE, IN_THE_SCENE, NOWHERE or the id of the crossing they ride. An id and not
# the crossing, which is freed when it ends.
func _place_of(peer_id: int) -> int:
	if _in_the_scene():
		return IN_THE_SCENE
	if _is_ashore(peer_id):
		return ASHORE
	var crossing: Crossing = Crossing.ridden_by(session, peer_id)
	return crossing.get_instance_id() if crossing != null else NOWHERE


# lo-que-no-cupo: whether `peer_id`'s player and `_eyes` are in one place: one island, or one crossing.
func _together(peer_id: int) -> bool:
	var place: int = _place_of(_eyes())
	return place != NOWHERE and place == _place_of(peer_id)


# Whether `shout` is still about where this player is. A word said in one place is not read in the next, as with the
# bubbles (CoopSession.fall_silent). One whose speaker and reader part before it could be read goes to the notice row.
func _is_here(shout: Shout) -> bool:
	if shout.marks_spot:
		return _is_ashore(_eyes())
	if _together(shout.peer_id):
		# como-lo-traes: everybody leaves an island in one call, so together is not enough: it was about there.
		return shout.place == _place_of(shout.peer_id)
	if _is_ashore(shout.peer_id) != _is_ashore(_eyes()) and shout.left_s > SHOUT_S / 2.0:
		said_elsewhere.emit(shout.text)
	return false


# A new one of its kind for `peer_id`, in place of the last; null when the two are not in one place. Nobody points
# at the sea from a crossing.
func _add(peer_id: int, marks_spot: bool, words: String, seconds: float) -> Shout:
	if not _together(peer_id) or (marks_spot and not _is_ashore(_eyes())):
		return null
	shouts.erase(shout_of(peer_id, marks_spot))
	var shout := Shout.new()
	shout.peer_id = peer_id
	shout.marks_spot = marks_spot
	shout.text = words if peer_id == local_peer else "%s: %s" % [session.player_name(peer_id), words]
	shout.color = TeammateBlock.chip_color(session.body(peer_id).look_slot)
	shout.left_s = seconds
	shout.place = _place_of(peer_id)
	shouts.append(shout)
	return shout


## Ages the shouts and places them for this frame. In the reader's own seconds: a host's world runs faster while the
## party rests.
func tick(delta: float = 0.0) -> void:
	if shouts.is_empty():
		return
	var kept: Array[Shout] = []
	var blocked: Array[Rect2] = []
	blocked.assign(avoid.call())
	var gone: bool = not is_instance_valid(session)
	for shout: Shout in shouts:
		shout.left_s -= EarClock.s(maxf(delta, 0.0))
		var lost: bool = gone or (not shout.marks_spot and not is_instance_valid(shout.follows))
		if shout.left_s <= 0.0 or lost or not _is_here(shout):
			continue
		kept.append(shout)
		var was: Rect2 = shout.plate
		shout.plate = Rect2()
		if not (held if shout.marks_spot else screen_shown):
			_place(shout, blocked, was)
	shouts = kept
	queue_redraw()


# `was`: where its plate stood the frame before.
func _place(shout: Shout, blocked: Array[Rect2], was: Rect2) -> void:
	if is_instance_valid(shout.follows) and shout.follows.is_inside_tree():
		shout.at = session.to_local(shout.follows.global_position)
	shout.point = to_hud.call(session.get_global_transform_with_canvas() * shout.at)
	var size := Vector2(ceilf(_width(shout.text)) + PAD_PX * 2.0, plate_height())
	shout.octant = -1
	if shout.place == IN_THE_SCENE:
		shout.plate = _near(SCENE_SPOT, size, blocked, blocked, was)
		if shout.plate.has_area():
			blocked.append(shout.plate)
		return
	# While their bubble can be read it is enough, also with their feet just out of the picture.
	if not shout.marks_spot and not _is_tucked(shout):
		return
	if SiteArrow.VIEW.has_point(shout.point):
		if shout.marks_spot:
			shout.plate = _beside(shout.point, size, blocked, shout)
		else:
			size.x += SiteArrow.ARROW_SIZE.x + PAD_PX
			var kept_off: Array[Rect2] = blocked.duplicate()
			kept_off.append_array(spare.call())
			shout.plate = _near(shout.point, size, blocked, kept_off, was)
			shout.octant = posmod(roundi((shout.point - shout.plate.get_center()).angle() / (PI / 4.0)), 8)
			if shout.plate.has_area():
				blocked.append(shout.plate)
		return
	shout.octant = SiteArrow.octant_of(shout.point)
	size.x += SiteArrow.ARROW_SIZE.x + PAD_PX
	var frame: Rect2 = SiteArrow.frame
	var from: Vector2 = SiteArrow.place(shout.point).get_center() - size / 2.0
	var rect := Rect2(from.clamp(frame.position, frame.end - size).floor(), size)
	shout.plate = TeammatePointers.clear_place(rect, blocked, SLIDE_STEP_PX, SLIDE_TRIES)
	# lo-que-no-cupo: with that edge taken (a notice, a line of one's own), a step inside the picture.
	if not shout.plate.has_area():
		shout.plate = _near(rect.get_center(), size, blocked, blocked, was)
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


# lo-que-no-cupo: the place nearest `point` for a plate of `size` that touches none of `blocked`: the one it has
# (`was`) while that is free, else one that covers nobody either (`kept_off`: `blocked`, the names and the players),
# else any. Empty where there is none.
static func _near(point: Vector2, size: Vector2, blocked: Array[Rect2], kept_off: Array[Rect2], was: Rect2 = Rect2()) -> Rect2:
	if was.size == size and not _touches(was, blocked):
		return was
	var clear: Rect2 = _nearest(point, size, kept_off)
	return clear if clear.has_area() else _nearest(point, size, blocked)


# Over, under or beside whatever is in the way.
static func _nearest(point: Vector2, size: Vector2, blocked: Array[Rect2]) -> Rect2:
	var frame: Rect2 = SiteArrow.frame
	var from: Vector2 = point - size / 2.0
	var lefts: Array[float] = [from.x]
	var tops: Array[float] = [from.y]
	for rect: Rect2 in blocked:
		lefts.append_array([rect.position.x - size.x - NEAR_GAP_PX, rect.end.x + NEAR_GAP_PX])
		tops.append_array([rect.position.y - size.y - NEAR_GAP_PX, rect.end.y + NEAR_GAP_PX])
	var best := Rect2()
	var best_way: float = INF
	for left: float in lefts:
		for top: float in tops:
			var place := Rect2(Vector2(left, top).clamp(frame.position, frame.end - size).floor(), size)
			var way: float = place.get_center().distance_squared_to(point)
			if way < best_way and not _touches(place, blocked):
				best = place
				best_way = way
	return best


# una-vuelta-mas: whether a phrase's own bubble found no room to be read (SpeechBubble.tucked). Once the bubble has
# gone, as it was then: a phrase nobody could read keeps its plate for the whole of its time.
func _is_tucked(shout: Shout) -> bool:
	if is_instance_valid(shout.bubble) and not shout.bubble.is_queued_for_deletion():
		shout.tucked = shout.bubble.tucked
	return shout.tucked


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
	return Letra.width_px(words)


## que-se-vea-de-lejos: how tall a plate is with the letters of now.
static func plate_height() -> float:
	return PLATE_HEIGHT + Letra.row_px() - Letra.ROW_PX[Letra.Size.NORMAL]


func _draw() -> void:
	for shout: Shout in shouts:
		if not shout.plate.has_area():
			continue
		var alpha: float = clampf(shout.left_s / FADE_S, 0.0, 1.0)
		if shout.octant < 0 and shout.marks_spot:
			_draw_corners(shout.point.floor(), Color(shout.color, alpha), alpha)
		draw_rect(shout.plate, Color(HudStyle.OUTLINE, 0.92 * alpha))
		draw_rect(shout.plate.grow(-0.5), Color(shout.color, alpha), false, 1.0)
		var text_at := Vector2(shout.plate.position.x + PAD_PX, Letra.base_y(shout.plate))
		if shout.octant >= 0:
			_draw_arrow(shout, alpha)
			text_at.x += SiteArrow.ARROW_SIZE.x + PAD_PX
		draw_string(Letra.font(), text_at, shout.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, Letra.font_px(), Color(HudStyle.CREAM, alpha))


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
