class_name NpcChoices
extends NpcRole
## la-farera (npcs-dialogue "Choices in a talk"): a dialogue state may end with 1-3 choices
## (DialogueStateData.choices). When a talk with a standing NPC has run to its last line on the peer
## of the player who talked, and the state entry holding that line has choices whose conditions hold
## for that player, the choice panel opens at the NPC; a pick is an ask to the host.
## - Host: notes the last line each player heard from each talk (`note_said`, every talk replaces
##   it); an ask is taken only from a player who can act, has met the NPC, stands within REACH_TILES of
##   it and whose last talk with it ended on the line asked about, for a choice of that line's entry
##   whose conditions hold for them. Then the offer is spent, the choice's effects apply to them, and
##   the NPC says the choice's next lines to them alone (which may end with choices of their own). Any
##   other ask changes nothing and is not answered.
## - The peer that talked: opens the panel (`talk_finished`). A trading NPC keeps its trade panel.
## Works the same with exactly one player offline: the ask is a local call.

## Host: a pick was taken (tests and the panel's owner may listen).
signal picked(npc_id: StringName, choice_id: StringName)

const NODE_NAME: StringName = &"Choices"
## How near the NPC the player must stand to answer (the talk panel's own reach).
const REACH_TILES: float = 3.0
## At most this many choices show.
const MAX_CHOICES: int = 3
## A sanity bound on a client's message.
const MAX_ID_LENGTH: int = 64

## This peer's choice panel, or null before `open` and after the HUD goes.
var panel: ChoicePanel
# Host: peer id -> {npc: StringName, line: StringName}, the last line that peer's player heard from
# their last talk with an NPC.
var _offered: Dictionary[int, Dictionary] = {}


func node_name() -> StringName:
	return NODE_NAME


func open(hud: RunHud) -> void:
	panel = ChoicePanel.new()
	panel.choices = self
	hud.add_child(panel)
	panel.bind(keeper.session, hud)
	panel.opened.connect(func() -> void: hud.list_open = true)
	panel.closed.connect(func() -> void: hud.list_open = false)


## Host: NPC `id` is about to say `lines` to `player` (a talk, or a choice's next lines); the last of
## them is what a choice may answer. No lines forget the offer.
func note_said(player: PlayerBody, id: StringName, lines: Array[StringName]) -> void:
	if not is_host() or player == null:
		return
	var peer: int = session().peer_of(player)
	if lines.is_empty():
		_offered.erase(peer)
	else:
		_offered[peer] = {"npc": id, "line": lines[lines.size() - 1]}


## Host: the line the player of `peer` may answer now, as {npc, line}, or {}.
func offer_of(peer: int) -> Dictionary:
	return _offered.get(peer, {})


## The choices of the entry holding line `line_id` of `talk`'s dialogue whose conditions hold for
## `player`, at most MAX_CHOICES, in their order; none with no player.
static func offered(talk: NpcTalk, line_id: StringName, player: PlayerBody) -> Array[ChoiceData]:
	var found: Array[ChoiceData] = []
	var entry := talk.entry_of(line_id) if talk != null else null
	if entry == null or player == null:
		return found
	for choice: ChoiceData in entry.choices:
		if found.size() >= MAX_CHOICES:
			break
		if choice != null and not choice.id.is_empty() and ConditionCheck.all_hold(choice.conditions, player):
			found.append(choice)
	return found


## The choice `choice_id` of the entry holding line `line_id` of `talk`'s dialogue, or null.
static func choice_of(talk: NpcTalk, line_id: StringName, choice_id: StringName) -> ChoiceData:
	var entry := talk.entry_of(line_id) if talk != null else null
	if entry == null or choice_id.is_empty():
		return null
	for choice: ChoiceData in entry.choices:
		if choice != null and choice.id == choice_id:
			return choice
	return null


# The talk with NPC `id` this peer's player had ran to its end: its last line's choices open.
func talk_finished(id: StringName) -> void:
	if panel == null or not is_instance_valid(panel) or TraderData.of(id) != null:
		return
	var talk := keeper.talk_of(id)
	var npc_body := keeper.body_of(id)
	if talk == null or npc_body == null or keeper.last_heard.is_empty():
		return
	var line_id: StringName = keeper.last_heard[keeper.last_heard.size() - 1]
	var shown: Array[ChoiceData] = offered(talk, line_id, session().body(session().multiplayer.get_unique_id()))
	if not shown.is_empty():
		panel.show_for(talk.npc, line_id, shown, npc_body)


## This peer's player picks choice `choice_id` of line `line_id` of NPC `id`'s talk.
func send_ask(id: StringName, line_id: StringName, choice_id: StringName) -> void:
	ask.rpc_id(CoopSession.HOST_ID, String(id), String(line_id), String(choice_id))


## Host, from any peer: its player picks choice `choice` of line `line` of NPC `npc_id`'s talk.
@rpc("any_peer", "call_local", "reliable")
func ask(npc_id: String, line: String, choice: String) -> void:
	if not multiplayer.is_server():
		return
	if npc_id.length() > MAX_ID_LENGTH or line.length() > MAX_ID_LENGTH or choice.length() > MAX_ID_LENGTH:
		return
	decide(_sender(), StringName(npc_id), StringName(line), StringName(choice))


## Host: the whole pick of the player of `peer` (see the class comment). Returns whether it was taken.
func decide(peer: int, id: StringName, line_id: StringName, choice_id: StringName) -> bool:
	var offer: Dictionary = _offered.get(peer, {})
	if offer.is_empty() or offer["npc"] != id or offer["line"] != line_id:
		return false
	var talk := keeper.talk_of(id)
	var npc_body := keeper.body_of(id)
	var player := session().body(peer)
	if talk == null or npc_body == null or not NpcRole.can_act(player) or not talk.has_met(player.get_instance_id()):
		return false
	if player.global_position.distance_to(npc_body.global_position) > REACH_TILES * IslandLayout.TILE:
		return false
	var choice := choice_of(talk, line_id, choice_id)
	if choice == null or not ConditionCheck.all_hold(choice.conditions, player):
		return false
	_offered.erase(peer)
	for effect: EffectData in choice.effects:
		# vente-conmigo: "Vente conmigo" is the companion keeper's, from where the NPC stands.
		if effect != null and effect.kind == EffectData.Kind.JOIN_PARTY:
			keeper.companions.join_later(effect.ref_id if not effect.ref_id.is_empty() else id, npc_body.position)
			continue
		EffectApplier.apply(effect, player, player)
	picked.emit(id, choice_id)
	if not choice.next_state.is_empty():
		var lines: Array[StringName] = talk.state_lines(choice.next_state, player.get_instance_id(), player)
		note_said(player, id, lines)
		keeper.say_to(player, id, lines, false)
	return true
