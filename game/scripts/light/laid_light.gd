class_name LaidLight
extends Node2D
## la-candela-viva (art-pass "A light in the hand"): the flame of a lamp or a torch that burns where it was set
## down, over its icon, and the lamp a beached raft carries: both in their own colours whatever the night is. A
## child of the item or the raft, so it is drawn with it, and gone the moment its light is. Drawing only.

const FLAME_FPS: float = 8.0
const BLOWN_BY: float = 0.6
## quien-cae-suelta: from the flame of the lamp on a beached raft (LightKind.flame_at) down to the lamp's own foot.
const FOOT: Vector2 = Vector2(0.0, 1.0)

var spot: LightSpot = null
var _flame: Node2D = Node2D.new()
var _clock_s: float = 0.0
var _shown: Vector2i = Vector2i(-1, -1)
# The ground the raft it is on lies in, and where that puts its picture (StructureLook).
var _bed: TerrainQuery = null
var _bed_cell: Vector2i = Vector2i.ZERO


func _init() -> void:
	name = &"LaidLight"
	# la-mar-llega-primero: after what it burns on has gone down in this frame (TideTakes), however long the frame.
	process_priority = 1
	_flame.material = CandelaArt.bright()
	_flame.draw.connect(_draw_flame)
	add_child(_flame)


static func of(of_spot: LightSpot) -> LaidLight:
	var laid := LaidLight.new()
	laid.spot = of_spot
	# Each its own beat, from where it lies.
	laid._clock_s = float(CandelaArt.scatter(int(of_spot.get_instance_id() % 1009), 40)) / FLAME_FPS
	return laid


## Where the foot of the lamp of a raft beached on `cell` of `terrain` is, from the raft's own spot: on its picture, which
## leans to the land (StructureLook). cada-cual-en-su-fila: and on that row it is among people, as the raft's box and stove.
static func on_raft(terrain: TerrainQuery, cell: Vector2i, lamp: LightKind) -> Vector2:
	var side: int = StructureArt.land_side(terrain, cell)
	return StructureArtData.standard().look_offset(StructureArt.KIND_RAFT, side) + Vector2(0.0, StructureArt.land_drop(terrain, cell, side)) + lamp.flame_at + FOOT


func _ready() -> void:
	_follow()


func _process(delta: float) -> void:
	if not is_instance_valid(spot) or spot.dying:
		queue_free()
		return
	_clock_s += delta
	_follow()
	_flame.visible = not spot.drowned()
	var now := Vector2i(flame_frame(), blown())
	if now != _shown:
		_shown = now
		_flame.queue_redraw()


func flame_frame() -> int:
	return 0 if HurtCues.reduce_flashes else posmod(floori(_clock_s * FLAME_FPS), 2)


## The way a strong wind blows it: 0 upright, 1 to the right, -1 to the left.
func blown() -> int:
	var wind: float = SmokeColumn.wind_at(global_position)
	return signi(roundi(wind)) if absf(wind) >= BLOWN_BY else 0


# With what is drawn of the thing it burns on: an item on its way from the hand, a raft that leans to the land
# (StructureLook).
func _follow() -> void:
	var on := get_parent() as Node2D
	if on == null or not is_instance_valid(spot):
		return
	if on.has_method(&"fly_offset"):
		position = on.call(&"fly_offset")
	elif spot.source == LightSpot.Source.RAFT and spot.kind != null:
		var session := CoopSession.of(on)
		if session != null:
			var cell := Vector2i((on.position / float(IslandLayout.TILE)).floor())
			if session.terrain != _bed or cell != _bed_cell:
				_bed = session.terrain
				_bed_cell = cell
				position = on_raft(_bed, cell, spot.kind)


func _draw() -> void:
	if not is_instance_valid(spot):
		return
	# The raft's lamp has no picture of its own on the deck; a lamp set down is its item's icon.
	if spot.source == LightSpot.Source.RAFT and spot.kind != null:
		CandelaArt.draw(self, spot.kind.holder, 0, -FOOT)


func _draw_flame() -> void:
	if not is_instance_valid(spot) or spot.kind == null:
		return
	if spot.source == LightSpot.Source.RAFT:
		var picture: Texture2D = PropLook.frame_of(LightSpot.FLAME_ART, &"flame_a" if flame_frame() == 0 else &"flame_b")
		if picture != null:
			_flame.draw_texture(picture, Vector2(-2.0, -11.0) - FOOT, spot.glow)
	elif not spot.kind.flame.is_empty():
		CandelaArt.draw_flame(_flame, spot.kind.flame, flame_frame(), spot.kind.flame_at, blown())
