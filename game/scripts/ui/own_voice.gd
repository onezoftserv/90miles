class_name OwnVoice
extends RefCounted
## un-texto-a-la-vez (ui-shell "Your own head waits its turn"): whether what this peer's own player has to say
## must wait. While their talk panel is open, or a bubble is already over their head, one more text is one too
## many: whatever is no danger waits (the landing's line, the weather, a harmless animal, a meter that can still
## wait), and each watch drops what is stale by then. A danger never asks. primero-lo-que-pasa: so does the storm that has
## just come in and is still to be told (HurricaneWatch.owes): what it takes is seen first. Drawing only, the same alone and with friends.

## Where the talk panel answers from (NpcTalkPanel): `session`, and `is_open()`. A group, because the panel
## knows the HUD, and the HUD the watches that ask here.
const TALK_GROUP: StringName = &"own_talk_panel"


## Whether `peer_id`'s player on this screen has a talk open, a bubble over their head or the storm before their eyes.
static func busy(session: CoopSession, peer_id: int) -> bool:
	return in_talk(session) or has_bubble(session, peer_id) or HurricaneWatch.owes(session)


## las-letras-en-su-sitio (art-pass "Thoughts wait while something hunts"): whether a thought of `peer_id`'s player must
## wait: they are busy, or something hunts them. Whoever has the news keeps it until then, as what was so when the hunt
## began may be so no more, or lie another way.
static func must_wait(session: CoopSession, peer_id: int) -> bool:
	if busy(session, peer_id):
		return true
	var player: PlayerBody = session.body(peer_id) if is_instance_valid(session) else null
	return player != null and ConditionCheck.can_speak(player) and Hunt.after(player)


## Whether somebody is talking to this screen's player on `session`'s talk panel.
static func in_talk(session: CoopSession) -> bool:
	return _open_panel(session) != null


## la-ultima-lectura: who has the word on `session`'s talk panel (an NpcData id), or "" with none open.
static func talker(session: CoopSession) -> StringName:
	var panel: Node = _open_panel(session)
	return panel.call(&"talker_id") if panel != null else &""


static func _open_panel(session: CoopSession) -> Node:
	if not is_instance_valid(session) or not session.is_inside_tree():
		return null
	for panel: Node in session.get_tree().get_nodes_in_group(TALK_GROUP):
		if panel.get(&"session") == session and bool(panel.call(&"is_open")):
			return panel
	return null


## Whether `peer_id`'s player has a bubble over their head that nobody has had time to read, or more to say after it
## (acaba-de-decirlo: from then on the next one may come).
static func has_bubble(session: CoopSession, peer_id: int) -> bool:
	var player: PlayerBody = session.body(peer_id) if is_instance_valid(session) else null
	var up := (player.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) if player != null else null) as SpeechBubble
	return up != null and not up.is_queued_for_deletion() and not (up.is_read() and up.after.is_empty())
