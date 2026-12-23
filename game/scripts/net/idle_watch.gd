class_name IdleWatch
extends RefCounted
## uno-se-apura (ui-shell "Teammate state word"): the host's count of how long each player has done nothing at
## all: no step, no button held, nothing taken in hand, not a word. After IDLE_S they have most likely left the
## keyboard, and the others read so. It changes nothing of the run. Solo has nobody to tell.

const IDLE_S: float = 90.0

var _still_s: Dictionary[int, float] = {}
# What each one last had: the hand's slot, crouched, running.
var _had: Dictionary[int, Array] = {}


## `peer_id` did something that is not in their body (a phrase, a pointed spot).
func stir(peer_id: int) -> void:
	_still_s[peer_id] = 0.0


## `delta` more seconds of `body`, `peer_id`'s player. Asleep, on the ground or held by the guard there is nothing
## to do, so it does not count.
func step(peer_id: int, body: PlayerBody, delta: float) -> void:
	var has: Array = [body.held_slot, body.intent.crouch, body.intent.run]
	var busy: bool = body.intent.direction != Vector2.ZERO or body.intent.interact_held or has != _had.get(peer_id, [])
	var out: bool = body.downed or body.captive or body.taken or body.left_island or body.meters.dead or body.rest_state != RestKeeper.State.AWAKE
	_had[peer_id] = has
	_still_s[peer_id] = 0.0 if busy or out else _still_s.get(peer_id, 0.0) + delta


func is_idle(peer_id: int) -> bool:
	return _still_s.get(peer_id, 0.0) >= IDLE_S


func forget(peer_id: int) -> void:
	_still_s.erase(peer_id)
	_had.erase(peer_id)
