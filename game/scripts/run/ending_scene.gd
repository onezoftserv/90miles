class_name EndingScene
extends RefCounted
## el-estrecho (endings-progression "Ending selection", "The ending scene"): which ending a run that
## ended on land or by `devuelto` gets, and its handwritten scene as landing-card pages. Pure: the
## shell picks it once the run is over and puts the pages on the summary (`ending_id`,
## `ending_pages`); the summary screen plays them before the libreta. The order is the design's:
## Devuelto, (El Niño), Solo (exactly one survivor), Todos, Los que llegamos. El Niño needs Yunior,
## who does not exist yet, so it is never picked here. Survivors are the players alive on land and
## the companions who arrived with them (papo); Todos needs at least one companion met and none lost.
## Each scene is a DialogueData of the ENDING kind, `ending_<name>`, whose state `scene` holds its
## lines in order; the first is the ending's title. A line with a `slot` is no page of its own: it
## becomes the lines of every companion whose ending role fills that slot in this ending for its fate
## (NpcData.ending_roles: Papo on the beach in Todos, his empty chair in Los que llegamos).

const CONTENT_TYPE: StringName = &"dialogue"
const STATE: StringName = &"scene"
## No ending: the run did not end on land or by `devuelto`.
const NONE: int = -1
const IDS: Dictionary[int, StringName] = {
	DataEnums.Ending.TODOS: &"ending_todos",
	DataEnums.Ending.LOS_QUE_LLEGAMOS: &"ending_los_que_llegamos",
	DataEnums.Ending.SOLO: &"ending_solo",
	DataEnums.Ending.DEVUELTO: &"ending_devuelto",
}


## The ending of a run that `landed` or ended `devuelto`, with `survivors` alive on land (players
## and arrived companions), `met` companions met this run and `lost` of them lost: a
## DataEnums.Ending, or NONE.
static func pick(landed: bool, devuelto: bool, survivors: int, met: int = 0, lost: int = 0) -> int:
	if devuelto:
		return DataEnums.Ending.DEVUELTO
	if not landed or survivors <= 0:
		return NONE
	if survivors == 1:
		return DataEnums.Ending.SOLO
	if met > 0 and lost == 0:
		return DataEnums.Ending.TODOS
	return DataEnums.Ending.LOS_QUE_LLEGAMOS


## The scene of `ending` in `locale` as landing-card pages ({header, text}, no header), from
## `catalog`; empty for NONE or a scene not written. `fates` (NPC id -> EndingRoleData.NpcEndState)
## fill its slot lines.
static func pages(ending: int, catalog: ContentCatalog, locale: String, fates: Dictionary[StringName, int] = {}) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if catalog == null or not IDS.has(ending):
		return found
	var scene := catalog.get_entry(CONTENT_TYPE, IDS[ending]) as DialogueData
	if scene == null:
		return found
	for entry: DialogueStateData in scene.states:
		if entry.state != STATE:
			continue
		for line: DialogueLineData in entry.lines:
			if not line.slot.is_empty():
				for filled: DialogueLineData in slot_lines(ending, line.slot, fates, catalog):
					found.append({"header": "", "text": _text(filled, locale)})
			elif not line.text_es.is_empty():
				found.append({"header": "", "text": _text(line, locale)})
		break
	return found


## papo: the lines that fill slot `slot` of `ending`: for each companion in `fates` (in id order),
## the lines of its own dialogue state named by each of its ending roles for this ending, slot and
## fate. A role's LOST is any loss (died or left behind); ANY is every fate.
static func slot_lines(ending: int, slot: StringName, fates: Dictionary[StringName, int], catalog: ContentCatalog) -> Array[DialogueLineData]:
	var lines: Array[DialogueLineData] = []
	var ids := PackedStringArray()
	for id: StringName in fates:
		ids.append(String(id))
	ids.sort()
	for id_text: String in ids:
		var id := StringName(id_text)
		var npc := catalog.get_entry(&"npcs", id) as NpcData
		if npc == null:
			continue
		for role: EndingRoleData in npc.ending_roles:
			if role == null or role.slot != slot or (not role.endings.is_empty() and not role.endings.has(ending)):
				continue
			if not fills(role.npc_state, fates[id]):
				continue
			var dialogue := catalog.get_entry(CONTENT_TYPE, npc.dialogue_id if not npc.dialogue_id.is_empty() else id) as DialogueData
			if dialogue == null:
				continue
			for state: DialogueStateData in dialogue.states:
				if state != null and state.state == role.dialogue_state:
					lines.append_array(state.lines)
					break
	return lines


## Whether a role asking for `wanted` fills for a companion whose fate is `fate`.
static func fills(wanted: int, fate: int) -> bool:
	if wanted == EndingRoleData.NpcEndState.ANY:
		return true
	if wanted == EndingRoleData.NpcEndState.LOST:
		return fate == EndingRoleData.NpcEndState.LOST or fate == EndingRoleData.NpcEndState.DIED or fate == EndingRoleData.NpcEndState.LEFT_BEHIND
	return wanted == fate


static func _text(line: DialogueLineData, locale: String) -> String:
	return line.text_en if locale == "en" and not line.text_en.is_empty() else line.text_es


## The shell's one call at the run's end: `summary` gets its ending and the scene's pages. A
## survivor is a player alive on land or a companion who arrived with them (or, by `devuelto`, nobody).
static func fill(summary: RunSummary, devuelto: bool, catalog: ContentCatalog, locale: String) -> void:
	var survivors: int = summary.companions_saved
	for entry: Dictionary in summary.entries:
		if not entry.get("dead", false):
			survivors += 1
	summary.ending_id = pick(summary.landed, devuelto, survivors, summary.companion_fates.size(), summary.companions_lost)
	summary.ending_pages = pages(summary.ending_id, catalog, locale, summary.companion_fates)
	# Returned players reached no shore: no route's arrival line under their names.
	if summary.ending_id == DataEnums.Ending.DEVUELTO:
		for entry: Dictionary in summary.entries:
			if not entry.get("dead", false):
				entry.erase("route")
				entry.erase("route_id")
				entry["line"] = ""
				entry["line_id"] = &""
