class_name LineWays
extends RefCounted
## lo-que-trae-el-mar (crossing "What the sea brings, in other words"; atencion-atencion's for the cutter):
## which way of each line of one crossing this peer shows. A line's ways are pairs, Spanish then English,
## flattened, the plain one first (add at the end: each player's game remembers by their place which it has
## shown). The way is chosen as the line first shows, the first this peer's player never read or the one read
## longest ago (CoopSession.way_of), and stays while it shows.

var _chosen: Dictionary[String, int] = {}


## The line remembered as `stem`, of `pairs`, in `locale`; looking for its way from number `from` on (the
## cutter's hails, one after another). "" with none.
func line(session: CoopSession, stem: String, pairs: PackedStringArray, locale: String, from: int = 0) -> String:
	return way(pairs, chosen(session, stem, count(pairs), from), locale)


## Which of the `of` ways of `stem` shows in this crossing.
func chosen(session: CoopSession, stem: String, of: int, from: int = 0) -> int:
	var key: String = "%s_%d" % [stem, from]
	if not _chosen.has(key):
		_chosen[key] = session.way_of(stem, of, from) if session != null else from
	return _chosen[key]


## How many ways `pairs` holds.
static func count(pairs: PackedStringArray) -> int:
	return ceili(pairs.size() / 2.0)


## Way number `index` (wrapping) of `pairs`, in `locale`; "" with none.
static func way(pairs: PackedStringArray, index: int, locale: String) -> String:
	if pairs.is_empty():
		return ""
	var at: int = posmod(index, count(pairs)) * 2
	return CrossingText.pick(pairs.slice(at, at + 2), locale)
