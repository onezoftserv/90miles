class_name TradeOfferData
extends Resource
## trade (npcs-dialogue "Traders"): one thing a trader swaps, embedded in TraderData.offers. Either
## goods (`item_id` and `count`) or a favour (`effects`, applied to the buyer, named by `name_es`).

## Unique within the trader.
@export var id: StringName = &""
## The goods; empty for a favour.
@export var item_id: StringName = &""
@export var count: int = 1
## A favour: applied to the player who pays (a hot meal, a coffee).
@export var effects: Array[EffectData] = []
## The row's words for a favour ("Un plato caliente"); goods use the item's name.
@export var name_es: String = ""
@export var name_en: String = ""
## con-su-dibujo: a favour's picture in the trade panel; goods show their item's.
@export var icon: Texture2D
## The price in trade value, before the trader's wariness.
@export var value: int = 1
## How many times the party can take it in a run; 0 means no limit.
@export var stock: int = 0


func is_favour() -> bool:
	return item_id.is_empty()


## The row's name in `locale`: the favour's words, or the item's name.
func display_name(locale: String = Habla.locale) -> String:
	if is_favour():
		return name_en if locale.begins_with("en") and not name_en.is_empty() else name_es
	return HudText.item_name(item_id, locale)
