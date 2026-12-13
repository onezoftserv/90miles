class_name NpcTalk
extends RefCounted
## What one NPC says in one run (first-voices "Talking to Ramón", "One favour"). Pure state, kept
## by the host: who has met the NPC, whether its one favour is done for the party, and which line
## of each rotating state each player hears next. It reads the NPC's DialogueData by state name and
## the favour from the NPC's first quest (NpcData.quests), so lines, costs and rewards are content
## edits. No quest log, no trust, no choices: a talk is a list of line ids.
##
## A talk plays, for the player who talks:
## - the first time: `greet`, then `<quest>_offer` (or `<quest>_met_after` when the party already
##   did the favour);
## - later, favour open and the player can pay: `<quest>_done` (the keeper takes and pays);
## - later, favour open and the player cannot pay: one line of `chat`, then one of `<quest>_active`;
## - later, favour done: one line of `chat`, then one of `<quest>_after`.
## An NPC with no quest plays `greet`, then one line of `chat` per talk.
##
## la-esperanza: a state may have variants, entries of the same name with `conditions`; for the
## player who talks, the highest-`priority` entry whose conditions hold for them plays (the capture
## scene picks its states the same way), and an entry with no conditions always holds. With no player
## only the entries with no conditions hold. Ramón's `greet` has one: he remembers the party his boat
## took off the sandbar (the run flag `rode_with_ramon`).

const GREET: StringName = &"greet"
const CHAT: StringName = &"chat"
## The prompt's words, with one %s for the NPC's name: talking, and handing over the favour.
const PROMPT: StringName = &"prompt"
const QUEST_PROMPT: String = "%s_prompt"
const OFFER: String = "%s_offer"
const MET_AFTER: String = "%s_met_after"
const ACTIVE: String = "%s_active"
const DONE: String = "%s_done"
const AFTER: String = "%s_after"
## The run flag the host sets when the favour is done: the quest id and this.
const DONE_FLAG: String = "%s_done"

var npc: NpcData
var dialogue: DialogueData
## The NPC's one favour, or null.
var quest: QuestData
## The favour is done for the whole party. The host decides; clients are told.
var quest_done: bool = false
var run_seed: int = 0
# Player key -> met.
var _met: Dictionary[int, bool] = {}
# "state|player key" -> how many times that player has been given a line of that state.
var _visits: Dictionary[String, int] = {}


## The talk state of `of_npc`, reading its dialogue from `catalog`.
static func create(of_npc: NpcData, catalog: ContentCatalog, seed_value: int = 0) -> NpcTalk:
	var talk := NpcTalk.new()
	talk.npc = of_npc
	talk.run_seed = seed_value
	var dialogue_id: StringName = of_npc.dialogue_id if not of_npc.dialogue_id.is_empty() else of_npc.id
	talk.dialogue = catalog.get_entry(&"dialogue", dialogue_id) as DialogueData if catalog != null else null
	talk.quest = of_npc.quests[0] if not of_npc.quests.is_empty() else null
	return talk


## Whether the player `key` has talked to the NPC this run.
func has_met(key: int) -> bool:
	return _met.has(key)


## Whether the favour is still asked for.
func quest_open() -> bool:
	return quest != null and not quest_done


## Whether `actor` holds what the favour asks for: every step's conditions hold for them alone.
func can_pay(actor: PlayerBody) -> bool:
	if not quest_open() or actor == null:
		return false
	for step: QuestStepData in quest.steps:
		if not ConditionCheck.all_hold(step.conditions, actor):
			return false
	return true


## The player `key` talks. `pays`: the favour is open and they hold what it asks. `actor`: their
## body, which a state's variants are tested against (null: the plain entries only). Returns
## {lines: Array[StringName] (line ids in order), first: bool, paid: bool}; `paid` marks the favour
## done here, and the caller takes and gives.
func talk(key: int, pays: bool, actor: PlayerBody = null) -> Dictionary:
	var lines: Array[StringName] = []
	var first: bool = not has_met(key)
	var paid: bool = false
	if first:
		_met[key] = true
		lines.append_array(_lines_of(GREET, key, actor))
		if quest != null:
			lines.append_array(_lines_of(_quest_state(MET_AFTER if quest_done else OFFER), key, actor))
	elif quest_open() and pays:
		quest_done = true
		paid = true
		lines.append_array(_lines_of(_quest_state(DONE), key, actor))
	else:
		lines.append_array(_lines_of(CHAT, key, actor))
		if quest != null:
			lines.append_array(_lines_of(_quest_state(AFTER if quest_done else ACTIVE), key, actor))
	return {"lines": lines, "first": first, "paid": paid}


## The player `key` has now met the NPC; returns whether this was the first time. For a role that
## chooses the lines itself (the informer, the boatman).
func mark_met(key: int) -> bool:
	var first: bool = not has_met(key)
	_met[key] = true
	return first


## The ids `key` hears from the state `named` (a role's own states), by the state's pick rule;
## `actor`, when given, picks among the state's variants.
func state_lines(named: StringName, key: int, actor: PlayerBody = null) -> Array[StringName]:
	return _lines_of(named, key, actor)


## The one-line form of state `named` in `locale`, its %s filled with the NPC's name (a role's
## prompt: "Darle algo a %s"); "" when the dialogue has no such state.
func form_text(named: StringName, locale: String) -> String:
	var state := _state(named)
	if state == null or state.lines.is_empty():
		return ""
	var form: String = DeathLines.text(state.lines[0], locale)
	return form % npc.get_display_name(locale) if form.contains("%s") else form


## The line `id` of this NPC's dialogue, or null.
func line(id: StringName) -> DialogueLineData:
	if dialogue == null:
		return null
	for state: DialogueStateData in dialogue.states:
		for found: DialogueLineData in state.lines:
			if found != null and found.id == id:
				return found
	return null


## The prompt's words in `locale`: "Hablar con Ramón", or with `give` the favour's hand-over
## ("Darle la madera a Ramón"). The NPC's name alone when the dialogue has no such line.
func prompt_text(locale: String, give: bool = false) -> String:
	var named: String = npc.get_display_name(locale)
	var state: DialogueStateData = _state(_quest_state(QUEST_PROMPT)) if give and quest != null else null
	if state == null:
		state = _state(PROMPT)
	if state == null or state.lines.is_empty():
		return named
	var form: String = DeathLines.text(state.lines[0], locale)
	return form % named if form.contains("%s") else form


## The run flag set when the favour is done; empty with no favour.
func done_flag() -> StringName:
	return StringName(DONE_FLAG % quest.id) if quest != null else &""


func _quest_state(form: String) -> StringName:
	return StringName(form % quest.id)


## The entry of state `named` that plays for `actor`: of those whose conditions hold for them, the
## one with the highest priority, the first in file order on a tie. An entry with no conditions
## always holds; with no actor, only those do. Null when the dialogue has no such state.
func _state(named: StringName, actor: PlayerBody = null) -> DialogueStateData:
	if dialogue == null:
		return null
	var best: DialogueStateData = null
	for state: DialogueStateData in dialogue.states:
		if state == null or state.state != named or (best != null and state.priority <= best.priority):
			continue
		if state.conditions.is_empty() or (actor != null and ConditionCheck.all_hold(state.conditions, actor)):
			best = state
	return best


# The ids `key` hears from the state `named`: all of a SEQUENCE in order; of a CYCLE the next
# one for that player; of a RANDOM_ONE one picked from the run seed and their visit.
func _lines_of(named: StringName, key: int, actor: PlayerBody = null) -> Array[StringName]:
	var ids: Array[StringName] = []
	var state := _state(named, actor)
	if state == null or state.lines.is_empty():
		return ids
	if state.pick == DialogueStateData.Pick.SEQUENCE:
		for found: DialogueLineData in state.lines:
			ids.append(found.id)
		return ids
	var count_key: String = "%s|%d" % [named, key]
	var visit: int = _visits.get(count_key, 0)
	_visits[count_key] = visit + 1
	var at: int = visit
	if state.pick == DialogueStateData.Pick.RANDOM_ONE:
		at = absi(hash(Vector3i(run_seed, key, visit)))
	ids.append(state.lines[at % state.lines.size()].id)
	return ids
