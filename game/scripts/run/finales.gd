class_name Finales
extends RefCounted
## lo-ganado (endings-progression "Endings seen"): the endings this install's player has read, kept in
## the profile (`Perfil.endings`, by dialogue id) and listed on the Recuerdos page. An ending's name is
## its scene's first line and its hint the line of the scene's own `hint` state, so a new ending is a
## data file and a row of EndingScene.IDS. One not read yet shows its hint and never its name. Local to
## each peer, and the same with exactly one player offline.

const HINT_STATE: StringName = &"hint"
## cada-llegada-su-cuento: the host's next telling of each ending, in the run's state (CoopSession.world_state).
const TELLINGS_KEY: String = "tellings"
## Four bits of that number for each ending, by its DataEnums.Ending.
const TELLING_BITS: int = 4
const MAX_TELLING: int = (1 << TELLING_BITS) - 1
## lo-que-acaba-de-pasar: after them, in as many bits, the turn of the lines that several endings share. It goes
## round in twelve, so the ways of a line told in two, three or four go on taking turns.
const SHARED_ROUND: int = 12
## la-ultima-lectura: a row of `landings`: who it is and how often, and a sanity bound on that.
const LANDED_ROW: String = "%s|%d"
const MAX_LANDINGS: int = 9999
## una-meta-a-tu-alcance: the endings that need no landing, by the furthest island a player must have reached
## before one is named as what to try next. The rest wait for a first landing.
const TRY_FROM: Dictionary[StringName, int] = {&"ending_se_quedaron": 4, &"ending_devuelto": 5}

## algo-que-querer: the ones nobody should be sent after while there is anything else to try: they ask for a loss.
const LAST_RESORT: Array[StringName] = [&"ending_devuelto", &"ending_los_que_llegamos"]
## The ones that are somebody's: who has to land.
const ASKS_FOR: Dictionary[StringName, StringName] = {&"ending_el_nino": &"yunior"}


## Every ending's dialogue id, in DataEnums.Ending order.
static func ids() -> Array[StringName]:
	var found: Array[StringName] = []
	var keys: Array[int] = EndingScene.IDS.keys()
	keys.sort()
	for key: int in keys:
		found.append(EndingScene.IDS[key])
	return found


## The ending's name ("Los que llegamos"), or "". mijo-y-mija: `her`: of a woman's ("Sola").
static func title(id: StringName, catalog: ContentCatalog = null, her: bool = Habla.woman) -> String:
	return _first(id, EndingScene.STATE, catalog, her).trim_suffix(".")


## How the ending is reached, in one line, or "".
static func hint(id: StringName, catalog: ContentCatalog = null) -> String:
	return _first(id, HINT_STATE, catalog)


## una-meta-a-tu-alcance: the island to have reached before `id` is worth naming (KeepsakeData.ONCE_LANDED:
## a landing first).
static func try_from_island(id: StringName) -> int:
	return TRY_FROM.get(id, KeepsakeData.ONCE_LANDED)


## algo-que-querer: the companions ending `id` is about, by NPC id.
static func asks_for(id: StringName) -> Array[StringName]:
	var found: Array[StringName] = []
	if ASKS_FOR.has(id):
		found.append(ASKS_FOR[id])
	return found


## How many of the endings `perfil` holds.
static func seen(perfil: Perfil) -> int:
	var count: int = 0
	for id: StringName in ids():
		if perfil != null and perfil.endings.has(String(id)):
			count += 1
	return count


## cada-llegada-su-cuento: which telling of ending `id` `perfil`'s player reads next (0 for the first): the first
## they never read, then the one they have read the fewest times.
static func next_telling(perfil: Perfil, id: StringName, catalog: ContentCatalog = null) -> int:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var scene := source.get_entry(EndingScene.CONTENT_TYPE, id) as DialogueData if source != null else null
	var best: int = 0
	if perfil != null and scene != null:
		for telling: int in range(1, mini(EndingScene.tellings(scene), MAX_TELLING + 1)):
			if perfil.times_read(String(id), telling) < perfil.times_read(String(id), best):
				best = telling
	return best


## la-ultima-lectura: how often each companion of `catalog` has landed with `perfil`'s player, for the run's state
## (CoopSession.LANDED_KEY): a LANDED_ROW for each who can be in an ending.
static func landings(perfil: Perfil, catalog: ContentCatalog = null) -> PackedStringArray:
	var rows := PackedStringArray()
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	if perfil == null or source == null:
		return rows
	for id: StringName in source.list_ids(&"npcs"):
		var npc := source.get_entry(&"npcs", id) as NpcData
		if npc != null and not npc.ending_roles.is_empty():
			rows.append(LANDED_ROW % [id, mini(perfil.counts.get(Perfil.NPC_LANDED_COUNT % id, 0), MAX_LANDINGS)])
	return rows


## la-ultima-lectura: the `rows` of the run's state, as EndingScene.fill takes them; what is no such row counts none.
static func landed_before(rows: Variant) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	if rows is PackedStringArray:
		for row: String in rows:
			var parts: PackedStringArray = row.split("|")
			if parts.size() == 2 and parts[1].is_valid_int():
				found[StringName(parts[0])] = clampi(parts[1].to_int(), 0, MAX_LANDINGS)
	return found


## cada-llegada-su-cuento: the next telling of every ending as one number, for the run's state: the host's
## profile picks, so a party that lands together reads the same words. In every second round of the tellings it
## goes on counting past the last one, so the people in the scene (two ways each) go on taking turns.
static func next_tellings(perfil: Perfil, catalog: ContentCatalog = null) -> int:
	var packed: int = 0
	for ending: int in EndingScene.IDS:
		var id: StringName = EndingScene.IDS[ending]
		var next: int = next_telling(perfil, id, catalog)
		if perfil != null and perfil.times_read(String(id), next) % 2 == 1:
			next = mini(next + EndingScene.tellings_of(ending, catalog), MAX_TELLING)
		packed |= next << (ending * TELLING_BITS)
	return packed | ((times_read(perfil, catalog) % SHARED_ROUND) << (DataEnums.Ending.size() * TELLING_BITS))


## lo-que-acaba-de-pasar: how many endings of any kind `perfil`'s player has read, each as often as it was read.
static func times_read(perfil: Perfil, catalog: ContentCatalog = null) -> int:
	var count: int = 0
	if perfil != null:
		for ending: int in EndingScene.IDS:
			for telling: int in mini(EndingScene.tellings_of(ending, catalog), MAX_TELLING + 1):
				count += perfil.times_read(String(EndingScene.IDS[ending]), telling)
	return count


## lo-que-acaba-de-pasar: the turn, in such a number, of the lines every ending tells alike (the car, the deal,
## whoever stayed behind): whoever read them in one ending reads other words in the next one, whichever it is.
static func shared_in(packed: int) -> int:
	return (packed >> (DataEnums.Ending.size() * TELLING_BITS)) & MAX_TELLING if packed > 0 else 0


## The place of `ending` in such a number, from the host or from nobody (0): its telling, or that one a round on.
static func telling_in(packed: int, ending: int) -> int:
	return (packed >> (ending * TELLING_BITS)) & MAX_TELLING if packed > 0 and EndingScene.IDS.has(ending) else 0


## The run's ending is picked: when this peer's player reads its scene (`summary.ending_pages` play), the
## profile keeps it, the log's newest run is named after it, and `summary` says which one it is, whether
## it is new and how many of them this install has read. Any other run changes nothing.
static func close_run(perfil: Perfil, summary: RunSummary) -> void:
	if perfil == null or not summary.plays_ending() or not EndingScene.IDS.has(summary.ending_id):
		return
	var id: StringName = EndingScene.IDS[summary.ending_id]
	summary.ending_name = title(id, null, summary.told_to_a_woman())
	# que-viaje-es: in a run that does not count the scene plays, and nothing is listed as read.
	if not summary.counted:
		summary.ending_new = not perfil.endings.has(String(id))
		return
	summary.ending_new = perfil.keep_ending(String(id), summary.ending_telling)
	summary.endings_seen = seen(perfil)
	summary.endings_total = ids().size()
	if summary.ending_new:
		summary.prizes.push_front(RunPrize.ending(id, summary.ending_name, summary.endings_seen, summary.endings_total))


static func _first(id: StringName, state: StringName, catalog: ContentCatalog, her: bool = Habla.woman) -> String:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	var scene := source.get_entry(EndingScene.CONTENT_TYPE, id) as DialogueData if source != null else null
	for line: DialogueLineData in EndingScene.own_lines(scene, state):
		if line != null and not line.text_es.is_empty():
			return Habla.field(line, "text", her)
	return ""
