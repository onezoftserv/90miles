class_name StormToll
extends RefCounted
## lo-que-se-llevo-el-ciclon (ui-shell "The hurricane says what it took"): the hurricane smashes a raft that is not
## tied down, works a tied one loose and tears up what was out making water, all on the frame it comes in and with
## the screen full of rain; whoever looked away found a building site where their raft had been. This says each
## once, when the notice row is free. It reads what stands on the island before and after, the same on every peer.

const TOOK_KEY: StringName = &"storm_took_raft"
const SHOOK_KEY: StringName = &"storm_shook_raft"
const GEAR_KEY: StringName = &"storm_took_gear"
## Seconds after it comes in before what stands is counted: a client hears of it from the host.
const SETTLE_S: float = 1.0

## The lines waiting to be said, oldest first: [key, the points the raft lost or 0].
var due: Array[Array] = []

# Whether the storm was still to come on the last frame, and what stood then.
var _coming: bool = false
var _blown_s: float = 0.0
var _had_raft: bool = false
var _points: float = 0.0
var _gear: int = 0


## One frame of `delta` seconds on `session`'s island, for `peer`.
func step(delta: float, session: CoopSession, peer: int) -> void:
	var keeper := HurricaneKeeper.of(session)
	if keeper == null or session.off_island(peer):
		_coming = false
		due.clear()
		return
	var raft := session.get_node_or_null(NodePath(RaftChip.RAFT_NAME)) as Raft
	if not keeper.has_broken():
		# uno-pa-cada-uno: a client's sky may blow before the host's word breaks anything here.
		_coming = keeper.is_warned() or (_coming and keeper.is_blowing())
		_blown_s = 0.0
		_had_raft = raft != null
		_points = raft.integrity if raft != null else 0.0
		_gear = _gear_standing(session)
		return
	if not _coming:
		return
	_blown_s += delta
	if _blown_s < SETTLE_S:
		return
	_coming = false
	if _had_raft and raft == null:
		due.append([TOOK_KEY, 0])
	elif _had_raft and ceili(raft.integrity) < ceili(_points):
		# The same rounding as the chip's two numbers, so the player's own sum comes out.
		due.append([SHOOK_KEY, ceili(_points) - ceili(raft.integrity)])
	if _gear_standing(session) < _gear:
		due.append([GEAR_KEY, 0])


## Says the next line on `notice` if there is one and nothing else is on the row or waits for it.
func say(notice: HudNotice, text: HudText, locale: String) -> bool:
	if due.is_empty() or not notice.shown_text().is_empty() or not notice.waiting_text().is_empty():
		return false
	var next: Array = due.pop_front()
	var line: String = text.line(next[0], locale)
	notice.show_line(line % next[1] if next[1] > 0 else line, HudNotice.AUTO_S, HudNotice.Priority.ALERT)
	return true


# The solar stills and rain catchers standing on `session`'s island.
static func _gear_standing(session: CoopSession) -> int:
	var standing: int = 0
	for group: StringName in [SolarStill.GROUP, RainCatcher.GROUP]:
		for node: Node in session.get_tree().get_nodes_in_group(group):
			if session.is_ancestor_of(node) and not node.is_queued_for_deletion():
				standing += 1
	return standing
