class_name RunKind
extends RefCounted
## que-viaje-es (endings-progression "A run knows its kind"): which trip a run is, and the one place that says what
## each kind takes in and gives back. The host decides it before the first island is made, tells everybody who joins
## (CoopSession.WORLD_STATE_TYPES) and keeps it with the run that is put down (RunSave.about). A normal run takes in
## what the profile won and gives back what it won; a daily starts everybody even and gives back; a repeated daily and
## a clave (a friend's number) do neither. What a player knows by having played comes and goes with every kind: who
## greets them, the lines heard, the animals and places seen, the pages read. The same with exactly one player
## offline, who is the host.

## Saved and sent as whole numbers: a new kind goes at the end, and no number is used twice.
enum Kind { NORMAL, DAILY, REPEATED, CLAVE }

const KIND_KEY: String = "kind"
## A daily's date as 20270314; 0 for none.
const DATE_KEY: String = "date"
## The run's name, apart from its number: two runs of one number are two runs.
const ID_KEY: String = "run_id"
const KEYS: Array[String] = [KIND_KEY, DATE_KEY, ID_KEY]


## The kind of `session`'s run; normal when nothing is said.
static func of(session: CoopSession) -> int:
	return _number(session, KIND_KEY)


static func date(session: CoopSession) -> int:
	return _number(session, DATE_KEY)


## The run's name; a run kept before runs had one goes by its number. 0 with no run.
static func run_id(session: CoopSession) -> int:
	var id: int = _number(session, ID_KEY)
	return id if id != 0 else RunDice.number_of(session)


## Whether the run takes in what the profile has won. A kind this copy does not know takes nothing.
static func brings(session: CoopSession) -> bool:
	return kind_brings(of(session))


## Whether what the run gives back counts for the profile. A kind this copy does not know counts for nothing.
static func counts(session: CoopSession) -> bool:
	return kind_counts(of(session))


static func kind_brings(kind: int) -> bool:
	return kind == Kind.NORMAL


static func kind_counts(kind: int) -> bool:
	return kind == Kind.NORMAL or kind == Kind.DAILY


## The three facts of a run, as they go into the world's state and the kept file.
static func facts(kind: int, day: int, id: int) -> Dictionary:
	return {KIND_KEY: kind, DATE_KEY: day, ID_KEY: id}


## The facts of `session`'s run as it is.
static func facts_of(session: CoopSession) -> Dictionary:
	return facts(of(session), date(session), run_id(session))


## A name for a new run: the only number of a run that does not come from its own, and not from the machine's dice
## either (la-misma-suerte). Never 0, which reads as "no run".
static func new_id() -> int:
	var id: int = Crypto.new().generate_random_bytes(4).decode_u32(0)
	return id if id != 0 else 1


static func _number(session: CoopSession, key: String) -> int:
	var value: Variant = session.world_state.get(key, 0) if session != null and is_instance_valid(session) else 0
	return value if value is int else 0
