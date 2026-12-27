class_name NpcTalk
extends RefCounted
## What one NPC says in one run (first-voices "Talking to Ramón", "One favour"). Pure state, kept
## by the host: who has met the NPC, whether its one favour is done for the party, and which line
## of each rotating state each player hears next. It reads the NPC's DialogueData by state name and
## the favour from the NPC's first quest (NpcData.quests), so lines, costs and rewards are content
## edits. No quest log, no trust: a talk is a list of line ids (la-farera: a choice that a talk's last
## line ends with is the NpcChoices role's, after the talk; `entry_of` finds the line's state).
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
##
## la-foto (npcs-dialogue "Later favours"): the NPC's quests after the first are favours it takes by
## hand. A later talk pays the first open favour, in list order, the player can pay (its own
## `<quest>_done`), and the prompt names it (`<quest>_prompt`); a first meeting with a player who can
## already pay a later favour plays that favour's `<quest>_offer` after the greeting, in place of the
## first favour's. Each favour is done once a run for the party; the first keeps every rule above.
##
## las-nasas (npcs-dialogue "Favours asked in turn"): a later favour that has `<quest>_active` lines is
## asked in turn (`asked_in_turn`): once the first favour is done, the talk that pays a favour plays its
## `<quest>_done` and then that favour's `<quest>_offer`, and a later talk of a player who has not heard
## it plays the offer alone; after that the player's talks close with its `<quest>_active` while it is
## open, and every talk once it is done closes with the `<quest>_after` of the last done favour that has
## one. A favour with no `_active` lines (Ramón's photo) is only taken by hand. A talk that asked a
## favour returns its id as `asked`; whether anyone in the party heard it is `was_asked`.
## lo-que-si-hay (npcs-dialogue "Asked only where it can be done"): a favour the island does not
## have what it takes for (`set_not_here`, kept by FavourLays) is not asked in turn there, neither offered
## nor reminded of; a player who carries what it asks still pays it.
## la-farera: a talk returns as `offered` the favour whose offer it played, the first favour's on a
## first meeting included (`asked` stays the favour asked in turn), and that offer counts as heard, so
## what a rule lays for the first favour (Caridad's drums) goes down at its offer too.
## nadie-empieza-de-cero (npcs-dialogue "Nobody starts over"): a rotating state starts, for each player, at the line they
## have not heard in the runs before, else at the one heard longest ago; and of the variants of a state with
## the same priority and the same conditions, the one they have not heard plays (YaDicho).
## se-corrio-la-bola (npcs-dialogue "Word gets round"): the lines of the state `noticias` are what the NPC has to say about
## what is going on: each names its topic (`slot`) and when it holds (`conditions`), and a player is told a
## topic once a run by each NPC (`fresh_news`, `mark_told`, `with_news`).
## en-la-cosa (npcs-dialogue "A shout and the talk after it"): of a state whose lines take turns, a player hears
## the one they never heard, or heard longest ago, this run included, whether it was talked or shouted
## (`heard_call`). And the greeting of somebody who landed with the NPC (LANDED_WITH) is said once: heard, it
## lets the other greetings go on.
## la-gente-distingue (npcs-dialogue "Whoever a friend brought along says who they are"): a player whose first talk with a
## companion comes when it already goes with the party never heard its greeting nor its deal: it says both in one line,
## the state `presento`, once (`introduction`). Whoever it knows from an earlier run is owed nothing.

const GREET: StringName = &"greet"
const CHAT: StringName = &"chat"
const NEWS: StringName = &"noticias"
## No player: under it goes what was said to anybody at all.
const NOBODY: int = -1
## la-gente-distingue: who they are and what the deal is, for whoever did not hear it when the party took them along.
const PRESENTO: StringName = &"presento"
## hablando-se-entiende (npcs-dialogue "Two companions talk"): the state with what this companion says to
## the one named, and the other's answer (that line's `speaker_id` is the other).
const EXCHANGE: String = "con_%s"
## Talk a role words with something to know in it: the news goes before it, not in its place.
const TELLS: Array[StringName] = [&"waiting", &"demand", &"chat_paid", &"chat_bribed"]
## en-la-cosa: the topics of `noticias` that tell of a loss: a companion says them before what it needs.
const LOSSES: Array[StringName] = [&"murio", &"companero_murio", &"volvio", &"rota", &"companero_quedo"]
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
## The NPC's first favour (the one it offers), or null.
var quest: QuestData
## la-foto: every favour of the NPC, in its list order (the first is `quest`).
var favours: Array[QuestData] = []
## The first favour is done for the whole party. The host decides; clients are told.
var quest_done: bool:
	get:
		return quest != null and _done.has(quest.id)
	set(value):
		if quest != null:
			set_done(quest.id, value)
var run_seed: int = 0
# la-foto: quest id -> done, for each favour done this run.
var _done: Dictionary[StringName, bool] = {}
# Player key -> met.
var _met: Dictionary[int, bool] = {}
# "state|player key" -> how many times that player has been given a line of that state.
var _visits: Dictionary[String, int] = {}
# en-la-cosa: "line id|player key" -> when they heard it this run, counting from 1: the lines of the states that take turns.
var _turns: Dictionary[String, int] = {}
# las-nasas: "quest id|player key" -> that player heard the favour's offer.
var _heard: Dictionary[String, bool] = {}
# las-nasas: quest id -> someone in the party heard its offer.
var _asked: Dictionary[StringName, bool] = {}
# se-corrio-la-bola: "topic|player key" -> that player was told about it; la-tropa-entera: and "line id|NOBODY" -> this
# person has said that line, to anybody.
var _told: Dictionary[String, bool] = {}
# la-gente-distingue: player key -> their first talk was with somebody already along, who has not said who they are.
var _owed: Dictionary[int, bool] = {}
# lo-que-si-hay: the favours the island the NPC stands on has nothing for.
var _not_here: Array[StringName] = []


## The talk state of `of_npc`, reading its dialogue from `catalog`.
static func create(of_npc: NpcData, catalog: ContentCatalog, seed_value: int = 0) -> NpcTalk:
	var talk := NpcTalk.new()
	talk.npc = of_npc
	talk.run_seed = seed_value
	var dialogue_id: StringName = of_npc.dialogue_id if not of_npc.dialogue_id.is_empty() else of_npc.id
	talk.dialogue = catalog.get_entry(&"dialogue", dialogue_id) as DialogueData if catalog != null else null
	for each: QuestData in of_npc.quests:
		if each != null:
			talk.favours.append(each)
	talk.quest = talk.favours[0] if not talk.favours.is_empty() else null
	return talk


## Whether the player `key` has talked to the NPC this run.
func has_met(key: int) -> bool:
	return _met.has(key)


## Whether the first favour is still asked for.
func quest_open() -> bool:
	return quest != null and not quest_done


## la-foto: whether favour `quest_id` is done for the party.
func is_done(quest_id: StringName) -> bool:
	return _done.has(quest_id)


## la-foto: marks favour `quest_id` done for the party, or not. The host decides; clients are told.
func set_done(quest_id: StringName, done: bool) -> void:
	if quest_id.is_empty():
		return
	if done:
		_done[quest_id] = true
	else:
		_done.erase(quest_id)


## la-foto: the favour `quest_id` of this NPC, or null.
func favour(quest_id: StringName) -> QuestData:
	for each: QuestData in favours:
		if each.id == quest_id:
			return each
	return null


## la-foto: the ids of the favours after the first that are done (a joiner is told them).
func later_done() -> Array[StringName]:
	var found: Array[StringName] = []
	for each: QuestData in favours:
		if each != quest and _done.has(each.id):
			found.append(each.id)
	return found


## la-foto: the first open favour, in list order, that `actor` can pay: every step's conditions hold
## for them alone. Null with none, or with no actor.
func payable(actor: PlayerBody) -> QuestData:
	if actor == null:
		return null
	for each: QuestData in favours:
		if not _done.has(each.id) and _holds(each, actor):
			return each
	return null


## Whether `actor` holds what an open favour asks for (`payable`).
func can_pay(actor: PlayerBody) -> bool:
	return payable(actor) != null


## las-nasas: the favour asked in turn now: the first open favour after the first, in list order,
## that has `<quest>_active` lines and can be done here, once the first favour is done. Null with none.
func asked_in_turn() -> QuestData:
	if quest == null or not _done.has(quest.id):
		return null
	for each: QuestData in favours:
		if each == quest or _done.has(each.id) or _not_here.has(each.id):
			continue
		if _state(_favour_state(each, ACTIVE)) != null:
			return each
	return null


## lo-que-si-hay: the favours of this NPC that the island it stands on now has nothing for.
func set_not_here(quest_ids: Array[StringName]) -> void:
	_not_here.assign(quest_ids)


## lo-que-me-pidieron: whether favour `quest_id` is one of those.
func is_not_here(quest_id: StringName) -> bool:
	return _not_here.has(quest_id)


## lo-que-me-pidieron: whether the NPC has words to ask for `of_favour`.
func has_offer(of_favour: QuestData) -> bool:
	return of_favour != null and _state(_favour_state(of_favour, OFFER)) != null


## lo-que-me-pidieron: whether the NPC reminds of `of_favour` while it is open; one it does not is taken
## by hand (Ramón's photo).
func is_reminded(of_favour: QuestData) -> bool:
	return of_favour != null and _state(_favour_state(of_favour, ACTIVE)) != null


## las-nasas: whether anyone in the party has heard favour `quest_id`'s offer this run.
func was_asked(quest_id: StringName) -> bool:
	return _asked.has(quest_id)


## las-nasas: whether the player `key` has heard favour `quest_id`'s offer.
func has_heard(quest_id: StringName, key: int) -> bool:
	return _heard.has("%s|%d" % [quest_id, key])


## The player `key` talks. `pays`: they hold what an open favour asks. `actor`: their body, which a
## state's variants and the favours' steps are tested against (null: the plain entries only, and a
## paying talk pays the first favour). Returns {lines: Array[StringName] (line ids in order), first:
## bool, paid: bool, quest: StringName, asked: StringName, offered: StringName}; `paid` marks the
## favour `quest` done here, and the caller takes and gives; `asked` is the later favour whose offer
## this talk played (empty: none); la-farera: `offered` is the favour whose offer it played, the first
## favour's included.
func talk(key: int, pays: bool, actor: PlayerBody = null) -> Dictionary:
	var lines: Array[StringName] = []
	var first: bool = not has_met(key)
	var paid: bool = false
	var paid_id: StringName = &""
	var asked_id: StringName = &""
	var offered_id: StringName = &""
	var paying: QuestData = null
	if not first and pays:
		paying = payable(actor) if actor != null else (quest if quest_open() else null)
	if first:
		_met[key] = true
		lines.append_array(_lines_of(GREET, key, actor))
		var asked: QuestData = _asked_first(actor)
		if asked != null:
			lines.append_array(_offer_to(asked, key, actor))
			asked_id = asked.id
		elif quest != null and quest_done:
			lines.append_array(_lines_of(_quest_state(MET_AFTER), key, actor))
		elif quest != null:
			lines.append_array(_offer_to(quest, key, actor))
			offered_id = quest.id
	elif paying != null:
		set_done(paying.id, true)
		paid = true
		paid_id = paying.id
		lines.append_array(_lines_of(_favour_state(paying, DONE), key, actor))
		# las-nasas: the favour asked in turn now is offered right after the pay.
		var next: QuestData = asked_in_turn()
		if next != null and not has_heard(next.id, key):
			lines.append_array(_offer_to(next, key, actor))
			asked_id = next.id
	else:
		var next: QuestData = asked_in_turn()
		if next != null and not has_heard(next.id, key):
			lines.append_array(_offer_to(next, key, actor))
			asked_id = next.id
		else:
			lines.append_array(_lines_of(CHAT, key, actor))
			if next != null:
				lines.append_array(_lines_of(_favour_state(next, ACTIVE), key, actor))
			elif quest != null:
				lines.append_array(_closing(key, actor))
	if offered_id.is_empty():
		offered_id = asked_id
	return {"lines": lines, "first": first, "paid": paid, "quest": paid_id, "asked": asked_id, "offered": offered_id}


## The player `key` has now met the NPC; returns whether this was the first time. For a role that
## chooses the lines itself (the informer, the boatman).
func mark_met(key: int) -> bool:
	var first: bool = not has_met(key)
	_met[key] = true
	return first


## la-gente-distingue: the player `key`, who never talked with this companion before it came along, is still to be told
## who it is. Its first talk may be about something that cannot wait, so this is kept apart from the meeting.
func owe_introduction(key: int) -> void:
	_owed[key] = true


## la-gente-distingue: what this companion says of itself to `key` when it owes it; nothing once said, nor to a player
## alone, who took it along (the state's own condition, read for `actor`).
func introduction(key: int, actor: PlayerBody) -> Array[StringName]:
	var lines: Array[StringName] = []
	if _owed.has(key):
		lines = _lines_of(PRESENTO, key, actor)
	if not lines.is_empty():
		_owed.erase(key)
	return lines


## The ids `key` hears from the state `named` (a role's own states), by the state's pick rule;
## `actor`, when given, picks among the state's variants.
func state_lines(named: StringName, key: int, actor: PlayerBody = null) -> Array[StringName]:
	return _lines_of(named, key, actor)


## en-la-cosa: the player `key` heard the NPC shout line `index` of the state `named`. Of lines that take turns
## the shout says what Gritos picks on that player's screen, by the same rule, so the talk after it goes on
## with another one.
func heard_call(named: StringName, index: int, key: int) -> void:
	var said := ways(named)
	if index < 0 or said.size() != 1 or said[0].pick != DialogueStateData.Pick.CYCLE:
		return
	var lines: Array[DialogueLineData] = said[0].lines
	_take_turn(_next_of(lines, key, index), key)


## se-corrio-la-bola: what the NPC has to say to `actor` about what is going on: a line of the first topic, in file
## order, that holds for them and that the player `key` was not told; of a topic's ways to say it, one that they have told
## nobody in this run (la-tropa-entera: a call is read by all), and of those the one not heard yet, or heard longest ago.
## Null with nothing new. lo-que-hicimos: the topics in `aired` are left out.
## en-la-cosa: with `losses_only`, only of the topics that tell of a loss.
func fresh_news(key: int, actor: PlayerBody, aired: Array[StringName] = [], losses_only: bool = false) -> DialogueLineData:
	var best: DialogueLineData = null
	for line: DialogueLineData in news_lines():
		if (best != null and line.slot != best.slot) or aired.has(line.slot) or (losses_only and not LOSSES.has(line.slot)):
			continue
		if _told.has("%s|%d" % [line.slot, key]) or not ConditionCheck.all_hold(line.conditions, actor):
			continue
		if best == null or [_was_said(line), YaDicho.place_for(key, line.id)] < [_was_said(best), YaDicho.place_for(key, best.id)]:
			best = line
	return best


## se-corrio-la-bola: the player `key` was told the topic of `line`.
func mark_told(line: DialogueLineData, key: int) -> void:
	_told["%s|%d" % [line.slot, key]] = true
	_told["%s|%d" % [line.id, NOBODY]] = true


# la-tropa-entera: 1 when this person has said `line` in this run, to anybody; else 0.
func _was_said(line: DialogueLineData) -> int:
	return int(_told.has("%s|%d" % [line.id, NOBODY]))


## se-corrio-la-bola: the place of `line` in the state `noticias` (a call over the head names it so).
func news_index(line: DialogueLineData) -> int:
	return news_lines().find(line)


## hablando-se-entiende: what this companion says to `other` and the answer; empty when it never opens with them.
func exchange_with(other: StringName) -> Array[DialogueLineData]:
	var none: Array[DialogueLineData] = []
	var state := _state(StringName(EXCHANGE % other))
	return state.lines if state != null else none


## se-corrio-la-bola: the talk `lines` with the news for `actor` in it, if there is any: in the place of the chat, before
## what a role tells (`TELLS`), or after the greeting of somebody the NPC knows from another run. A
## stranger is introduced first, and a talk about anything else stays as it is.
func with_news(lines: Array[StringName], key: int, actor: PlayerBody) -> Array[StringName]:
	var opens := entry_of(lines[0]) if not lines.is_empty() else null
	if opens == null or actor == null:
		return lines
	var known: bool = actor.known_by.get(npc.id, 0) > 0
	# A chat with conditions is already about this very moment (the hurricane blowing).
	if not ((opens.state == CHAT and opens.conditions.is_empty()) or TELLS.has(opens.state) or (opens.state == GREET and known)):
		return lines
	var line := fresh_news(key, actor, _already_in(opens))
	if line == null:
		return lines
	mark_told(line, key)
	var out: Array[StringName] = lines.duplicate()
	var at: int = 0
	if opens.state == CHAT:
		out.remove_at(0)
	elif opens.state == GREET:
		while at < out.size() and entry_of(out[at]).state == GREET:
			at += 1
	out.insert(at, line.id)
	return out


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


## la-farera: the entry of this NPC's dialogue whose lines hold line `id` (a state's variant, with its
## choices), or null.
func entry_of(id: StringName) -> DialogueStateData:
	if dialogue == null or id.is_empty():
		return null
	for state: DialogueStateData in dialogue.states:
		if state == null:
			continue
		for found: DialogueLineData in state.lines:
			if found != null and found.id == id:
				return state
	return null


## The prompt's words in `locale`: "Hablar con Ramón", or with `give` the favour's hand-over
## ("Darle la madera a Ramón"); la-foto: `held` names which favour (the first when null: "Darle la
## foto a Ramón" for his second). The NPC's name alone when the dialogue has no such line.
func prompt_text(locale: String, give: bool = false, held: QuestData = null) -> String:
	var named: String = npc.get_display_name(locale)
	var asked: QuestData = held if held != null else quest
	var state: DialogueStateData = _state(_favour_state(asked, QUEST_PROMPT)) if give and asked != null else null
	if state == null:
		state = _state(PROMPT)
	if state == null or state.lines.is_empty():
		return named
	var form: String = DeathLines.text(state.lines[0], locale)
	return form % named if form.contains("%s") else form


## a-grito-limpio: the ways this person has to shout `named`: the entries of that state with lines, under
## the conditions of the first of them, in file order.
func ways(named: StringName) -> Array[DialogueStateData]:
	var found: Array[DialogueStateData] = []
	if dialogue == null:
		return found
	for state: DialogueStateData in dialogue.states:
		if state != null and state.state == named and not state.lines.is_empty() \
				and (found.is_empty() or state.conditions == found[0].conditions):
			found.append(state)
	return found


## The run flag set when the favour is done (the first when `of_favour` is null); empty with no
## favour.
func done_flag(of_favour: QuestData = null) -> StringName:
	var asked: QuestData = of_favour if of_favour != null else quest
	return StringName(DONE_FLAG % asked.id) if asked != null else &""


# se-corrio-la-bola: every line of the state `noticias`, in file order.
func news_lines() -> Array[DialogueLineData]:
	var state := _state(NEWS)
	return state.lines if state != null else [] as Array[DialogueLineData]


func _quest_state(form: String) -> StringName:
	return StringName(form % quest.id)


# la-foto: the state `form` of favour `of_favour` (`ramon_la_foto_done`).
func _favour_state(of_favour: QuestData, form: String) -> StringName:
	return StringName(form % of_favour.id)


# las-nasas: the offer of `of_favour` for the player `key`, who has now heard it (and so has the party).
func _offer_to(of_favour: QuestData, key: int, actor: PlayerBody) -> Array[StringName]:
	_heard["%s|%d" % [of_favour.id, key]] = true
	_asked[of_favour.id] = true
	return _lines_of(_favour_state(of_favour, OFFER), key, actor)


# las-nasas: the closing line of a talk with no favour asked in turn: the first favour's `_active` while
# it is open; once done, the `_after` of the last done favour in list order that has one, else the
# first's.
func _closing(key: int, actor: PlayerBody) -> Array[StringName]:
	if quest_open():
		return _lines_of(_quest_state(ACTIVE), key, actor)
	for at: int in range(favours.size() - 1, 0, -1):
		var each: QuestData = favours[at]
		# hasta-en-balsa: what closes a favour of another island may speak of what stands there.
		if _done.has(each.id) and not _not_here.has(each.id) and _state(_favour_state(each, AFTER), actor) != null:
			return _lines_of(_favour_state(each, AFTER), key, actor)
	return _lines_of(_quest_state(AFTER), key, actor)


# la-foto: every step's conditions of `of_favour` hold for `actor` alone.
func _holds(of_favour: QuestData, actor: PlayerBody) -> bool:
	for step: QuestStepData in of_favour.steps:
		if not ConditionCheck.all_hold(step.conditions, actor):
			return false
	return true


# la-foto: on a first meeting, the later favour whose offer plays in place of the first's: the first
# open favour after the first, in list order, that `actor` can already pay and whose `<quest>_offer`
# is written (even when they could pay the first too). Else null.
func _asked_first(actor: PlayerBody) -> QuestData:
	if actor == null:
		return null
	for each: QuestData in favours:
		if each == quest or _done.has(each.id) or not _holds(each, actor):
			continue
		if _state(_favour_state(each, OFFER), actor) != null:
			return each
	return null


# en-la-cosa: the topics a greeting already speaks of: the weather it hangs on (Papo shouts in the hurricane).
func _already_in(opens: DialogueStateData) -> Array[StringName]:
	var found: Array[StringName] = []
	if opens.state != GREET:
		return found
	for line: DialogueLineData in news_lines():
		if _weather_of(line.conditions) != &"" and _weather_of(line.conditions) == _weather_of(opens.conditions):
			found.append(line.slot)
	return found


static func _weather_of(conditions: Array[ConditionData]) -> StringName:
	for condition: ConditionData in conditions:
		if condition.kind == ConditionData.Kind.WEATHER_IS and not condition.negate:
			return condition.ref_id
	return &""


## The entry of state `named` that plays for `actor`: of those whose conditions hold for them, the
## one with the highest priority, the first in file order on a tie. An entry with no conditions
## always holds; with no actor, only those do. Null when the dialogue has no such state. nadie-empieza-de-cero: of
## the entries tied under the same conditions, the one the player `key` has not heard, or heard longest ago.
## en-la-cosa: one that hangs on having landed together and was heard in an earlier run is over.
func _state(named: StringName, actor: PlayerBody = null, key: int = 0) -> DialogueStateData:
	if dialogue == null:
		return null
	var best: DialogueStateData = null
	for state: DialogueStateData in dialogue.states:
		if state == null or state.state != named or (best != null and state.priority < best.priority):
			continue
		if best != null and state.priority == best.priority and not _fresher(state, best, key):
			continue
		if _is_over(state, key):
			continue
		if state.conditions.is_empty() or (actor != null and ConditionCheck.all_hold(state.conditions, actor)):
			best = state
	return best


# nadie-empieza-de-cero: whether `state` says to the player `key` what `best` would, in words heard less lately.
func _fresher(state: DialogueStateData, best: DialogueStateData, key: int) -> bool:
	if state.lines.is_empty() or best.lines.is_empty() or state.conditions != best.conditions:
		return false
	return YaDicho.place_for(key, state.lines[0].id) < YaDicho.place_for(key, best.lines[0].id)


# en-la-cosa: whether `state` hangs on having landed with the NPC and the player `key` heard it in a run before.
static func _is_over(state: DialogueStateData, key: int) -> bool:
	return not state.lines.is_empty() and state.conditions.any(func(each: ConditionData) -> bool:
		return each.kind == ConditionData.Kind.LANDED_WITH and not each.negate) \
			and YaDicho.place_for(key, state.lines[0].id) > 0


# en-la-cosa: how lately the player `key` heard line `id`: 0 for never, this run's after every other run's (as
# RecuerdosKeeper.said_place answers on their own machine).
func _place_of(id: StringName, key: int) -> int:
	var now: int = _turns.get("%s|%d" % [id, key], 0)
	return YaDicho.MAX_LINES + now if now > 0 else YaDicho.place_for(key, id)


# en-la-cosa: of `lines`, the one the player `key` never heard, looking from `from` on, else the one heard longest ago.
func _next_of(lines: Array[DialogueLineData], key: int, from: int = 0) -> DialogueLineData:
	var best: DialogueLineData = lines[posmod(from, lines.size())]
	for step: int in range(1, lines.size()):
		var each: DialogueLineData = lines[posmod(from + step, lines.size())]
		if _place_of(each.id, key) < _place_of(best.id, key):
			best = each
	return best


func _take_turn(line: DialogueLineData, key: int) -> void:
	var last: int = _turns.values().max() if not _turns.is_empty() else 0
	_turns["%s|%d" % [line.id, key]] = last + 1


# The ids `key` hears from the state `named`: all of a SEQUENCE in order; of a CYCLE the next
# one for that player (nadie-empieza-de-cero: the ones never heard first); of a RANDOM_ONE one picked from the run
# seed and their visit.
func _lines_of(named: StringName, key: int, actor: PlayerBody = null) -> Array[StringName]:
	var ids: Array[StringName] = []
	var state := _state(named, actor, key)
	if state == null or state.lines.is_empty():
		return ids
	if state.pick == DialogueStateData.Pick.SEQUENCE:
		for found: DialogueLineData in state.lines:
			ids.append(found.id)
		return ids
	if state.pick == DialogueStateData.Pick.CYCLE:
		var next: DialogueLineData = _next_of(state.lines, key)
		_take_turn(next, key)
		ids.append(next.id)
		return ids
	var count_key: String = "%s|%d" % [named, key]
	var visit: int = _visits.get(count_key, 0)
	_visits[count_key] = visit + 1
	ids.append(state.lines[absi(hash(Vector3i(run_seed, key, visit))) % state.lines.size()].id)
	return ids
