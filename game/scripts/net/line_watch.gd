class_name LineWatch
extends RefCounted
## amigo-sin-senal (coop-networking "A silent teammate is said"): the host's count of how long each
## client has said nothing. A client in a run sends something every BEAT_S whatever its player is doing,
## so PlayerNet.SILENCE_S without a word is a line that has stopped, not a player who stands still.
## Counted in physics steps, so the host's own freeze is not taken for the others' silence. Solo has no
## client to count.

## Seconds between two signs of life from a client: seven in a row may be lost before it counts as silent.
const BEAT_S: float = 0.25

# Seconds since the last word of each client heard at least once. One still building its world has not
# spoken yet and is not silent.
var _silent_s: Dictionary[int, float] = {}


## Something arrived from `peer_id`.
func hear(peer_id: int) -> void:
	_silent_s[peer_id] = 0.0


func step(delta: float) -> void:
	for peer_id: int in _silent_s:
		_silent_s[peer_id] += delta


func is_silent(peer_id: int) -> bool:
	return _silent_s.get(peer_id, 0.0) >= PlayerNet.SILENCE_S


## `peer_id` dropped or left: its silence is over, one way or the other.
func forget(peer_id: int) -> void:
	_silent_s.erase(peer_id)
