class_name KeptIsland
extends RefCounted
## en-un-dos-por-tres: the islands that going on with a kept run builds, made on a thread while the title or the
## lobby shows. A late reef takes 5 to 8 s to make, and in the button's own call the game stood still for all of it,
## long enough for Windows to say that it does not answer.

## Every run is built on this one first, also one that goes on somewhere else.
const FIRST: StringName = &"sandbar"


## The islands of `run`, a kept run's arrival (RunSave): id, number and seed.
static func of(run: Dictionary) -> Array[Array]:
	var islands: Array[Array] = [[FIRST, 1, int(run["seed"])]]
	var landing: Dictionary = run["landing"]
	if not landing.is_empty():
		islands.append([StringName(landing["to"]), int(landing["index"]), int(run["seed"])])
	return islands


## Has the islands of `run` made, whichever are not. Whether any is still under way.
static func make(run: Dictionary) -> bool:
	var islands: Array[Array] = of(run)
	for island: Array in islands:
		IslandSource.prepare(island[0], island[1], island[2])
	return islands.any(func(island: Array) -> bool: return IslandSource.is_preparing(island[0], island[1], island[2]))
