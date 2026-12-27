class_name CrossingFishermanLook
extends Node2D
## el-bote-del-68 (crossing "The fisherman's boat"): the Miami fisherman's boat drawn on the Strait
## (drawing only; it reads its parent crossing every frame). He comes from the west across the bow with
## no light on, holds ahead of the vessel with his line on it through the tow, lets go and leaves east:
## from outside the picture and out of it again (por-donde-viene-la-ola).

## Over the sea and the hazards, under the deck, as the cutter.
const LOOK_Z: int = -24
## la-balsa-de-verdad: his line lies over a raft's awning and its sail's cloth, under its mast.
const LINE_Z: int = SailPoint.CLOTH_Z + 1
## Where it is made fast on a raft with a mast: this far up from the mast's foot, under the cloth's hem.
const MAST_TIE_PX: float = 26.0
const FRAMES: SpriteFrames = preload("res://assets/art/creatures/bote_del_68_frames.tres")
const ANIMATION: StringName = &"idle"
const WATER_LINE_SHADER: Shader = preload("res://scenes/art/waterline.gdshader")
const FOAM: Color = Color(0.56078434, 0.8784314, 0.9411765, 1)
## The frame's row the sea comes up to, and his stern's cleat in a frame.
const WATER_ROW: float = 61.0
const CLEAT_PX: Vector2 = Vector2(6.0, 48.0)
## His towing place: the frame's middle from the deck's top centre, in px (ahead, a little east).
const PLACE_PX: Vector2 = Vector2(56.0, -58.0)
const ROPE: Color = Color(0.8509804, 0.627451, 0.4, 1)
const ROPE_EDGE: Color = Color(0.13333334, 0.1254902, 0.20392157, 1)
const ROPE_SAG_PX: float = 5.0
const ROPE_POINTS: int = 8

var hull: Sprite2D = null
var line: Node2D = null


func _init() -> void:
	z_index = LOOK_Z


func _ready() -> void:
	hull = Sprite2D.new()
	hull.name = &"Hull"
	hull.centered = false
	hull.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hull.visible = false
	hull.add_to_group(&"art_view")
	var water := ShaderMaterial.new()
	water.shader = WATER_LINE_SHADER
	water.set_shader_parameter(&"foam_color", FOAM)
	water.set_shader_parameter(&"water_line_y", WATER_ROW)
	hull.material = water
	add_child(hull)
	line = Node2D.new()
	line.name = &"Line"
	line.z_index = LINE_Z - LOOK_Z
	line.draw.connect(_draw_line)
	add_child(line)


func _process(_delta: float) -> void:
	step()
	line.queue_redraw()


## The boat's rect now (absolute px), or an empty rect when he is not on the sea.
func hull_rect() -> Rect2:
	var crossing := get_parent() as Crossing
	var across: float = FishermanTow.across(crossing)
	if is_nan(across):
		return Rect2()
	var size: Vector2 = FRAMES.get_frame_texture(ANIMATION, 0).get_size()
	var deck: Rect2 = crossing.deck_rect()
	var picture: Rect2 = CrossingArt.picture(crossing)
	var place := Vector2(deck.get_center().x, deck.position.y) + PLACE_PX - size * 0.5
	var edge_x: float = picture.end.x if across > 0.0 else picture.position.x - size.x
	return Rect2(Vector2(roundf(lerpf(place.x, edge_x, absf(across))), roundf(place.y)), size)


## His line from the stern to the vessel's bow, or to its mast (absolute px), or nothing when it is not on it.
func rope_points() -> PackedVector2Array:
	var points := PackedVector2Array()
	var crossing := get_parent() as Crossing
	if FishermanTow.phase(crossing) != FishermanTow.Phase.TOWING:
		return points
	var deck: Rect2 = crossing.deck_rect()
	var stern: Vector2 = hull_rect().position + CLEAT_PX
	var bow := Vector2(deck.get_center().x, deck.position.y + 2.0)
	var mast: Node2D = crossing.sail.mast if crossing.sail != null and crossing.sail.state != CrossingSail.State.NONE else null
	if is_instance_valid(mast):
		bow = mast.global_position
	bow += CrossingRide.at(crossing, bow)
	if is_instance_valid(mast):
		bow.y -= MAST_TIE_PX
	for i: int in ROPE_POINTS + 1:
		var share: float = float(i) / float(ROPE_POINTS)
		points.append((stern.lerp(bow, share) + Vector2(0.0, sin(share * PI) * ROPE_SAG_PX)).round())
	return points


## Shows the boat as it is now.
func step() -> void:
	var rect := hull_rect()
	if hull == null:
		return
	hull.visible = rect.size != Vector2.ZERO
	if not hull.visible:
		return
	var crossing := get_parent() as Crossing
	var frame: int = floori(crossing.elapsed_s * FRAMES.get_animation_speed(ANIMATION)) % FRAMES.get_frame_count(ANIMATION)
	hull.texture = FRAMES.get_frame_texture(ANIMATION, frame)
	hull.global_position = rect.position


func _draw_line() -> void:
	var points: PackedVector2Array = rope_points()
	if points.size() < 2:
		return
	var own := PackedVector2Array()
	for point: Vector2 in points:
		own.append(point - global_position)
	line.draw_polyline(own, ROPE_EDGE, 3.0)
	line.draw_polyline(own, ROPE, 1.0)
