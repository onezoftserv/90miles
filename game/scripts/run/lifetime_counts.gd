class_name LifetimeCounts
extends RefCounted
## lo-vivido-cuenta (endings-progression "What a run leaves counted"): what a finished run adds to this install's
## lifetime counts for later, beside what the keepsakes read. A pure reading of the run's end, the same on every
## peer: the host's run flags and the party's kills reach a client, a joiner and a kept run, so a player who came
## back half way counts what one who never left does. RecuerdosKeeper adds the counts to the profile.
##
## Nothing reads them yet: v2's logros will (docs/v2/steam.md), and a run played before they were counted could
## never be counted afterwards. So a key, once players have it, never changes its name or its meaning.

## A feat that spares its creature: "drive_off_el_tigre".
const SPARING_FEAT: String = "drive_off_"

## A landing this peer's player lived through.
const LANDED_ALIVE: String = "landed_alive"
## The same, with nobody of the party ever taken by the coast guard.
const LANDED_FREE: String = "landed_free"
## The same as LANDED_ALIVE, with no animal killed by the party, nor caught for its meat. A fish on a line is
## no animal here: it is never met.
const LANDED_CLEAN: String = "landed_clean"
## One finished favour, by quest id.
const FAVOUR_COUNT: String = "favour_%s"
## One feat, by its key. One that drives a creature off counts only when the party did not kill it later.
const FEAT_COUNT: String = "feat_%s"
## One scene lived, by set piece and choice.
const SCENE_COUNT: String = "scene_%s_%s"
const DOMINOES_COUNT: String = "scene_dominoes_night"


## The counts the run of `summary` adds for `peer`'s player, each once. `kills`: what the party killed
## (RunRecord.kills).
static func of_run(summary: RunSummary, peer: int, kills: Dictionary[StringName, int], catalog: ContentCatalog) -> Array[String]:
	var counted: Array[String] = []
	if summary.landed and _lived(summary, peer):
		counted.append(LANDED_ALIVE)
		if not summary.flags.get(RunRecord.CAUGHT_FLAG, false):
			counted.append(LANDED_FREE)
		if not summary.flags.get(RunRecord.HUNTED_FLAG, false):
			counted.append(LANDED_CLEAN)
	for key: StringName in FeatLines.standard().lines:
		var spared: StringName = StringName(String(key).trim_prefix(SPARING_FEAT)) if key.begins_with(SPARING_FEAT) else &""
		if summary.flags.get(StringName(RunRecord.FEAT_FLAG % key), false) and kills.get(spared, 0) == 0:
			counted.append(FEAT_COUNT % key)
	for id: StringName in catalog.list_ids(&"npcs"):
		for favour: QuestData in (catalog.get_entry(&"npcs", id) as NpcData).quests:
			if summary.flags.get(StringName(NpcTalk.DONE_FLAG % favour.id), false):
				counted.append(FAVOUR_COUNT % favour.id)
	for id: StringName in catalog.list_ids(SetPieceSites.SET_PIECES):
		for choice: ChoiceData in (catalog.get_entry(SetPieceSites.SET_PIECES, id) as SetPieceData).choices:
			if summary.flags.get(SetPieceSites.flag_of(id, choice.id), false):
				counted.append(SCENE_COUNT % [id, choice.id])
	if summary.flags.get(RunRecord.DOMINOES_FLAG, false):
		counted.append(DOMINOES_COUNT)
	return counted


static func _lived(summary: RunSummary, peer: int) -> bool:
	for entry: Dictionary in summary.entries:
		if entry.get("peer", 0) == peer:
			return not entry.get("dead", false)
	return false
