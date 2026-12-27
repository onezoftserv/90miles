class_name CangrejoLook
extends Node2D
## de-cangrejo (ui-shell "The crab on screen"): a dead teammate's crab as every peer draws it: a small crab
## with its player's name over it, in their colour (cual-es-cual), and what it carries on its back, gliding to where the host last said it
## is. Its own player's also holds the camera while they walk it. Drawing only.
## la-gente-tambien (art-pass "The crab has a life of its own"): it digs its way out of the sand and back into
## it, lifts a claw now and then while it stands, hops as it loads and unloads, dances to its own joke and
## wades with its legs under the water.

const GROUP: StringName = &"cangrejo_looks"
const GLIDE: float = 12.0
## Farther than this it does not glide: it was brought beside somebody.
const JUMP_PX: float = 48.0
const FEET_PX: float = 8.0
const NAME_TOP_PX: float = -31.0
## The name over a load.
const LOADED_NAME_TOP_PX: float = -39.0
const SNAP_S: float = 0.9
const STILL_PX: float = 0.4
## Coming up: its eyes are over the sand for PEEP_S, showing PEEP_PX, and all of it is out after COME_S. Going down.
const PEEP_S: float = 0.35
const PEEP_PX: float = 5.0
const COME_S: float = 0.6
const GO_S: float = 0.3
const TALL_PX: float = 14.0
## The line its load stands on, behind its eyes, how far down it starts from the ground, and for how long.
const BACK_PX: float = 9.0
const LIFT_S: float = 0.2
## A hop as it takes or leaves something, and with its warning: (px, seconds).
const HOP: Vector2 = Vector2(3.0, 0.2)
## The joke's dance, and how long it leans to each side.
const DANCE_S: float = 1.6
const LEAN_S: float = 0.2
## Seconds between two idle claws, the least and most, and how long one lasts.
const CLAW_EVERY_S: Vector2 = Vector2(2.5, 6.0)
const CLAW_S: float = 0.7
## How deep its legs go in the shallows, and the seconds between two rings as it wades.
const WADE_PX: float = 4.0
const RING_EVERY_S: float = 0.45
const CUT_SHADER: Shader = preload("res://scenes/art/creature_cut.gdshader")
const SHADOW: PackedScene = preload("res://scenes/art/shadow.tscn")

var target: Vector2 = Vector2.ZERO
## Its player's place in the party (PlayerBody.look_slot): whose voice it has (HablaVoice).
var look_slot: int = 0
## mijo-y-mija: its player is a woman (PlayerBody.is_woman).
var woman: bool = false
## lo-que-no-cupo: the player themselves: what the crab says is theirs.
var player: PlayerBody = null
var item_id: StringName = &""
var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
var camera: Camera2D = null
var shadow: DropShadow = null
## It is on its way down and free of its player.
var going: bool = false

var _load: Sprite2D = Sprite2D.new()
# How far under its picture's middle what it carries ends.
var _load_foot_px: float = FEET_PX
var _name: Label = Label.new()
var _bounce: BodyBounce = BodyBounce.new()
var _dice: RandomNumberGenerator = RandomNumberGenerator.new()
var _snap_s: float = 0.0
var _dance_s: float = 0.0
var _come_s: float = 0.0
var _go_s: float = 0.0
var _lift_s: float = LIFT_S
var _claw_in_s: float = CLAW_EVERY_S.x
var _ring_s: float = 0.0
var _in_water: bool = false
# The size of letters its name is in.
var _letters: Letra.Size = Letra.Size.NORMAL


static func make(tuning: CangrejoTuning, called: String, at: Vector2) -> CangrejoLook:
	var look := CangrejoLook.new()
	look.position = at
	look.target = at
	look.sprite.sprite_frames = tuning.frames
	look._name.text = called
	look._dice.seed = hash(called)
	look.shadow = SHADOW.instantiate() as DropShadow
	look.shadow.size = DropShadow.Size.SMALL
	look.add_child(look.shadow)
	# On its back: behind its eyes and claws.
	look.add_child(look._load)
	look.add_child(look.sprite)
	look.add_child(look._name)
	return look


func _ready() -> void:
	var cut := ShaderMaterial.new()
	cut.shader = CUT_SHADER
	sprite.material = cut
	sprite.play(&"idle")
	add_to_group(GROUP)
	_name.add_theme_font_size_override(&"font_size", HudStyle.FONT_PX)
	_name.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_name.add_theme_color_override(&"font_color", TeammateBlock.ink_of(look_slot))
	_name.add_theme_color_override(&"font_outline_color", HudStyle.OUTLINE)
	_name.add_theme_constant_override(&"outline_size", 2)
	_dress_name()
	_in_water = GroundLook.is_water(self, global_position)
	_draw_at(0.0)
	_stir()


# In the letters of now, about its middle. Its height goes with the crab (_draw_at).
func _dress_name() -> void:
	_letters = Letra.size
	Letra.dress(_name)
	_name.size = _name.get_minimum_size()
	_name.position = Vector2(-roundf(_name.size.x / 2.0), _name_y(NAME_TOP_PX))


func carry(id: StringName) -> void:
	if id == item_id:
		return
	item_id = id
	var item := GameState.content.get_entry(&"items", id) as ItemData if not id.is_empty() else null
	_load.texture = PlantLooks.shown_icon(item, self) if item != null else null
	if _load.texture != null:
		_load_foot_px = float(_load.texture.get_image().get_used_rect().end.y) - _load.texture.get_size().y / 2.0
	_lift_s = 0.0
	_bounce.hop(HOP.x, HOP.y)


## lo-que-no-cupo: the crab and the name over it, in its own pixels.
func drawn_rect() -> Rect2:
	var figure: Texture2D = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame) if sprite.sprite_frames != null else null
	var size: Vector2 = figure.get_size() if figure != null else Vector2.ZERO
	return Rect2(sprite.position - size / 2.0, size).merge(Rect2(_name.position, _name.size))


## Its claws go up for a moment.
func snap() -> void:
	_snap_s = SNAP_S
	_dance_s = 0.0
	_bounce.hop(HOP.x, HOP.y)


## It told a joke, and nobody laughs louder.
func dance() -> void:
	_dance_s = DANCE_S
	_snap_s = 0.0


## Its player walks as one no longer: it goes down into the sand and is gone. The view is free at once.
func leave() -> void:
	if camera != null:
		camera.enabled = false
		camera.queue_free()
		camera = null
	if not is_visible_in_tree():
		queue_free()
		return
	going = true
	_name.visible = false
	carry(&"")
	_bounce.reset()
	_stir()


## Its own player's: the view follows it, inside the limits of `like`.
func hold_camera(like: Camera2D) -> void:
	if going:
		return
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
	step(delta)


## One frame: its glide, and what it does meanwhile.
func step(delta: float) -> void:
	if going:
		_go_s += delta
		if _go_s >= GO_S:
			queue_free()
	var gap: Vector2 = target - position
	if gap.length() > JUMP_PX:
		# Down here and up there.
		_stir()
		position = target
		_come_s = 0.0
		_in_water = GroundLook.is_water(self, global_position)
		_stir()
	else:
		position = position.lerp(target, minf(GLIDE * delta, 1.0))
	_come_s += delta
	_lift_s += delta
	_snap_s = maxf(_snap_s - delta, 0.0)
	_dance_s = maxf(_dance_s - delta, 0.0)
	_bounce.step(delta, false)
	var walks: bool = gap.length() > STILL_PX
	_claw_in_s = _claw_in_s - delta if not walks else maxf(_claw_in_s, CLAW_EVERY_S.x)
	if _claw_in_s < -CLAW_S:
		_claw_in_s = _dice.randf_range(CLAW_EVERY_S.x, CLAW_EVERY_S.y)
	var wanted: StringName = &"idle"
	if _snap_s > 0.0:
		wanted = &"windup"
	elif walks:
		wanted = &"move"
	elif _dance_s > 0.0 or _claw_in_s < 0.0:
		wanted = &"pinch"
	if sprite.animation != wanted:
		sprite.play(wanted)
	if absf(gap.x) > STILL_PX:
		sprite.flip_h = gap.x < 0.0
	elif _dance_s > 0.0 and not walks:
		sprite.flip_h = floori(_dance_s / LEAN_S) % 2 == 0
	_wade(delta, walks)
	if _letters != Letra.size:
		_dress_name()
	_draw_at(1.0 if _dance_s > 0.0 and not walks and not sprite.flip_h else (-1.0 if _dance_s > 0.0 and not walks else 0.0))
	_give_way()


# Where the sprite, its load, its name and its shadow go, `aside` px off its place, and how much of it is hidden.
func _draw_at(aside: float) -> void:
	var down: float = under_px()
	var up: float = _bounce.hop_px()
	sprite.position = Vector2(aside, -FEET_PX + down - up)
	(sprite.material as ShaderMaterial).set_shader_parameter(&"cut_y", FEET_PX - down + up if down > 0.0 else 1000.0)
	shadow.visible = down <= 0.0
	_load.visible = _load.texture != null and _come_s >= COME_S
	if _load.visible:
		var rise: float = roundf(BACK_PX * clampf(_lift_s / LIFT_S, 0.0, 1.0))
		_load.position = Vector2(aside, down - up - rise - _load_foot_px)
	_name.position.y = _name_y(LOADED_NAME_TOP_PX if _load.texture != null else NAME_TOP_PX)


# Where its name's top goes for its foot to stay where small letters with their top at `top` have it.
func _name_y(top: float) -> float:
	return top + HudStyle.FONT.get_height(HudStyle.FONT_PX) - _name.size.y


# cada-nombre-se-lee: it walks among the living all day, and its name gives way as theirs do (NameTag): over whoever is
# named there and over the crabs nearer the viewer, aside from an edge of the picture, and gone while somebody else's
# words or a sign lie on it or its row is cut.
func _give_way() -> void:
	if going or not is_visible_in_tree():
		return
	_name.position.x = roundf(NameTag.aside_of(self, _name.size.x) - _name.size.x / 2.0)
	var taken: Array[Rect2] = NameTag.all_drawn(self)
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other := node as CangrejoLook
		if other != null and other != self and not other.going and other.is_visible_in_tree() and other.get_viewport() == get_viewport() and other._stands_before(self):
			taken.append(Rect2(other._name.global_position, other._name.size))
	_name.position.y -= NameTag.up_from(taken, Rect2(_name.global_position, _name.size))
	var words: Rect2 = name_on_screen()
	_name.visible = NameTag.whole_row(words, self) and not NameTag.under_words(words, self) and not NameTag.under_a_sign(words, self)


# Two that were called to the same friend stand on one point: of those the one drawn over the other.
func _stands_before(other: CangrejoLook) -> bool:
	if position == other.position:
		return get_index() > other.get_index()
	return position.y > other.position.y or (position.y == other.position.y and position.x < other.position.x)


## Where its name is, on the screen of the world.
func name_on_screen() -> Rect2:
	return get_global_transform_with_canvas() * Rect2(_name.position, _name.size)


## Whether its name is read now.
func is_named() -> bool:
	return _name.is_visible_in_tree()


## How many px of it are under the sand or the water now.
func under_px() -> float:
	var wet: float = WADE_PX if _in_water else 0.0
	if going:
		return maxf(roundf(TALL_PX * clampf(_go_s / GO_S, 0.0, 1.0)), wet)
	if _come_s < PEEP_S:
		return TALL_PX - PEEP_PX
	return maxf(roundf((TALL_PX - PEEP_PX) * (1.0 - clampf((_come_s - PEEP_S) / (COME_S - PEEP_S), 0.0, 1.0))), wet)


func _wade(delta: float, walks: bool) -> void:
	_in_water = GroundLook.is_water(self, global_position)
	_ring_s = _ring_s - delta if _in_water and walks else 0.0
	if _in_water and walks and _ring_s <= 0.0:
		_ring_s = RING_EVERY_S
		BeastFx.stamp(self, position, BeastFx.Kind.RING)


# The sand, or the water, it moves as it goes in or comes out.
func _stir() -> void:
	if is_visible_in_tree():
		BeastFx.stamp(self, position, BeastFx.Kind.SPLASH if _in_water else BeastFx.Kind.PUFF)
