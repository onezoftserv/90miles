class_name TradeValues
extends Resource
## trade (npcs-dialogue "Trade value"): what a unit of an item is worth to a trader when its own
## file does not say (ItemData.trade_value 0): one value per item category, so food and junk both
## count without a line in every item file. One file, game/resources/npc_trade_values.tres.
## Pure rules: the host prices with them and a client's panel shows the same numbers.

const PATH: String = "res://resources/npc_trade_values.tres"

## ItemData.Category -> the value of one unit; a category left out is worth nothing.
@export var category_values: Dictionary[ItemData.Category, int] = {}

static var _standard: TradeValues = null


## The game's table (loaded on first use, never as an exported default).
static func standard() -> TradeValues:
	if _standard == null:
		_standard = load(PATH) as TradeValues
		if _standard == null:
			_standard = TradeValues.new()
	return _standard


## What one unit of `item` is worth: its own trade value, else its category's. Nothing for an item
## that cannot be carried, for a concealed (secret) item, and for one whose own value is below 0.
func value_of(item: ItemData) -> int:
	if item == null or not item.can_pick_up or item.conceal_radius_tiles > 0.0:
		return 0
	if item.trade_value != 0:
		return maxi(item.trade_value, 0)
	return maxi(category_values.get(item.category, 0), 0)
