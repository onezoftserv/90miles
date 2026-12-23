class_name CangrejoLook
extends Node2D
## de-cangrejo (ui-shell "The crab on screen"): a dead teammate's crab as every peer draws it: a small crab
## with its player's name over it, in their colour (cual-es-cual), and what it carries on its back, gliding to where the host last said it
## is. Its own player's also holds the camera while they walk it. Drawing only.

const GLIDE: float = 12.0
## Farther than this it does not glide: it was brought beside somebody.
const JUMP_PX: float = 48.0
const FEET_PX: float = 8.0
const CARRY_RISE_PX: float = 17.0
const NAME_TOP_PX: float = -31.0
const SNAP_S: float = 0.6
const STILL_PX: float = 0.4

var target: Vector2 = Vector2.ZERO
## Its player's place in the party (PlayerBody.look_slot): whose voice it has (HablaVoice).
var look_slot: int = 0
## mijo-y-mija: its player is a woman (PlayerBody.is_woman).
var woman: bool = false
var item_id: StringName = &""
var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
var camera: Camera2D = null

var _load: Sprite2D = Sprite2D.new()
var _name: Label = Label.new()
var _snap_s: float = 0.0


static func make(tuning: CangrejoTuning, called: String, at: Vector2) -> CangrejoLook:
	var look := CangrejoLook.new()
	look.position = at
	look.target = at
	look.sprite.sprite_frames = tuning.frames
	look.sprite.position.y = -FEET_PX
	look._load.position.y = -CARRY_RISE_PX
	look._load.scale = Vector2.ONE * 0.5
	look._name.text = called
	look.add_child(look.sprite)
	look.add_child(look._load)
	look.add_child(look._name)
	return look


func _ready() -> void:
	sprite.play(&"idle")
	_name.add_theme_font_size_override(&"font_size", 8)
	_name.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_name.add_theme_color_override(&"font_color", TeammateBlock.ink_of(look_slot))
	_name.add_theme_color_override(&"font_outline_color", HudStyle.OUTLINE)
	_name.add_theme_constant_override(&"outline_size", 2)
	_name.size = _name.get_minimum_size()
	_name.position = Vector2(-roundf(_name.size.x / 2.0), NAME_TOP_PX)


func carry(id: StringName) -> void:
	if id == item_id:
		return
	item_id = id
	var item := GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null
	_load.texture = PlantLooks.shown_icon(item, self) if item != null else null


## Its claws go up for a moment.
func snap() -> void:
	_snap_s = SNAP_S


## Its own player's: the view follows it, inside the limits of `like`.
func hold_camera(like: Camera2D) -> void:
	if camera == null:
		camera = Camera2D.new()
		add_child(camera)
	camera.zoom = like.zoom
	camera.limit_left = like.limit_left
	camera.limit_top = like.limit_top
	camera.limit_right = like.limit_right
	camera.limit_bottom = like.limit_bottom
	if not camera.is_current():
		camera.make_current()


func _process(delta: float) -> void:
	var gap: Vector2 = target - position
	position = target if gap.length() > JUMP_PX else position.lerp(target, minf(GLIDE * delta, 1.0))
	_snap_s = maxf(_snap_s - delta, 0.0)
	var wanted: StringName = &"pinch" if _snap_s > 0.0 else (&"move" if gap.length() > STILL_PX else &"idle")
	if sprite.animation != wanted:
		sprite.play(wanted)
	if absf(gap.x) > STILL_PX:
		sprite.flip_h = gap.x < 0.0
