class_name Conocidos
extends RefCounted
## te-conozco (endings-progression "NPC memory"): who a player has met in runs before. A profile
## counts, for each NPC that remembers (NpcData.remembers_across_runs), the finished runs in which this
## install's player met them. The counts come along like the keepsakes (`CoopSession.ask_carried`) and
## stay on the player's body on the host (`PlayerBody.known_by`), where a RETURNING condition reads
## them, so each player of a party is greeted by their own past. They choose words, never a price, a
## favour or a rule. Works the same with exactly 1 player offline.
## en-la-cosa: the finished runs that landed with them aboard come along the same way
## (`Perfil.NPC_LANDED_COUNT`, `PlayerBody.landed_with`, read by LANDED_WITH).

## The Perfil count key of an NPC.
const COUNT_KEY: String = "met_%s"
const CONTENT_TYPE: StringName = &"npcs"
## The most runs a greeting tells apart; a client's larger claim reads as this.
const MAX_TIMES: int = 99


## Whether NPC `id` remembers people from one run to the next.
static func remembers(id: StringName) -> bool:
	var npc := GameState.content.get_entry(CONTENT_TYPE, id) as NpcData
	return npc != null and npc.remembers_across_runs


## NPC id -> the runs before this one in which `perfil`'s player met them; only the ones met.
static func of_profile(perfil: Perfil) -> Dictionary[StringName, int]:
	return _counted(perfil, COUNT_KEY)


## en-la-cosa: NPC id -> the runs before this one that landed with them aboard; only the ones who did.
static func landed_of(perfil: Perfil) -> Dictionary[StringName, int]:
	return _counted(perfil, Perfil.NPC_LANDED_COUNT)


static func _counted(perfil: Perfil, key: String) -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	for id: StringName in GameState.content.list_ids(CONTENT_TYPE):
		var times: int = perfil.count_of(key % id)
		if times > 0 and remembers(id):
			found[id] = mini(times, MAX_TIMES)
	return found


## What the host keeps of a claim: `ids[i]` met in `times[i]` runs, or landed with, for NPCs that remember.
static func checked(ids: PackedStringArray, times: PackedInt32Array) -> Dictionary[StringName, int]:
	var kept: Dictionary[StringName, int] = {}
	for i: int in mini(mini(ids.size(), times.size()), GameState.content.list_ids(CONTENT_TYPE).size()):
		var id := StringName(ids[i])
		if times[i] > 0 and remembers(id):
			kept[id] = mini(times[i], MAX_TIMES)
	return kept
