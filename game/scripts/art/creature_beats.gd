class_name CreatureBeats
extends RefCounted
## los-bichos-vivos: the beats of an animal's body, as whole pixels its drawing is off its place (art-pass
## "The body gives the warning", "A bite reaches the one bitten", "A creature anticipates and recoils",
## "An animal starts, skids and gets up"). They are read from the synced windup, blow count, state and
## sleep, so every peer draws the same: a warning draws back and crouches in thirds, a bite goes to the
## one bitten and back, a blow pushes it away, a fright holds it for a hop before it bolts, a run stops
## in a skid, sleep and waking go down and up a pixel at a time. Pure drawing: the body is never moved.

## How fast the measured speed follows the real one, and how long a body has not moved when it has stopped.
const SPEED_EASE: float = 12.0
const STOPPED_S: float = 0.045
## A bite that waits is this far past its way out: all of it is on the one bitten.
const JUST_OUT_S: float = 0.005
const SLEEP: StringName = &"sleep"

## What it is off its place by now, across the ground; how much lower its body is (its legs bend, or
## its back goes under water; negative stands out of the water); and how high it is off the ground.
var offset: Vector2 = Vector2.ZERO
var low_px: float = 0.0
var hop_px: float = 0.0
## True on the one frame each happens.
var bit: bool = false
var startled: bool = false
var skidded: bool = false

var _tuning: CreatureMotionTuning = CreatureMotionTuning.standard()
var _pace: CreaturePace = null
var _clock_s: float = 0.0
var _seen: bool = false
var _state: StringName = &""
var _state_s: float = 0.0
var _first_state: bool = true
var _windup: float = 0.0
var _hits: int = 0
var _asleep: bool = false
var _toward: Vector2 = Vector2.DOWN
var _bite_s: float = INF
var _reach: Vector2 = Vector2.ZERO
# bicho-que-se-ve-venir: how long this bite has waited on the one bitten for a harm the host still holds.
var _waited_s: float = 0.0
var _recoil_s: float = INF
var _push: Vector2 = Vector2.ZERO
var _startle_s: float = INF
var _left_at: Vector2 = Vector2.ZERO
var _leap_s: float = INF
var _speed_px_s: float = 0.0
var _run_s: float = 0.0
var _still_s: float = 0.0
var _settle_s: float = INF
var _low_s: float = INF


func _init(pace: CreaturePace) -> void:
	_pace = pace


## One frame. `state` is the synced one, `prey` how far the nearest player is from the drawn body
## (Vector2.INF: nobody), `at` where the body is drawn, `travel_px` how far it went.
func step(creature: Creature, entry: CreatureArtEntry, state: StringName, prey: Vector2, at: Vector2, travel_px: float, delta: float) -> void:
	bit = false
	startled = false
	skidded = false
	_clock_s += delta
	# What goes under after its bite waits with the bite.
	if not _bite_waits(creature, entry, prey):
		_state_s += delta
	if state != _state:
		if _seen:
			_change(creature, entry, state, prey, at)
		_first_state = not _seen
		_state = state
		_state_s = 0.0
	if not _seen:
		_seen = true
		_hits = creature.hit_serial
		_asleep = creature.asleep
		_windup = CreatureTell.shown_of(creature, entry)
	# las-manos-en-la-obra D1: a swing's blow pushes it when its stroke lands.
	if creature.hit_serial != _hits and SwingArc.until_blow(creature, creature.global_position) <= 0.0:
		if creature.hit_serial > _hits:
			_recoil_s = -delta
			_push = -_way(creature, prey)
		_hits = creature.hit_serial
	# lo-esquivaste: at 1 it has let go, though its harm may wait for a friend's line.
	var windup: float = CreatureTell.shown_of(creature, entry)
	if windup > 0.0:
		_toward = _aimed(creature, entry, prey)
	elif _windup >= _tuning.release_from and entry.bite_states.is_empty():
		_bite(entry, prey)
	_windup = windup
	if creature.asleep != _asleep:
		_asleep = creature.asleep
		# One with no picture of lying down (a drugged shark, a nest) has nothing to go down to.
		if creature.data.sprite_frames != null and creature.data.sprite_frames.has_animation(SLEEP):
			_low_s = -delta
	_place(creature, entry, prey, at, travel_px, delta)


## How far through a bite it is: 0 to 1 while the jaws shut and hold, 1 to 2 on the way back, -1 when it
## is not biting.
func bite_t() -> float:
	if _bite_s < _tuning.bite_hold_s:
		return _bite_s / _tuning.bite_hold_s
	if _bite_s < _tuning.bite_hold_s + _tuning.bite_back_s:
		return 1.0 + (_bite_s - _tuning.bite_hold_s) / _tuning.bite_back_s
	return -1.0


## The way to the one it is about to bite or biting; zero when it does neither.
func aim() -> Vector2:
	return _toward if _windup > 0.0 or bite_t() >= 0.0 else Vector2.ZERO


## Seconds the synced state has been the one it is; INF for the one it was first seen in.
func state_s() -> float:
	return INF if _first_state else _state_s


## Whether it holds still to start (its picture is the startled one, if its sheet has it).
func starting() -> bool:
	return _startle_s < _tuning.startle_s


## Whether this frame has a use for the nearest player's place (nobody looks for one otherwise).
func wants_prey(creature: Creature, entry: CreatureArtEntry, state: StringName) -> bool:
	return creature.windup > 0.0 or _windup > 0.0 or creature.hit_serial != _hits or state != _state or (entry.lean_px > 0.0 and entry.lean_states.has(String(state)))


## Whether its synced facing points at the one it warns or bites: the brain turns the creature to the one it chose, who
## need not be the nearest. A shark that circles looks along its circle: it has no bite of this kind.
func points(creature: Creature, entry: CreatureArtEntry) -> bool:
	return entry.bite_px > 0.0 and creature.facing != Vector2.ZERO and (creature.windup > 0.0 or _windup > 0.0)


## How far from its place its open jaws reach.
func reach_px(entry: CreatureArtEntry) -> float:
	return entry.mouth_px + entry.bite_px + _tuning.bite_gap_px


## Whether it is on its way down to sleep: still its standing body, lower and lower.
func lying_down() -> bool:
	return _asleep and _low_s < INF


# The way a warning points.
func _aimed(creature: Creature, entry: CreatureArtEntry, prey: Vector2) -> Vector2:
	if points(creature, entry):
		return creature.facing.normalized()
	return _way(creature, prey)


# The way to the one it is after, else where it looks.
func _way(creature: Creature, prey: Vector2) -> Vector2:
	if prey != Vector2.INF and prey.length() > 0.5:
		return prey.normalized()
	return creature.facing.normalized() if creature.facing != Vector2.ZERO else Vector2.DOWN


func _change(creature: Creature, entry: CreatureArtEntry, state: StringName, prey: Vector2, at: Vector2) -> void:
	if entry.startle_states.has(String(state)) and not entry.startle_states.has(String(_state)):
		_startle_s = 0.0
		_left_at = at
		startled = true
	if entry.leap_states.has(String(state)):
		_leap_s = 0.0
	if _bites_on(creature, entry, state):
		if prey != Vector2.INF and prey.length() > 0.5:
			_toward = prey.normalized()
		_bite(entry, prey)


# con-dientes D8: one that runs in to bite (a feral dog, a barracuda) shuts its jaws where the run ends, not
# where it lets go, and not when a blow is what sends it back.
func _bites_on(creature: Creature, entry: CreatureArtEntry, state: StringName) -> bool:
	if not entry.bite_states.has(String(state)) or creature.hit_serial > _hits:
		return false
	return entry.leap_states.is_empty() or entry.leap_states.has(String(_state))


func _bite(entry: CreatureArtEntry, prey: Vector2) -> void:
	if entry.bite_px <= 0.0:
		return
	_reach_for(entry, prey)
	_bite_s = 0.0
	_waited_s = 0.0
	bit = true


func _reach_for(entry: CreatureArtEntry, prey: Vector2) -> void:
	var gap: float = prey.length() if prey != Vector2.INF else 0.0
	var reach: float = clampf(gap - entry.mouth_px - _tuning.bite_gap_px, _tuning.bite_least_px, entry.bite_px)
	_reach = (_toward * reach).round()


# bicho-que-se-ve-venir (art-pass "A bite reaches the one bitten"): whether its jaws stay where they are. The host
# has let go of the strike and holds its harm for the line of a guest (CreatureWorld.line_wait_s): `windup` stays at
# 1 until then, on every screen. Whoever has gone out of its reach is not waited for: it has missed them.
func _bite_waits(creature: Creature, entry: CreatureArtEntry, prey: Vector2) -> bool:
	if _bite_s >= _tuning.bite_hold_s or creature.windup < 1.0 or _waited_s >= _tuning.bite_waits_s or prey == Vector2.INF:
		return false
	return prey.length() <= reach_px(entry)


func _place(creature: Creature, entry: CreatureArtEntry, prey: Vector2, at: Vector2, travel_px: float, delta: float) -> void:
	offset = Vector2.ZERO
	low_px = 0.0
	hop_px = 0.0
	if _windup > 0.0 and entry.tell == CreatureArtEntry.Tell.BODY:
		_warn(entry)
	if _bite_s < INF:
		if _bite_waits(creature, entry, prey):
			_waited_s += delta
			if prey.length() > 0.5:
				_toward = prey.normalized()
				_reach_for(entry, prey)
			_bite_s = minf(_bite_s, _tuning.bite_out_s + JUST_OUT_S - delta)
		_lunge(delta)
	if _recoil_s < INF:
		_recoil_s += delta
		var steps: PackedFloat32Array = _tuning.heavy_recoil_px if entry.heavy else _tuning.recoil_px
		var step: int = floori(_recoil_s / _tuning.recoil_step_s)
		if step < steps.size():
			offset += (_push * steps[step]).round()
		else:
			_recoil_s = INF
	if _startle_s < INF:
		_start(at, delta)
	if _leap_s < INF:
		_leap_s += delta
		if _leap_s < _tuning.leap_s:
			hop_px = maxf(hop_px, roundf(sin(PI * _leap_s / _tuning.leap_s) * _tuning.leap_px))
		else:
			_leap_s = INF
	_run(entry, travel_px, delta)
	if _low_s < INF:
		# Lying down its standing body goes down to the ground; getting up it comes up from there.
		_low_s += delta
		var step: float = floorf(_low_s / _tuning.rise_step_s)
		if step >= float(_tuning.rise_px):
			_low_s = INF
		else:
			low_px = maxf(low_px, step + 1.0 if _asleep else float(_tuning.rise_px) - step)
	if entry.lean_px > 0.0 and entry.lean_states.has(String(_state)) and prey != Vector2.INF:
		offset += (prey.normalized() * minf(entry.lean_px, prey.length())).round()
	if entry.dip_px > 0.0 and _windup <= 0.0 and entry.dip_states.has(String(_state)):
		low_px += _dip(entry)


# The windup's thirds: weight back, then low, then still but for a tremble. A water creature stands out
# of the water instead (`tell_low_px` below 0) and dips just before it goes, as its fin always did.
func _warn(entry: CreatureArtEntry) -> void:
	var third: int = mini(floori(_windup * 3.0), 2)
	offset -= (_toward * (entry.tell_back_px if third > 0 else ceilf(entry.tell_back_px / 2.0))).round()
	if entry.tell_low_px >= 0.0:
		low_px = entry.tell_low_px if third > 0 else floorf(entry.tell_low_px / 2.0)
	else:
		low_px = roundf(entry.tell_low_px * CreatureTell.rise_share(_windup))
	hop_px = roundf(sin(PI * _windup) * entry.arc_px)
	if entry.arc_px <= 0.0 and _windup >= _tuning.tremble_from and fposmod(_clock_s, _tuning.tremble_s * 2.0) < _tuning.tremble_s:
		offset += Vector2(1.0 if absf(_toward.x) <= absf(_toward.y) else 0.0, 0.0) if entry.tell_back_px <= 0.0 else -(_toward).round()


func _lunge(delta: float) -> void:
	_bite_s += delta
	var share: float = 0.0
	if _bite_s < _tuning.bite_out_s:
		share = 0.6
	elif _bite_s < _tuning.bite_hold_s:
		share = 1.0
	else:
		share = 1.0 - ceilf(3.0 * (_bite_s - _tuning.bite_hold_s) / _tuning.bite_back_s) / 3.0
	if share <= 0.0:
		_bite_s = INF
		return
	offset += (_reach * share).round()


# Held where it was when it took fright, with a hop, then gone after its own body.
func _start(at: Vector2, delta: float) -> void:
	_startle_s += delta
	var hold: float = _tuning.startle_s
	var t: float = clampf((_startle_s - hold) / _tuning.startle_back_s, 0.0, 1.0)
	if t >= 1.0:
		_startle_s = INF
		return
	var behind: Vector2 = _left_at - at
	if behind.length() <= _tuning.glide_snap_px:
		offset += (behind * (1.0 - t)).round()
	var hop_t: float = clampf(_startle_s / (hold * 1.5), 0.0, 1.0)
	hop_px = maxf(hop_px, roundf(sin(PI * hop_t) * _tuning.startle_hop_px))


# A run that stops: a pixel lower for a beat, and the dust of the skid.
func _run(entry: CreatureArtEntry, travel_px: float, delta: float) -> void:
	if _settle_s < INF:
		_settle_s += delta
		if _settle_s < _tuning.settle_s:
			low_px = maxf(low_px, 1.0)
		else:
			_settle_s = INF
	if delta <= 0.0 or entry.stride_px <= 0.0 or entry.water_line:
		return
	# Smoothed: a screen faster than the simulation sees it stand still on every other frame.
	_speed_px_s = lerpf(_speed_px_s, travel_px / delta, minf(1.0, delta * SPEED_EASE))
	_still_s = 0.0 if travel_px > 0.0 else _still_s + delta
	if _still_s >= STOPPED_S:
		if _run_s >= _tuning.run_s:
			skidded = true
			_settle_s = 0.0
		_run_s = 0.0
	elif _speed_px_s >= _tuning.run_px_s:
		_run_s += delta


# A hidden head goes under for a moment, at uneven times.
func _dip(entry: CreatureArtEntry) -> float:
	var round_s: float = lerpf(_tuning.dip_every_s.x, _tuning.dip_every_s.y, _pace.phase)
	return entry.dip_px if fposmod(_clock_s + _pace.phase * round_s, round_s) < _tuning.dip_s else 0.0
