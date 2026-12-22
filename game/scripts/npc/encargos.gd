class_name Encargos
extends RefCounted
## lo-que-me-pidieron (npcs-dialogue "What people asked, in the libreta"): what this peer's player was
## asked for and can still do something about, as lines for the libreta page. Read from what this peer
## already has (NpcKeeper's talks, the offers its player heard, who stands here and who travels along);
## changes nothing and sends nothing. Ashore only:
## - each favour whose offer this player heard, open, while the NPC stands on this island or travels with
##   the party, and only where the island has what it asks for: its step's journal text, with have/need
##   when it asks for one item;
## - a favour taken by hand (no `_active` lines: Ramón's photo) once the player carries what it wants and
##   has met the NPC, wherever they are;
## - a companion's status that things cure (Dayana's ankle), with have/need of each.
## The same with exactly 1 player, offline.

const COUNT: String = "%s %d/%d."


static func lines(keeper: NpcKeeper, player: PlayerBody, text: HudText, locale: String) -> PackedStringArray:
	var shown := PackedStringArray()
	if keeper == null or player == null or keeper.session.off_island(keeper.session.peer_of(player)):
		return shown
	for id: StringName in keeper.talks:
		var talk: NpcTalk = keeper.talks[id]
		for favour: QuestData in talk.favours:
			if talk.is_done(favour.id) or not talk.has_offer(favour):
				continue
			if not _to_do(keeper, talk, favour, player):
				continue
			for step: QuestStepData in favour.steps:
				shown.append(step_line(step, player, locale))
	shown.append_array(_cures(keeper, player, text, locale))
	return shown


## "Llévale a Ramón 2 de madera de la costa. 1/2." (the count only for a step that asks for one item).
static func step_line(step: QuestStepData, player: PlayerBody, locale: String) -> String:
	var words: String = step.description_en if locale.begins_with("en") and not step.description_en.is_empty() else step.description_es
	if step.conditions.size() != 1 or step.conditions[0] == null or step.conditions[0].kind != ConditionData.Kind.HAS_ITEM:
		return words
	var need: int = maxi(1, roundi(step.conditions[0].amount))
	return COUNT % [words, mini(player.inventory.count_id(step.conditions[0].ref_id), need), need]


static func _to_do(keeper: NpcKeeper, talk: NpcTalk, favour: QuestData, player: PlayerBody) -> bool:
	if not talk.is_reminded(favour):
		return keeper.met(talk.npc.id) and talk.payable(player) == favour
	if not keeper.offers_heard.has(favour.id) or talk.is_not_here(favour.id):
		return false
	return keeper.body_of(talk.npc.id) != null or keeper.companions.body_of(talk.npc.id) != null


static func _cures(keeper: NpcKeeper, player: PlayerBody, text: HudText, locale: String) -> PackedStringArray:
	var shown := PackedStringArray()
	for id: StringName in keeper.companions.members:
		var npc: NpcData = keeper.companions.members[id].npc
		var body := keeper.companions.body_of(id)
		if npc == null or npc.companion == null or body == null or not body.alive:
			continue
		for status: CompanionStatusData in CompanionNeed.active_statuses(CompanionState.of_node(body), npc.companion):
			if status.cure_item_ids.is_empty():
				continue
			var counts := PackedStringArray()
			for item_id: StringName in status.cure_item_ids:
				counts.append(text.line(&"carried", locale) % [mini(player.inventory.count_id(item_id), 1), 1, HudText.item_name(item_id, locale)])
			shown.append(text.line(&"errand_cure", locale) % [npc.get_display_name(locale), _name_of(status, locale).to_lower(), ", ".join(counts)])
	return shown


static func _name_of(status: CompanionStatusData, locale: String) -> String:
	return status.name_en if locale.begins_with("en") and not status.name_en.is_empty() else status.name_es
