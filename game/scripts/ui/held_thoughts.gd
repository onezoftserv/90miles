class_name HeldThoughts
extends Node
## las-letras-en-su-sitio (art-pass "Thoughts wait while something hunts"): what a player would think aloud in their turn
## (CoopSession.say_in_turn) while something hunts them: it waits here, not seen, not heard and with no talking
## gesture, until the hunt is over and nobody is talking to them (OwnVoice), as long as a line waits for the one before
## it (SpeechBubble.WAIT_MAX_S). A child of whoever thinks it. primero-lo-que-pasa: so does what they had to say as the
## storm came in, until the storm's own line is said; of that, what warns waits for no hunt.

const NODE_NAME: StringName = &"HeldThoughts"

var lines: Array[SpeechBubble.Waiting] = []


## The thoughts that wait with `speaker`, or null; `make` puts the node there.
static func of(speaker: Node2D, make: bool = false) -> HeldThoughts:
	var held := speaker.get_node_or_null(NodePath(NODE_NAME)) as HeldThoughts
	if held == null and make:
		held = HeldThoughts.new()
		held.name = NODE_NAME
		speaker.add_child(held)
	return held


func _process(delta: float) -> void:
	step(EarClock.s(delta))


## `delta` seconds of the player's own time.
func step(delta: float) -> void:
	for line: SpeechBubble.Waiting in lines:
		line.left_s -= delta
	lines = lines.filter(func(line: SpeechBubble.Waiting) -> bool: return line.left_s > 0.0)
	var speaker := get_parent() as PlayerBody
	var session := CoopSession.of(self)
	if lines.is_empty() or speaker == null or session == null or not ConditionCheck.can_speak(speaker):
		_go()
	elif not OwnVoice.in_talk(session) and not HurricaneWatch.owes(session):
		var told: Array[SpeechBubble.Waiting] = lines
		if Hunt.after(speaker):
			told = lines.filter(func(line: SpeechBubble.Waiting) -> bool: return line.warns)
			lines = lines.filter(func(line: SpeechBubble.Waiting) -> bool: return not line.warns)
		else:
			_go()
		if not told.is_empty():
			session.say_waiting(speaker, told)


# Out of the tree at once: another line may come in this same frame.
func _go() -> void:
	lines = []
	get_parent().remove_child(self)
	queue_free()
