class_name CrossingDeck
extends Sprite2D
## The crossing's deck (art-pass "Crossing look", "Raft site and raft"; design.md D18, T5, T8): the
## raft frame StructureArt picks for the vessel's integrity, centred on the deck so it covers the
## deck rect, and nothing once the deck has sunk or on a swim with no vessel. A car route draws the
## car instead, each by its share of the route's vessel integrity (vessel-car-board D3, D4); a
## board route has no shared deck, its boards are CrossingBoards'. Its lowest rows are
## drawn through the water-line shader, so the logs and tubes sit in the sea with a ripple along
## them instead of lying on it. It only reads its parent, every frame, so a client and a late
## joiner show the integrity they received; it is `Deck` in crossing.tscn, at z -20.
## art-carriers: the turtle route draws Vieja and the fishing boat route the boat from above, each by
## the same share rule, instead of the raft; a frame with more than one picture (Vieja's flippers)
## loops on the peer's own clock. A taller frame (the boat) takes its own water line row.

const WATER_LINE_SHADER: Shader = preload("res://scenes/art/waterline.gdshader")

## The frame row the sea comes up to: the ripple row, with the fading rows under it.
@export var water_line_row: int = 26
@export var foam_color: Color = Color.WHITE

var frame_name: StringName = StructureArt.NO_FRAME
## The picture of the frame shown now (0 unless the frame loops).
var picture: int = 0
var _art: StructureArtData
var _frames: SpriteFrames
var _water_row: int = 26


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	_art = StructureArtData.standard()
	var water := ShaderMaterial.new()
	water.shader = WATER_LINE_SHADER
	water.set_shader_parameter(&"foam_color", foam_color)
	material = water
	_follow()


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	var crossing := get_parent() as Crossing
	var shown: StringName = StructureArt.NO_FRAME
	if crossing != null and crossing.route != null and crossing.integrity.intact():
		var frames := frames_for(crossing.route)
		if frames != _frames:
			_frames = frames
			frame_name = StructureArt.NO_FRAME
			_water_row = _art.deck_water_rows.get(_kind_of(crossing.route), water_line_row) as int
		shown = StructureArt.vessel_frame(crossing.integrity.value, crossing.integrity.maximum)
	visible = shown != StructureArt.NO_FRAME and _frames != null and _frames.has_animation(shown)
	if not visible:
		frame_name = StructureArt.NO_FRAME
		return
	position = crossing.deck_center()
	var count: int = _frames.get_frame_count(shown)
	var now: int = StructureArt.loop_frame(Time.get_ticks_msec() / 1000.0, _frames.get_animation_speed(shown), count) if count > 1 else 0
	if shown != frame_name or now != picture:
		frame_name = shown
		picture = now
		texture = _frames.get_frame_texture(shown, now)
		var top: float = -texture.get_size().y / 2.0
		(material as ShaderMaterial).set_shader_parameter(&"water_line_y", top + _water_row)


## The deck frames of `route`'s vessel: the car, Vieja, the fishing boat, else the raft.
func frames_for(route: RouteData) -> SpriteFrames:
	if _art == null:
		return null
	match route.vessel:
		DataEnums.Vessel.CAR:
			return _art.car
		DataEnums.Vessel.TURTLE:
			return _art.turtle if _art.turtle != null else _art.raft
		DataEnums.Vessel.BOAT:
			return _art.fishing_boat if _art.fishing_boat != null else _art.raft
	return _art.raft


static func _kind_of(route: RouteData) -> StringName:
	match route.vessel:
		DataEnums.Vessel.TURTLE:
			return &"turtle"
		DataEnums.Vessel.BOAT:
			return &"boat"
		DataEnums.Vessel.CAR:
			return &"car"
	return &"raft"
