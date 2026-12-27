class_name Toss
extends RefCounted
## ahi-te-va (coop-networking "Throwing to a teammate"): the rules of throwing one unit to a friend a few
## tiles away, with the button that hands it to one beside you. Pure and static, like HandOver: the HUD
## picks the friend and runs `check`, and the host runs `check` again (`CoopSession.toss_for`). Solo has
## nobody to throw to: `target` is null and the button sets the stack down.

const LINE_STEP_PX: float = 6.0


## The nearest teammate of `session` that `body`, looking `toward`, would throw what slot `slot` holds to:
## farther than an arm, within range, in the way they look and with no wall between. Null for none, for a
## thing being worn and always solo.
static func target(body: PlayerBody, slot: int, session: CoopSession, toward: Vector2, tuning: TossTuning) -> PlayerBody:
	if body == null or session == null or toward == Vector2.ZERO or not _may_leave(body, slot):
		return null
	var best: PlayerBody = null
	var best_px: float = tuning.range_tiles * PlayerBody.TILE_SIZE
	for peer_id: int in session.peer_ids():
		var other := session.body(peer_id)
		if other == body or not HandOver.can_receive(other):
			continue
		var gap: Vector2 = other.global_position - body.global_position
		if gap.length() > best_px or absf(gap.angle_to(toward)) > deg_to_rad(tuning.half_angle_deg):
			continue
		if walled(body, other):
			continue
		best = other
		best_px = gap.length()
	return best


## Why `giver` may not throw one unit of slot `slot` to `to` now, or OK: the hand-over's own rules, over a
## throw's range (`leeway_tiles` more on the host, whose players have moved on since the client looked).
static func check(giver: PlayerBody, slot: int, to: PlayerBody, departed: bool, tuning: TossTuning, leeway_tiles: float = 0.0) -> HandOver.Reason:
	var reach_px: float = (tuning.range_tiles + leeway_tiles) * PlayerBody.TILE_SIZE
	var reason: HandOver.Reason = HandOver.check(giver, slot, to, departed, reach_px)
	if reason == HandOver.Reason.OK and (not _may_leave(giver, slot) or walled(giver, to)):
		return HandOver.Reason.OUT_OF_REACH
	# sin-llamada: what only their mouth has room for is no use at the feet of somebody asleep or at a job.
	if reason == HandOver.Reason.OK and not catches(to):
		match to.inventory.room_for(giver.inventory.slots[slot].item_id):
			Inventory.Room.ROOM_OK:
				pass
			Inventory.Room.TOO_HEAVY:
				return HandOver.Reason.TOO_HEAVY
			_:
				return HandOver.Reason.FULL
	return reason


## Whether `other` has their hands free to catch it: not at a timed job, and awake. Somebody out of their
## depth always catches it, since what falls there is lost.
static func catches(other: PlayerBody) -> bool:
	if other.terrain != null and other.terrain.terrain_at(other.cell()) == DataEnums.Terrain.DEEP:
		return true
	return other.rest_state == 0 and not WorkShown.hold_under_way(other.interaction_hold, other)


## Whether a wall stands between the two (a wreck's bulkheads); over anything else it flies.
static func walled(from: PlayerBody, to: PlayerBody) -> bool:
	if from.terrain == null:
		return false
	var gap: Vector2 = to.position - from.position
	var steps: int = ceili(gap.length() / LINE_STEP_PX)
	for k: int in range(1, steps):
		if TerrainQuery.blocks(from.terrain.terrain_at(SitePlacer.cell_at(from.position + gap * (float(k) / steps)))):
			return true
	return false


static func _may_leave(body: PlayerBody, slot: int) -> bool:
	return slot >= 0 and slot < body.inventory.slots.size() and not body.inventory.slots[slot].worn
