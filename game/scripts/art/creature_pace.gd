class_name CreaturePace
extends RefCounted
## los-bichos-vivos: which picture of its animation a creature shows. Three clocks (art-pass "Feet push the
## ground", "Each animal in its own time", "The body gives the warning"):
## - a gait goes by the ground covered: the next picture every `stride_px`, never faster than
##   `max_step_fps`;
## - a windup's pictures go by the synced windup, never by a clock;
## - any other loop goes by the creature's own clock: where it starts and how fast it runs come from its
##   name, so a pack is never in step and every peer sees the same; a rest holds its first picture for
##   uneven times and only then looks round.
## Pure drawing. The sheet's frames, order and speeds are the data they were.

const MOVE: String = "move"
const IDLE: String = "idle"
## The names a windup's and a bite's pictures have, in a sheet that draws them.
const WINDUP: StringName = &"windup"
const BITE: StringName = &"bite"
const GOLDEN: float = 0.618034
const SILVER: float = 0.414214

## Its own start (0 to 1) and rate (near 1).
var phase: float = 0.0
var rate: float = 1.0
## Seconds the animation shown has been on.
var shown_s: float = 0.0

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _seed: int = 0
var _strides: float = 0.0
var _strode: bool = false
var _held: int = -1
var _holds: int = 0
# The animation last shown, whether it is a gait and whether it is a rest: names are not cut up on every frame.
var _of: StringName = &""
var _of_entry: CreatureArtEntry = null
var _gait: bool = false
var _rests: bool = false


func _init(name: StringName = &"") -> void:
	_seed = hash(String(name)) & 0xffff
	phase = part(0)
	rate = 1.0 + _tuning.rate_spread * (2.0 * fposmod(float(_seed) * SILVER, 1.0) - 1.0)


## The `index`th of this creature's own numbers, 0 to 1. Names that follow each other are far apart in it.
func part(index: int) -> float:
	return fposmod(float(_seed) * GOLDEN + float(index) * SILVER, 1.0)


## `move` of `move_side`: an animation's name without its facing.
static func base_name(animation: StringName) -> String:
	var name: String = String(animation)
	for suffix: StringName in [CreatureAnim.SIDE, CreatureAnim.UP, CreatureAnim.DOWN]:
		if name.ends_with("_" + String(suffix)):
			return name.trim_suffix("_" + String(suffix))
	return name


static func is_gait(entry: CreatureArtEntry, animation: StringName) -> bool:
	return entry.stride_px > 0.0 and entry.gait.has(base_name(animation))


## Shows the picture of `animation` for this frame. `windup` is the synced one, `travel_px` how far the
## drawn body went, `slower` a rate on top of its own (a spent ambusher's), `started` whether the
## animation has just begun.
func show(sprite: AnimatedSprite2D, entry: CreatureArtEntry, animation: StringName, windup: float, travel_px: float, delta: float, started: bool, slower: float = 1.0) -> void:
	var frames: SpriteFrames = sprite.sprite_frames
	var count: int = frames.get_frame_count(animation)
	var loops: bool = frames.get_animation_loop(animation)
	shown_s = 0.0 if started else shown_s + delta
	if animation != _of or entry != _of_entry:
		_of = animation
		_of_entry = entry
		_gait = is_gait(entry, animation)
		_rests = entry.idle_rest_s.y > 0.0 and base_name(animation) == IDLE
	if count <= 1:
		sprite.speed_scale = 1.0
		_strode = false
		return
	if windup > 0.0 and (not loops or animation == WINDUP):
		_strode = false
		_hold(sprite, mini(floori(windup * float(count)), count - 1))
		return
	if _gait:
		if not _strode:
			_strides = phase * float(count)
		_strode = true
		_strides = fposmod(_strides + minf(travel_px / entry.stride_px, _tuning.max_step_fps * delta), float(count))
		_hold(sprite, mini(floori(_strides), count - 1))
		return
	_strode = false
	if not loops:
		sprite.speed_scale = 1.0
		return
	if started:
		var start: float = phase * float(count)
		sprite.set_frame_and_progress(mini(floori(start), count - 1), fposmod(start, 1.0))
		_held = -1
	if _rests:
		_rest(sprite, entry, animation)
	else:
		sprite.speed_scale = rate * slower


# The picture `frame`, held by hand: the sprite stays playing, at no speed.
func _hold(sprite: AnimatedSprite2D, frame: int) -> void:
	sprite.speed_scale = 0.0
	if sprite.frame != frame:
		sprite.frame = frame


# An uneven rest: the first picture is held a new time each round, any other at least `least_hold_s`.
func _rest(sprite: AnimatedSprite2D, entry: CreatureArtEntry, animation: StringName) -> void:
	if sprite.frame == _held:
		return
	_held = sprite.frame
	_holds += 1
	var frames: SpriteFrames = sprite.sprite_frames
	var natural_s: float = frames.get_frame_duration(animation, _held) / maxf(frames.get_animation_speed(animation), 0.01)
	var resting: bool = frames.get_frame_texture(animation, _held) == frames.get_frame_texture(animation, 0)
	var hold_s: float = lerpf(entry.idle_rest_s.x, entry.idle_rest_s.y, part(_holds)) if resting else maxf(natural_s, _tuning.least_hold_s)
	sprite.speed_scale = rate * natural_s / maxf(hold_s, 0.01)
