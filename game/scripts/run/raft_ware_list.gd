class_name RaftWareList
extends Resource
## la-balsa-con-nombre: what the raft's page sells, saved as game/resources/raft_wares.tres: the names and the
## things that fly, in the order the page lists them. A new one is an entry here; no script changes.

@export var names: Array[RaftWare] = []
@export var flags: Array[RaftWare] = []


## Every ware, the names first.
func all() -> Array[RaftWare]:
	var wares: Array[RaftWare] = []
	wares.append_array(names)
	wares.append_array(flags)
	return wares


## What is wrong with the list; nothing when it can be sold.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	var seen: Dictionary[StringName, bool] = {}
	for ware: RaftWare in all():
		if ware == null or ware.id.is_empty() or ware.cost <= 0:
			found.append("an entry has no id or no price")
			continue
		if seen.has(ware.id):
			found.append("%s is there twice" % ware.id)
		seen[ware.id] = true
		for text: String in [ware.name_es, ware.name_en, ware.line_es, ware.line_en] as Array[String]:
			if text.is_empty():
				found.append("%s lacks a word in one language" % ware.id)
		if names.has(ware) != ware.is_name() or names.has(ware) == ware.gloss_en.is_empty():
			found.append("%s is neither a name with its gloss nor something with a look" % ware.id)
	return found
