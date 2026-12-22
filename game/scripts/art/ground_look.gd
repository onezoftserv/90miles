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


## Ground a body can stand on.
static func is_dry(node: Node, at: Vector2) -> bool:
	var ground: DataEnums.Terrain = terrain_at(node, at)
	return not TerrainQuery.is_water(ground) and not TerrainQuery.blocks(ground)
