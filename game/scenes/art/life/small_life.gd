class_name SmallLife
extends Node2D
## la-tierra-viva: what is always gently alive on an island besides its gulls and crabs: fish in the
## shallows, a butterfly or a dragonfly by day, cocuyos by night, a flock that passes over. The `SmallLife`
## child of sandbar_island.tscn (`art_view`, on every peer); its parts are the LifePart nodes under it.
## It lays them out when the island changes, from the island as it was drawn (the same on every peer), and
## each frame tells them what they answer to: the view, the players, the lit fires, the hour, the weather.
## It reads and never writes, and never looks at a creature, so nothing here gives a hidden one away. Like
## WildlifeView it reads its parent by its fields: the island's scene holds this script.

const PLAYER_GROUP: StringName = &"players"
const FIRE_GROUP: StringName = &"lit_fires"

@export var tuning: SmallLifeTuning = null

## Defaults to the game's one sky.
var sky: WorldSky = null
var seen: LifeSeen = LifeSeen.new()
var parts: Array[LifePart] = []

var _laid_for: IslandLayout = null


func _init() -> void:
	add_to_group(&"art_view")


func _ready() -> void:
	if tuning == null:
		tuning = SmallLifeTuning.standard()
	if sky == null:
		sky = WeatherManager.sky
	for node: Node in find_children("*", "Node2D", true, false):
		var part := node as LifePart
		if part != null:
			part.tuning = tuning
			part.add_to_group(&"art_view")
			parts.append(part)


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	var fresh: bool = _follow()
	if _laid_for == null:
		return
	_look()
	# The camera is out at sea on a crossing: nothing of the island goes along with it.
	visible = seen.view.intersects(Rect2(Vector2.ZERO, Vector2(_laid_for.size) * LifeGround.TILE))
	for part: LifePart in parts:
		if fresh:
			part.settle(seen)
		if visible:
			part.tick(delta, seen)


# Lays the parts out once the island is another one and its ground has been painted.
func _follow() -> bool:
	var source: Node = get_parent()
	var built := source.get(&"built") as IslandLayout if source != null else null
	if built == _laid_for:
		return false
	var ground: LifeGround = null
	if built != null:
		var view := source.get_node_or_null(^"Terrain") as TerrainView
		if view == null or view.paint == null:
			return false
		ground = LifeGround.of(built, view.paint)
	_laid_for = built
	for part: LifePart in parts:
		part.lay(ground)
	return built != null


func _look() -> void:
	var port: Viewport = get_viewport()
	seen.view = (get_global_transform().affine_inverse() * port.get_canvas_transform().affine_inverse()) * port.get_visible_rect()
	seen.ground = get_parent().get(&"terrain") as GridTerrain
	seen.players = _places(PLAYER_GROUP)
	seen.fires = _places(FIRE_GROUP)
	seen.still = HurtCues.reduce_flashes
	if sky != null:
		seen.phase = sky.clock.phase()
		seen.time_s = sky.clock.time_of_day_s
		seen.weather = sky.weather
		seen.rough = LifeSeen.is_rough(sky.weather)


func _places(group: StringName) -> PackedVector2Array:
	var found := PackedVector2Array()
	for node: Node in get_tree().get_nodes_in_group(group):
		var player := node as PlayerBody
		if player != null and (player.left_island or player.taken):
			# Away with the squad or already at sea: their body only stays where it was.
			continue
		if node is Node2D:
			found.append(to_local((node as Node2D).global_position))
	return found
