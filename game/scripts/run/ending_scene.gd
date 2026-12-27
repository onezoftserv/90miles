class_name EndingScene
extends RefCounted
## el-estrecho (endings-progression "Ending selection", "The ending scene"): which ending a run that
## ended on land or by `devuelto` gets, and its handwritten scene as landing-card pages. Pure: the
## shell picks it once the run is over and puts the pages on the summary (`ending_id`,
## `ending_pages`); the summary screen plays them before the libreta. The order is the design's:
## Devuelto, Los que se quedan (los-que-se-quedan: the party stayed with the family), El Niño, Solo (exactly one survivor), Todos, Los que llegamos. los-finales: El Niño is
## picked by data, when a companion whose NPC names it as its `arrival_ending` (Yunior) arrived.
## Survivors are the players alive on land and the companions who arrived with them (papo); Todos
## needs at least one companion met and none lost.
## Each scene is a DialogueData of the ENDING kind, `ending_<name>`, whose state `scene` holds its
## lines in order; the first is the ending's title. A line with a `slot` is no page of its own: it
## becomes the lines of every companion whose ending role fills that slot in this ending for its fate
## (NpcData.ending_roles: Papo on the beach in Todos, his empty chair in Los que llegamos).
## la-cuenta: two slots are filled from the scene's own states instead. `vessel` becomes the state
## `vessel_<kind>` for the vessel the party landed in (DataEnums.Vessel, lower case: `vessel_raft`,
## `vessel_dolphin_pod`), or `vessel_any` when it is not known or not written; `loss` becomes the state
## `loss` only when someone was lost: a dead player or a companion lost. Todos needs no loss of any
## kind, dead players included.
## los-finales: a line that names conditions shows only when they hold against the run's flags (the
## epilogue lines: `galleguito_a_bordo`, `almendron_a_bordo` ...), and so does a role (Caridad's lamp).
## An NPC that never joined fills a role for any end state that names conditions that hold. Nobody is
## tested: an ending reads flags alone, the same on every peer (coop-networking "Run flags on every peer").

const CONTENT_TYPE: StringName = &"dialogue"
const STATE: StringName = &"scene"
## la-cuenta: the slots the scene fills from its own states.
const VESSEL_SLOT: StringName = &"vessel"
const LOSS_SLOT: StringName = &"loss"
## la-ultima-lectura: in the id of the pages a scene closes with, after the shore.
const EPILOGUE: String = "_epilogue_"
const VESSEL_STATE_PREFIX: String = "vessel_"
const ANY_VESSEL_STATE: StringName = &"vessel_any"
const LOSS_STATE: StringName = &"loss"
## cada-llegada-su-cuento: the state of a scene's second telling is `telling_2`, of its third `telling_3`. Each
## holds other words for the scene's lines, a line `<id>_2` for the line `<id>`; a line it lacks stays.
const TELLING_STATE: String = "telling_%d"
## No vessel known (a summary made by hand, a survivor who left by no route).
const NO_VESSEL: int = -1
## No ending: the run did not end on land or by `devuelto`.
const NONE: int = -1
const IDS: Dictionary[int, StringName] = {
	DataEnums.Ending.TODOS: &"ending_todos",
	DataEnums.Ending.LOS_QUE_LLEGAMOS: &"ending_los_que_llegamos",
	DataEnums.Ending.SOLO: &"ending_solo",
	DataEnums.Ending.DEVUELTO: &"ending_devuelto",
	DataEnums.Ending.EL_NINO: &"ending_el_nino",
	DataEnums.Ending.SE_QUEDARON: &"ending_se_quedaron",
}

# los-finales: condition kinds an ending cannot read, warned once each.
static var _warned: Dictionary[int, bool] = {}


## The ending of a run that `landed` or ended `devuelto`, with `survivors` alive on land (players
## and arrived companions), `met` companions met this run, `lost` of them lost and `dead` players
## dead or gone: a DataEnums.Ending, or NONE. la-cuenta: a dead player is a loss, so Todos needs none.
## los-finales: `arrival` is the ending an arrived companion picks (`arrival_of`, El Niño), right
## after Devuelto; NONE (or Devuelto, which no landing is) picks nothing. los-que-se-quedan: a party that
## `stayed` with the family gets its own ending whoever is with it (never after a landing).
static func pick(landed: bool, devuelto: bool, survivors: int, met: int = 0, lost: int = 0, dead: int = 0, arrival: int = NONE, stayed: bool = false) -> int:
	if devuelto:
		return DataEnums.Ending.DEVUELTO
	if stayed and survivors > 0:
		return DataEnums.Ending.SE_QUEDARON
	if not landed or survivors <= 0:
		return NONE
	if arrival != DataEnums.Ending.DEVUELTO and IDS.has(arrival):
		return arrival
	if survivors == 1:
		return DataEnums.Ending.SOLO
	if met > 0 and lost == 0 and dead == 0:
		return DataEnums.Ending.TODOS
	return DataEnums.Ending.LOS_QUE_LLEGAMOS


## The scene of `ending` in `locale` as landing-card pages ({header, text}, no header), from
## `catalog`; empty for NONE or a scene not written. `fates` (NPC id -> EndingRoleData.NpcEndState)
## fill its slot lines. la-cuenta: `vessel` (a DataEnums.Vessel, or NO_VESSEL) picks the vessel line,
## and the loss line shows when `dead` players were lost or a companion in `fates` was.
## los-finales: `flags` (the run's flags) decide every line and role that names conditions.
## cada-llegada-su-cuento: in telling `telling` (0 for the first; past the last one they begin again).
## lo-que-acaba-de-pasar: the lines that name conditions are the ones several endings tell alike (the car, the
## deal): they go by `shared`, which counts endings of any kind; negative, by the scene's own telling. la-ultima-lectura:
## so do its last pages (EPILOGUE), which four endings end on; and `landed` is how often each companion has come ashore
## with the host's player before (CoopSession.LANDED_KEY), for whoever arrived.
## mijo-y-mija: said to a woman (`her`) or a man.
static func pages(ending: int, catalog: ContentCatalog, locale: String, fates: Dictionary[StringName, int] = {}, vessel: int = NO_VESSEL, dead: int = 0, flags: Dictionary[StringName, bool] = {}, telling: int = 0, shared: int = -1, her: bool = Habla.woman, landed: Dictionary[StringName, int] = {}) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if catalog == null or not IDS.has(ending):
		return found
	var scene := catalog.get_entry(CONTENT_TYPE, IDS[ending]) as DialogueData
	if scene == null:
		return found
	var lost_any: bool = dead > 0 or lost_count(fates) > 0
	var retold: Dictionary[StringName, DialogueLineData] = retelling(scene, telling % tellings(scene))
	var shared_turn: int = shared if shared >= 0 else telling
	var shared_retold: Dictionary[StringName, DialogueLineData] = retelling(scene, shared_turn % tellings(scene))
	for line: DialogueLineData in own_lines(scene, STATE):
		if line == null or not holds(line.conditions, flags):
			continue
		var filled: Array[DialogueLineData] = []
		if line.slot == VESSEL_SLOT:
			filled = vessel_lines(scene, vessel)
		elif line.slot == LOSS_SLOT:
			if lost_any:
				filled = own_lines(scene, LOSS_STATE)
		elif not line.slot.is_empty():
			filled = slot_lines(ending, line.slot, fates, catalog, flags, telling, shared_turn, landed)
		elif not line.text_es.is_empty():
			filled.append(line)
		for each: DialogueLineData in filled:
			if each != null and holds(each.conditions, flags):
				var own: bool = each.conditions.is_empty() and not String(each.id).contains(EPILOGUE)
				var words: Dictionary[StringName, DialogueLineData] = retold if own else shared_retold
				found.append({"header": "", "text": _text(words.get(each.id, each), locale, her)})
	return found


## cada-llegada-su-cuento: how many ways `scene` is told, the first one included.
static func tellings(scene: DialogueData) -> int:
	var count: int = 1
	while not own_lines(scene, StringName(TELLING_STATE % (count + 1))).is_empty():
		count += 1
	return count


## cada-llegada-su-cuento: how many ways the scene of `ending` is told (1 with no scene).
static func tellings_of(ending: int, catalog: ContentCatalog = null) -> int:
	var source: ContentCatalog = catalog if catalog != null else GameState.content
	return tellings(source.get_entry(CONTENT_TYPE, IDS.get(ending, &"")) as DialogueData) if source != null else 1


## cada-llegada-su-cuento: the other words of telling `telling` of `scene`, by the id of the line they stand
## for; empty for the first (0) and for one it does not have.
static func retelling(scene: DialogueData, telling: int) -> Dictionary[StringName, DialogueLineData]:
	var found: Dictionary[StringName, DialogueLineData] = {}
	if telling < 1:
		return found
	var suffix: String = "_%d" % (telling + 1)
	for line: DialogueLineData in own_lines(scene, StringName(TELLING_STATE % (telling + 1))):
		if line != null:
			found[StringName(String(line.id).trim_suffix(suffix))] = line
	return found


## la-cuenta: the lines of `scene`'s own state `state`, or none.
static func own_lines(scene: DialogueData, state: StringName) -> Array[DialogueLineData]:
	if scene != null:
		for entry: DialogueStateData in scene.states:
			if entry != null and entry.state == state:
				return entry.lines
	return [] as Array[DialogueLineData]


## la-cuenta: the lines `scene` says its vessel with: its state for `vessel` (`vessel_raft` ...),
## else `vessel_any`.
static func vessel_lines(scene: DialogueData, vessel: int) -> Array[DialogueLineData]:
	if vessel >= 0 and vessel < DataEnums.Vessel.size():
		var lines: Array[DialogueLineData] = own_lines(scene, vessel_state(vessel))
		if not lines.is_empty():
			return lines
	return own_lines(scene, ANY_VESSEL_STATE)


## la-cuenta: the state name of `vessel`'s line: `vessel_` and its DataEnums.Vessel name in lower case.
static func vessel_state(vessel: int) -> StringName:
	return StringName(VESSEL_STATE_PREFIX + String(DataEnums.Vessel.keys()[vessel]).to_lower())


## la-cuenta: how many companions in `fates` were lost: any fate but ARRIVED, or STAYED (Tomás on the last cay,
## of his own will: nobody misses who asked to stay).
static func lost_count(fates: Dictionary[StringName, int]) -> int:
	var count: int = 0
	for id: StringName in fates:
		if fates[id] != EndingRoleData.NpcEndState.ARRIVED and fates[id] != EndingRoleData.NpcEndState.STAYED:
			count += 1
	return count


## papo: the lines that fill slot `slot` of `ending`: for each companion in `fates` (in id order),
## the lines of its own dialogue state named by each of its ending roles for this ending, slot and
## fate. A role's LOST is any loss (died or left behind); ANY is every fate.
## los-finales: a role fills only while its conditions hold against `flags`; an NPC of `catalog`
## that is not in `fates` (never joined) fills a role for ANY end state that names conditions that
## hold (Caridad's lamp). Every NPC is taken in id order.
## cada-llegada-su-cuento: a role's state may be there more than once, each one a way to tell it; the
## scene's `telling` takes the ways in turn. lo-que-acaba-de-pasar: whoever never joined says the same in every
## ending, so their ways go by `shared`, the turn of the endings of any kind (negative: by `telling`).
## la-ultima-lectura: and whoever arrived says nearly the same in all of them, so theirs go by how often they have
## landed with the host's player (`landed`; not in it, by `telling`).
static func slot_lines(ending: int, slot: StringName, fates: Dictionary[StringName, int], catalog: ContentCatalog, flags: Dictionary[StringName, bool] = {}, telling: int = 0, shared: int = -1, landed: Dictionary[StringName, int] = {}) -> Array[DialogueLineData]:
	var lines: Array[DialogueLineData] = []
	var ids := PackedStringArray()
	for id: StringName in catalog.list_ids(&"npcs"):
		ids.append(String(id))
	for id: StringName in fates:
		if not ids.has(String(id)):
			ids.append(String(id))
	ids.sort()
	# la-otra-mitad: whoever never came along speaks first, so El Chino, who came, has the last word.
	var in_turn := PackedStringArray()
	for came: bool in [false, true] as Array[bool]:
		for id_text: String in ids:
			if fates.has(StringName(id_text)) == came:
				in_turn.append(id_text)
	for id_text: String in in_turn:
		var id := StringName(id_text)
		var npc := catalog.get_entry(&"npcs", id) as NpcData
		if npc == null:
			continue
		var met: bool = fates.has(id)
		for role: EndingRoleData in npc.ending_roles:
			if role == null or role.slot != slot or (not role.endings.is_empty() and not role.endings.has(ending)):
				continue
			if met and not fills(role.npc_state, fates[id]):
				continue
			if not met and (role.npc_state != EndingRoleData.NpcEndState.ANY or role.conditions.is_empty()):
				continue
			if not holds(role.conditions, flags):
				continue
			var dialogue := catalog.get_entry(CONTENT_TYPE, npc.dialogue_id if not npc.dialogue_id.is_empty() else id) as DialogueData
			if dialogue == null:
				continue
			var ways: Array[DialogueStateData] = []
			for state: DialogueStateData in dialogue.states:
				if state != null and state.state == role.dialogue_state:
					ways.append(state)
			if not ways.is_empty():
				var turn: int = telling if met or shared < 0 else shared
				if met and fates[id] == EndingRoleData.NpcEndState.ARRIVED:
					turn = landed.get(id, telling)
				lines.append_array(ways[turn % ways.size()].lines)
	return lines


## Whether a role asking for `wanted` fills for a companion whose fate is `fate`.
static func fills(wanted: int, fate: int) -> bool:
	if wanted == EndingRoleData.NpcEndState.ANY:
		return true
	if wanted == EndingRoleData.NpcEndState.LOST:
		return fate == EndingRoleData.NpcEndState.LOST or fate == EndingRoleData.NpcEndState.DIED or fate == EndingRoleData.NpcEndState.LEFT_BEHIND
	return wanted == fate


static func _text(line: DialogueLineData, locale: String, her: bool) -> String:
	return line.text_in(locale, false, her)


## los-finales: whether every one of `conditions` holds against the run's `flags`, as an ending reads
## them with nobody to test (null entries are skipped; none at all holds).
static func holds(conditions: Array[ConditionData], flags: Dictionary[StringName, bool]) -> bool:
	for condition: ConditionData in conditions:
		if condition != null and not holds_one(condition, flags):
			return false
	return true


## los-finales: one condition against the run's `flags`: FLAG_SET (the flag), QUEST_DONE (the quest's
## done flag, `<quest id>_done`), ALL_OF and ANY_OF (their children), each negated or not. Any other
## kind never holds, negated or not, and is warned once.
static func holds_one(condition: ConditionData, flags: Dictionary[StringName, bool]) -> bool:
	var result: bool = false
	match condition.kind:
		ConditionData.Kind.FLAG_SET:
			result = not condition.ref_id.is_empty() and flags.get(condition.ref_id, false)
		ConditionData.Kind.QUEST_DONE:
			result = not condition.ref_id.is_empty() and flags.get(StringName(NpcTalk.DONE_FLAG % condition.ref_id), false)
		ConditionData.Kind.ALL_OF:
			result = true
			for child: DataPart in condition.children:
				if child is ConditionData and not holds_one(child as ConditionData, flags):
					result = false
					break
		ConditionData.Kind.ANY_OF:
			for child: DataPart in condition.children:
				if child is ConditionData and holds_one(child as ConditionData, flags):
					result = true
					break
		_:
			if not _warned.has(condition.kind):
				_warned[condition.kind] = true
				push_warning("EndingScene: an ending cannot read %s; it never holds" % ConditionData.Kind.keys()[condition.kind])
			return false
	return result != condition.negate


## los-finales: the ending an arrived companion picks: of the companions whose fate in `fates` is
## ARRIVED, in id order, the first whose NPC names an `arrival_ending`; NONE when none does.
static func arrival_of(fates: Dictionary[StringName, int], catalog: ContentCatalog) -> int:
	if catalog == null:
		return NONE
	var ids := PackedStringArray()
	for id: StringName in fates:
		if fates[id] == EndingRoleData.NpcEndState.ARRIVED:
			ids.append(String(id))
	ids.sort()
	for id_text: String in ids:
		var npc := catalog.get_entry(&"npcs", StringName(id_text)) as NpcData
		if npc != null and npc.arrival_ending != DataEnums.Ending.DEVUELTO and IDS.has(npc.arrival_ending):
			return npc.arrival_ending
	return NONE


## The shell's one call at the run's end: `summary` gets its ending and the scene's pages. A
## survivor is a player alive on land or a companion who arrived with them (or, by `devuelto`, nobody).
## cada-llegada-su-cuento: `next` is the telling of each ending this run reads (Finales.next_tellings); la-ultima-lectura:
## `landed` is how often each companion had landed with the host's player before it (Finales.landed_before).
static func fill(summary: RunSummary, devuelto: bool, catalog: ContentCatalog, locale: String, next: int = 0, landed: Dictionary[StringName, int] = {}) -> void:
	var survivors: int = summary.companions_saved
	var dead: int = 0
	for entry: Dictionary in summary.entries:
		if entry.get("dead", false):
			dead += 1
		else:
			survivors += 1
	var arrival: int = arrival_of(summary.companion_fates, catalog)
	summary.ending_id = pick(summary.landed, devuelto, survivors, summary.companion_fates.size(), summary.companions_lost, dead, arrival, summary.stayed)
	var telling: int = Finales.telling_in(next, summary.ending_id)
	summary.ending_telling = telling % tellings_of(summary.ending_id, catalog)
	summary.ending_pages = pages(summary.ending_id, catalog, locale, summary.companion_fates, vessel_of(summary, catalog), dead, summary.flags, telling, Finales.shared_in(next), summary.told_to_a_woman(), landed)
	# Returned players reached no shore: no route's arrival line under their names.
	if summary.ending_id == DataEnums.Ending.DEVUELTO:
		for entry: Dictionary in summary.entries:
			if not entry.get("dead", false):
				entry.erase("route")
				entry.erase("route_id")
				entry["line"] = ""
				entry["line_id"] = &""


## la-cuenta: the vessel the party landed in: that of the route most survivors left by (the first of
## them on a tie, in entry order), or NO_VESSEL when none left by a route the catalog knows.
## con-los-brazos: SWIMMERS when it broke at sea and more than half of those who left on it swam in: the
## raft that went to pieces is on no beach, in the lines or in the picture.
static func vessel_of(summary: RunSummary, catalog: ContentCatalog) -> int:
	var counts: Dictionary[StringName, int] = {}
	var order: Array[StringName] = []
	var swam: Dictionary[StringName, int] = {}
	for entry: Dictionary in summary.entries:
		var route_id: StringName = entry.get("route_id", &"")
		if entry.get("dead", false) or route_id.is_empty():
			continue
		if not counts.has(route_id):
			counts[route_id] = 0
			order.append(route_id)
		counts[route_id] += 1
		swam[route_id] = swam.get(route_id, 0) + (1 if entry.get("swam", false) else 0)
	var best: StringName = &""
	for route_id: StringName in order:
		if best.is_empty() or counts[route_id] > counts[best]:
			best = route_id
	if not best.is_empty() and swam[best] * 2 > counts[best]:
		return DataEnums.Vessel.SWIMMERS
	var route: RouteData = null
	if catalog != null and not best.is_empty():
		route = catalog.get_entry(&"routes", best) as RouteData
	return route.vessel if route != null else NO_VESSEL
