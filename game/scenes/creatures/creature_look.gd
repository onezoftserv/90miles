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

## los-bichos-vivos: moments a later sound can go on, each emitted on every peer as that peer draws it: its bite
## reached out, it took off, came down, dived into the water or onto the ground, took fright, skidded to a
## stop, and went back under into hiding.
signal snapped
signal took_off
signal landed
signal splashed
signal startled
signal skidded
signal submerged
## It was killed, and what is left of it lies in its place (FallenLook). Whoever draws it in its stead stops.
signal felled

const WATERLINE_SHADER: Shader = preload("res://scenes/art/waterline.gdshader")
const CUT_SHADER: Shader = preload("res://scenes/art/creature_cut.gdshader")
## A perched look sorts this far south of its creature's position, over the palm whose trunk base
## that position is, and its sprite is raised by as much.
const PERCH_SORT_PX: float = 1.0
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
## los-bichos-vivos: how it moves: where a client draws it, its pictures' pace, its beats and its flight.
var motion: CreatureMotion = CreatureMotion.new()
## del-agua-a-la-balsa: a hunter's turn, rush and bite at a swimmer.
var swim: HunterSwim = HunterSwim.new()
# Seconds since the last step while out of the picture (at once for the first).
var _unseen_s: float = AWAY_S
var _stepped: bool = false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shadow: DropShadow = $Shadow


func _ready() -> void:
	# After the players' default priority: a client moves a remote player's drawn body and its look
	# turns in their own _process, so a creature on that player's head is placed from where the
	# player is drawn this frame, never one frame behind (creature-perch-ride D8).
	process_priority = 1
	swim.bit.connect(func(_at: Vector2) -> void: snapped.emit())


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
	motion.read(creature, entry, state, rider != null, delta)
	swim.step(creature, entry, state, self, motion.offset, delta)
	motion.offset += swim.offset
	_tell_moments()
	if swim.heading != Vector2.ZERO:
		facing = swim.heading
	elif motion.heading != Vector2.ZERO:
		facing = motion.heading
	# On a head it stands still, however its rider moves, and turns with them.
	_anim.turns = rider == null
	_anim.observe(Vector2.ZERO if rider != null else creature.position, delta)
	var key: StringName = motion.key_of(frames, entry, animation_key(creature, frames, state))
	var animation: StringName = _anim.update(frames, entry, key, facing, delta)
	var held: StringName = motion.forced(frames, key, sprite.animation)
	animation = held if not held.is_empty() else animation
	if animation.is_empty():
		_show_nothing()
		return
	if sprite.sprite_frames != frames:
		sprite.sprite_frames = frames
	sprite.visible = true
	var started: bool = sprite.animation != animation or (not sprite.is_playing() and frames.get_animation_loop(animation))
	if started:
		sprite.play(animation)
	motion.show(sprite, entry, animation, delta, started)
	facing = _anim.facing_drawn
	if swim.bite >= 0 and frames.has_animation(FishSize.STRIKE):
		facing = swim.heading
		animation = FishSize.STRIKE
		sprite.animation = animation
		sprite.pause()
		sprite.frame = mini(swim.bite, frames.get_frame_count(animation) - 1)
	sprite.flip_h = CreatureAnim.flipped(animation, facing)
	var frame_height: float = frames.get_frame_texture(animation, 0).get_size().y
	if rider != null:
		_place_on_head(rider, frame_height)
	else:
		_place(entry, state, frame_height)


func _tell_moments() -> void:
	if motion.beats.bit:
		snapped.emit()
	if motion.beats.startled:
		startled.emit()
	if motion.beats.skidded:
		skidded.emit()
	if motion.went_under:
		submerged.emit()
	if motion.flight == null:
		return
	if motion.flight.took_off:
		took_off.emit()
	if motion.flight.landed:
		landed.emit()
	if motion.flight.splashed:
		splashed.emit()


## los-bichos-vivos: how far over its place the creature is drawn (a bird's height), for a mark that stands
## over it, and where the drawing's own place is.
func drawn_lift() -> float:
	return motion.height_px


## The offset of a mark that belongs to `creature`'s body from the creature's place: where its look is
## drawn, on a client between two synced places, in a lunge or a recoil, up in the air.
static func offset_of(creature: Node) -> Vector2:
	var look := creature.get_node_or_null(^"Look") as CreatureLook if creature != null else null
	return look.motion.offset + Vector2(0.0, -look.motion.height_px) if look != null else Vector2.ZERO


# creature-perch-ride D8: a creature sitting on a player's head (`perch_peer`) is drawn on that
# player's body as this peer draws it (a client's own predicted body included, so it never trails
# at the synced 10 Hz position): the look node 1 px south of the body so it sorts over its rider,
# the sprite's feet on the head (BodyLook), no shadow. The synced position stays for everything else.
func _place_on_head(rider: PlayerBody, frame_height: float) -> void:
	global_position = rider.global_position + Vector2(0.0, PERCH_SORT_PX)
	var head := rider.get_node_or_null(^"BodyLook") as BodyLook
	var head_y: float = head.head_y() if head != null else 0.0
	sprite.position = Vector2(0.0, head_y - frame_height / 2.0 - PERCH_SORT_PX)
	# la-balsa-se-mece, del-agua-a-la-balsa: and wherever its rider is drawn from its body: up and down with the
	# planks, over the side, down in the water.
	var look := rider.get_node_or_null(^"Look") as PlayerLook
	if look != null:
		sprite.position += look.position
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
# on the perch (los-bichos-vivos: on its way up or down between them); the shadow on the ground; the water
# line for a water creature. A body that crouches goes down, its legs cut at the ground.
func _place(entry: CreatureArtEntry, state: StringName, frame_height: float) -> void:
	var perched: bool = not entry.perch_state.is_empty() and state == entry.perch_state
	var sort_px: float = PERCH_SORT_PX if perched else 0.0
	position = motion.offset + Vector2(0.0, sort_px)
	var feet: float = entry.foot_px - motion.height_px + motion.low_px
	# palmas-al-viento D6: a perched creature's feet stay on its palm's crown as the crown leans.
	var lean: Vector2 = _crown_lean(entry) if perched else Vector2.ZERO
	sprite.position = Vector2(lean.x, feet - frame_height / 2.0 - sort_px + lean.y)
	shadow.visible = entry.has_shadow and not perched and not entry.water_line
	var size: DropShadow.Size = entry.shadow_under(motion.high())
	if shadow.size != size:
		shadow.size = size
	shadow.position = Vector2(0.0, entry.shadow_y_px - sort_px)
	if not entry.water_line:
		_cut(frame_height / 2.0 - motion.low_px if motion.low_px > 0.0 and motion.height_px <= 0.0 else INF)
		return
	z_index = UNDER_DECK_Z if entry.under_water > 0.0 and _at_a_crossing() else 0
	var water := sprite.material as ShaderMaterial
	if water == null or water.shader != WATERLINE_SHADER:
		water = ShaderMaterial.new()
		water.shader = WATERLINE_SHADER
		sprite.material = water
	water.set_shader_parameter(&"water_line_y", entry.water_line_px - frame_height / 2.0 - motion.low_px + motion.height_px)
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


# The rows of a land creature's picture from `from_y` down are under the ground; none of them for INF.
func _cut(from_y: float) -> void:
	if from_y == INF:
		sprite.material = null
		return
	var skin := sprite.material as ShaderMaterial
	if skin == null or skin.shader != CUT_SHADER:
		skin = ShaderMaterial.new()
		skin.shader = CUT_SHADER
		sprite.material = skin
	skin.set_shader_parameter(&"cut_y", from_y)


# palmas-al-viento D6: how far the leaning crown carries a perched creature's feet from where they
# stand on an upright palm. The palm is the one whose trunk base is the creature's position.
func _crown_lean(entry: CreatureArtEntry) -> Vector2:
	var creature := get_parent() as Node2D
	if creature == null:
		return Vector2.ZERO
	var perch := Vector2(0.0, -entry.perch_lift_px)
	var skew: float = PalmWind.skew_now(PalmWind.cell_of(creature.global_position), _art_tuning)
	return PalmWind.crown_offset(perch, skew) - perch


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
