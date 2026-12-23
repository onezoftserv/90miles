class_name YaDicho
extends RefCounted
## nadie-empieza-de-cero (npcs-dialogue "Nobody starts over"): what the people of the cays and the companions
## already told a player, in the runs before. A profile keeps the ids of the lines this install's player
## heard, the last heard at the end (`Perfil.heard_lines`); they come along like the keepsakes
## (`CoopSession.ask_carried`, as numbers) and stay on the player's body on the host
## (`PlayerBody.heard_before`), where NpcTalk starts each rotating list at a line that player has not heard,
## or at the one heard longest ago. They choose words, never a price, a favour or a rule. Works the same with
## exactly 1 player offline.

## The most lines kept: about seven runs of talk, a party's bubbles included (el-cuerpo-no-se-repite).
const MAX_LINES: int = 1000


## The number a line id travels as.
static func key_of(id: StringName) -> int:
	return String(id).hash() & 0x7fffffff


## What `perfil`'s player heard, as numbers, the last heard at the end.
static func row(perfil: Perfil) -> PackedInt32Array:
	var out := PackedInt32Array()
	for id: String in perfil.heard_lines:
		out.append(key_of(StringName(id)))
	return out


## A row as the host keeps it: each line's number -> its place, 1 for the one heard longest ago. A row
## longer than a profile keeps counts from its end.
static func places(heard: PackedInt32Array) -> Dictionary[int, int]:
	var out: Dictionary[int, int] = {}
	var kept: PackedInt32Array = heard.slice(-MAX_LINES)
	for i: int in kept.size():
		out[kept[i]] = i + 1
	return out


## The place of line `id` for the player whose body has the instance id `key` (as NpcTalk is asked): 0 when
## they never heard it, or when nobody has that id.
static func place_for(key: int, id: StringName) -> int:
	var holder: PlayerBody = instance_from_id(key) as PlayerBody if is_instance_id_valid(key) else null
	return holder.heard_before.get(key_of(id), 0) if holder != null else 0


## `lines` for that player, the ones never heard first and then the ones heard longest ago; the file's
## order among equals, so a player with nothing behind them hears the list as it is written.
static func in_order(lines: Array[DialogueLineData], key: int) -> Array[DialogueLineData]:
	var placed: Array[Vector2i] = []
	for i: int in lines.size():
		placed.append(Vector2i(place_for(key, lines[i].id), i))
	placed.sort()
	var out: Array[DialogueLineData] = []
	for each: Vector2i in placed:
		out.append(lines[each.y])
	return out
