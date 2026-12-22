class_name MixDuck
extends RefCounted
## body-tells "Death moment": the mix drops for a beat when a player goes down or dies. It lowers
## the buses AudioManager plays on (AudioBuses: Efectos, Ambiente and Música) under the player's own
## levels and leaves Master, the player's volume setting, alone. `start()` begins a duck; `step(delta)` fades in, holds, fades
## out and writes the buses; `clear()` puts them back at once. Feedback only.

var tuning: BodyTellTuning = null
## 0 (the mix as it is) to 1 (fully ducked) now.
var level: float = 0.0
var _hold_left_s: float = 0.0


func _init(tell_tuning: BodyTellTuning = null) -> void:
	tuning = tell_tuning if tell_tuning != null else BodyTellTuning.standard()


## A death moment begins: the mix ducks and holds for the tuning's hold.
func start() -> void:
	if tuning != null:
		_hold_left_s = tuning.fall_s + tuning.hold_s


func active() -> bool:
	return _hold_left_s > 0.0 or level > 0.0


## One frame of the duck.
func step(delta: float) -> void:
	if tuning == null or not active():
		return
	if _hold_left_s > 0.0:
		_hold_left_s = maxf(_hold_left_s - delta, 0.0)
		level = move_toward(level, 1.0, delta / maxf(tuning.duck_in_s, 0.001))
	else:
		level = move_toward(level, 0.0, delta / maxf(tuning.duck_out_s, 0.001))
	apply(db())


## The buses' level now, in dB (0 is the mix as it is).
func db() -> float:
	return tuning.duck_db * level if tuning != null else 0.0


## Ends the duck now and puts the buses back.
func clear() -> void:
	_hold_left_s = 0.0
	level = 0.0
	apply(0.0)


## Lowers the three buses by `volume_db`.
static func apply(volume_db: float) -> void:
	AudioBuses.duck_all(volume_db)


## The Efectos bus's level now, in dB, for checks.
static func bus_db() -> float:
	var index: int = AudioServer.get_bus_index(AudioBuses.SFX)
	return AudioServer.get_bus_volume_db(index) if index >= 0 else 0.0
