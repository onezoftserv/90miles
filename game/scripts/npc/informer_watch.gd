class_name InformerWatch
extends RefCounted
## el-chivato (npcs-dialogue "The informer"): one informer's day. Pure state the host steps:
## - IDLE: he has not noticed the party today.
## - SEEN: he has, and the grace runs; he warns as it runs out.
## - INFORMED: the grace ran out unpaid; he has told the patrol and keeps signalling.
## - PAID: the party paid today's tribute; he says nothing more until the next day.
## A new day starts him at IDLE again: the tribute is daily. States are append-only (synced).

enum State {
	IDLE,
	SEEN,
	INFORMED,
	PAID,
}

## What a step reports, in order.
const EVENT_NOTICED: StringName = &"noticed"
const EVENT_TELL: StringName = &"tell"
const EVENT_INFORMED: StringName = &"informed"
const EVENT_SIGNAL: StringName = &"signal"
const EVENT_NEW_DAY: StringName = &"new_day"

var state: State = State.IDLE
## Seconds of grace left in SEEN.
var due_s: float = 0.0
## The day the state belongs to.
var day: int = 0
## How many warnings he has called this grace.
var tells: int = 0
## Seconds until his next signal in INFORMED.
var signal_s: float = 0.0


## One step of `delta` seconds on day `today`; `noticed`: a visible player is within his reach
## now. Returns what happened, as the constants above.
func step(delta: float, today: int, noticed: bool, data: InformerData) -> Array[StringName]:
	var events: Array[StringName] = []
	if today != day:
		if day != 0 and state != State.IDLE:
			events.append(EVENT_NEW_DAY)
		day = today
		state = State.IDLE
	match state:
		State.IDLE:
			if noticed:
				notice(data)
				events.append(EVENT_NOTICED)
		State.SEEN:
			due_s -= delta
			while tells < data.tell_at.size() and due_s <= data.grace_s * data.tell_at[tells] and due_s > 0.0:
				tells += 1
				events.append(EVENT_TELL)
			if due_s <= 0.0:
				state = State.INFORMED
				signal_s = 0.0
				events.append(EVENT_INFORMED)
		State.INFORMED:
			signal_s -= delta
			if signal_s <= 0.0:
				signal_s = maxf(data.signal_every_s, 0.1)
				events.append(EVENT_SIGNAL)
	return events


## He notices the party (a player came close, or talked to him): the grace starts. Nothing when
## he already has, or is paid.
func notice(data: InformerData) -> void:
	if state != State.IDLE:
		return
	state = State.SEEN
	due_s = data.grace_s
	tells = 0


## The party pays today's tribute. Returns whether it was owed.
func pay() -> bool:
	if state == State.PAID:
		return false
	state = State.PAID
	return true


func owes() -> bool:
	return state != State.PAID
