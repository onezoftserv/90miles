class_name FireHeat
extends RefCounted
## caldero (survival-meters "A fire at midday"): a lit fire is hot to stand by when the sun is
## already up. Host: between 10:00 and 16:00 each living player within the table's tiles of a lit
## fire gains its Calor per second, shade or no shade. A fire with no sky over it (a bare test fire)
## warms nobody.


## Host: `delta` seconds of `fire`'s heat under `climate`. Returns how many players it warmed.
static func warm(fire: Node2D, climate: ClimateState, delta: float, table: CalderoTable = null) -> int:
	if fire == null or climate == null or not climate.midday or delta <= 0.0 or not fire.is_inside_tree():
		return 0
	var numbers: CalderoTable = table if table != null else CalderoTable.standard()
	if numbers == null or numbers.noon_heat_per_s <= 0.0:
		return 0
	var reach_px: float = numbers.noon_heat_tiles * PlayerBody.TILE_SIZE
	var warmed: int = 0
	for node: Node in fire.get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var player := node as PlayerBody
		if player == null or player.multiplayer != fire.multiplayer or player.meters.dead or player.left_island:
			continue
		if player.global_position.distance_to(fire.global_position) <= reach_px:
			player.meters.add(DataEnums.Meter.HEAT, numbers.noon_heat_per_s * delta)
			warmed += 1
	return warmed
