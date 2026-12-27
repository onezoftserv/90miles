class_name Nombretes
extends Resource
## los-nombretes (endings-progression "A nickname for each player"): the nicknames
## (res://resources/nombretes.tres) and who gets which. Every peer works it out from the same counts, so all
## of them read the same.

const PATH: String = "res://resources/nombretes.tres"

@export var rows: Array[NombreteData] = []

static var _standard: Nombretes = null


static func standard() -> Nombretes:
	if _standard == null:
		_standard = load(PATH) as Nombretes
	return _standard


## A nickname for each of `counted` (a player's counts, one per Fechorias.Deed, in the summary's order).
## otro-nombrete: of those whose mark somebody reached, one that `told` (the ids the host has read, the last at the
## end) does not hold goes first, or the one read longest ago; among equals, the one gone farthest past, and to
## whoever did, unless that leaves without any somebody who could have had one. No nickname goes to two. Whoever is
## left takes one of those for nothing in particular by the same rule, from the one `run_seed` picks on.
func deal(counted: Array[PackedInt32Array], run_seed: int, told: PackedStringArray = []) -> Array[NombreteData]:
	var out: Array[NombreteData] = []
	out.resize(counted.size())
	var free: Array[NombreteData] = rows.filter(func(row: NombreteData) -> bool: return row.least > 0)
	var can: int = _servable(counted, out, free)
	while can > 0:
		var choices: Array[Choice] = []
		for row: NombreteData in free:
			for index: int in counted.size():
				if out[index] == null and row.earned_by(counted[index]):
					choices.append(Choice.new(row, index, told.rfind(String(row.id)), float(row.times_in(counted[index])) / row.least, choices.size()))
		choices.sort_custom(Choice.before)
		for choice: Choice in choices:
			out[choice.who] = choice.row
			var rest: Array[NombreteData] = free.filter(func(row: NombreteData) -> bool: return row != choice.row)
			if _servable(counted, out, rest) == can - 1:
				free = rest
				break
			out[choice.who] = null
		can -= 1
	var plain: Array[NombreteData] = rows.filter(func(row: NombreteData) -> bool: return row.least <= 0)
	for index: int in out.size():
		if out[index] == null and not plain.is_empty():
			out[index] = _least_told(plain, run_seed, told)
			plain.erase(out[index])
	return out


# How many of the players with nothing in `out` can have one of `free` that they earned, no two the same.
static func _servable(counted: Array[PackedInt32Array], out: Array[NombreteData], free: Array[NombreteData], from: int = 0) -> int:
	if from >= counted.size():
		return 0
	var most: int = _servable(counted, out, free, from + 1)
	if out[from] != null:
		return most
	# As many choices as there are players are enough to find one that is in nobody's way.
	var earned: Array[NombreteData] = free.filter(func(row: NombreteData) -> bool: return row.earned_by(counted[from])).slice(0, counted.size())
	for mine: NombreteData in earned:
		most = maxi(most, 1 + _servable(counted, out, free.filter(func(row: NombreteData) -> bool: return row != mine), from + 1))
	return most


# The first of `some`, from `start` on, that `told` does not hold, or the one told longest ago.
static func _least_told(some: Array[NombreteData], start: int, told: PackedStringArray) -> NombreteData:
	var best: NombreteData = null
	for i: int in some.size():
		var row: NombreteData = some[posmod(start + i, some.size())]
		if best == null or told.rfind(String(row.id)) < told.rfind(String(best.id)):
			best = row
	return best


## The id of every nickname.
func ids() -> PackedStringArray:
	var all := PackedStringArray()
	for row: NombreteData in rows:
		all.append(String(row.id))
	return all


# A nickname somebody earned: when the host read it last (-1 never), how far past its mark they went, and its place
# in the table's order, which settles a tie the same way on every peer.
class Choice:
	var row: NombreteData
	var who: int
	var told_at: int
	var share: float
	var place: int

	func _init(p_row: NombreteData, p_who: int, p_told_at: int, p_share: float, p_place: int) -> void:
		row = p_row
		who = p_who
		told_at = p_told_at
		share = p_share
		place = p_place

	static func before(a: Choice, b: Choice) -> bool:
		if a.told_at != b.told_at:
			return a.told_at < b.told_at
		if a.share != b.share:
			return a.share > b.share
		return a.place < b.place
