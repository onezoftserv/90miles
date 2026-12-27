class_name InformerWatch
extends RefCounted
## el-chivato (npcs-dialogue "The informer"): one informer's day. Pure state the host steps:
## - IDLE: he has not noticed the party today.
## - SEEN: he has, and the grace runs; he warns as it runs out.
## - INFORMED: the grace ran out unpaid; he has told the patrol and keeps signalling.
## - PAID: the party paid today's tribute; he says nothing more until the next day.
## A new day starts him at IDLE again: the tribute is daily. States are append-only (synced).
## la-ultima-lectura: with the launch tied up in port by a squall there is nobody to tell, so his grace and his signals
## stand still, and once a day he says so to whoever he can see (EVENT_RAIN).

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
const EVENT_RAIN: StringName = &"rain"
## la-ultima-lectura: seconds of such a squall, with somebody in his sight, before he speaks of it.
const RAIN_AFTER_S: float = 6.0

var state: State = State.IDLE
## Seconds of grace left in SEEN.
var due_s: float = 0.0
## The day the state belongs to.
var day: int = 0
## How many warnings he has called this grace.
var tells: int = 0
## Seconds until his next signal in INFORMED.
var signal_s: float = 0.0
## la-ultima-lectura: he has seen the party on a day before this one: a new day is no stranger's landing.
var known: bool = false
## Whether he spoke of the rain today, and how long he has had somebody to say it to.
var rained: bool = false
var wet_s: float = 0.0


## One step of `delta` seconds on day `today`; `noticed`: a visible player is within his reach
## now; `tied_up`: a squall keeps the launch in port. Returns what happened, as the constants above.
func step(delta: float, today: int, noticed: bool, data: InformerData, tied_up: bool = false) -> Array[StringName]:
	var events: Array[StringName] = []
	if today != day:
		if day != 0 and state != State.IDLE:
			events.append(EVENT_NEW_DAY)
			known = true
		day = today
		state = State.IDLE
		rained = false
		wet_s = 0.0
	match state:
		State.IDLE:
			if noticed:
				notice(data)
				events.append(EVENT_NOTICED)
		State.SEEN, State.INFORMED when tied_up:
			wet_s += delta if noticed else 0.0
			if not rained and wet_s >= RAIN_AFTER_S:
				rained = true
				events.append(EVENT_RAIN)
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
