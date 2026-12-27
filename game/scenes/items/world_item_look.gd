class_name WorldItemLook
extends Node2D
## How a pick-up is drawn (art-pass "Item icons" and "Drop shadows"; design.md D17, K6, K7, K8):
## its item's 16x16 icon centred on the pick-up and raised 3 px (5 px for an icon under 8 px
## tall), over the 8x4 shadow. Drawing only (`art_view`, set in world_item.tscn): every frame it
## reads the pick-up's item id and writes nothing back. While `concealed` neither icon nor shadow
## shows, and while `shimmer` is also set it draws the glint instead (secret-cay "Shimmer"; drawn
## from fx/secret_glint.png since art-lo-que-falta: small as it opens, then full). WorldItem sets
## both for a concealed item; this is separate from
## Interactable.hides_contents, which only words the prompt.
## la-tierra-viva: in the open it catches the light now and then (ItemSparkle), a small star drawn over the
## icon; none while concealed, nor with "Reducir destellos".

## SPD's perspective raise, scaled to 16 px icons.
const RAISE_PX: float = 3.0
## The shimmer's glint: a four-point star, white round a pale yellow heart, centred over the spot.
const GLINT_ART: SpriteFrames = preload("res://assets/art/fx/secret_glint_frames.tres")
## Seconds the glint shows small before it opens full.
const GLINT_SMALL_S: float = 0.15
## Its frame's foot below the pick-up, so the star's heart stands RAISE_PX above it.
const GLINT_FOOT_PX: float = 2.0
## Raise of a flat icon, one under SHORT_ICON_PX tall.
const SHORT_RAISE_PX: float = 5.0
const SHORT_ICON_PX: int = 8

## Hides icon and shadow (a pick-up another capability conceals).
@export var concealed: bool = false:
	set(value):
		concealed = value
		_show()
		queue_redraw()
## item_sparkle.png, set in world_item.tscn.
@export var sparkle_art: Texture2D = null
## While concealed, draws the shimmer's glint (secret-cay).
var shimmer: bool = false:
	set(value):
		if shimmer != value:
			shimmer = value
			_glint_s = 0.0
			queue_redraw()

var _item_id: StringName = &""
var _item: ItemData = null
var _texture: Texture2D = null
var _raise: float = RAISE_PX
## Seconds the glint has shown (drawing only).
var _glint_s: float = 0.0
## la-tierra-viva: this item's own time, and the frame of the star it shows (-1 none).
var _clock_s: float = 0.0
var _phase_s: float = 0.0
var _sparkle: int = -1

@onready var icon: Sprite2D = $Icon
@onready var shadow: Sprite2D = $Shadow


## How far `texture` is raised: SHORT_RAISE_PX when its opaque pixels are under SHORT_ICON_PX tall.
static func raise_for(texture: Texture2D) -> float:
	if texture == null:
		return RAISE_PX
	var image: Image = texture.get_image()
	if image == null:
		return RAISE_PX
	return SHORT_RAISE_PX if image.get_used_rect().size.y < SHORT_ICON_PX else RAISE_PX


func _ready() -> void:
	_phase_s = ItemSparkle.phase_of(String(get_parent().name))
	icon.draw.connect(_draw_sparkle)
	_show()


func _process(delta: float) -> void:
	_show()
	_catch_light(delta)
	if concealed and shimmer:
		var was: StringName = glint_look()
		_glint_s += delta
		if glint_look() != was:
			queue_redraw()


func _draw() -> void:
	if not concealed or not shimmer:
		return
	PropLook.draw(self, GLINT_ART, glint_look(), GLINT_FOOT_PX)


## The glint's frame now: small as it opens, then full (drawing only; when it shows stays
## WorldItem's).
func glint_look() -> StringName:
	return &"small" if _glint_s < GLINT_SMALL_S else &"full"


## The frame of the star over the icon now; -1 for none.
func sparkle_frame() -> int:
	return _sparkle


func _catch_light(delta: float) -> void:
	_clock_s += delta
	var now: int = ItemSparkle.frame(_clock_s, _phase_s) if icon.visible and not HurtCues.reduce_flashes else -1
	if now != _sparkle:
		_sparkle = now
		icon.queue_redraw()


# Over the icon, in its own drawing (no node of its own): the star's heart on its brightest pixel.
func _draw_sparkle() -> void:
	if _sparkle < 0 or sparkle_art == null or _texture == null:
		return
	var size := Vector2(ItemSparkle.FRAME_PX)
	var heart: Vector2 = Vector2(ItemSparkle.bright_px(_texture)) - (_texture.get_size() / 2.0).floor()
	icon.draw_texture_rect_region(sparkle_art, Rect2(heart - (size / 2.0).floor(), size), Rect2(Vector2(float(_sparkle) * size.x, 0.0), size))


func _show() -> void:
	if not is_node_ready():
		return
	var item_id: StringName = get_parent().get(&"item_id")
	if item_id != _item_id:
		_item_id = item_id
		_item = GameState.content.get_entry(&"items", item_id) as ItemData
	# fruta-roja: an unknown plant shows its run's look until its party knows it.
	var texture: Texture2D = PlantLooks.shown_icon(_item, get_parent()) if _item != null else null
	if texture != _texture:
		_texture = texture
		_raise = raise_for(texture)
		icon.texture = _texture
		icon.position = Vector2(0.0, -_raise)
	var shown: bool = _texture != null and not concealed
	if shown != icon.visible or shown != shadow.visible:
		icon.visible = shown
		shadow.visible = shown
