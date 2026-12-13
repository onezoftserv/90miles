class_name PlantLook
extends Resource
## fruta-roja (crafting-inventory "The run's looks"): one look of the identify game, what an unknown
## plant shows until its party names it: an id, a name in each language and a 16x16 icon. The looks
## live in IdentifyTuning, one pool per identify group.

@export var id: StringName = &""
@export var group: ItemData.IdentifyGroup = ItemData.IdentifyGroup.FRUTA
@export var name_es: String = ""
@export var name_en: String = ""
## 16x16 icon, outlined like an item icon.
@export var sprite: Texture2D = null


## The name a player reads. English falls back to Spanish when it is empty.
func get_display_name(locale: String = Habla.locale) -> String:
	if locale.begins_with("en") and not name_en.is_empty():
		return name_en
	return name_es
