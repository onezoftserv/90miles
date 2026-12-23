class_name GroundLook
extends RefCounted
## la-gente-tambien: what the ground is at a drawn place, asked by the looks that wade, swim or haul a boat
## over it. Every peer has the island's terrain, so all of them draw the same. In a rig with no session every
## place is dry beach.


static func terrain_at(node: Node, at: Vector2) -> DataEnums.Terrain:
	var session := CoopSession.of(node)
	if session == null or session.terrain == null:
		return DataEnums.Terrain.BEACH
	return session.terrain.terrain_at(Vector2i((session.to_local(at) / IslandLayout.TILE).floor()))


static func is_water(node: Node, at: Vector2) -> bool:
	return TerrainQuery.is_water(terrain_at(node, at))


## How many px lower than on dry ground a body at `at` is drawn: 0 out of the water, WaterTuning.SWIM_SINK where it
## swims; a player who wades beside it stands as deep.
static func sink_at(node: Node, at: Vector2) -> int:
	var session := CoopSession.of(node)
	if session == null or session.terrain == null:
		return 0
	return WadeDepth.sink_at(session.terrain, session.to_local(at), WaterTuning.standard())


## Ground a body can stand on.
static func is_dry(node: Node, at: Vector2) -> bool:
	var ground: DataEnums.Terrain = terrain_at(node, at)
	return not TerrainQuery.is_water(ground) and not TerrainQuery.blocks(ground)
