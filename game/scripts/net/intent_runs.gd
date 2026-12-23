class_name IntentRuns
extends RefCounted
## donde-ibas (coop-networking "Intent delivery"): how a client's movement intents travel. A player walks
## the same way for many frames, so equal intents in a row are told once with how many there are: two
## seconds of walking straight take the room of one intent, and every message can carry everything the
## host has not acknowledged.
##
## A message is HEAD_BYTES of head (the first intent's number, u32, their time step, f64, and the newest
## physics step of the host's the sender has seen, u32: lo-esquivaste) and
## RUN_BYTES a run (how many, u8; flags and press count, u8; direction, two f32). What the host reads
## comes from another player's game, so a message that is not exactly that is nothing.

const HEAD_BYTES: int = 16
const RUN_BYTES: int = 10
const MAX_RUN: int = 255
## The most intents one message may hold: all a client keeps.
const MAX_INTENTS: int = PredictionBuffer.MAX_PENDING
const RUN: int = 1
const CROUCH: int = 2
const INTERACT: int = 4
## The press count of the interact button sits above the three flags.
const PRESSES_SHIFT: int = 3


## The newest of `intents` (numbered in a row, oldest first) that fit in `max_runs` runs of one time step.
static func newest(intents: Array[PendingIntent], max_runs: int) -> Array[PendingIntent]:
	var from: int = intents.size()
	var runs: int = 0
	while from > 0 and intents.size() - from < MAX_INTENTS:
		var one: PendingIntent = intents[from - 1]
		if from == intents.size() or not _alike(one, intents[from]):
			runs += 1
			if runs > max_runs or one.delta != intents[intents.size() - 1].delta:
				break
		from -= 1
	return intents.slice(from)


## How many runs `intents` make.
static func count(intents: Array[PendingIntent]) -> int:
	var runs: int = 0
	for i: int in intents.size():
		if i == 0 or not _alike(intents[i - 1], intents[i]):
			runs += 1
	return runs


## The message for `intents`: one time step, numbered in a row, oldest first; from a client that has seen
## the host's physics step `seen_step`.
static func pack(intents: Array[PendingIntent], seen_step: int = 0) -> PackedByteArray:
	var bytes := PackedByteArray()
	if intents.is_empty():
		return bytes
	bytes.resize(HEAD_BYTES)
	bytes.encode_u32(0, intents[0].seq)
	bytes.encode_double(4, intents[0].delta)
	bytes.encode_u32(12, maxi(seen_step, 0))
	var at: int = 0
	for i: int in intents.size():
		if i > 0 and _alike(intents[i - 1], intents[i]) and bytes[at] < MAX_RUN:
			bytes[at] += 1
			continue
		at = bytes.size()
		bytes.resize(at + RUN_BYTES)
		bytes[at] = 1
		bytes[at + 1] = _flags(intents[i])
		bytes.encode_float(at + 2, intents[i].intent.direction.x)
		bytes.encode_float(at + 6, intents[i].intent.direction.y)
	return bytes


## The intents of a message that are newer than `after`, oldest first; empty for one that is not a message of
## ours. Nothing is made for the ones the host has already, which are most of them: every message says again
## what is not acknowledged. Whether each is a move the rules allow is the session's to say.
static func unpack(bytes: PackedByteArray, after: int = 0) -> Array[PendingIntent]:
	var none: Array[PendingIntent] = []
	if bytes.size() < HEAD_BYTES + RUN_BYTES or (bytes.size() - HEAD_BYTES) % RUN_BYTES != 0:
		return none
	var seq: int = bytes.decode_u32(0)
	var delta: float = bytes.decode_double(4)
	if seq < 1:
		return none
	var told: int = 0
	for at: int in range(HEAD_BYTES, bytes.size(), RUN_BYTES):
		told += bytes[at]
		if bytes[at] < 1 or told > MAX_INTENTS:
			return none
	if seq + told - 1 <= after:
		return none
	var intents: Array[PendingIntent] = []
	for at: int in range(HEAD_BYTES, bytes.size(), RUN_BYTES):
		var flags: int = bytes[at + 1]
		var direction := Vector2(bytes.decode_float(at + 2), bytes.decode_float(at + 6))
		for i: int in bytes[at]:
			if seq > after:
				var intent := MoveIntent.create(direction, (flags & RUN) != 0, (flags & CROUCH) != 0, (flags & INTERACT) != 0)
				intents.append(PendingIntent.create(seq, intent, delta, flags >> PRESSES_SHIFT))
			seq += 1
	return intents


## lo-esquivaste: the host's step the sender of a message had seen; 0 for none and for what is no message.
static func seen_step(bytes: PackedByteArray) -> int:
	return bytes.decode_u32(12) if bytes.size() >= HEAD_BYTES else 0


static func _flags(pending: PendingIntent) -> int:
	return (RUN if pending.intent.run else 0) | (CROUCH if pending.intent.crouch else 0) \
		| (INTERACT if pending.intent.interact_held else 0) | pending.presses << PRESSES_SHIFT


static func _alike(a: PendingIntent, b: PendingIntent) -> bool:
	return a.intent.direction == b.intent.direction and a.delta == b.delta and _flags(a) == _flags(b)
