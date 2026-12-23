class_name PersonVoice
extends RefCounted
## la-gente-tambien (art-pass "Whoever talks moves their hands"): when the figure of somebody who is no
## player is talking, from what this peer already shows: a bubble over it, its words coming out in the talk
## panel, a call in the HUD's call windows. Static; drawing only.


## Whether `figure`, NPC `id`, talks now: it has a bubble, or the talk panel of `keeper` (an NpcKeeper, or
## null) is saying its words.
static func talks(figure: Node, id: StringName, keeper: Node) -> bool:
	if figure.has_node(NodePath(CoopSession.BUBBLE_NAME)):
		return true
	# The keeper by what it has, never by its class: the scenes that ask load nothing of the run's keepers.
	var panel: Variant = keeper.get(&"panel") if keeper != null and not id.is_empty() else null
	return is_instance_valid(panel) and (panel as Node).call(&"talking_id") == id


## Calls `speak` with the words of every call out loud that `figure` makes in its session.
static func hear_calls(figure: Node2D, speak: Callable) -> void:
	var session := CoopSession.of(figure)
	if session == null:
		return
	var heard := func(speaker: Node2D, text: String) -> void:
		if speaker == figure:
			speak.call(text)
	session.call_shown.connect(heard)
	figure.tree_exited.connect(func() -> void:
		if is_instance_valid(session) and session.call_shown.is_connected(heard):
			session.call_shown.disconnect(heard), CONNECT_ONE_SHOT)
