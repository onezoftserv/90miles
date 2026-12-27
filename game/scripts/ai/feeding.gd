class_name Feeding
extends RefCounted
## Feeding a creature what a player has in hand (sueno-acumulado, perro-flaco): the creature's
## ITEM_FED counters say what it takes (item ids or tags) and what it does then: SLEEP puts it to
## sleep for the counter's `duration_s` (shorter each time, Creature.sleep_for), anything else is
## its brain's to answer (`CreatureBrain.fed`: the stray dog follows). Pure rules the host's
## interaction and each peer's prompt both ask, so the prompt names what the host will do.
## A creature that moves and can be put to sleep takes the bait itself from a player who comes
## within the counter's radius with it in hand (`auto`: the shark that circles a swimmer); one that
## stands still is handed it with the interact button.

const PROMPT_SLEEP: StringName = &"feed_bait"
const PROMPT_FEED: StringName = &"feed_creature"
## A hand-over is refused from farther than this many tiles when the counter names no radius.
const HAND_TILES: float = 1.5


## `data`'s ITEM_FED counter that takes `item`, or null.
static func counter_for(data: CreatureData, item: ItemData) -> CreatureCounterData:
	if data == null or item == null:
		return null
	for counter: CreatureCounterData in data.counters:
		if counter == null or counter.trigger != CreatureCounterData.Trigger.ITEM_FED:
			continue
		if counter.item_ids.has(item.id):
			return counter
		for tag: DataEnums.ItemTag in counter.item_tags:
			if item.tags.has(tag):
				return counter
	return null


## The counter of `creature` that takes what `by` has in hand, or null (nothing in hand, not food
## it takes, a creature that is asleep).
static func held_counter(creature: Creature, by: Node) -> CreatureCounterData:
	if creature == null or creature.data == null or creature.asleep:
		return null
	return counter_for(creature.data, ToolVerbs.held_item(by))


## Whether `data` takes anything at all.
static func is_fed(data: CreatureData) -> bool:
	if data == null:
		return false
	for counter: CreatureCounterData in data.counters:
		if counter != null and counter.trigger == CreatureCounterData.Trigger.ITEM_FED:
			return true
	return false


static func prompt_id(counter: CreatureCounterData) -> StringName:
	return PROMPT_SLEEP if counter.response == CreatureCounterData.Response.SLEEP else PROMPT_FEED


## Host: `by` gives `creature` what they have in hand; true if it took it (one unit is used up).
static func feed(creature: Creature, by: PlayerBody) -> bool:
	var counter := held_counter(creature, by)
	if counter == null:
		return false
	var reach: float = counter.radius_tiles if counter.radius_tiles > 0.0 else HAND_TILES
	if by.global_position.distance_to(creature.global_position) > reach * CreatureNav.TILE:
		return false
	var item: ItemData = ToolVerbs.held_item(by)
	if counter.response != CreatureCounterData.Response.SLEEP:
		var haul: int = creature.haul_count
		if creature.brain == null or not creature.brain.fed(creature, by, counter):
			return false
		by.inventory.take_from_hand(ToolVerbs.held_slot(by), 1)
		# What it takes in its mouth to eat aside is seen there, not in the hand it came from.
		if creature.haul_count == haul:
			Giving.handed(by, creature.global_position, item.id, true)
		return true
	if not by.inventory.take_from_hand(ToolVerbs.held_slot(by), 1):
		return false
	Giving.handed(by, creature.global_position, item.id, true)
	creature.sleep_for(counter.duration_s)
	return true


## Host: a creature that moves takes its sleeping bait from the first player within reach who has
## it in hand; true if it did.
static func auto(creature: Creature, world: CreatureWorld) -> bool:
	if creature.asleep or creature.data.speed_tiles_s <= 0.0:
		return false
	for counter: CreatureCounterData in creature.data.counters:
		if counter == null or counter.trigger != CreatureCounterData.Trigger.ITEM_FED or counter.response != CreatureCounterData.Response.SLEEP:
			continue
		for body: PlayerBody in world.players():
			if held_counter(creature, body) == counter and feed(creature, body):
				return true
	return false
