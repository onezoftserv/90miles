class_name PredictionBuffer
extends RefCounted
## The client's numbered intents (coop-networking "Host authority"): each intent the client
## predicts is kept until the host acknowledges it, so a correction from the host can be
## followed by a replay of the intents the host has not processed yet.

## 2.5 s at 60 Hz: the 2 s a player walks on without a word from the host (PlayerNet.SILENCE_S) and what
## was on its way. A player whose steps fill it stands still (PlayerNet), so none is dropped.
const MAX_PENDING: int = 150

## The seq of the newest pushed intent (0 before the first).
var last_seq: int = 0
## The newest seq the host has acknowledged.
var acked_seq: int = 0
var _pending: Array[PendingIntent] = []


## Stores a copy of `intent` with its time step and press count and returns its seq (1, 2, 3...).
func push(intent: MoveIntent, delta: float, presses: int = 0) -> int:
	last_seq += 1
	_pending.append(PendingIntent.create(last_seq, intent.copy(), delta, presses))
	while _pending.size() > MAX_PENDING:
		_pending.pop_front()
	return last_seq


## Drops every intent up to and including `seq`. Older acknowledgements change nothing.
func acknowledge(seq: int) -> void:
	if seq <= acked_seq:
		return
	acked_seq = seq
	while not _pending.is_empty() and _pending[0].seq <= seq:
		_pending.pop_front()


## The unacknowledged intents, oldest first.
func pending() -> Array[PendingIntent]:
	return _pending.duplicate()


func size() -> int:
	return _pending.size()


## donde-ibas: whether one more step could not be kept, nor told.
func is_full() -> bool:
	return _pending.size() >= MAX_PENDING


## donde-ibas: leaves `count` numbers out: the next intent is numbered that much later.
func skip(count: int) -> void:
	last_seq += count


func clear() -> void:
	_pending.clear()
