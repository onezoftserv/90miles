class_name CreatureLook
extends Node2D
## A creature's look (art-pass "Creature frames from data", "The sandbar's creatures", "Drop
## shadows"; design.md D16, D19, D22, K1, K4, K15): the `Look` child of creature.tscn, in
## `art_view`. Every frame it reads its creature's data, synced `position`, `facing` and
## `state_id` and draws them: the animation CreatureAnim picks, the airborne and perch lifts, the
## shadow on the ground and the water-line material, from the creature art data. It never writes
## the creature. A creature without frames (a boss proxy) draws nothing and never plays.
## art-bestiario: a sleeping creature plays `sleep`, and one without a brain plays the step its stir
## meter stands at (`rustle`, `alert`, `swarm`), when its frames have that animation.
## CreatureRig processes no frames, so the tests drive `step` themselves.

const WATERLINE_SHADER: Shader = preload("res://scenes/art/waterline.gdshader")
## A perched look sorts this far south of its creature's position, over the palm whose trunk base
## that position is, and its sprite is raised by as much.
const PERCH_SORT_PX: float = 1.0
## las-matas-de-verdad: a palm's crown is far above a gull's flight, so its feet glide between the two
## heights in this many seconds instead of jumping.
const PERCH_GLIDE_S: float = 0.3
## SeeThrough, loaded when first drawn and not named, or the scripts would load in a cycle (StructureLook).
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"
## el-rebote: a windup that ends from at least this far along is a strike released (one cut short
## early is not).
const RELEASE_FROM: float = 0.5
## art-bestiario: what a sleeping creature plays, and what a brainless one plays at each stir step
## past calm (Stir.Level RUSTLE, ALERT, SWARM).
const SLEEP: StringName = &"sleep"
## los-bichos-de-nuevo: on a crossing a creature whose body shows under the water is drawn where a swimmer
## behind the raft is: over the sea and under the deck, so it can pass under the boards.
const UNDER_DECK_Z: int = PlayerLook.UNDER_DECK_Z
const STIR_STEPS: Array[StringName] = [&"rustle", &"alert", &"swarm"]

## fuera-de-cuadro: a creature farther than this outside the screen (px) is out of the picture: its look
## is worked out every AWAY_S instead of every frame.
const SCREEN_MARGIN_PX: float = 96.0
const AWAY_S: float = 0.125

@export var art: CreatureArt

var _anim: CreatureAnim = CreatureAnim.new()
## palmas-al-viento: the palms' lean numbers, for a creature perched on a leaning crown.
var _art_tuning: ArtTuning = ArtTuning.standard()
## el-rebote: the drawn creature's squash and stretch: a blow squashes it, a windup crouches it
## (anticipation) and its release stretches it (the lunge). Read from the synced `hit_serial` and
## `windup`, so every peer draws the same beats.
var bounce: BodyBounce = BodyBounce.new()
var _seen_hits: int = -1
var _last_windup: float = 0.0
# Seconds since the last step while out of the picture (at once for the first).
var _unseen_s: float = AWAY_S
var _stepped: bool = false
# How far up to its perch the creature is drawn, 0 to 1; -1 before the first step, which starts it there.
var _perch_share: float = -1.0
# The look of the palm it perches on (a StructureLook), kept while it stays there.
var _palm: Node2D = null
# What turns a tree see-through (a SeeThrough); null for the other creatures.
var _through: Node = null

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shadow: DropShadow = $Shadow


func _ready() -> void:
	# After the players' default priority: a client moves a remote player's drawn body and its look
	# turns in their own _process, so a creature on that player's head is placed from where the
	# player is drawn this frame, never one frame behind (creature-perch-ride D8).
	process_priority = 1


func _process(delta: float) -> void:
	_unseen_s += delta
	if _unseen_s < AWAY_S and not in_picture():
		return
	step(_unseen_s if _stepped else delta)
	# The first wait differs from one creature to the next, so they don't all fall on one frame.
	_unseen_s = 0.0 if _stepped else AWAY_S * float(get_parent().get_index() % 8) / 8.0
	_stepped = true


## Whether the creature is on this peer's screen or near enough to come onto it before the next step.
func in_picture() -> bool:
	var parent := get_parent() as Node2D
	if parent == null:
		return true
	var at: Vector2 = parent.get_global_transform_with_canvas().origin
	return get_viewport_rect().grow(SCREEN_MARGIN_PX).has_point(at)


## Whether the creature is drawn up on its perch, far from the ground its position is on.
func is_up() -> bool:
	return _perch_share > 0.5


## Draws the creature as it is now, `delta` seconds after the last step.
func step(delta: float) -> void:
	var creature := get_parent() as Creature
	var data: CreatureData = creature.data if creature != null else null
	var frames: SpriteFrames = data.sprite_frames if data != null else null
	if frames == null:
		_show_nothing()
		return
	var entry: CreatureArtEntry = art.entry(data.id) if art != null else CreatureArtEntry.new()
	var state: StringName = _state_name(creature)
	var rider := _rider(creature)
	var facing: Vector2 = _rider_facing(rider, creature.facing) if rider != null else creature.facing
	# On a head it stands still, however its rider moves.
	_anim.observe(Vector2.ZERO if rider != null else creature.position, delta)
	var animation: StringName = _anim.update(frames, entry, animation_key(creature, frames, state), facing, delta)
	if animation.is_empty():
		_show_nothing()
		return
	if sprite.sprite_frames != frames:
		sprite.sprite_frames = frames
	sprite.visible = true
	if sprite.animation != animation or (not sprite.is_playing() and frames.get_animation_loop(animation)):
		sprite.play(animation)
	sprite.flip_h = CreatureAnim.flipped(animation, facing)
	var frame_height: float = frames.get_frame_texture(animation, 0).get_size().y
	if rider != null:
		_place_on_head(rider, frame_height)
		_perch_share = 0.0
		sprite.scale = Vector2.ONE
	else:
		_place(entry, state, frame_height, delta)
		_draw_bounce(creature, frame_height, delta)


## el-rebote: the squash share drawn now, the windup's crouch included.
func drawn_share() -> float:
	return clampf(bounce.share + _last_windup * bounce.tuning.windup_squash, -bounce.tuning.max_share, bounce.tuning.max_share)


# el-rebote: kicks on a new blow and on a windup's release, then scales the sprite about its feet
# (the bottom of its frame, `frame_height` / 2 under the sprite's centre).
func _draw_bounce(creature: Creature, frame_height: float, delta: float) -> void:
	if _seen_hits < 0:
		_seen_hits = creature.hit_serial
	elif creature.hit_serial != _seen_hits:
		_seen_hits = creature.hit_serial
		bounce.kick(bounce.tuning.hit_kick)
	var windup: float = clampf(creature.windup, 0.0, 1.0)
	if windup <= 0.0 and _last_windup >= RELEASE_FROM:
		bounce.kick(bounce.tuning.release_kick)
	_last_windup = windup
	bounce.step(delta, false)
	var share: float = drawn_share()
	var drawn := Vector2(1.0 + share * bounce.tuning.width_share, 1.0 - share)
	sprite.scale = drawn
	sprite.position.y += roundf(frame_height / 2.0 * (1.0 - drawn.y))


# creature-perch-ride D8: a creature sitting on a player's head (`perch_peer`) is drawn on that
# player's body as this peer draws it (a client's own predicted body included, so it never trails
# at the synced 10 Hz position): the look node 1 px south of the body so it sorts over its rider,
# the sprite's feet on the head (BodyLook), no shadow. The synced position stays for everything else.
func _place_on_head(rider: PlayerBody, frame_height: float) -> void:
	global_position = rider.global_position + Vector2(0.0, PERCH_SORT_PX)
	var head := rider.get_node_or_null(^"BodyLook") as BodyLook
	var head_y: float = head.head_y() if head != null else 0.0
	sprite.position = Vector2(0.0, head_y - frame_height / 2.0 - PERCH_SORT_PX)
	# la-balsa-se-mece: and up and down with the planks its rider stands on.
	var look := rider.get_node_or_null(^"Look") as PlayerLook
	if look != null:
		sprite.position += look.ride_px
	shadow.visible = false
	sprite.material = null


# The body of the player whose head the creature sits on, as this peer has it; null when it sits on
# nobody or this peer has no such body yet (then it is drawn at its synced position).
func _rider(creature: Creature) -> PlayerBody:
	if creature.perch_peer == 0:
		return null
	var session := CoopSession.of(creature)
	return session.body(creature.perch_peer) if session != null else null


# The way the rider's look faces on this peer, as a direction; `fallback` without a look.
static func _rider_facing(rider: PlayerBody, fallback: Vector2) -> Vector2:
	var look := rider.get_node_or_null(^"Look") as PlayerLook
	if look == null:
		return fallback
	match look.facing.dir:
		Facing.Dir.UP:
			return Vector2.UP
		Facing.Dir.LEFT:
			return Vector2.LEFT
		Facing.Dir.RIGHT:
			return Vector2.RIGHT
	return Vector2.DOWN


# The look node 1 px south while perched; the sprite's feet on the foot line, lifted in the air or
# on the perch, gliding from one to the other; the shadow on the ground; the water line for a water
# creature; a creature as tall as a tree see-through round whoever stands behind it.
func _place(entry: CreatureArtEntry, state: StringName, frame_height: float, delta: float) -> void:
	var perched: bool = not entry.perch_state.is_empty() and state == entry.perch_state
	var airborne: bool = entry.airborne_states.has(String(state))
	position = Vector2(0.0, PERCH_SORT_PX if perched else 0.0)
	var feet := Vector2(0.0, entry.foot_px - (entry.air_lift_px if airborne else 0.0))
	var share: float = 1.0 if perched else 0.0
	_perch_share = share if _perch_share < 0.0 else move_toward(_perch_share, share, delta / PERCH_GLIDE_S)
	if _perch_share > 0.0:
		feet = feet.lerp(_perch(entry), _perch_share)
		if _perch_share < 1.0:
			feet = feet.round()
	sprite.position = feet - Vector2(0.0, frame_height / 2.0 + position.y)
	shadow.visible = entry.has_shadow and not perched and not entry.water_line
	if shadow.size != entry.shadow_size:
		shadow.size = entry.shadow_size
	shadow.position = Vector2(0.0, entry.shadow_y_px - position.y)
	if not entry.water_line:
		_see_through(entry)
		if is_up() and is_instance_valid(_palm):
			# Up in a crown that opens, a solid gull would stand on air and hide whoever is behind.
			sprite.material = _palm.call(&"crown_material") as Material
		return
	z_index = UNDER_DECK_Z if entry.under_water > 0.0 and _at_a_crossing() else 0
	var water := sprite.material as ShaderMaterial
	if water == null:
		water = ShaderMaterial.new()
		water.shader = WATERLINE_SHADER
		sprite.material = water
	water.set_shader_parameter(&"water_line_y", entry.water_line_px - frame_height / 2.0)
	water.set_shader_parameter(&"under_water", entry.under_water)


# Whether the creature swims in the sea of a crossing under way.
func _at_a_crossing() -> bool:
	var creature := get_parent() as Creature
	var session := CoopSession.of(creature) if creature != null else null
	if session == null:
		return false
	for crossing: Crossing in Crossing.under_way(session):
		if crossing.sea_rect().has_point(crossing.to_local(creature.global_position)):
			return true
	return false


# Where a perched creature's feet are, from its position: in the nest of the palm whose trunk base that
# position is, as that palm's look draws it, leaning with the wind (las-matas-de-verdad; palmas-al-viento
# D6). With no palm drawn there, `perch_lift_px` up, with the lean of that cell.
func _perch(entry: CreatureArtEntry) -> Vector2:
	var perch := Vector2(0.0, -entry.perch_lift_px)
	var creature := get_parent() as Node2D
	if creature == null:
		return perch
	var at: Vector2 = creature.global_position
	if not is_instance_valid(_palm) or _palm.global_position.distance_squared_to(at) >= 1.0:
		_palm = PalmWind.palm_at(get_tree(), at)
	if _palm != null:
		return (_palm.call(&"nest_point") as Vector2) - at
	return PalmWind.crown_offset(perch, PalmWind.skew_now(PalmWind.cell_of(at), _art_tuning))


# las-matas-de-verdad: a creature that is a tree turns see-through round whoever stands behind it; any
# other draws plainly.
func _see_through(entry: CreatureArtEntry) -> void:
	if not entry.see_through:
		sprite.material = null
		return
	if _through == null:
		_through = (load(SEE_THROUGH_PATH) as GDScript).call(&"over", sprite) as Node
	if _through != null:
		_through.set(&"foot_px", -sprite.position.y)


func _show_nothing() -> void:
	sprite.visible = false
	shadow.visible = false


## art-bestiario: the name the animation is picked by: `sleep` while the creature sleeps, the stir
## step of a creature without a brain (`state` empty), each only when `frames` has it; else `state`.
static func animation_key(creature: Creature, frames: SpriteFrames, state: StringName) -> StringName:
	if creature.asleep and frames.has_animation(SLEEP):
		return SLEEP
	if state.is_empty() and creature.stir_level > 0:
		var step: StringName = STIR_STEPS[clampi(creature.stir_level, 1, STIR_STEPS.size()) - 1]
		if frames.has_animation(step):
			return step
	return state


# The creature's synced state as the brain names it, in lower case; &"" without a brain.
func _state_name(creature: Creature) -> StringName:
	if creature.brain == null:
		return &""
	var names: Array[StringName] = creature.brain.names()
	if creature.state_id < 0 or creature.state_id >= names.size():
		return &""
	return StringName(String(names[creature.state_id]).to_lower())
