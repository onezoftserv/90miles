class_name TradeRules
extends RefCounted
## trade (npcs-dialogue "Paying with what you hold out"): the sums of a trade. Pure: the host
## decides with them and a client's panel shows the same numbers. A price is in trade value; the
## player pays in units of the one item they hold out, rounded up, and no change is given.

## What the host answers an ask with.
enum Answer {
	OK,
	GIFT,
	NO_VALUE,
	SHORT,
	SOLD_OUT,
	NOT_NOW,
	## A favour that would give the asker nothing: they know already what it lends.
	KNOWN,
}

## The dialogue state a trader answers each `Answer` with (the trader's own lines).
const ANSWER_STATES: Dictionary[int, StringName] = {
	Answer.OK: &"trade_ok",
	Answer.GIFT: &"trade_gift",
	Answer.NO_VALUE: &"trade_no_value",
	Answer.SHORT: &"trade_short",
	Answer.SOLD_OUT: &"trade_sold_out",
}
## `Answer.KNOWN`'s state, apart: only a trader whose favour teaches or lends a recipe has its lines.
const KNOWN_STATE: StringName = &"trade_known"


## The price of an offer worth `value` to a trader `wariness` wary (0..1): value x (1 + markup x
## wariness), rounded up, never under 1.
static func price(value: int, wariness: float, markup: float) -> int:
	return maxi(ceili(float(maxi(value, 1)) * (1.0 + maxf(markup, 0.0) * clampf(wariness, 0.0, 1.0)) - 0.000001), 1)


## How many units worth `unit_value` each pay `cost`, rounded up; 0 when the unit is worth nothing.
static func units_for(cost: int, unit_value: int) -> int:
	if unit_value <= 0:
		return 0
	return maxi(ceili(float(cost) / float(unit_value) - 0.000001), 1)


## The wariness left after a gift worth `gift_value`.
static func calmed(wariness: float, gift_value: int, calm_per_value: float) -> float:
	return clampf(wariness - maxf(calm_per_value, 0.0) * float(maxi(gift_value, 0)), 0.0, 1.0)


## una-cosa-por-otra: whether `offer` gives the very thing `item_id` held out for it: two ropes for a rope.
static func is_same(offer: TradeOfferData, item_id: StringName) -> bool:
	return not offer.is_favour() and offer.item_id == item_id


## How many of `offer` the party can still take, given `sold` already; -1 for no limit.
static func left(offer: TradeOfferData, sold: int) -> int:
	return -1 if offer.stock <= 0 else maxi(offer.stock - sold, 0)
