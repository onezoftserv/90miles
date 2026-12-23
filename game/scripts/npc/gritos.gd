class_name Gritos
extends RefCounted
## a-grito-limpio (npcs-dialogue "A shout in other words"): what this peer's screen shows when somebody
## ashore shouts. A person's talk holds a shout as one or more ways: entries of the same state under the
## same conditions, the plain one first. The way this peer's player has not read comes first, in the file's
## order, and then the one read longest ago; what is read is kept with the lines people told them
## (RecuerdosKeeper). A shout in several lines (the informer's two warnings, a quarrel) goes on in the way
## it started. A state whose lines take turns (`pick` CYCLE: a companion's hunger, a refusal) picks the
## line the same way. The host says who shouts, what and how far in; each peer picks the words for its own
## screen, so nothing more is sent. Works the same with exactly 1 player offline.

# Who shouts and what -> the way it goes on in.
var _going: Dictionary[String, int] = {}


## Line `index` (wrapping) of what `talk`'s person shouts for `named`, in this peer's own words, or null when
## they have none. It counts as read when it can be: a player away from the island sees no window.
func line(session: CoopSession, talk: NpcTalk, named: StringName, index: int) -> DialogueLineData:
	var ways: Array[DialogueStateData] = talk.ways(named) if talk != null else [] as Array[DialogueStateData]
	if ways.is_empty() or index < 0:
		return null
	var key: String = "%s/%s" % [talk.npc.id, named]
	var going: int = _going.get(key, -1)
	if going < 0 or going >= ways.size() or index % ways[going].lines.size() == 0:
		var openers: Array[StringName] = []
		for way: DialogueStateData in ways:
			openers.append(way.lines[0].id)
		going = OtrosOjos.next_of(session, openers) if ways.size() > 1 else 0
		_going[key] = going
	var said: Array[DialogueLineData] = ways[going].lines
	var at: int = index % said.size()
	if ways[going].pick == DialogueStateData.Pick.CYCLE:
		var ids: Array[StringName] = []
		for each: DialogueLineData in said:
			ids.append(each.id)
		at = OtrosOjos.next_of(session, ids, index)
	# A player away from the island reads no shout (CallWindows), so nothing counts as read.
	if is_instance_valid(session) and not session.off_island(session.multiplayer.get_unique_id()):
		OtrosOjos.keep(session, said[at].id)
	return said[at]
