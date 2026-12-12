class_name EndingScene
extends RefCounted
## el-estrecho (endings-progression "Ending selection", "The ending scene"): which ending a run that
## ended on land or by `devuelto` gets, and its handwritten scene as landing-card pages. Pure: the
## shell picks it once the run is over and puts the pages on the summary (`ending_id`,
## `ending_pages`); the summary screen plays them before the libreta. The order is the design's:
## Devuelto, (El Niño), Solo (exactly one survivor), (Todos), Los que llegamos. El Niño and Todos
## need Yunior and companions, which do not exist yet, so they are never picked here.
## Each scene is a DialogueData of the ENDING kind, `ending_<name>`, whose state `scene` holds its
## lines in order; the first is the ending's title.

const CONTENT_TYPE: StringName = &"dialogue"
const STATE: StringName = &"scene"
## No ending: the run did not end on land or by `devuelto`.
const NONE: int = -1
const IDS: Dictionary[int, StringName] = {
	DataEnums.Ending.LOS_QUE_LLEGAMOS: &"ending_los_que_llegamos",
	DataEnums.Ending.SOLO: &"ending_solo",
	DataEnums.Ending.DEVUELTO: &"ending_devuelto",
}


## The ending of a run that `landed` or ended `devuelto`, with `survivors` players alive on land: a
## DataEnums.Ending, or NONE.
static func pick(landed: bool, devuelto: bool, survivors: int) -> int:
	if devuelto:
		return DataEnums.Ending.DEVUELTO
	if not landed or survivors <= 0:
		return NONE
	if survivors == 1:
		return DataEnums.Ending.SOLO
	return DataEnums.Ending.LOS_QUE_LLEGAMOS


## The scene of `ending` in `locale` as landing-card pages ({header, text}, no header), from
## `catalog`; empty for NONE or a scene not written.
static func pages(ending: int, catalog: ContentCatalog, locale: String) -> Array[Dictionary]:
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
			found.append({"header": "", "text": line.text_en if locale == "en" and not line.text_en.is_empty() else line.text_es})
		break
	return found


## The shell's one call at the run's end: `summary` gets its ending and the scene's pages. A
## survivor is a player alive on land (or, by `devuelto`, nobody).
static func fill(summary: RunSummary, devuelto: bool, catalog: ContentCatalog, locale: String) -> void:
	var survivors: int = 0
	for entry: Dictionary in summary.entries:
		if not entry.get("dead", false):
			survivors += 1
	summary.ending_id = pick(summary.landed, devuelto, survivors)
	summary.ending_pages = pages(summary.ending_id, catalog, locale)
	# Returned players reached no shore: no route's arrival line under their names.
	if summary.ending_id == DataEnums.Ending.DEVUELTO:
		for entry: Dictionary in summary.entries:
			if not entry.get("dead", false):
				entry.erase("route")
				entry.erase("route_id")
				entry["line"] = ""
				entry["line_id"] = &""
