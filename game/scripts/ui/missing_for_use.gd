class_name MissingForUse
extends RefCounted
## que-le-falta (inventory-hud "A use that wants something else names it"): what a player must still have
## in the bag before an item in hand can be used: the cup of water the sugar is stirred into, the fish
## the salt is for. Each use of the item that waits only for things from the bag gives one group; any
## group is enough. Words only: the host decides the use.

const AND: Dictionary[String, String] = {"es": " y ", "en": " and "}
const OR: Dictionary[String, String] = {"es": ", o ", "en": ", or "}


## The groups of item ids `body` lacks for the uses of `item`, in the order of its uses.
static func groups(body: PlayerBody, item: ItemData) -> Array[PackedStringArray]:
	var out: Array[PackedStringArray] = []
	if body == null or item == null:
		return out
	for use: ItemUseData in item.uses:
		var ids := PackedStringArray()
		for condition: ConditionData in use.conditions:
			if ConditionCheck.holds(condition, body):
				continue
			if condition.kind != ConditionData.Kind.HAS_ITEM or condition.negate or condition.ref_id.is_empty():
				ids.clear()
				break
			ids.append(String(condition.ref_id))
		if not ids.is_empty() and not out.has(ids):
			out.append(ids)
	return out


## Those groups in words: "chismosa seca, o madera de la costa y trapo"; empty when there is nothing to name.
static func words(body: PlayerBody, item: ItemData, locale: String) -> String:
	var tongue: String = "en" if locale.begins_with("en") else "es"
	var parts := PackedStringArray()
	for ids: PackedStringArray in groups(body, item):
		var names := PackedStringArray()
		for id: String in ids:
			var wanted: ItemData = body.inventory.item_for(StringName(id))
			var name: String = wanted.get_display_name(locale) if wanted != null else id
			names.append(name.left(1).to_lower() + name.substr(1))
		parts.append(AND[tongue].join(names))
	return OR[tongue].join(parts)
