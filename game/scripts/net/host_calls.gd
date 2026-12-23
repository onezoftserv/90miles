class_name HostCalls
extends RefCounted
## toc-toc (net-platform "Both ends call"), the host's end: the houses of the friends whose "Toc, toc" was
## pasted. Each is called from the very port the game listens on, so this house's router takes what comes
## back for an answer and lets it in. Often at first, while the friend waits, and then now and then for as
## long as the session lasts: whoever loses the line can come back by the same way.

signal changed

## CALLING until somebody comes in from that house, or OFTEN_FOR_S goes by (UNANSWERED: it is still called).
enum State { CALLING, INSIDE, UNANSWERED }

const OFTEN_S: float = 0.25
const OFTEN_FOR_S: float = 180.0
const NOW_AND_THEN_S: float = 8.0
## Some routers answer whoever knocks, and remember them: after that, their own house's call to the same place
## goes out by another port and nobody hears it. There the host has to call before the friend does. So of every
## TURN_S seconds of the clock, which both computers have alike, the first ones are the host's: both go quiet
## until such a router forgets (30 s), the host calls again at FORGOTTEN_S and the friend at FRIEND_AGAIN_S. It goes
## on like that until the friend is in.
const TURN_S: float = 120.0
const FORGOTTEN_S: float = 38.0
const FRIEND_AGAIN_S: float = 46.0
## Whoever has just copied or pasted calls at once, whatever the clock says.
const AT_ONCE_S: float = 3.0
## A friend who sends another "Toc, toc" takes the place of the oldest one.
const MAX_HOUSES: int = 6
## What a call starts with: ENet takes it for nobody it knows and drops it.
const RING: PackedByteArray = [255, 255, 84, 79, 67]


class House:
	var note: HouseNote
	var state: State = State.CALLING
	var since_s: float = 0.0
	var next_s: float = 0.0
	## Where the friend came in from last, "" before that.
	var in_from: String = ""
	var in_port: int = 0


var houses: Array[House] = []
## Sends (address, port, bytes) from the port the game listens on. Tests replace it.
var send: Callable = Callable()
## The clock of the turns, in seconds. Tests replace it.
var clock: Callable = Time.get_unix_time_from_system
## Whether a line from (address, port) is still held.
var is_line_held: Callable = Callable()


## The packet that says `secret`.
static func ring(secret: PackedByteArray) -> PackedByteArray:
	return RING + secret


## Whether one who has been calling for `since_s` goes quiet at `clock_s`, in a turn that is quiet `until_s`.
static func is_quiet(clock_s: float, until_s: float, since_s: float) -> bool:
	return since_s >= AT_ONCE_S and fposmod(clock_s, TURN_S) < until_s


## Starts calling at the house `note` tells of. The same note again starts it afresh, unless its friend is in now:
## who was in may have left, or been turned away.
func add(note: HouseNote) -> House:
	for house: House in houses:
		if house.note.secret == note.secret:
			if _is_in(house):
				return house
			houses.erase(house)
			break
	var added := House.new()
	added.note = note
	houses.append(added)
	if houses.size() > MAX_HOUSES:
		houses.pop_front()
	changed.emit()
	return added


func clear() -> void:
	if not houses.is_empty():
		houses.clear()
		changed.emit()


func poll(delta: float) -> void:
	for house: House in houses:
		house.since_s += delta
		house.next_s -= delta
		if house.state == State.CALLING and house.since_s >= OFTEN_FOR_S:
			_become(house, State.UNANSWERED)
		if house.next_s > 0.0 or (house.state != State.INSIDE and is_quiet(clock.call(), FORGOTTEN_S, house.since_s)):
			continue
		house.next_s = OFTEN_S if house.state == State.CALLING else NOW_AND_THEN_S
		if send.is_valid():
			for address: String in house.note.addresses():
				send.call(address, house.note.port, ring(house.note.secret))


## Somebody came in `from` an address and a port: the house they belong to is not called so often any more. It is
## the one with that very port, there or the last time, and for a router that gave the friend another the last one
## pasted with that address and with nobody in.
func came_in(from: String, from_port: int) -> void:
	var address: String = NetPeers.plain_address(from)
	var theirs: House = null
	for house: House in houses:
		if not _is_same(house.note, address):
			continue
		if from_port in [house.note.port, house.in_port]:
			theirs = house
			break
		if not _is_in(house):
			theirs = house
	if theirs == null:
		return
	theirs.in_from = from
	theirs.in_port = from_port
	if theirs.state != State.INSIDE:
		_become(theirs, State.INSIDE)


func _is_in(house: House) -> bool:
	return house.state == State.INSIDE and is_line_held.is_valid() and is_line_held.call(house.in_from, house.in_port)


static func _is_same(note: HouseNote, address: String) -> bool:
	for each: String in note.addresses():
		if HouseNote.bytes_of(each) == HouseNote.bytes_of(address):
			return true
	return false


func _become(house: House, next: State) -> void:
	house.state = next
	changed.emit()
