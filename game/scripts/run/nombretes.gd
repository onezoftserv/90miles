class_name Nombretes
extends Resource
## los-nombretes (endings-progression "A nickname for each player"): the nicknames
## (res://resources/nombretes.tres) and who gets which. Every peer works it out from the same counts, so all
## of them read the same.

const PATH: String = "res://resources/nombretes.tres"

@export var rows: Array[NombreteData] = []


static func standard() -> Nombretes:
	return load(PATH) as Nombretes


## One line for each of `counted` (a player's counts, one per Fechorias.Deed, in the summary's order). The
## player who went farthest past what a nickname asks for has it first; no nickname goes to two. Whoever is
## left takes one of those for nothing in particular, which `run_seed` picks.
func deal(counted: Array[PackedInt32Array], run_seed: int, locale: String) -> PackedStringArray:
	var out := PackedStringArray()
	out.resize(counted.size())
	var free: Array[NombreteData] = rows.filter(func(row: NombreteData) -> bool: return row.least > 0)
	while true:
		var who: int = -1
		var best: NombreteData = null
		var best_share: float = 0.0
		for row: NombreteData in free:
			for index: int in counted.size():
				var times: int = _times(counted[index], row)
				var share: float = float(times) / row.least
				if out[index].is_empty() and times >= row.least and share > best_share:
					who = index
					best = row
					best_share = share
		if best == null:
			break
		out[who] = best.text(_times(counted[who], best), locale)
		free.erase(best)
	var plain: Array[NombreteData] = rows.filter(func(row: NombreteData) -> bool: return row.least <= 0)
	var nth: int = 0
	for index: int in out.size():
		if out[index].is_empty() and not plain.is_empty():
			out[index] = plain[posmod(run_seed + nth, plain.size())].text(0, locale)
			nth += 1
	return out


static func _times(counts: PackedInt32Array, row: NombreteData) -> int:
	return counts[row.deed] if row.deed < counts.size() else 0
