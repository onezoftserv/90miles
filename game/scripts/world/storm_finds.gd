class_name StormFinds
extends Node
## lo-que-el-ciclon-se-lleva (weather-daynight "What the storm leaves is uncovered"): when and how what the hurricane
## leaves on its key comes to lie there. It used to be laid all at once as the storm ended, on sand that had been dry
## for a minute.
## - Host: a find goes down as the surge leaves its ring, and one farther in, where no water comes, once the sea
##   is going back and nobody has its place in view. Each once: what is taken meanwhile is not laid again. What is
##   left at the storm's end (a place somebody looked at all that time) the island lays then, thrown in by the wind.
## - Every peer: a find laid where the sea is still drawn over the sand is drawn once its edge has run off it
##   (TideCreep), and offered to this peer's own player from then on (WorldItem.is_seen). Where it lies is the host's.
## A session child under one name on every peer, gone with the island. Offline the same, with one player.

const NAME: StringName = &"StormFinds"
## Seconds between two looks at which places nobody sees.
const LOOK_EVERY_S: float = 0.5
## Half the picture, and as much more round it as a find's own picture and a camera on its way need.
const HALF_VIEW_PX: Vector2 = Vector2(320.0, 180.0)
const ROUND_IT_PX: float = 48.0
## A find is never kept out of the picture longer than this once the surge has left it.
const WAIT_MOST_S: float = 12.0
## Where the last gust throws a find in from, as seen from its place: upwind.
const BLOWN_IN_PX: Vector2 = Vector2(64.0, -24.0)

## Host: lays the storm's finds whose cell `due` (a cell, whether it is time) says; the island's.
var lay: Callable = Callable()

var _session: CoopSession = null
var _tide: TideKeeper = null
var _view: TerrainView = null
var _level: int = 0
var _highest: int = 0
var _going_back: bool = false
var _looked_s: float = 0.0
# The finds not drawn yet, by their instance ids, and for how long.
var _under: Dictionary[int, float] = {}


## Every peer: the finds of the hurricane that `tide` takes the surge of; `view` draws its ground.
static func furnish(session: CoopSession, tide: TideKeeper, view: TerrainView, with_lay: Callable) -> StormFinds:
	var finds := StormFinds.new()
	finds.name = NAME
	finds._session = session
	finds._tide = tide
	finds._view = view
	finds.lay = with_lay
	finds._level = tide.surge_level
	finds._highest = tide.surge_level
	tide.surged.connect(finds._on_surged)
	session.pickups.child_entered_tree.connect(finds._on_laid)
	session.add_child(finds)
	# Whoever joins in mid-storm has the host's pick-ups before the island that they lie on.
	for node: Node in session.pickups.get_children():
		if node is WorldItem and tide.is_surged(_cell_of(node as WorldItem)):
			finds._on_laid(node)
	return finds


# Nothing stays hidden without it.
func _exit_tree() -> void:
	for id: int in _under:
		var item := instance_from_id(id) as WorldItem
		if item != null:
			item.under_sea = false
	_under.clear()


func _process(delta: float) -> void:
	for id: int in _under.keys():
		var item := instance_from_id(id) as WorldItem
		if item == null:
			_under.erase(id)
			continue
		# What the island laid while the surge stands (a run gone on with, a friend who comes) waits for it to go.
		if _tide.is_surged(_cell_of(item)):
			continue
		_under[id] += delta
		if _under[id] >= WAIT_MOST_S or not is_under(_cell_of(item)):
			item.under_sea = false
			_under.erase(id)
	if not _going_back or _level <= 0 or not _tide.is_host():
		return
	_looked_s += delta
	if _looked_s < LOOK_EVERY_S:
		return
	_looked_s = 0.0
	lay.call(func(cell: Vector2i) -> bool: return _tide.rings.get(cell, 0) > _highest and not in_view(cell))


# The surge stands at `level` now: what it has just left is laid bare.
func _on_surged(level: int) -> void:
	var was: int = _level
	_level = level
	_highest = maxi(_highest, level)
	_going_back = level < was
	# At the storm's end the island has laid all that was left.
	if not _going_back or not _tide.is_host() or _tide.surge.gone:
		return
	lay.call(func(cell: Vector2i) -> bool:
		var ring: int = _tide.rings.get(cell, 0)
		return ring > level and ring <= was and not TerrainQuery.is_water(_tide.live.terrain_at(cell)))


## Whether `cell` was never under the surge, so nothing uncovers what is laid there.
func is_inland(cell: Vector2i) -> bool:
	return _tide.rings.get(cell, 0) > _highest


## Whether any player may have `cell` in their picture, as the host knows them: their camera follows them inside the
## island's edges, or the crab they walk as (despues-del-ciclon).
func in_view(cell: Vector2i) -> bool:
	var at: Vector2 = IslandLayout.cell_center(cell)
	for peer_id: int in _session.peer_ids():
		var body := _session.body(peer_id)
		if body == null:
			continue
		var low := Vector2(body.camera.limit_left, body.camera.limit_top) + HALF_VIEW_PX
		var high := Vector2(body.camera.limit_right, body.camera.limit_bottom) - HALF_VIEW_PX
		var middle: Vector2 = Cangrejos.figure_of(_session, peer_id).position.clamp(low, high.max(low))
		if Rect2(middle, Vector2.ZERO).grow_individual(HALF_VIEW_PX.x, HALF_VIEW_PX.y, HALF_VIEW_PX.x, HALF_VIEW_PX.y).grow(ROUND_IT_PX).has_point(at):
			return true
	return false


## Whether the sea is drawn over `cell` on this peer: it stands there, the ground without it is still being
## painted, or its edge has not run off the middle of it.
func is_under(cell: Vector2i) -> bool:
	if _tide.is_surged(cell):
		return true
	if _view == null or not is_instance_valid(_view) or _view.paint == null or TerrainQuery.is_water(_tide.live.terrain_at(cell)):
		return false
	return TerrainQuery.is_water(_view.paint.grid.terrain_at(cell)) or _view.creep.still_over(IslandLayout.cell_center(cell))


# A find that came to lie under the sea's edge: not what a player set down or laid from their hands, nor what flies there.
func _on_laid(node: Node) -> void:
	var item := node as WorldItem
	# The next island's own are laid in the frame this one goes, before this is freed.
	if item == null or not is_inside_tree() or item.set_down or item.low_hand.is_finite() or item.fly_from.is_finite():
		return
	var cell: Vector2i = _cell_of(item)
	if not _tide.rings.has(cell) or not is_under(cell):
		return
	# The island lays its own at the middle of a cell. What anybody else lets fall there is seen at once.
	if item.position != IslandLayout.cell_center(cell):
		return
	_under[item.get_instance_id()] = 0.0
	if item.is_node_ready():
		item.under_sea = true
		return
	# Its look is there once it is ready.
	item.ready.connect(func() -> void: item.under_sea = true, CONNECT_ONE_SHOT)


static func _cell_of(item: WorldItem) -> Vector2i:
	return Vector2i((item.position / float(IslandLayout.TILE)).floor())
