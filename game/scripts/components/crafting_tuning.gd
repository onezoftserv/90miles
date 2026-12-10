class_name CraftingTuning
extends Resource
## Every number of crafting-inventory in one file (game/resources/crafting_tuning.tres), like
## SurvivalTuning. Provisional until playtests; sources: crafting-inventory spec, ITEMS.md.

## Carry limit; above 15 while swimming, energy drains x2 (swimming overload is a later change).
@export var weight_limit: float = 30.0
## Slots per player.
@export var slot_count: int = 12
## Seconds a fire burns: 12 in-game hours at 30 s each.
@export var fire_burn_s: float = 360.0
## Seconds the put-out interaction is held.
@export var fire_put_out_hold_s: float = 2.0
## fire-anywhere: a lit fire in its last this many seconds burns low and takes wood.
@export var fire_low_s: float = 60.0
## The item a low fire is fed, one unit at a time.
@export var fire_feed_item_id: StringName = &"driftwood"
## Seconds one fed unit adds.
@export var fire_feed_s: float = 90.0
## Seconds the feed interaction is held.
@export var fire_feed_hold_s: float = 1.0
## Seconds of continuous rain before a rain catcher holds a cup.
@export var rain_fill_s: float = 30.0
## Solar still: in-game hours per still cup (the still itself is a later change).
@export var still_cup_every_game_hours: float = 12.0
## Host requests (use, craft, deposit) a peer may send: a burst, then per second.
@export var action_burst: float = 10.0
@export var actions_per_s: float = 10.0
## tuning-pass-1 "Harvest holds": seconds interact is held to take a pick-up that is work to get,
## by the pick-up's set (`group`) or, first, by "group/item id" (a lobster out of its trap, rope cut
## off a trap or the empty raft, a plank dragged off the rocks). A set that is not named has no
## hold: what lies on the sand by the landing is picked up with a press.
@export var harvest_hold_s: Dictionary[String, float] = {}


## The hold of a pick-up of `item_id` in the set `group`: its "group/item id" entry, else its
## group's, else 0.
func harvest_hold(group: StringName, item_id: StringName) -> float:
	var both: String = "%s/%s" % [group, item_id]
	if harvest_hold_s.has(both):
		return maxf(harvest_hold_s[both], 0.0)
	return maxf(harvest_hold_s.get(String(group), 0.0), 0.0)
