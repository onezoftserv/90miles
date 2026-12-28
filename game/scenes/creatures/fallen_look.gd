class_name FallenLook
extends Node2D
## los-bichos-vivos (art-pass "A death is seen"): what is left of a killed animal, on every peer, laid by the
## session's `draw_kill` as the animal goes: its last picture, white for an instant, knocked away
## from the blow with a small hop, turned over, lying a moment and gone in three steps. A sea animal
## turns and sinks behind its water line in a ring; a boss takes a second and a half, with dust or
## splashes over its body. It is a picture only: no group, no area, nothing the simulation can find; it frees itself.

## It came down on the ground, or turned over in the water: a sound's moment.
signal fell

## A dead creature is the nearest of its kind this near the place the host said (pixels).
const NEAR_PX: float = 32.0
const CUT_SHADER: Shader = preload("res://scenes/art/creature_cut.gdshader")
const BRIGHT: Color = Color(3.0, 3.0, 3.0, 1.0)
const DIE: StringName = &"die"
## Seconds between a big one's three bursts.
const BURST_S: float = 0.3
## It stands this long before it starts to go down.
const BIG_HOLD_S: float = 0.4
## One bob of a fish belly up.
const BOB_S: float = 0.5
const NO_CUT: float = 1000.0
const BURSTS: Array[Vector2] = [Vector2(-10.0, 2.0), Vector2(9.0, -2.0), Vector2(0.0, 4.0)]
## cada-golpe-a-su-tiempo: what a living one has over it (its warning or its sleep, a net, its blood).
const MARKS: Array[NodePath] = [^"Tell", ^"Mood", ^"NetOver", ^"BleedDrops"]

static var _laid: Array[FallenLook] = []

## The one it was, and how it goes.
var id: StringName = &""
var death: CreatureArtEntry.Death = CreatureArtEntry.Death.FALL
var age_s: float = 0.0
## True once it lies: the dust of its fall may show.
var lying: bool = false

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _sprite: Sprite2D = null
var _shadow: Sprite2D = null
var _frames: SpriteFrames = null
var _place: Vector2 = Vector2.ZERO
var _way: Vector2 = Vector2.ZERO
## The picture's height, where its middle rests (feet on their line), how high it was in the air, the empty
## rows over its head, and the line it stands on or the water's.
var _tall_px: float = 0.0
var _rest_y: float = 0.0
var _height_px: float = 0.0
var _blank_px: float = 0.0
## It died on dry ground, whatever its kind does in the water (a boa in the scrub, a stranded jellyfish).
var _dry: bool = false
var _line_y: float = 0.0
var _lie_s: float = 0.0
var _bursts: int = 0
## las-manos-en-la-obra D1: a creature killed by a swing is gone on the tick of the hit, before the stroke is
## seen: what is left of it stands as it was until the blow lands.
var _waits: bool = true
## cada-golpe-a-su-tiempo: where a swing at it was aimed (global pixels), which is not always where it is drawn; what it
## wears from the blow on; and until then what was over it, drawn as it was.
var _struck_at: Vector2 = Vector2.ZERO
var _skin: ShaderMaterial = null
var _marks: Array[Node2D] = []
## bicho-que-se-ve-venir: what it had stolen (CarriedLook), still on it until the blow lands and lets it fly out.
var _haul: Node2D = null


## Lays what is left of the creature of `kind` that died at `at` (global pixels), one of `creatures`' children,
## beside it, and hides its own look for the frame it still has. `who` is its node name, if the host said it.
## Null when there is none, or it leaves none. One that only its dust is left of (`Death.PUFF`) stands there until the
## blow too, and goes with it.
static func lay(creatures: Node, at: Vector2, kind: StringName, who: String = "") -> FallenLook:
	var dead: Creature = _find(creatures, at, kind, who)
	if dead == null:
		return null
	var look := dead.get_node_or_null(^"Look") as CreatureLook
	if look == null or look.art == null or look.sprite == null or not look.sprite.visible or look.sprite.sprite_frames == null:
		return null
	var entry: CreatureArtEntry = look.art.entry(dead.data.id)
	var made := FallenLook.new()
	made.id = dead.data.id
	made.death = entry.death
	made._take(dead, look, entry)
	creatures.add_child(made)
	look.visible = false
	look.felled.emit()
	while _laid.size() > made._tuning.max_fallen:
		(_laid.front() as FallenLook).free()
	return made


# The one named, and nobody else: with a name that is gone already no neighbour is taken for it. The nearest of its
# kind only when no name was said.
static func _find(creatures: Node, at: Vector2, kind: StringName, who: String) -> Creature:
	if not who.is_empty():
		var named := creatures.get_node_or_null(NodePath(who)) as Creature
		return named if named != null and named.data != null and named.data.id == kind else null
	var best: Creature = null
	var best_gap: float = NEAR_PX
	for node: Node in creatures.get_children():
		var creature := node as Creature
		if creature == null or creature.data == null or creature.data.id != kind:
			continue
		var look := creature.get_node_or_null(^"Look") as CreatureLook
		var gap: float = creature.global_position.distance_to(at)
		if gap <= best_gap and (look == null or look.visible):
			best = creature
			best_gap = gap
	return best


func _init() -> void:
	# After the arms that swing (SwingArc), as a creature's own look: the blow is seen on it in the frame of its spark.
	process_priority = 1


func _enter_tree() -> void:
	_laid.append(self)


func _exit_tree() -> void:
	_laid.erase(self)


func _process(delta: float) -> void:
	step(delta)


## cada-golpe-a-su-tiempo: the dead that are drawn now: what is see-through round the living (GrowthView, SeeThrough) stays
## so round them, or it would shut over an animal before it is seen struck, and over its fall.
static func laid() -> Array[FallenLook]:
	return _laid


## Ages it by `delta` and draws it as it is then.
func step(delta: float) -> void:
	if _waits:
		_waits = SwingArc.until_blow(self, _struck_at) > 0.0
		if _waits:
			return
		if death == CreatureArtEntry.Death.PUFF:
			queue_free()
			return
		_take_blow()
	age_s += delta
	if age_s >= life_s():
		queue_free()
		return
	var fall_s: float = _tuning.fall_s
	var fallen: float = clampf(age_s / fall_s, 0.0, 1.0)
	if not lying and fallen >= 1.0:
		lying = true
		fell.emit()
		_turn()
		if on_ground():
			BeastFx.stamp(self, position + Vector2(0.0, _line_y), BeastFx.Kind.PUFF, _line_y + 1.0)
		elif death != CreatureArtEntry.Death.BIG:
			BeastFx.stamp(self, position + Vector2(0.0, _line_y), BeastFx.Kind.SPLASH if death == CreatureArtEntry.Death.SINK else BeastFx.Kind.RING)
	_sprite.self_modulate = BRIGHT if age_s < _tuning.fall_flash_s and not HurtCues.reduce_flashes else Color.WHITE
	var up: float = 0.0
	if death == CreatureArtEntry.Death.BIG:
		up = -maxf(0.0, floorf((age_s - BIG_HOLD_S) * _tuning.big_sink_px_s))
		_burst()
	else:
		position = (_place + _way * _tuning.fall_slide_px * (1.0 - (1.0 - fallen) * (1.0 - fallen))).round()
		up = roundf(_height_px * (1.0 - fallen * fallen) + sin(PI * fallen) * _tuning.fall_hop_px)
		if lying and death == CreatureArtEntry.Death.SINK:
			up = -floorf((age_s - fall_s) * _tuning.sink_px_s)
		elif lying and death == CreatureArtEntry.Death.FLOAT and not _dry:
			up = roundf(0.5 + 0.5 * sin((age_s - fall_s) * TAU / BOB_S)) - 1.0
	_draw_at(up)


# cada-golpe-a-su-tiempo: it stood as it was until now: what was over it goes, what it had stolen flies out, and it takes
# the first picture of its end.
func _take_blow() -> void:
	for mark: Node2D in _marks:
		mark.queue_free()
	_marks.clear()
	if _haul != null:
		_haul.queue_free()
		_haul = null
	_sprite.visible = true
	_sprite.modulate = Color.WHITE
	_sprite.material = _skin
	if _frames.has_animation(DIE):
		_sprite.texture = _frames.get_frame_texture(DIE, 0)


## Whether it comes down on dry ground, in dust: what lives in the water too, once it is ashore (a boa in the scrub,
## a stranded jellyfish). A sound asks the same.
func on_ground() -> bool:
	return death == CreatureArtEntry.Death.FALL or (_dry and death != CreatureArtEntry.Death.BIG)


## Seconds from the blow until nothing of it is left.
func life_s() -> float:
	if death == CreatureArtEntry.Death.BIG:
		return _tuning.big_death_s
	return _tuning.fall_s + _lie_s + _tuning.fade_step_s * 3.0


## How many steps of its going it is in: 0 (all there) to 3.
func thinned() -> int:
	return clampi(floori((age_s - (life_s() - _tuning.fade_step_s * 3.0)) / _tuning.fade_step_s) + 1, 0, 3)


# Everything of the dying creature this drawing keeps: its picture now, where it is drawn, its water line.
func _take(dead: Creature, look: CreatureLook, entry: CreatureArtEntry) -> void:
	var seen: AnimatedSprite2D = look.seen()
	_struck_at = dead.global_position
	_frames = look.sprite.sprite_frames
	_place = dead.position + look.position
	position = _place
	_tall_px = _frames.get_frame_texture(look.sprite.animation, look.sprite.frame).get_size().y
	_rest_y = entry.foot_px - _tall_px / 2.0
	_height_px = look.drawn_lift()
	_blank_px = maxf(_tall_px - entry.head_px, 0.0)
	_line_y = entry.foot_px
	_dry = not entry.water_line or dead.state_name() == &"BEACHED"
	_way = -look.motion.toward(dead)
	_lie_s = _tuning.lie_in_water_s if entry.water_line else _tuning.lie_s if dead.data.loot.is_empty() else _tuning.lie_with_loot_s
	_sprite = Sprite2D.new()
	_sprite.name = &"Body"
	# cada-golpe-a-su-tiempo: to the pixel as it was seen, crouched, under the water or pale, until the blow (`_take_blow`).
	_sprite.texture = seen.sprite_frames.get_frame_texture(seen.animation, seen.frame)
	_sprite.flip_h = seen.flip_h
	_sprite.position = seen.position if seen == look.sprite else seen.global_position - look.global_position
	_sprite.visible = seen.visible
	_sprite.modulate = seen.modulate
	_sprite.self_modulate = seen.self_modulate
	_sprite.material = seen.material
	if look.shadow.visible:
		# Without its script: a plain picture on the ground.
		_shadow = look.shadow.duplicate(0) as Sprite2D
		add_child(_shadow)
	add_child(_sprite)
	var carried := dead.get_node_or_null(NodePath(CarriedLook.NODE_NAME)) as CarriedLook
	if carried != null and carried.visible:
		_haul = Node2D.new()
		_haul.position = carried.position - look.position
		_haul.add_child(carried.sprite.duplicate(0))
		add_child(_haul)
		if _haul.position.y < 0.0:
			move_child(_haul, 0)
		carried.visible = false
	for path: NodePath in MARKS:
		var mark := dead.get_node_or_null(path) as Node2D
		if mark == null:
			continue
		mark.set_process(false)
		dead.remove_child(mark)
		mark.position -= look.position
		add_child(mark)
		_marks.append(mark)
	# Its water line as the look had it, whatever else that skin says.
	var worn := look.sprite.material as ShaderMaterial
	_skin = worn.duplicate() as ShaderMaterial if entry.water_line and worn != null else ShaderMaterial.new()
	_skin.shader = CreatureLook.WATERLINE_SHADER if entry.water_line else CUT_SHADER
	if entry.water_line:
		_line_y = entry.foot_px + entry.water_line_px - _tall_px
	z_index = look.z_index


# On its back: its sheet's last `die` picture, or the one it had upside down, lowered by what was empty over
# its head. One that sinks goes down as it was.
func _turn() -> void:
	if _frames.has_animation(DIE):
		_sprite.texture = _frames.get_frame_texture(DIE, _frames.get_frame_count(DIE) - 1)
	elif death == CreatureArtEntry.Death.FALL or death == CreatureArtEntry.Death.FLOAT:
		_sprite.flip_v = true
		_sprite.offset.y = _blank_px


# `up` px over its line (or `-up` under it): what is under the ground is cut, what is under water fades.
func _draw_at(up: float) -> void:
	var skin := _sprite.material as ShaderMaterial
	_sprite.position.y = _rest_y - up
	if skin.shader == CUT_SHADER:
		skin.set_shader_parameter(&"cut_y", _tall_px / 2.0 + up if up < 0.0 else NO_CUT)
		skin.set_shader_parameter(&"thinned", thinned())
	else:
		skin.set_shader_parameter(&"water_line_y", _line_y - _sprite.position.y)
		_sprite.modulate.a = 1.0 - 0.3 * float(thinned())
	if _shadow != null:
		_shadow.visible = thinned() < 2


func _burst() -> void:
	while _bursts < BURSTS.size() and age_s >= float(_bursts) * BURST_S:
		var wet: bool = (_sprite.material as ShaderMaterial).shader != CUT_SHADER
		BeastFx.stamp(self, position + BURSTS[_bursts] + Vector2(0.0, _line_y), BeastFx.Kind.SPLASH if wet else BeastFx.Kind.PUFF)
		_bursts += 1
