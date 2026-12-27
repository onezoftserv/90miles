class_name CrossingTowLook
extends Node2D
## a-remolque (crossing "The raft astern"): the party's raft, following a boat that tows it on a rope, in
## the frame its integrity has on the beach. Drawing only: nobody boards it, nothing hits it, and it goes
## with the boat if the boat breaks. It reads RaftTow every frame, so every peer and a joiner draw the
## same. `Tow` in crossing.tscn, under the hazards and the deck.
## a-la-vista: both hulls are the pictures' own (DeckArt): the raft comes whole, a rope's length behind the
## stern the boat is drawn with, tied at its two front corners.
## del-agua-a-la-balsa: a boat that breaks drags it under by those ropes (CrossingWreck), and is not alone in going.

const FOAM_COLOR: Color = Color(0.56078434, 0.8784314, 0.9411765, 1.0)
## Pixels of open water between the boat's stern and the raft.
const ROPE_PX: float = 14.0
## The raft's hull from its frame's middle, and the frame's row the sea comes up to, for a sheet that names none.
const DECK: Rect2 = Rect2(-32.0, -16.0, 64.0, 32.0)
const WATER_ROW: int = 26
## Seconds the raft takes to reach the wave the boat has just climbed.
const LATE_S: float = 0.5
## Where the two ropes are made fast: out from the middle at the stern, in from the raft's sides, and down from its front.
const STERN_PX: float = 7.0
const CORNER_PX: float = 18.0
const FRONT_PX: float = 4.0
## How it goes down behind a broken boat: the seconds until its ropes pull, how long it takes, one end 8 px ahead; and
## the share of that time its ropes are still seen.
const PULLED_S: float = 0.9
const SINK_S: float = 1.6
const LEAD_PX: float = 8.0
const ROPES_SHARE: float = 0.55
## The least that is seen of them as they lead down to the boat.
const ROPE_LEFT: float = 0.3

var hull: Sprite2D = null
## The ropes, over the raft's front log.
var ropes: Node2D = null
var _age_s: float = 0.0
# The boat's rise and fall over the last LATE_S: x the second, y the pixels.
var _waves: Array[Vector2] = []
# The ropes' ends, stern then raft, west then east.
var _ends: PackedVector2Array = PackedVector2Array()
# The raft going down behind its broken boat, until its ropes are under.
var _loss: CrossingWreck.Loss = null
# Where the ropes were made fast to the boat as it broke, west then east.
var _stern: PackedVector2Array = PackedVector2Array()


func _init() -> void:
	add_to_group(&"art_view")
	hull = Sprite2D.new()
	hull.material = VesselHull.water(FOAM_COLOR)
	add_child(hull)
	ropes = Node2D.new()
	ropes.draw.connect(_draw_ropes)
	add_child(ropes)


func _process(delta: float) -> void:
	_age_s += delta
	var frames: SpriteFrames = StructureArtData.standard().raft
	var texture: Texture2D = _shown(frames)
	var crossing := get_parent() as Crossing
	if texture == null and visible and hull.texture != null and _loss == null:
		_drag_under(crossing, frames)
	if _loss != null:
		_follow_under()
		return
	visible = texture != null
	if not visible:
		return
	var ride := CrossingRide.of(crossing)
	var raft: Rect2 = DeckArt.hull(frames, DECK)
	var row: int = DeckArt.water_row(frames, WATER_ROW)
	if texture != hull.texture:
		VesselHull.show_frame(hull, texture, row, raft.size.x)
	var boat: Vector2 = ride.moved(0) if ride != null else Vector2.ZERO
	_waves.append(Vector2(_age_s, boat.y))
	while _waves.size() > 1 and _waves[1].x <= _age_s - LATE_S:
		_waves.remove_at(0)
	var towing: Rect2 = CrossingRide.drawn_rect(crossing, 0)
	var stern := Vector2(crossing.deck_center().x, towing.end.y) - position
	# Its front edge a rope's length behind the stern; it follows where the boat has been, not where it is.
	var back: float = ROPE_PX - raft.position.y
	var aside: float = float(ride.track_px(back)) if ride != null else 0.0
	hull.position = (stern + Vector2(aside, back)).round()
	var rise := Vector2(0.0, _waves[0].y)
	VesselHull.ride(hull, rise, 0, row, ride.water_px(0) if ride != null else 0)
	var front: Vector2 = hull.position + rise + Vector2(0.0, raft.position.y + FRONT_PX)
	_ends = PackedVector2Array()
	for side: float in [-1.0, 1.0]:
		_ends.append((stern + boat + Vector2(side * STERN_PX, -1.0)).round())
		_ends.append((front + Vector2(side * (raft.size.x / 2.0 - CORNER_PX), 0.0)).round())
	ropes.queue_redraw()


## The raft's hull as it is drawn now, in the crossing's coordinates; empty while nothing is towed.
func raft_rect() -> Rect2:
	if not visible or hull.texture == null:
		return Rect2()
	var raft: Rect2 = DeckArt.hull(StructureArtData.standard().raft, DECK)
	return Rect2(position + hull.position + raft.position, raft.size)


# The boat has broken on this player's screen: the wreck takes the raft over as it lies, and here only its ropes are left.
func _drag_under(crossing: Crossing, frames: SpriteFrames) -> void:
	var wreck := crossing.get_node_or_null(^"Wreck") as CrossingWreck if crossing != null else null
	if wreck == null or crossing.finished or crossing.integrity.intact():
		return
	var going := CrossingWreck.Going.new(PULLED_S, SINK_S, LEAD_PX, 0.0)
	_loss = wreck.drag_under(position + hull.position, hull.texture, DeckArt.hull(frames, DECK), DeckArt.water_row(frames, WATER_ROW), going)
	_stern = PackedVector2Array([_ends[0], _ends[2]])
	hull.visible = false


func _follow_under() -> void:
	if _loss.under or _loss.age_s >= PULLED_S + SINK_S * ROPES_SHARE:
		visible = false
		return
	# The boat takes its end of them down, so less and less of them is over the water; the raft's end goes with the raft.
	var seen: float = maxf(1.0 - floorf(_loss.age_s / CrossingWreck.STEP_S) * CrossingWreck.STEP_S / (PULLED_S + SINK_S * ROPES_SHARE), ROPE_LEFT)
	var slid := Vector2(0.0, _loss.parts[0].offset.y) if not _loss.parts.is_empty() else Vector2.ZERO
	var raft: Rect2 = Rect2(hull.position + _loss.hull.position, _loss.hull.size)
	for side: int in 2:
		_ends[side * 2 + 1] = (Vector2(raft.get_center().x + (side * 2.0 - 1.0) * (raft.size.x / 2.0 - CORNER_PX), raft.position.y + FRONT_PX) + slid).round()
		_ends[side * 2] = _ends[side * 2 + 1].lerp(_stern[side], seen).round()
	ropes.queue_redraw()


func _shown(frames: SpriteFrames) -> Texture2D:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null or not crossing.integrity.intact():
		return null
	var raft: Node2D = RaftTow.astern(crossing.session(), crossing.route)
	if raft == null or frames == null:
		return null
	var frame: StringName = StructureArt.vessel_frame(raft.get(&"integrity"), raft.get(&"max_integrity"))
	return frames.get_frame_texture(frame, 0) if frames.has_animation(frame) else null


# As the fisherman's line: a light rope with a dark edge.
func _draw_ropes() -> void:
	for width: float in [3.0, 1.0]:
		for from: int in range(0, _ends.size(), 2):
			ropes.draw_line(_ends[from], _ends[from + 1], CrossingFishermanLook.ROPE_EDGE if width > 1.0 else CrossingFishermanLook.ROPE, width)
