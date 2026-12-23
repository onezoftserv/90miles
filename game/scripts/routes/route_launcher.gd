class_name RouteLauncher
extends RefCounted
## Pure rules for starting a route (escape-routes "Riders by capacity"): whether the party
## requirements hold for the player who starts it, and who rides. A requirement reads the
## starter's own state; one scoped ANY_PLAYER (the Gulf Stream's compass, charts and reader,
## lo-que-dice-la-mar) reads whoever would board with them. Nothing is pooled: one player has it all.


## Whether `route`'s requirements hold for `starter` leaving with `boarding` (everybody who would ride,
## the starter among them; empty: the starter's session).
static func can_start(route: RouteData, starter: PlayerBody, boarding: Array[PlayerBody] = []) -> bool:
	return ConditionCheck.all_hold(route.requirements, starter, boarding)


## los-delfines-del-musico: `route`'s boarding radius in pixels for `party` (a living Músico draws
## the dolphins closer: RouteData.board_radius_bonus).
static func board_radius_px(route: RouteData, party: Array[PlayerBody]) -> float:
	var backgrounds: Array[StringName] = []
	for player: PlayerBody in party:
		if is_instance_valid(player) and not player.meters.dead:
			backgrounds.append(player.background_id)
	return float(route.board_radius_for(backgrounds)) * PlayerBody.TILE_SIZE


## The riders among `candidates`, the sender first. Only living, standing players within the
## route's boarding radius of `anchor` can ride. A taken player never does, and a captive only on the
## stolen dinghy (a route with a guard radius), which frees them. An empty list when the sender cannot
## ride.
static func riders(route: RouteData, sender: PlayerBody, candidates: Array[PlayerBody], anchor: Vector2) -> Array[PlayerBody]:
	var none: Array[PlayerBody] = []
	var radius_px: float = board_radius_px(route, candidates)
	if not _can_board(sender, anchor, radius_px):
		return none
	var nearby: Array[PlayerBody] = []
	for candidate: PlayerBody in candidates:
		if candidate != sender and (route.guard_radius_tiles > 0.0 or not candidate.captive) and _can_board(candidate, anchor, radius_px):
			nearby.append(candidate)
	if route.capacity_mode == RouteData.CapacityMode.PER_SWIMMER:
		if not ConditionCheck.all_hold(route.rider_requirements, sender):
			return none
		nearby = nearby.filter(func(other: PlayerBody) -> bool: return ConditionCheck.all_hold(route.rider_requirements, other))
	elif route.capacity_mode == RouteData.CapacityMode.FIXED:
		nearby.sort_custom(func(a: PlayerBody, b: PlayerBody) -> bool: return a.global_position.distance_to(anchor) < b.global_position.distance_to(anchor))
		nearby = nearby.slice(0, maxi(route.capacity - 1, 0))
	var riders: Array[PlayerBody] = [sender]
	riders.append_array(nearby)
	return riders


## Host, once the route starts (escape-routes "Route items spent at the start"): takes each item a
## top-level requirement of kind HAS_ITEM marked `consume` asks for, `amount` of it, from
## `starter` for the route's requirements and from every rider for its rider requirements. A
## negated condition or one nested in ANY_OF or ALL_OF is never spent. Call it only after every
## check passed, so a refused start spends nothing.
static func spend(route: RouteData, starter: PlayerBody, riders: Array[PlayerBody]) -> void:
	_spend_from(route.requirements, starter)
	for rider: PlayerBody in riders:
		_spend_from(route.rider_requirements, rider)


static func _spend_from(conditions: Array[ConditionData], player: PlayerBody) -> void:
	for condition: ConditionData in conditions:
		if condition.kind == ConditionData.Kind.HAS_ITEM and condition.consume and not condition.negate:
			player.inventory.remove_id(condition.ref_id, maxi(roundi(condition.amount), 1))


static func _can_board(player: PlayerBody, anchor: Vector2, radius_px: float) -> bool:
	if player.taken or player.meters.dead or player.meters.downed or player.meters.last_stand:
		return false
	return player.global_position.distance_to(anchor) <= radius_px
