class_name Estrenos
extends RefCounted
## pelos-ganados: the hairs and hats an install wins for Tu pinta. A head to win is a `LookPart` file
## that says how (`won_by_item`: anyone of the party put that item on this run; `won_by_count`: a
## lifetime count), so a new one is data. They are kept in the profile (`Perfil.looks`) when a run
## ends. Drawing only: nothing here changes a run. Apart from Pinta, which the player's own look
## loads, so that the look never loads the profile.

## The count keys read off the profile itself.
const RUNS: String = "runs"
const LANDINGS: String = "landings"


## The hairs an install with `perfil` may pick: the pack's eight, then the ones it has won.
static func offered(perfil: Perfil) -> Array[StringName]:
	var hairs: Array[StringName] = Pinta.HAIRS.duplicate()
	if perfil != null:
		for part: LookPart in Pinta.won_parts():
			if perfil.looks.has(String(part.id)):
				hairs.append(part.id)
	return hairs


## Whether `perfil` has a head left to win that may be spoken of: one won by a secret item never counts.
static func left_to_win(perfil: Perfil) -> bool:
	for part: LookPart in Pinta.won_parts():
		if perfil != null and perfil.looks.has(String(part.id)):
			continue
		if part.won_by_item.is_empty() or not SecretRules.is_secret(GameState.content.get_entry(&"items", part.won_by_item)):
			return true
	return false


## Whether `perfil`'s record and the run's `flags` win `part`.
static func earned(part: LookPart, perfil: Perfil, flags: Dictionary[StringName, bool]) -> bool:
	if not part.won_by_item.is_empty() and flags.get(Pinta.worn_flag(part.won_by_item), false):
		return true
	if part.won_by_count.is_empty():
		return false
	var have: int = perfil.count_of(part.won_by_count)
	match part.won_by_count:
		RUNS:
			have = perfil.runs
		LANDINGS:
			have = perfil.landings
	return have >= maxi(part.won_need, 1)


## At a run's end: keeps in `perfil` every head it wins now and does not hold; saves once. Returns the
## parts won now.
static func newly_won(perfil: Perfil, flags: Dictionary[StringName, bool]) -> Array[LookPart]:
	var won: Array[LookPart] = []
	if perfil == null:
		return won
	for part: LookPart in Pinta.won_parts():
		if perfil.looks.has(String(part.id)) or not earned(part, perfil, flags):
			continue
		perfil.looks.append(String(part.id))
		won.append(part)
	if not won.is_empty():
		perfil.save()
	return won
