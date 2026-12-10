class_name Flotador
extends RefCounted
## relleno-de-goma (crossing "A tube on the body"): what a float worn on the body does. A float is
## worn while it is the item in the player's hand (the selected slot: the tube slung across the
## chest), so wearing it costs the hand and the slot, and a tube lashed to the raft as a fitting is
## not on anybody. Pure reads the host's simulation, a client's prediction and the HUD's ring all
## ask, so they agree. (Players are read through ToolVerbs, never typed as PlayerBody: the rescue
## points load this and load early.)


## The float `by` wears now, or null.
static func worn(by: Node, table: FloatTable = null) -> FloatRow:
	var item: ItemData = ToolVerbs.held_item(by)
	if item == null:
		return null
	var rows: FloatTable = table if table != null else FloatTable.standard()
	return rows.row_for(item.id) if rows != null else null


## What `by`'s own speed in water is multiplied by.
static func swim_speed_factor(by: Node, table: FloatTable = null) -> float:
	var row: FloatRow = worn(by, table)
	return row.swim_speed_factor if row != null else 1.0


## What the energy `by` pays to keep up with the vessel is multiplied by.
static func sea_drain_factor(by: Node, table: FloatTable = null) -> float:
	var row: FloatRow = worn(by, table)
	return row.sea_drain_factor if row != null else 1.0


## What the health `by` loses with no energy at sea is multiplied by.
static func drown_factor(by: Node, table: FloatTable = null) -> float:
	var row: FloatRow = worn(by, table)
	return row.drown_factor if row != null else 1.0


## What the hold that brings `swimmer` aboard (their own climb, or a teammate's pull) is multiplied by.
static func board_hold_factor(swimmer: Node, table: FloatTable = null) -> float:
	var row: FloatRow = worn(swimmer, table)
	return row.board_hold_factor if row != null else 1.0
