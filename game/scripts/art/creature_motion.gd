class_name CreatureMotion
extends RefCounted
## los-bichos-vivos (art-pass "Animals move like animals"): how one CreatureLook's animal moves on this
## peer. It puts together where a client draws it (DrawnGlide), which picture it shows (CreaturePace), its
## beats (CreatureBeats) and its flight (BirdFlight); the look draws what this says. It reads the
## synced creature and never writes it.

## Longer than the 0.1 s between two synced places: past it a bird holds its place.
const HOLDS_S: float = 0.15

## Where the drawing stands from the creature's place, how much lower its body is, how high its feet are
## over the ground line, and how far the drawn body went this frame.
var offset: Vector2 = Vector2.ZERO
var low_px: float = 0.0
var height_px: float = 0.0
var travel_px: float = 0.0
## The way it looks when that is not its own facing: at the one it bites, round its circle in the air. Zero: its own.
var heading: Vector2 = Vector2.ZERO
## True on the one frame its body has gone back under into hiding.
var went_under: bool = false
var pace: CreaturePace = null
var beats: CreatureBeats = null
var flight: BirdFlight = null

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _glide: DrawnGlide = null
var _raw: Vector2 = Vector2.ZERO
var _seen: bool = false
var _moved_s: float = 0.0
var _state: StringName = &""
var _windup: float = 0.0
var _spent: bool = false
var _rode: bool = false
# Whether the dive under way met water, and not sand or a deck.
var _wet_dive: bool = false
## Whether this bite's picture is the first of the animation after its warning.
var _opens: bool = false


## One frame of `creature`, whose synced state is `state`. `riding` while it sits on a player's head,
## whose drawn body it follows instead.
func read(creature: Creature, entry: CreatureArtEntry, state: StringName, riding: bool, delta: float) -> void:
	if pace == null:
		pace = CreaturePace.new(creature.name)
		beats = CreatureBeats.new(pace)
		if DrawnGlide.wanted(creature):
			_glide = DrawnGlide.new()
	var raw: Vector2 = creature.position
	_moved_s = 0.0 if raw != _raw or not _seen else _moved_s + delta
	var glided := Vector2.ZERO
	if _glide != null:
		glided = _glide.follow(raw, delta, riding or _strikes(creature, entry, state, raw))
		travel_px = _glide.travel_px
	else:
		travel_px = raw.distance_to(_raw) if _seen else 0.0
	_raw = raw
	_seen = true
	_windup = clampf(creature.windup, 0.0, 1.0)
	var prey: Vector2 = _prey(creature, glided) if beats.wants_prey(creature, entry, state) else Vector2.INF
	beats.step(creature, entry, state, prey, raw + glided, travel_px, delta)
	_state = state
	offset = glided + beats.offset
	low_px = beats.low_px
	height_px = beats.hop_px
	# It faces the one it warns and bites, whichever way it came.
	heading = beats.aim() if beats.striking() or beats.bite_t() >= 0.0 or (entry.bite_px > 0.0 and entry.tell == CreatureArtEntry.Tell.BODY) else Vector2.ZERO
	_fly(entry, state, riding, delta)
	_sink(creature, entry, state)
	if flight != null and flight.splashed:
		_wet_dive = BeastFx.over_water(creature)
	if flight != null and flight.splashed and _wet_dive:
		BeastFx.stamp(creature, creature.position + offset + Vector2(0.0, entry.foot_px), BeastFx.Kind.SPLASH)
	if beats.skidded:
		BeastFx.stamp(creature, creature.position + offset + Vector2(0.0, entry.foot_px), BeastFx.Kind.SKID)


# A client sees a strike's own leap in one jump, as the host does: whatever draws the strike starts there.
func _strikes(creature: Creature, entry: CreatureArtEntry, state: StringName, raw: Vector2) -> bool:
	var let_go: bool = _windup >= _tuning.release_from and creature.windup <= 0.0
	return (let_go or (state != _state and entry.one_shots.has(state))) and _glide.at.distance_to(raw) > _tuning.strike_jump_px


## The animation asked for: a windup's and a bite's own pictures where the sheet has them, a bird's wings
## on its way up and down, its standing body as it lies down to sleep, what follows a one-shot that has
## ended; else `key`.
func key_of(frames: SpriteFrames, entry: CreatureArtEntry, key: StringName) -> StringName:
	if beats.bite_t() >= 0.0 and frames.has_animation(CreaturePace.BITE):
		return CreaturePace.BITE
	if _windup > 0.0 and entry.tell == CreatureArtEntry.Tell.BODY and frames.has_animation(CreaturePace.WINDUP):
		return CreaturePace.WINDUP
	if flight != null and flight.dive_part() < 0:
		if flight.crouching():
			return &"idle"
		if flight.beating():
			return &"move"
	if flight != null and flight.dive_part() == BirdFlight.Dive.OUT and frames.has_animation(entry.dive_state) and frames.get_frame_count(entry.dive_state) < 4:
		# A sheet with no picture of coming out of the water flies out of it.
		return &"move"
	if beats.lying_down():
		return &"idle"
	if entry.after.has(key) and _spent:
		return entry.after[key]
	return key


## What it bites with when its sheet has no picture of its own for that: the last one of its warning
## (`shown`, the jaws open), held till it lets go, or the first of what follows when that one is new (the
## crocodile's jaws at their widest). Empty: CreatureAnim's own choice.
func forced(frames: SpriteFrames, key: StringName, shown: StringName) -> StringName:
	if key == CreaturePace.BITE or not _biting() or not frames.has_animation(shown) or frames.get_animation_loop(shown):
		_opens = _opens and _biting()
		return &""
	if beats.bit:
		_opens = _opens_wider(frames, key, shown)
	return &"" if _opens else shown


## Sets the picture of `animation` on `sprite`.
func show(sprite: AnimatedSprite2D, entry: CreatureArtEntry, animation: StringName, delta: float, started: bool) -> void:
	var slower: float = _tuning.spent_rate if _spent else 1.0
	pace.show(sprite, entry, animation, _windup, travel_px, delta, started, slower)
	sprite.self_modulate = Color(1.0, 1.0, 1.0, _tuning.spent_alpha) if _spent else Color.WHITE
	if _opens and _biting():
		_hold(sprite, 0)
	if animation == CreaturePace.BITE:
		var count: int = sprite.sprite_frames.get_frame_count(animation)
		_hold(sprite, mini(floori(beats.bite_t() * float(count) / 2.0), count - 1))
	if flight != null:
		_wings(sprite, entry, animation, delta)


## The unit vector from the drawn body to the nearest player (its facing when there is none).
func toward(creature: Creature) -> Vector2:
	var way: Vector2 = _prey(creature, offset)
	if way != Vector2.INF and way.length() > 0.5:
		return way.normalized()
	return creature.facing.normalized() if creature.facing != Vector2.ZERO else Vector2.DOWN


## Whether it is off the ground (its shadow is a flying one's).
func high() -> bool:
	return flight != null and height_px >= _tuning.high_px


# While its jaws are on the one it bites.
func _biting() -> bool:
	return beats.bite_t() >= 0.0 and beats.bite_t() < 1.0


# Whether `key` starts with a picture its warning `shown` has not shown.
func _opens_wider(frames: SpriteFrames, key: StringName, shown: StringName) -> bool:
	if key == shown or not frames.has_animation(key):
		return false
	var first: Texture2D = frames.get_frame_texture(key, 0)
	for index: int in frames.get_frame_count(shown):
		if frames.get_frame_texture(shown, index) == first:
			return false
	return true


func _wings(sprite: AnimatedSprite2D, entry: CreatureArtEntry, animation: StringName, delta: float) -> void:
	var count: int = sprite.sprite_frames.get_frame_count(animation)
	var part: int = flight.dive_part()
	if part >= 0 and animation == entry.dive_state:
		# con-dientes: its head goes under only in water: ashore it comes down on the ground and up again.
		if part == BirdFlight.Dive.SPLASH and not _wet_dive and count == 4:
			part = BirdFlight.Dive.PLUNGE
		_hold(sprite, mini(floori(float(part) * float(count) / 4.0), count - 1))
		return
	var flaps: bool = flight.flying() and entry.airborne_states.has(String(_state)) and entry.glide_frame >= 0 and entry.glide_frame < count and count >= 4
	if flaps and _windup <= 0.0 and flight.gliding(delta):
		_hold(sprite, entry.glide_frame)
	elif flight.beating() or (_windup > 0.0 and flight.flying()):
		sprite.speed_scale = _tuning.max_step_fps / maxf(sprite.sprite_frames.get_animation_speed(animation), 0.01)


func _hold(sprite: AnimatedSprite2D, frame: int) -> void:
	sprite.speed_scale = 0.0
	if sprite.frame != frame:
		sprite.frame = frame


func _fly(entry: CreatureArtEntry, state: StringName, riding: bool, delta: float) -> void:
	if entry.airborne_states.is_empty() and entry.perch_state.is_empty():
		return
	if flight == null:
		flight = BirdFlight.new(pace)
	if riding:
		_rode = true
		return
	if _rode:
		_rode = false
		flight.from_height(entry.air_lift_px)
	var airborne: bool = entry.airborne_states.has(String(state))
	var perched: bool = not entry.perch_state.is_empty() and state == entry.perch_state
	var target: float = entry.perch_lift_px + entry.foot_px if perched else entry.air_lift_px if airborne else 0.0
	flight.step(delta, target, not entry.dive_state.is_empty() and state == entry.dive_state, _moved_s < HOLDS_S or not airborne, _windup, not airborne)
	height_px += flight.height_px
	low_px = maxf(low_px, flight.low_px)
	offset += flight.drift
	heading = flight.heading if flight.heading != Vector2.ZERO else heading


# A body going back into hiding slides down behind its water line (or the ground) and is then shown as the
# hiding place it is, slower and paler while its long rest runs.
func _sink(creature: Creature, entry: CreatureArtEntry, state: StringName) -> void:
	var was: bool = _spent
	_spent = false
	went_under = false
	if not entry.after.has(state) or creature.data.sprite_frames == null:
		return
	var frames: SpriteFrames = creature.data.sprite_frames
	var length_s: float = CreatureAnim.length_s(frames, state) if frames.has_animation(state) else 0.0
	var slide_from: float = length_s * 0.4
	var down: float = floorf((beats.state_s() - slide_from) / _tuning.sink_step_s) if beats.state_s() < INF else INF
	_spent = beats.state_s() >= length_s and down >= entry.sink_px
	went_under = _spent and not was and beats.state_s() < INF
	if not _spent:
		low_px += clampf(down, 0.0, entry.sink_px)


# The way from the drawn body to the nearest player in play, or Vector2.INF.
func _prey(creature: Creature, glided: Vector2) -> Vector2:
	if not creature.is_inside_tree():
		return Vector2.INF
	var from: Vector2 = creature.global_position + glided
	var best := Vector2.INF
	for node: Node in creature.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != creature.multiplayer or not CoopSession.is_alive(body) or body.left_island or body.captive or body.taken:
			continue
		var way: Vector2 = body.global_position - from
		if best == Vector2.INF or way.length_squared() < best.length_squared():
			best = way
	return best
