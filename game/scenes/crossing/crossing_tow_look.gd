class_name CrossingTowLook
extends Node2D
## a-remolque (crossing "The raft astern"): the party's raft, following a boat that tows it on a rope, in
## the frame its integrity has on the beach. Drawing only: nobody boards it, nothing hits it, and it goes
## with the boat if the boat breaks. It reads RaftTow every frame, so every peer and a joiner draw the
## same. `Tow` in crossing.tscn, under the hazards and the deck.

const ROPE_COLOR: Color = Color("8a6f30")
const FOAM_COLOR: Color = Color(0.56078434, 0.8784314, 0.9411765, 1.0)
## Pixels of open rope between the boat's stern and the raft.
const ROPE_PX: float = 14.0
## The row of the raft's frame the sea comes up to, as the deck's (CrossingDeck.water_line_row).
const WATER_ROW: int = 26
## Seconds the raft takes to reach the wave the boat has just climbed.
const LATE_S: float = 0.5

var hull: Sprite2D = null
var _age_s: float = 0.0
# The boat's rise and fall over the last LATE_S: x the second, y the pixels.
var _waves: Array[Vector2] = []
var _stern: Vector2 = Vector2.ZERO
var _bow: Vector2 = Vector2.ZERO


func _init() -> void:
	add_to_group(&"art_view")
	hull = Sprite2D.new()
	hull.material = VesselHull.water(FOAM_COLOR)
	add_child(hull)


func _process(delta: float) -> void:
	_age_s += delta
	var texture: Texture2D = _shown()
	visible = texture != null
	if not visible:
		return
	if texture != hull.texture:
		VesselHull.show_frame(hull, texture, WATER_ROW)
	var crossing := get_parent() as Crossing
	var ride := CrossingRide.of(crossing)
	var size: Vector2 = texture.get_size()
	var boat: Vector2 = ride.moved(0) if ride != null else Vector2.ZERO
	_waves.append(Vector2(_age_s, boat.y))
	while _waves.size() > 1 and _waves[1].x <= _age_s - LATE_S:
		_waves.remove_at(0)
	# It follows where the boat has been, not where it is.
	var aside: float = float(ride.track_px(ROPE_PX + size.y / 2.0)) if ride != null else 0.0
	_stern = Vector2(crossing.deck_center().x, crossing.deck_rect().end.y) - position
	hull.position = (_stern + Vector2(aside, ROPE_PX + size.y / 2.0)).round()
	VesselHull.ride(hull, Vector2(0.0, _waves[0].y), 0, WATER_ROW, ride.water_px(0) if ride != null else 0)
	_bow = hull.position + Vector2(0.0, _waves[0].y - size.y / 2.0)
	_stern += boat
	queue_redraw()


func _shown() -> Texture2D:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.route == null or not crossing.integrity.intact():
		return null
	var raft: Node2D = RaftTow.astern(crossing.session(), crossing.route)
	var frames: SpriteFrames = StructureArtData.standard().raft
	if raft == null or frames == null:
		return null
	var frame: StringName = StructureArt.vessel_frame(raft.get(&"integrity"), raft.get(&"max_integrity"))
	return frames.get_frame_texture(frame, 0) if frames.has_animation(frame) else null


func _draw() -> void:
	for side: float in [-1.0, 1.0]:
		draw_line(_stern + Vector2(side * 6.0, -2.0), _bow + Vector2(side * 10.0, 3.0), ROPE_COLOR, 1.0)
