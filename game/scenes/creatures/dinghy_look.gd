class_name DinghyLook
extends Node2D
## art-guardacostas D3 (art-pass "Patrol boat and dinghy look"): a patrol boat's dinghy, a child of the
## boat's creature node that its SquadLook makes and places at `dinghy_px` every frame. The creature
## sorts its children by y, so the dinghy sorts by its own place on the beach, not the boat's. It shows
## `row` while it is between the boat and the landing and `beached` once it lies on the landing with the
## squad ashore, mirrored by the way it last rowed. barcos-de-verdad: it is a boat its squad fits in, so
## while it rows two of the guard's own looks sit in it, one at the oars and one looking out, and it is cut
## at its water line; drawn up on the sand it is whole and throws a shadow. Drawing only (`art_view`): it is placed by the look
## from the boat's synced state and writes nothing back.

const NODE_NAME: StringName = &"DinghyLook"
const ROW: StringName = &"row"
const BEACHED: StringName = &"beached"
const ROW_FPS: float = 4.0
## How much of a sitting soldier shows over the gunwale (frame rows from the head down).
const SEATED_ROWS: int = 25
## The boat's shadow on the sand: its half size, and its middle from the keel's.
const SHADOW_HALF: Vector2 = Vector2(22.0, 4.0)
const SHADOW_AT: Vector2 = Vector2(0.0, 1.0)

var sprite: AnimatedSprite2D = null
## True when it shows mirrored (rowing toward -x).
var mirrored: bool = false
## The soldiers sitting in it, from the oars forward, and its shadow on the sand.
var crew: Array[Sprite2D] = []
var shadow: HullShadow = null
var _art: GuardacostasArt = GuardacostasArt.standard()
var _last: Vector2 = Vector2.INF


func _ready() -> void:
	add_to_group(&"art_view")
	sprite = AnimatedSprite2D.new()
	sprite.name = &"Sprite"
	sprite.centered = false
	sprite.sprite_frames = _art.dinghy_frames
	shadow = HullShadow.create(SHADOW_HALF, SHADOW_AT)
	add_child(shadow)
	add_child(sprite)
	for seat: int in _art.dinghy_seats.size():
		_seat_soldier(seat)


## Shows the dinghy at `at` (session pixels, its keel's middle), `beached` or rowing.
func show_at(at: Vector2, beached: bool) -> void:
	visible = true
	if _last != Vector2.INF and absf(at.x - _last.x) > 0.01:
		mirrored = at.x < _last.x
	_last = at
	global_position = at
	if sprite == null:
		return
	sprite.flip_h = mirrored
	sprite.offset = _art.dinghy_offset(mirrored)
	shadow.visible = beached
	var row: int = _art.dinghy_water_row
	_place_crew(beached)
	var animation: StringName = BEACHED if beached else ROW
	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(animation):
		return
	BoatAfloat.put(sprite, BoatAfloat.UNCUT_Y if beached or row <= 0 else sprite.offset.y + float(row))
	if beached:
		if sprite.animation != animation or sprite.is_playing():
			sprite.stop()
			sprite.animation = animation
		sprite.frame = 0
	elif not sprite.is_playing() or sprite.animation != animation:
		sprite.play(animation)


# A soldier of the guard's looks for seat `seat`, seen from the side and cut at the gunwale.
func _seat_soldier(seat: int) -> void:
	if _art.soldier_looks.is_empty():
		return
	var frames: SpriteFrames = LookComposer.compose(_art.soldier_looks[seat % _art.soldier_looks.size()]).frames
	var pose: StringName = PlayerPose.animation(PlayerPose.Pose.STANDING, Facing.Dir.RIGHT)
	if frames == null or not frames.has_animation(pose):
		return
	var standing := frames.get_frame_texture(pose, 0) as AtlasTexture
	if standing == null:
		return
	var seated := AtlasTexture.new()
	seated.atlas = standing.atlas
	seated.region = Rect2(standing.region.position, Vector2(standing.region.size.x, float(SEATED_ROWS)))
	var soldier := Sprite2D.new()
	soldier.name = "Crew%d" % seat
	soldier.centered = false
	soldier.texture = seated
	sprite.add_child(soldier)
	crew.append(soldier)


# The crew in their seats while the boat rows: the first with their back to the bow, the others facing it.
func _place_crew(beached: bool) -> void:
	for seat: int in crew.size():
		var soldier: Sprite2D = crew[seat]
		soldier.visible = not beached
		var at: Vector2i = _art.dinghy_seats[seat]
		var x: float = float(_art.dinghy_cell.x - 1 - at.x if mirrored else at.x)
		soldier.flip_h = mirrored != (seat == 0)
		soldier.position = sprite.offset + Vector2(x - soldier.texture.get_size().x * 0.5, float(at.y - SEATED_ROWS))


## Hides the dinghy (the squad is aboard).
func hide_dinghy() -> void:
	visible = false
	_last = Vector2.INF


## The animation on show.
func animation() -> StringName:
	return sprite.animation if sprite != null else &""
