class_name DinghyLook
extends Node2D
## art-guardacostas D3 (art-pass "Patrol boat and dinghy look"): a patrol boat's dinghy, a child of the
## boat's creature node that its SquadLook makes and places at `dinghy_px` every frame. The creature
## sorts its children by y, so the dinghy sorts by its own place on the beach, not the boat's. It shows
## `row` while it is between the boat and the landing and `beached` once it lies on the landing with the
## squad ashore, mirrored by the way it last rowed. barcos-de-verdad: it is a boat its squad fits in, cut
## at its water line; drawn up on the sand it is whole and throws a shadow. la-gente-tambien: whoever sits in
## it (its crew, a DinghyCrew, or a captive) is seen from the near rail up (NearSide). Drawing only
## (`art_view`): it is placed by the look from the boat's synced state and writes nothing back.

const NODE_NAME: StringName = &"DinghyLook"
const ROW: StringName = &"row"
const BEACHED: StringName = &"beached"
const ROW_FPS: float = 4.0
## The boat's shadow on the sand: its half size, and its middle from the keel's.
const SHADOW_HALF: Vector2 = Vector2(22.0, 4.0)
const SHADOW_AT: Vector2 = Vector2(0.0, 1.0)

var sprite: AnimatedSprite2D = null
## True when it shows mirrored (rowing toward -x).
var mirrored: bool = false
## Its shadow on the sand. la-gente-tambien: the near side of the hull, and who is with the boat (null: nobody).
var shadow: HullShadow = null
var near: NearSide = null
var crew: DinghyCrew = null
var _art: GuardacostasArt = GuardacostasArt.standard()
var _last: Vector2 = Vector2.INF


func _ready() -> void:
	add_to_group(&"art_view")
	y_sort_enabled = true
	sprite = AnimatedSprite2D.new()
	sprite.name = &"Sprite"
	sprite.centered = false
	sprite.sprite_frames = _art.dinghy_frames
	shadow = HullShadow.create(SHADOW_HALF, SHADOW_AT)
	add_child(shadow)
	add_child(sprite)
	near = NearSide.along(_art.dinghy_rail)
	add_child(near)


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
	near.show_of(sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame), Vector2.ZERO, sprite.offset, mirrored, sprite.material)


## la-gente-tambien: the `count` soldiers who row it or haul it over sand, one frame on; none with 0.
func step_crew(delta: float, count: int, on_sand: bool) -> void:
	if count <= 0:
		if crew != null:
			crew.queue_free()
			crew = null
		return
	if crew == null:
		crew = DinghyCrew.new()
		add_child(crew)
		crew.muster(count, _art, on_sand)
	crew.step(delta, global_position, mirrored, on_sand, sprite.frame if sprite != null else 0)


## la-gente-tambien: where soldier `index` of its squad is with the boat now, in absolute pixels.
func place_of(index: int, on_sand: bool) -> Vector2:
	return global_position + DinghyCrew.place(index, mirrored, on_sand)


## Hides the dinghy (the squad is aboard).
func hide_dinghy() -> void:
	visible = false
	_last = Vector2.INF
	step_crew(0.0, 0, false)


## The animation on show.
func animation() -> StringName:
	return sprite.animation if sprite != null else &""
