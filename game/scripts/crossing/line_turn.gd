class_name LineTurn
extends RefCounted
## la-ultima-lectura (crossing "Who needs help is told until it is read", "A squall that is far waits its turn"): the
## turn of one line on this peer's row. It is due from its moment for as long as it shows; while the row says
## something else it waits, one cut short before it could be read comes back whole, and one that was read does not
## come back. Never sent: each peer reads its own row.

## por-que-se-puso-triste: how long a line may wait for the row at most, unless its owner gives it longer.
const WAIT_MAX_S: float = 20.0

## When it was first due, for one whose moment can move (a watch at the bow brings it forward); -1 before that.
var from_s: float = -1.0
var wait_max_s: float = WAIT_MAX_S
## How long it has waited for the row, how long it has been read, and whether that was enough.
var waited_s: float = 0.0
var read_s: float = 0.0
var was_read: bool = false


## Whether the line, first due at `from_s` and shown for `line_s`, is due at `now`.
func is_due(now: float, from_s: float, line_s: float) -> bool:
	return not was_read and now >= from_s - Crossing.EPSILON_S and now < from_s + waited_s + line_s


## `passed_s` went by while it was due: whether the row `shows` it now, and whether it `showed` it until now.
func step(shows: bool, showed: bool, passed_s: float) -> void:
	if passed_s <= 0.0 or waited_s >= wait_max_s:
		return
	if shows:
		read_s += passed_s if showed else 0.0
	elif read_s >= CrossingText.standard().read_s:
		was_read = true
	else:
		waited_s = minf(waited_s + passed_s + read_s, wait_max_s)
		read_s = 0.0
