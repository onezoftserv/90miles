class_name Anima
extends RefCounted
## anima (coop-networking "Ánima"): what a dead co-op player may still do for the living, decided
## on the host. A dead player asks (CoopSession.request_anima) to point at a spot, to warn of a
## threat near it, or to nudge a small loose item by it; the host checks who asks, where, and how
## long ago they last did it, does the little there is to do, and tells every peer what to draw
## (CoopSession.show_anima). Nothing here harms, blocks or takes: a point is a mark, a warning is a
## cue that only comes when a threat is really there, and a nudge moves one small pick-up a few
## pixels toward the nearest living teammate, never onto water.
## desde-la-otra-orilla: whoever waits alive on the next shore has the same three, with the same limits.
## Solo: a dead solo player's run is over, so there is nobody to ask for; with no other player
## alive and in play every ask is refused.

enum Act { POINT, WARN, NUDGE }

const TILE_PX: float = 16.0

var tuning: AnimaTuning = AnimaTuning.standard()
# Host: when each peer last did each act, and anything at all (seconds of the session's clock).
var _done_at_s: Dictionary[int, PackedFloat64Array] = {}
var _last_at_s: Dictionary[int, float] = {}


## Whether `act` is one of the three.
static func is_act(act: int) -> bool:
	return act >= 0 and act < Act.size()


## Whether `body`'s player may help so: dead, or waiting on the next shore for the friends who are still on the
## island. Whoever the guard rowed away has their hands tied.
static func may_help(body: PlayerBody) -> bool:
	if not is_instance_valid(body) or body.meters == null:
		return false
	return body.meters.dead or waits_ashore(body)


## desde-la-otra-orilla: whether `body`'s player is alive on the next shore, waiting for the rest.
static func waits_ashore(body: PlayerBody) -> bool:
	return body.left_island and not body.taken and not body.meters.dead


## Host: answers `peer`'s ask to do `act` at `at` (session coordinates) at time `now_s`. Returns
## what every peer draws, {"at": Vector2, "to": Vector2}, or an empty Dictionary when it is refused
## or there is nothing to do; only an ask that did something starts its cooldown. `to` is where a
## warned-of threat stands, or where a nudged item now lies; for a point it equals `at`.
func answer(session: CoopSession, peer: int, act: int, at: Vector2, now_s: float) -> Dictionary:
	if session == null or not is_act(act) or not at.is_finite():
		return {}
	var asker := session.body(peer)
	if not may_help(asker) or ready_in(peer, act, now_s) > 0.0:
		return {}
	var near: PlayerBody = nearest_living(session, asker, at)
	if near == null or near.position.distance_to(at) > tuning.reach_tiles * TILE_PX:
		return {}
	var to: Vector2 = at
	match act:
		Act.WARN:
			var threat: Node2D = threat_near(session, at)
			if threat == null:
				return {}
			to = threat.position
		Act.NUDGE:
			var moved: WorldItem = _nudge(session, near, at)
			if moved == null:
				return {}
			to = moved.position
	var times: PackedFloat64Array = _times(peer)
	times[act] = now_s
	_done_at_s[peer] = times
	_last_at_s[peer] = now_s
	return {"at": at, "to": to}


## Seconds before `peer` may do `act` again at `now_s` (0: now).
func ready_in(peer: int, act: int, now_s: float) -> float:
	if not is_act(act):
		return INF
	var wait_s: float = tuning.cooldown_for(act) - (now_s - _times(peer)[act])
	var gap_s: float = tuning.min_gap_s - (now_s - _last_at_s.get(peer, -INF))
	return maxf(maxf(wait_s, gap_s), 0.0)


## The living player in play (not dead, not waiting on the shore, not `asker`) nearest `at`, or null.
static func nearest_living(session: CoopSession, asker: PlayerBody, at: Vector2) -> PlayerBody:
	var best: PlayerBody = null
	var best_distance: float = INF
	for peer_id: int in session.peer_ids():
		var other := session.body(peer_id)
		if other == null or other == asker or other.meters.dead or other.left_island:
			continue
		var distance: float = other.position.distance_squared_to(at)
		if distance < best_distance:
			best = other
			best_distance = distance
	return best


## The threat nearest `at` within the warning's radius, or null: a hostile creature or a patrol. A
## creature that only defends itself, flees or passes by is not a threat.
func threat_near(session: CoopSession, at: Vector2) -> Node2D:
	var best: Node2D = null
	var best_distance: float = tuning.warn_radius_tiles * TILE_PX
	for child: Node in session.entities.get_children():
		var creature := child as Creature
		if creature == null or creature.is_queued_for_deletion() or creature.data == null:
			continue
		if creature.data.disposition != CreatureData.Disposition.HOSTILE and not creature.is_patrol():
			continue
		var distance: float = creature.position.distance_to(at)
		if distance <= best_distance:
			best = creature
			best_distance = distance
	return best


## The pick-up a nudge at `at` would move, or null: the nearest one in reach that lies loose (no
## harvest hold, not concealed), is light, and is a small stack. hasta-el-borde: nor one that the sea is drawn over
## on the host, whose word it is for a guest's crab too.
func loose_item_near(session: CoopSession, at: Vector2) -> WorldItem:
	var best: WorldItem = null
	var best_distance: float = tuning.nudge_reach_tiles * TILE_PX
	for child: Node in session.pickups.get_children():
		var item := child as WorldItem
		if item == null or item.is_queued_for_deletion() or item.concealed or item.under_sea or item.harvest_hold_s > 0.0:
			continue
		if item.count > tuning.nudge_max_count or not item.bundle.is_empty():
			continue
		var data := GameState.content.get_entry(&"items", item.item_id) as ItemData
		if data == null or data.weight > tuning.nudge_max_weight or data.conceal_radius_tiles > 0.0:
			continue
		var distance: float = item.position.distance_to(at)
		if distance <= best_distance:
			best = item
			best_distance = distance
	return best


## Where a nudge would put `item` for `toward`: `nudge_px` nearer them, or where it lies when they
## already stand on it or the ground there is water or not ground at all.
func nudged_spot(item: WorldItem, toward: PlayerBody) -> Vector2:
	var gap: Vector2 = toward.position - item.position
	if gap.length() <= tuning.nudge_px:
		return item.position
	var spot: Vector2 = item.position + gap.normalized() * tuning.nudge_px
	var cell := Vector2i(floori(spot.x / TILE_PX), floori(spot.y / TILE_PX))
	var ground: DataEnums.Terrain = toward.terrain.terrain_at(cell)
	if TerrainQuery.is_water(ground) or not IslandLayout.WALKABLE.has(ground):
		return item.position
	return spot


# Host: moves the loose item by `at` toward `toward`. The pick-up is laid again at its new spot
# (the spawner shows that to every peer and to anyone who joins later), keeping what a tool has
# left, how fresh food is and, for a set trap, its night. Returns the new pick-up, or null when nothing moved.
func _nudge(session: CoopSession, toward: PlayerBody, at: Vector2) -> WorldItem:
	var item: WorldItem = loose_item_near(session, at)
	if item == null:
		return null
	var spot: Vector2 = nudged_spot(item, toward)
	if spot.is_equal_approx(item.position):
		return null
	var moved: WorldItem = session.spawn_pickup(item.item_id, item.count, spot)
	if moved == null:
		return null
	moved.carried_in(item.carried_out())
	var traps := session.get_node_or_null(NodePath(TrapKeeper.NODE_NAME)) as TrapKeeper
	if traps != null:
		traps.relaid(item, moved)
	item.queue_free()
	return moved


func _times(peer: int) -> PackedFloat64Array:
	if _done_at_s.has(peer):
		return _done_at_s[peer]
	var times := PackedFloat64Array()
	times.resize(Act.size())
	times.fill(-INF)
	return times
