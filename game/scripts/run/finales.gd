class_name Finales
extends RefCounted
## lo-ganado (endings-progression "Endings seen"): the endings this install's player has read, kept in
## the profile (`Perfil.endings`, by dialogue id) and listed on the Recuerdos page. An ending's name is
## its scene's first line and its hint the line of the scene's own `hint` state, so a new ending is a
## data file and a row of EndingScene.IDS. One not read yet shows its hint and never its name. Local to
## each peer, and the same with exactly one player offline.

const HINT_STATE: StringName = &"hint"
## una-meta-a-tu-alcance: the endings that need no landing, by the furthest island a player must have reached
## before one is named as what to try next. The rest wait for a first landing.
const TRY_FROM: Dictionary[StringName, int] = {&"ending_se_quedaron": 4, &"ending_devuelto": 5}


## Every ending's dialogue id, in DataEnums.Ending order.
static func ids() -> Array[StringName]:
	var found: Array[StringName] = []
	var keys: Array[int] = EndingScene.IDS.keys()
	keys.sort()
	for key: int in keys:
		found.append(EndingScene.IDS[key])
	return found


## The ending's name ("Los que llegamos"), or "".
static func title(id: StringName, catalog: ContentCatalog = null) -> String:
	return _first(id, EndingScene.STATE, catalog).trim_suffix(".")


## How the ending is reached, in one line, or "".
static func hint(id: StringName, catalog: ContentCatalog = null) -> String:
	return _first(id, HINT_STATE, catalog)


## una-meta-a-tu-alcance: the island to have reached before `id` is worth naming (KeepsakeData.ONCE_LANDED:
## a landing first).
static func try_from_island(id: StringName) -> int:
	return TRY_FROM.get(id, KeepsakeData.ONCE_LANDED)


## How many of the endings `perfil` holds.
static func seen(perfil: Perfil) -> int:
	var count: int = 0
	for id: StringName in ids():
		if perfil != null and perfil.endings.has(String(id)):
			count += 1
	return count


## The run's ending is picked: when this peer's player reads its scene (`summary.ending_pages` play), the
## profile keeps it, the log's newest run is named after it, and `summary` says which one it is, whether
## it is new and how many of them this install has read. Any other run changes nothing.
static func close_run(perfil: Perfil, summary: RunSummary) -> void:
	if perfil == null or not summary.plays_ending() or not EndingScene.IDS.has(summary.ending_id):
		return
	var id: StringName = EndingScene.IDS[summary.ending_id]
	summary.ending_name = title(id)
	summary.ending_new = perfil.keep_ending(String(id))
	summary.endings_seen = seen(perfil)
	summary.endings_total = ids().size()
	if summary.ending_new:
		summary.prizes.push_front(RunPrize.ending(id, summary.ending_name, summary.endings_seen, summary.endings_total))


static func _first(id: StringName, state: StringName, catalog: ContentCatalog) -> String:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var scene := source.get_entry(EndingScene.CONTENT_TYPE, id) as DialogueData if source != null else null
	for line: DialogueLineData in EndingScene.own_lines(scene, state):
		if line != null and not line.text_es.is_empty():
			return Habla.field(line, "text")
	return ""
