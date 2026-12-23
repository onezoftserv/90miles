class_name ItemCardTuning
extends Resource
## item-card: the item card's size, limits and words, saved as res://resources/item_card_tuning.tres.
## Drawing only: nothing here is read by the simulation. Each words entry is (Spanish, English).

const STANDARD_PATH: String = "res://resources/item_card_tuning.tres"
const WORDS: Array[StringName] = [&"weight_one", &"weight_stack", &"stack", &"uses_left", &"use", &"use_other", &"use_needs", &"good_for", &"cooks", &"dries", &"in_hand", &"fuel", &"makes", &"spoils", &"spoils_left", &"turning", &"rotten", &"on_pickup", &"hint", &"minutes", &"seconds", &"hit", &"hit_unaware", &"hit_reach", &"hit_bleeds"]

@export_group("Layout")
## The card's width, and the y its bottom edge sits on: above the notice row, clear of the meters.
@export var width_px: float = 268.0
@export var bottom_y: float = 304.0
## Pixels between the card's frame and its rows, and one row's height.
@export var pad_px: float = 6.0
@export var row_px: float = 10.0
## la-ficha-en-grande: the same with large letters: a wider card and a bottom above the notice row where
## it stands then.
@export var large_width_px: float = 364.0
@export var large_bottom_y: float = 290.0
## con-su-dibujo: the first `head_rows` rows (the name and the weight) stand beside the item's picture, in a slot
## `picture_px` wide with `picture_gap_px` after it, over a rule in `rule_gap_px` of room.
@export var head_rows: int = 2
@export var picture_px: float = 20.0
@export var picture_gap_px: float = 5.0
@export var rule_gap_px: float = 5.0
## The most rows the card shows; what does not fit is left out, last rows first.
@export var max_rows: int = 16

@export_group("Content")
## The most uses listed, the most recipe names in "Pa' hacer", and the most rows of the description.
## la-ficha-entera: the description takes what the rows above it leave, up to this many.
@export var max_uses: int = 3
@export var max_recipes: int = 3
@export var description_rows: int = 12
## The ItemData field names read for the seconds an item takes to spoil; the first one found above
## 0 is shown. A field no item has yet (another change's) is simply not shown.
@export var spoil_fields: Array[StringName] = [&"spoil_s"]
## The InventorySlot field names read for the seconds a held stack has left, the same way.
@export var spoil_left_fields: Array[StringName] = [&"spoil_left_s"]
## What a tag costs or brings, shown as a warning row: only tags the simulation acts on.
@export var tag_notes: Dictionary[DataEnums.ItemTag, PackedStringArray] = {}
## What a tool in hand does to each kind of target (ToolVerb.target_kind), as a short phrase.
@export var tool_kind_words: Dictionary[StringName, PackedStringArray] = {}
@export var words: Dictionary[StringName, PackedStringArray] = {}


func word(key: StringName, locale: String = Habla.locale) -> String:
	return HudText.pick(words.get(key, PackedStringArray()), locale)


func tag_note(tag: DataEnums.ItemTag, locale: String = Habla.locale) -> String:
	return HudText.pick(tag_notes.get(tag, PackedStringArray()), locale)


func tool_kind_word(kind: StringName, locale: String = Habla.locale) -> String:
	return HudText.pick(tool_kind_words.get(kind, PackedStringArray()), locale)


## The room one row's words have now, in pixels.
func row_width() -> float:
	return (large_width_px if Letra.is_large() else width_px) - 2.0 * pad_px


## con-su-dibujo: the same for a row beside the picture.
func head_width() -> float:
	return row_width() - picture_px - picture_gap_px


## Where row `index` stands in the card, and how wide it is.
func row_rect(index: int) -> Rect2:
	var beside: bool = index < head_rows
	var left: float = pad_px + (picture_px + picture_gap_px if beside else 0.0)
	return Rect2(left, pad_px + index * row_height() + (0.0 if beside else rule_gap_px), head_width() if beside else row_width(), row_height())


## Where the picture's slot stands: beside the name and the weight, in the middle of the two.
func picture_rect() -> Rect2:
	return Rect2(pad_px, pad_px + floorf((head_rows * row_height() - picture_px) / 2.0), picture_px, picture_px)


## The height of a row now.
func row_height() -> float:
	return Letra.list_row_px() if Letra.is_large() else row_px


## Where a card of `rows` rows sits, in a view this wide: centred, its bottom over the notice row.
func rect(rows: int, view_width: float) -> Rect2:
	var wide: float = large_width_px if Letra.is_large() else width_px
	var tall: float = rows * row_height() + 2.0 * pad_px + Letra.tail_px() + (rule_gap_px if rows > head_rows else 0.0)
	return Rect2(floorf((view_width - wide) / 2.0), (large_bottom_y if Letra.is_large() else bottom_y) - tall, wide, tall)


## What is wrong with the table, one line each; empty when it is sound.
func problems() -> PackedStringArray:
	var found: PackedStringArray = []
	for key: StringName in WORDS:
		var pair: PackedStringArray = words.get(key, PackedStringArray())
		if pair.size() != 2 or pair[0].is_empty() or pair[1].is_empty():
			found.append("words[%s] needs Spanish and English" % key)
	for tag: DataEnums.ItemTag in tag_notes:
		if tag_notes[tag].size() != 2:
			found.append("tag_notes[%d] needs Spanish and English" % tag)
	for kind: StringName in tool_kind_words:
		if tool_kind_words[kind].size() != 2:
			found.append("tool_kind_words[%s] needs Spanish and English" % kind)
	if max_rows < 2 or row_width() < 128.0:
		found.append("the card is too small to read")
	return found
