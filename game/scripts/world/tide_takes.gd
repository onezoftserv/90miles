class_name TideTakes
extends Node
## la-mar-llega-primero (art-pass "The sea takes what it reaches"): what lies on the sand that a rising sea takes goes
## under as the drawn edge of the water gets to it, a few steps down, instead of being gone from dry sand or lying on
## the open sea until it is gone. The mirror of StormFinds, on every island: the surge, the king tide, and the catch
## that the high tide takes back from a pool.
## - What the sea takes is the TideKeeper's (`is_taking`), the same on every peer; the host's spawner takes it off for
##   good a moment later. Each peer draws it by its own edge (TerrainView.is_sea_over), so nothing is sent.
## - Until it has gone under it is seen, and offered to this peer's own player (WorldItem.is_seen); then neither.
##   What the host does not take after all (a turn that never comes) is seen again.
## - A lamp or a torch that burns there goes out with its first step down (WorldItem.in_sea, LightSpot.drowned).
## - hasta-el-borde: asked for the thing's own place, wherever in its cell it lies, once it has come down there.
## Drawing only. A session child under one name on every peer, gone with the island. Offline the same, with one player.

const NAME: StringName = &"TideTakes"
## Seconds each step down shows (WorldItemLook.SUNK_SHARES).
const STEP_S: float = 0.15

var _session: CoopSession = null
var _tide: TideKeeper = null
var _view: TerrainView = null
# The pick-ups the edge has got to, by their instance ids, and how long ago.
var _under: Dictionary[int, float] = {}


## Every peer: what `tide` takes from the ground that `view` draws.
static func furnish(session: CoopSession, tide: TideKeeper, view: TerrainView) -> TideTakes:
	var takes := TideTakes.new()
	takes.name = NAME
	takes._session = session
	takes._tide = tide
	takes._view = view
	session.add_child(takes)
	return takes


## The one of `session`'s island, or null.
static func of(session: CoopSession) -> TideTakes:
	return session.get_node_or_null(NodePath(NAME)) as TideTakes if session != null else null


## Whether the sea is drawn over the ground at `point` (session space) on this peer.
func is_over(point: Vector2) -> bool:
	return is_instance_valid(_view) and _view.is_sea_over(point)


# Nothing stays under without it.
func _exit_tree() -> void:
	for id: int in _under:
		var item := instance_from_id(id) as WorldItem
		if item != null:
			_draw_down(item, 0.0)
	_under.clear()


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	if _under.is_empty() and not _tide.is_taking_any():
		return
	var still: Dictionary[int, float] = {}
	for node: Node in _session.pickups.get_children():
		var item := node as WorldItem
		if item == null or item.is_queued_for_deletion():
			continue
		var id: int = item.get_instance_id()
		if not _tide.is_taking(item):
			if _under.has(id):
				_draw_down(item, 0.0)
			continue
		if _under.has(id):
			still[id] = _under[id] + delta
		elif item.fly_left_s > 0.0:
			# hasta-el-borde: on its way from a hand or a blow it is over the water, and may not be out of the hand yet.
			continue
		elif not item.under_sea and (is_over(item.position) or _tide.pools.has(CreatureNav.cell_of(item.position))):
			# A pool is water already: what is in it goes as the tide turns.
			still[id] = 0.0
		else:
			continue
		_draw_down(item, still[id] + STEP_S)
	_under = still


# `item` as it is `down_s` into going under: a step each STEP_S, and out of sight after the last; 0: whole.
func _draw_down(item: WorldItem, down_s: float) -> void:
	var down: int = floori(down_s / STEP_S)
	item.under_sea = down > WorldItemLook.SUNK_SHARES.size()
	# A run with its art stripped has no look.
	if is_instance_valid(item.look):
		item.look.set(&"sunk", 0 if item.under_sea else down)
