class_name PitchWatch
extends RefCounted
## a-la-pelota: the pitches on their way (AlBate), as a peer can know of them. Nobody is told of one that was let by:
## it is read off the batter's bag, one more of that ball than they had without it. Several may be in the air to one
## batter, so one that has come counts for the rest, and what leaves the bag meanwhile does too. It writes nothing.


class Pitch:
	extends RefCounted
	var item_id: StringName = &""
	var pitcher: int = 0
	var batter: int = 0
	## How many of it the batter has without this one.
	var had: int = 0
	## Seconds until it is given up.
	var left_s: float = 0.0


## Those still on their way, the oldest first: a swing is at the first of them (AlBate.swing).
var flying: Array[Pitch] = []

var _session: CoopSession = null


func bind(run_session: CoopSession) -> void:
	_session = run_session


## `pitcher` has just thrown `item_id` to `batter`; it is waited for `late_s` longer than it can take.
func add(pitcher: int, batter: int, item_id: StringName, late_s: float) -> void:
	var body: PlayerBody = _session.body(batter)
	if not is_instance_valid(body):
		return
	var pitch := Pitch.new()
	pitch.item_id = item_id
	pitch.pitcher = pitcher
	pitch.batter = batter
	pitch.had = body.inventory.count_id(item_id)
	pitch.left_s = AlBate.of(_session).let_by_s() + late_s
	flying.append(pitch)


## The one `batter` swung at, no longer waited for; null when it is not known.
func swung(batter: int) -> Pitch:
	for pitch: Pitch in flying:
		if pitch.batter == batter:
			flying.erase(pitch)
			return pitch
	return null


## One frame, `delta` seconds of the listener's after the last: those that are in their batter's bag since then.
func step(delta: float) -> Array[Pitch]:
	var come: Array[Pitch] = []
	for pitch: Pitch in flying.duplicate():
		pitch.left_s -= delta
		var body: PlayerBody = _session.body(pitch.batter)
		var count: int = body.inventory.count_id(pitch.item_id) if is_instance_valid(body) else 0
		if count > pitch.had:
			flying.erase(pitch)
			come.append(pitch)
			for other: Pitch in flying:
				if other.batter == pitch.batter and other.item_id == pitch.item_id:
					other.had += 1
			continue
		pitch.had = count
		if pitch.left_s <= 0.0:
			flying.erase(pitch)
	return come
