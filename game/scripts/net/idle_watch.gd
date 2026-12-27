class_name IdleWatch
extends RefCounted
## uno-se-apura (ui-shell "Teammate state word"): the host's count of how long each player has done nothing at
## all: no step, no button held, nothing taken in hand, not a word, no key or mouse in any window (SeguirSin.here).
## After IDLE_S they have most likely left the keyboard, and the others read so. With everybody else across, it lets
## them call that player (seguir-sin). Solo has nobody to tell.

const IDLE_S: float = 90.0

var _still_s: Dictionary[int, float] = {}
# What each one last had: the hand's slot, crouched, running.
var _had: Dictionary[int, Array] = {}


## `peer_id` did something that is not in their body (a phrase, a pointed spot).
func stir(peer_id: int) -> void:
	_still_s[peer_id] = 0.0


## cada-uno-en-su-puesto: whether `body` waits out the hurricane of `session`'s island where it does no harm, under a
## roof or in a dry pit: the goal itself says to stay there until it passes.
static func waits_out_the_storm(session: CoopSession, body: PlayerBody) -> bool:
	var storm := HurricaneKeeper.of(session)
	return storm != null and storm.is_blowing() and body.terrain != null and body.terrain.is_sheltered(body.cell())


## `delta` more seconds of `body`, `peer_id`'s player. Asleep, on the ground or held by the guard there is nothing
## to do, so it does not count; nor does `still_on_purpose`: at sea, where the lookout's job is to stand still,
## hidden while the guard or a raid is about, or under a roof while the hurricane blows.
func step(peer_id: int, body: PlayerBody, delta: float, still_on_purpose: bool = false) -> void:
	var has: Array = [body.held_slot, body.intent.crouch, body.intent.run]
	var busy: bool = body.intent.direction != Vector2.ZERO or body.intent.interact_held or has != _had.get(peer_id, [])
	var out: bool = body.downed or body.captive or body.taken or body.left_island or body.meters.dead or body.rest_state != RestKeeper.State.AWAKE
	_had[peer_id] = has
	_still_s[peer_id] = 0.0 if busy or out or still_on_purpose else _still_s.get(peer_id, 0.0) + delta


func is_idle(peer_id: int) -> bool:
	return _still_s.get(peer_id, 0.0) >= IDLE_S


func forget(peer_id: int) -> void:
	_still_s.erase(peer_id)
	_had.erase(peer_id)
