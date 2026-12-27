class_name CrossingCutterLook
extends Node2D
## el-guardacostas: how the cutter is drawn (drawing only; it reads its parent crossing every frame,
## so a client and a late joiner draw what they hold). From its call the cutter slides in over the picture's
## edge on its side, its lamp blinking; in the sweep a pale beam runs down the sea at the beam's lane,
## brighter at its core; in the chase the beam holds the vessel and the cutter closes in, its siren
## flashing; after a lost chase it pulls away.
## por-donde-viene-la-ola: it leaves from where it lies, its bow turned the way it goes, gathering way until it is
## outside the picture again.
## a-bordo: the cutter is GuardacostasArt's sheet (`Hull`, a Sprite2D child, side-on with its bow
## toward the vessel: mirrored on the east side), its frame picked from the phase and the crossing
## clock (`animation_for`, `frame_index`), its lower rows cut at the water line like the deck's. The
## searchlight is still drawn in code, under the hull: a cone from the lens pixel to the beam's lane,
## then the band down the sea. No art, no hull: nothing else stands in for it (as the patrol launch).

## Over the sea and the hazards, under the deck.
const LOOK_Z: int = -24
const BEAM: Color = Color(0.796, 0.859, 0.988, 0.26)
const BEAM_CORE: Color = Color(0.984, 0.949, 0.212, 0.35)
## The hull's frame in tiles when there is no art to measure.
const HULL_TILES: Vector2 = Vector2(10.0, 6.0)
## barcos-de-verdad: it is placed by its water line, whatever the size of its picture: so far above the
## deck's middle in the sweep, and in the chase a little ahead of the deck's front edge.
const WATER_ABOVE_PX: float = 55.0
const CHASE_WATER_PX: float = 8.0
## How far its bow reaches in over the sea's edge in the sweep: the lanes it lies on stay the same few at
## the side, and the rest of so long a ship is out beyond the edge.
const BOW_INSIDE_PX: float = 96.0
## Seconds the hull takes to leave after the pass.
const LEAVE_S: float = 5.0
## The lamp blinks (and the siren flashes) on this period, half of it lit.
const BLINK_S: float = 0.6
const CALL: StringName = &"call"
const SWEEP: StringName = &"sweep"
const CHASE: StringName = &"chase"
const LEAVE: StringName = &"leave"
const WATER_LINE_SHADER: Shader = preload("res://scenes/art/waterline.gdshader")
const FOAM: Color = Color(0.56078434, 0.8784314, 0.9411765, 1)

## The cutter's sprite.
var hull: Sprite2D = null
## The animation and frame on show, and whether the hull is mirrored (bow toward -x).
var animation: StringName = &""
var frame: int = 0
var mirrored: bool = false
var _art: GuardacostasArt = GuardacostasArt.standard()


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
	water.set_shader_parameter(&"water_line_y", float(_art.cutter_water_row) if _art != null else HULL_TILES.y * Crossing.TILE_PX)
	hull.material = water
	add_child(hull)


func _process(_delta: float) -> void:
	queue_redraw()
	step()


## The animation the cutter shows in `phase`: its blinking lamp while called, lit in the sweep, the
## siren in the chase and its wake as it leaves.
static func animation_for(phase: CrossingCutter.Phase) -> StringName:
	match phase:
		CrossingCutter.Phase.CALLED:
			return CALL
		CrossingCutter.Phase.CHASE:
			return CHASE
		CrossingCutter.Phase.PASSED, CrossingCutter.Phase.LOST:
			return LEAVE
	return SWEEP


## The frame of `animation_for(phase)` at crossing time `elapsed_s`: the lamp lit (frame 0) for the
## first half of each blink and dark (frame 1) for the second while called, the siren likewise in the
## chase; frame 0 otherwise. Every peer has the same clock, so every peer shows the same frame.
static func frame_index(phase: CrossingCutter.Phase, elapsed_s: float) -> int:
	if phase != CrossingCutter.Phase.CALLED and phase != CrossingCutter.Phase.CHASE:
		return 0
	if HurtCues.reduce_flashes:
		return 0
	return 0 if fmod(maxf(elapsed_s, 0.0), BLINK_S) < BLINK_S * 0.5 else 1


## How far in the hull is now, 0 (beyond the edge) to 1 (in its sweep spot), more in the chase; as it leaves, from 1
## where it lay to 0 beyond the edge again; NAN when it is not on the sea.
func hull_share() -> float:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished or crossing.cutter == null:
		return NAN
	var cutter: CrossingCutter = crossing.cutter
	var at: CrossingBeat = cutter.beat(crossing)
	if at == null:
		return NAN
	var now: float = crossing.elapsed_s
	match cutter.phase(crossing):
		CrossingCutter.Phase.CALLED:
			return clampf(1.0 - (at.time_s - now) / maxf(cutter.tuning.lead_s, 0.1), 0.0, 1.0)
		CrossingCutter.Phase.SWEEP:
			return 1.0
		CrossingCutter.Phase.CHASE:
			return 1.0 + clampf((now - cutter.spotted_at_s) / maxf(cutter.tuning.chase_s, 0.1), 0.0, 1.0)
		CrossingCutter.Phase.PASSED, CrossingCutter.Phase.LOST:
			var since: float = cutter.outcome_at_s if cutter.outcome_at_s >= 0.0 else at.time_s + cutter.tuning.sweep_s
			var left: float = 1.0 - (now - since) / LEAVE_S
			return left if left > 0.0 else NAN
	return NAN


## The hull's frame size in px: the art's cell, or HULL_TILES without art.
func hull_size() -> Vector2:
	return Vector2(_art.cutter_cell) if _art != null and _art.cutter_frames != null else HULL_TILES * Crossing.TILE_PX


## Whether it leaves now.
func is_leaving() -> bool:
	var phase: CrossingCutter.Phase = (get_parent() as Crossing).cutter.phase(get_parent() as Crossing)
	return phase == CrossingCutter.Phase.PASSED or phase == CrossingCutter.Phase.LOST


## The hull's rect now (absolute px), or an empty rect when it is not on the sea.
func hull_rect() -> Rect2:
	var share: float = hull_share()
	if is_nan(share):
		return Rect2()
	var crossing := get_parent() as Crossing
	if not is_leaving():
		return Rect2(_place(crossing, share).round(), hull_size())
	# A lost chase ends beside the vessel, a pass that saw nobody in the sweep spot.
	var from: Vector2 = _place(crossing, 2.0 if crossing.cutter.phase(crossing) == CrossingCutter.Phase.LOST else 1.0)
	var gone: float = 1.0 - share
	return Rect2(from.lerp(Vector2(_place(crossing, 0.0).x, from.y), gone * gone).round(), hull_size())


# Where the hull lies `share` of its way in: 0 beyond the picture's edge, 1 its sweep spot, 2 beside the deck.
func _place(crossing: Crossing, share: float) -> Vector2:
	var east: bool = crossing.cutter.side_sign(crossing) > 0.0
	var sea: Rect2 = crossing.sea_rect()
	var picture: Rect2 = CrossingArt.picture(crossing)
	var tile: float = Crossing.TILE_PX
	var size := hull_size()
	var deck: Rect2 = crossing.deck_rect()
	var water_row: float = float(_art.cutter_water_row) if _art != null and _art.cutter_frames != null else size.y
	var row: float = deck.get_center().y - WATER_ABOVE_PX - water_row
	# In its sweep spot the hull's bow is just inside the edge; in the chase it closes to beside the deck.
	var edge_x: float = sea.end.x - BOW_INSIDE_PX if east else sea.position.x + BOW_INSIDE_PX - size.x
	var out_x: float = picture.end.x if east else picture.position.x - size.x
	var near_x: float = deck.end.x + tile if east else deck.position.x - tile - size.x
	var x: float = lerpf(out_x, edge_x, minf(share, 1.0))
	if share > 1.0:
		x = lerpf(edge_x, near_x, share - 1.0)
		row = lerpf(row, deck.position.y - CHASE_WATER_PX - water_row, share - 1.0)
	return Vector2(x, row)


## The searchlight's lens now (absolute px): the art's lens pixel on the hull, mirrored with it.
func lamp_point() -> Vector2:
	var rect := hull_rect()
	if _art == null or _art.cutter_frames == null:
		return rect.position + Vector2(rect.size.x * 0.5, rect.size.y * 0.25)
	var crossing := get_parent() as Crossing
	return rect.position + _art.cutter_lamp(crossing.cutter.side_sign(crossing) > 0.0) + Vector2(0.5, 0.5)


## mar-de-luna: what the cutter lights through the night's dark (drawing only), in world px as
## (x, y, radius): its hull's middle, then points down the band its beam lays on the sea, every
## `step_tiles`. Empty while it is not on the sea.
func glints(step_tiles: float) -> Array[Vector3]:
	var found: Array[Vector3] = []
	var rect := hull_rect()
	if rect.size == Vector2.ZERO:
		return found
	var to_world: Transform2D = (get_parent().get_parent() as Node2D).global_transform if get_parent() != null and get_parent().get_parent() is Node2D else Transform2D.IDENTITY
	var middle: Vector2 = to_world * rect.get_center()
	found.append(Vector3(middle.x, middle.y, rect.size.length() * 0.5))
	var crossing := get_parent() as Crossing
	var lane: float = crossing.cutter.beam_lane(crossing)
	if is_nan(lane):
		return found
	var tile: float = Crossing.TILE_PX
	var sea: Rect2 = crossing.sea_rect()
	var beam_x: float = crossing.deck_center().x + (lane - crossing.steer.position) * tile + CrossingRide.slip_px(crossing)
	var radius: float = (crossing.cutter.tuning.beam_half_tiles + 0.5) * tile
	var y: float = minf(rect.end.y, sea.end.y)
	var step_px: float = maxf(step_tiles, 0.5) * tile
	while y <= sea.end.y:
		var at: Vector2 = to_world * Vector2(beam_x, y)
		found.append(Vector3(at.x, at.y, radius))
		y += step_px
	return found


# la-avioneta: the sheet of the cutter this crossing meets.
func _frames(crossing: Crossing) -> SpriteFrames:
	if _art == null:
		return null
	if crossing != null and crossing.cutter.tuning.american and _art.american_cutter_frames != null:
		return _art.american_cutter_frames
	return _art.cutter_frames


## Shows the hull's frame as it is now.
func step() -> void:
	var crossing := get_parent() as Crossing
	var rect := hull_rect()
	var frames: SpriteFrames = _frames(crossing)
	if hull == null or rect.size == Vector2.ZERO or frames == null:
		if hull != null:
			hull.visible = false
		return
	var phase: CrossingCutter.Phase = crossing.cutter.phase(crossing)
	mirrored = (crossing.cutter.side_sign(crossing) > 0.0) != is_leaving()
	animation = animation_for(phase)
	frame = mini(frame_index(phase, crossing.elapsed_s), frames.get_frame_count(animation) - 1) if frames.has_animation(animation) else 0
	hull.texture = frames.get_frame_texture(animation, frame) if frames.has_animation(animation) else null
	hull.flip_h = mirrored
	hull.global_position = rect.position
	hull.visible = hull.texture != null


func _draw() -> void:
	var rect := hull_rect()
	if rect.size == Vector2.ZERO:
		return
	var crossing := get_parent() as Crossing
	var cutter: CrossingCutter = crossing.cutter
	var lane: float = cutter.beam_lane(crossing)
	if is_nan(lane):
		return
	# The beam, under the hull: a cone from the lens to the lane at the hull's water line, then the band.
	var origin := global_position
	var tile: float = Crossing.TILE_PX
	var sea: Rect2 = crossing.sea_rect()
	var beam_x: float = crossing.deck_center().x + (lane - crossing.steer.position) * tile + CrossingRide.slip_px(crossing)
	var half: float = cutter.tuning.beam_half_tiles * tile
	var lamp: Vector2 = lamp_point() - origin
	var top: float = minf(rect.end.y, sea.end.y) - origin.y
	var bottom: float = sea.end.y - origin.y
	var left: float = roundf(beam_x - half) - origin.x
	var right: float = roundf(beam_x + half) - origin.x
	draw_colored_polygon(PackedVector2Array([lamp, Vector2(right, top), Vector2(left, top)]), BEAM)
	draw_rect(Rect2(left, top, right - left, bottom - top), BEAM)
	draw_line(lamp, Vector2(roundf(beam_x) - origin.x, top), BEAM_CORE, 2.0)
	draw_rect(Rect2(roundf(beam_x) - origin.x - 1.0, top, 2.0, bottom - top), BEAM_CORE)
