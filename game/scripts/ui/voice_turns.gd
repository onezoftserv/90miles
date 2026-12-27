class_name VoiceTurns
extends RefCounted
## el-cuerpo-no-se-repite (ui-shell "Spoken meter lines"): where each of the meter voices' line sets starts this
## run. A meter line shows over its player on every screen, so all peers must work out the same one, and no
## profile can choose alone: the host's stands for the party, as for the endings (Finales.next_tellings). It
## picks, for each set, where a run's worth of lines starts that it never read, in the order they are written,
## else the ones it read longest ago, and sends those places in the run's state. From there a set takes its turns,
## counted by player in the same state, so a joiner goes on from the same count. One byte a set, in one order on
## every peer: the common dialogue's sets, then those of each background with a voice of its own. They choose
## words, never a rule. Works the same with exactly 1 player offline.

const STATE_KEY: String = "voice_turns"
## How many times each player has spoken from each set: a row of sets for each look slot. Every peer counts what
## its screen shows, and the host's count comes with its sky every few seconds.
const COUNTS_KEY: String = "voice_counts"
const DIALOGUE_TYPE: StringName = &"dialogue"
const BACKGROUND_TYPE: StringName = &"backgrounds"
## The most line sets there may be, and the most bytes a joiner takes from a host's word: a row for each player.
const MAX_SETS: int = 255
const MAX_BYTES: int = MAX_SETS * NetPeers.MAX_PLAYERS
## About how many times a run says a line of one set: a set starts where that many in a row are the least read.
const A_RUN_SAYS: int = 4
## la-tropa-entera: a count with this bit is a place that a newcomer was given (`join`): of that set they have said nothing.
const PLACED: int = 128
## cada-cual-por-su-lao: the quarter of a set each look slot begins at: the first two halves apart.
const QUARTERS: Array[int] = [0, 2, 1, 3]


## The dialogues a body speaks from in `catalog`: the common one `common`, then each background's own.
static func dialogues(common: StringName, catalog: ContentCatalog) -> Array[StringName]:
	var found: Array[StringName] = [common]
	for id: StringName in catalog.list_ids(BACKGROUND_TYPE):
		var background := catalog.get_entry(BACKGROUND_TYPE, id) as BackgroundData
		if background != null and not background.voice_dialogue_id.is_empty() and not found.has(background.voice_dialogue_id):
			found.append(background.voice_dialogue_id)
	return found


## The place each line set starts at, by `place_of` (a line id -> how lately it was read, 0 for never).
static func next(common: StringName, place_of: Callable, catalog: ContentCatalog) -> PackedByteArray:
	var turns := PackedByteArray()
	if catalog == null:
		return turns
	for id: StringName in dialogues(common, catalog):
		var data := catalog.get_entry(DIALOGUE_TYPE, id) as DialogueData
		if data == null:
			continue
		for state: DialogueStateData in data.states:
			turns.append(_first(state, place_of))
	return turns


## What `perfil` alone says of a line id: how lately its player read it, 0 for never.
static func place_in(perfil: Perfil) -> Callable:
	var places: Dictionary[String, int] = {}
	for i: int in perfil.heard_lines.size():
		places[perfil.heard_lines[i]] = i + 1
	return func(id: StringName) -> int: return places.get(String(id), 0)


## Where the set `key` of dialogue `id` starts by `turns` (the run's state, so anything), or -1 when they do not
## say: a run with no host's word.
static func start_of(turns: Variant, common: StringName, id: StringName, key: StringName, catalog: ContentCatalog) -> int:
	if not turns is PackedByteArray or catalog == null:
		return -1
	var at: int = _index_of(common, id, key, catalog)
	return (turns as PackedByteArray)[at] if at >= 0 and at < (turns as PackedByteArray).size() else -1


## cada-cual-por-su-lao: how far along a set of `count` lines the player of look slot `slot` begins, so that friends
## who speak of the same thing at the same time, one of them for the second time, do not say the same words: a
## quarter of the set from each other, two friends half of it. That holds for four in a set of eight lines or more;
## in one of four to seven only slots 0 and 1, and 2 and 3, are safe. A set too short: one line on from each other.
static func apart(slot: int, count: int) -> int:
	if count < NetPeers.MAX_PLAYERS:
		return slot
	return count * QUARTERS[posmod(slot, QUARTERS.size())] / QUARTERS.size()


## The player of look slot `slot` speaks from the set `key` of dialogue `id` once more: which time it is this run,
## from 0. Counted in `state`, the run's, on every peer that shows the line. la-tropa-entera: a time whose line is the
## last one some friend said is stepped over, unless the set is `limited` (said a given number of times a run).
static func turn(state: Dictionary, slot: int, common: StringName, id: StringName, key: StringName, catalog: ContentCatalog, limited: bool = false) -> int:
	var at: int = _index_of(common, id, key, catalog) if catalog != null else -1
	if at < 0 or slot < 0 or slot >= NetPeers.MAX_PLAYERS:
		return 0
	var row: int = _sets(common, catalog)
	at += slot * row
	var counts: PackedByteArray = _counts(state)
	if counts.size() <= at:
		counts.resize((slot + 1) * row)
	var nth: int = counts[at] & (PLACED - 1) if limited else _past_friends(counts, slot, at - slot * row, row, _sizes(common, catalog)[at - slot * row])
	counts[at] = (nth + 1) % PLACED
	state[COUNTS_KEY] = counts
	return nth


# la-tropa-entera: the next time of look slot `slot` in the set `at` (of `size` lines, in rows of `row`) whose line is no
# friend's last one, nor their own; the very next time when each of them is somebody's.
static func _past_friends(counts: PackedByteArray, slot: int, at: int, row: int, size: int) -> int:
	var own: int = counts[slot * row + at]
	var nth: int = own & (PLACED - 1)
	var last: Array[int] = []
	for friend: int in counts.size() / row:
		var said: int = counts[friend * row + at]
		if friend != slot and said > 0 and said < PLACED:
			last.append((said - 1 + apart(friend, size)) % size)
	for step: int in (size if nth == 0 or own >= PLACED else size - 1):
		if not last.has((nth + step + apart(slot, size)) % size):
			return nth + step
	return nth


## la-ultima-lectura: how many times the player of look slot `slot` has spoken from that set this run.
static func times(state: Dictionary, slot: int, common: StringName, id: StringName, key: StringName, catalog: ContentCatalog) -> int:
	var at: int = _index_of(common, id, key, catalog) if catalog != null else -1
	if at < 0 or slot < 0 or slot >= NetPeers.MAX_PLAYERS:
		return 0
	at += slot * _sets(common, catalog)
	var counts: PackedByteArray = _counts(state)
	return counts[at] & (PLACED - 1) if at < counts.size() else 0


## The player of look slot `slot` is gone from the run: whoever takes the slot starts to count anew. A state in which
## they never spoke stays as it is.
static func forget(state: Dictionary, slot: int, common: StringName, catalog: ContentCatalog) -> void:
	var row: int = _sets(common, catalog) if catalog != null else 0
	var counts: PackedByteArray = _counts(state)
	if counts.size() <= slot * row:
		return
	for at: int in range(slot * row, mini((slot + 1) * row, counts.size())):
		counts[at] = 0
	state[COUNTS_KEY] = counts


## que-cuadre: whoever joins a run that has talked for a while, with look slot `slot`, goes on from the most any friend
## has said of each set, or from the next place that is no friend's last line, nor the one after it where the set has
## room: from zero they would say next what a friend has just said, `apart` or not. A row that has counts is left alone (they came back). What is said a given number of
## times a run (`limited`) starts from none.
static func join(state: Dictionary, slot: int, common: StringName, limited: Array[StringName], catalog: ContentCatalog) -> void:
	var row: int = _sets(common, catalog) if catalog != null else 0
	var counts: PackedByteArray = _counts(state)
	if row == 0 or counts.is_empty() or slot < 0 or slot >= NetPeers.MAX_PLAYERS:
		return
	if counts.size() < (slot + 1) * row:
		counts.resize((slot + 1) * row)
	var skipped: Array[int] = []
	for key: StringName in limited:
		skipped.append(_index_of(common, common, key, catalog))
	if range(row).any(func(at: int) -> bool: return counts[slot * row + at] > 0):
		return
	var sizes: PackedInt32Array = _sizes(common, catalog)
	for at: int in row:
		if skipped.has(at) or sizes[at] == 0:
			continue
		var said: Array[int] = []
		var friends: Array[int] = []
		for friend: int in counts.size() / row:
			if counts[friend * row + at] > 0:
				said.append(counts[friend * row + at] & (PLACED - 1))
				friends.append(friend)
		if not said.is_empty():
			counts[slot * row + at] = mini(_clear_of(said, friends, slot, sizes[at]), PLACED - 1) | PLACED
	state[COUNTS_KEY] = counts


# Where the player of look slot `slot` begins in a set of `size` lines that `friends` have said `said` times each.
static func _clear_of(said: Array[int], friends: Array[int], slot: int, size: int) -> int:
	var last: Array[int] = []
	var next_up: Array[int] = []
	for i: int in friends.size():
		last.append((said[i] - 1 + apart(friends[i], size)) % size)
		next_up.append((said[i] + apart(friends[i], size)) % size)
	var most: int = said.max()
	var clear: int = most
	for from: int in range(most + size - 1, most - 1, -1):
		var line: int = (from + apart(slot, size)) % size
		if not last.has(line) and (not next_up.has(line) or clear == most):
			clear = from
	return clear


## que-cuadre: the host's counts, `told`, in `state`, but for the rows of the look slots in `waiting`: their players have
## something to say that this screen has yet to show and the host has counted already.
static func level(state: Dictionary, told: PackedByteArray, waiting: Array[int], common: StringName, catalog: ContentCatalog) -> void:
	var row: int = _sets(common, catalog) if catalog != null else 0
	var own: PackedByteArray = _counts(state)
	var counts: PackedByteArray = told.duplicate()
	for slot: int in waiting:
		if slot < 0 or slot >= NetPeers.MAX_PLAYERS:
			continue
		if counts.size() < (slot + 1) * row:
			counts.resize((slot + 1) * row)
		for at: int in range(slot * row, (slot + 1) * row):
			counts[at] = own[at] if at < own.size() else 0
	state[COUNTS_KEY] = counts


static func _counts(state: Dictionary) -> PackedByteArray:
	return state[COUNTS_KEY] if state.get(COUNTS_KEY) is PackedByteArray else PackedByteArray()


# How many sets there are: the length of a player's row.
static func _sets(common: StringName, catalog: ContentCatalog) -> int:
	return _sizes(common, catalog).size()


# How many lines each set has, in the order of `next`.
static func _sizes(common: StringName, catalog: ContentCatalog) -> PackedInt32Array:
	var sizes := PackedInt32Array()
	for id: StringName in dialogues(common, catalog):
		var data := catalog.get_entry(DIALOGUE_TYPE, id) as DialogueData
		if data != null:
			for state: DialogueStateData in data.states:
				sizes.append(state.lines.size() if state != null else 0)
	return sizes


# The number of the set `key` of dialogue `id`, in the order of `next`; -1 when there is none.
static func _index_of(common: StringName, id: StringName, key: StringName, catalog: ContentCatalog) -> int:
	var at: int = 0
	for each: StringName in dialogues(common, catalog):
		var data := catalog.get_entry(DIALOGUE_TYPE, each) as DialogueData
		if data == null:
			continue
		for state: DialogueStateData in data.states:
			if each == id and state != null and state.state == key:
				return at
			at += 1
	return -1


# Where a run's worth of lines in a row was read the longest ago: by the last read of them, then by the first
# ones, then by the order they are written.
static func _first(state: DialogueStateData, place_of: Callable) -> int:
	if state == null or state.lines.is_empty():
		return 0
	var places: Array[int] = []
	for line: DialogueLineData in state.lines:
		places.append(place_of.call(line.id) if line != null else 0)
	var best: int = 0
	var least: Array[int] = []
	for start: int in places.size():
		var run: Array[int] = [0]
		for nth: int in mini(A_RUN_SAYS, places.size()):
			run.append(places[(start + nth) % places.size()])
		run[0] = run.max()
		if least.is_empty() or run < least:
			best = start
			least = run
	return best
