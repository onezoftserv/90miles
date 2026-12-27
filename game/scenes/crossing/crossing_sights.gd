class_name CrossingSights
extends Node2D
## lo-que-pasa-flotando (crossing "Things that float by"): what drifts past a crossing out of reach: an
## empty raft, a made bed, the list for a line nobody stands in any more. One on a short crossing, two on
## a longer one, in its quiet stretches, and none twice in a run until all have been seen. It passes far
## to one side, with no ring round it, so it never reads as something to grab or to dodge, and one rider
## says a line about it, unless a danger is called, somebody is met on the sea or they are already speaking.
##
## Every peer works the same ones out from the plan, the run's seed and the island left, so all see the
## same thing; nothing is sent and the crossing never changes. The words are, on each screen, the ones its
## player has not read of that thing, or read longest ago (lo-que-trae-el-mar). `Sights` in crossing.tscn. Drawing only.

const SALT: int = 0x51647
const FOAM: Color = Color("#d9f0f0")
## The foam's row reaches this far out on both sides of the picture.
const FOAM_REACH_PX: float = 2.0
const TRAVEL_NAME: NodePath = ^"Travel"

var table: SeaSightTable = SeaSightTable.standard()
## What passes: {"sight": SeaSightData, "time_s": when it is abreast, "lane": tiles, "peer": who speaks}.
var passing: Array[Dictionary] = []
var _rolled_for: CrossingPlan = null
var _spoken: Dictionary[int, bool] = {}


func _process(_delta: float) -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.plan == null or table == null:
		return
	if crossing.plan != _rolled_for:
		_rolled_for = crossing.plan
		passing = roll(crossing.plan, _run_seed(crossing), _island_left(crossing), crossing.peers(), table)
	_speak(crossing)
	queue_redraw()


## What floats by a crossing with `plan` that left the run's island `left_index` (from 1).
static func roll(plan: CrossingPlan, run_seed: int, left_index: int, peers: Array[int], from: SeaSightTable) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if from == null or from.sights.is_empty() or peers.is_empty():
		return found
	# One order for the whole run: each crossing takes the next two places in it.
	var order: Array[int] = []
	order.assign(range(from.sights.size()))
	var run_dice := RandomNumberGenerator.new()
	run_dice.seed = hash([run_seed, SALT])
	for index: int in range(order.size() - 1, 0, -1):
		var other: int = run_dice.randi_range(0, index)
		var kept: int = order[index]
		order[index] = order[other]
		order[other] = kept
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, left_index, SALT])
	var sorted_peers: Array[int] = peers.duplicate()
	sorted_peers.sort()
	var count: int = 2 if plan.length_s >= from.two_from_s else 1
	var times: Array[float] = []
	for number: int in count:
		var free: Array[float] = []
		var at: float = from.margin_s
		while at <= plan.length_s - from.margin_s:
			if _is_quiet(plan, at, from) and times.all(func(taken: float) -> bool: return absf(taken - at) >= from.apart_s):
				free.append(at)
			at += 1.0
		if free.is_empty():
			break
		times.append(free[dice.randi_range(0, free.size() - 1)])
		var place: int = posmod((maxi(left_index, 1) - 1) * 2 + number, order.size())
		var lane: float = dice.randf_range(from.lane_tiles.x, from.lane_tiles.y) * (1.0 if dice.randi_range(0, 1) == 1 else -1.0)
		found.append({"sight": from.sights[order[place]], "time_s": times[-1], "lane": lane, "peer": sorted_peers[dice.randi_range(0, sorted_peers.size() - 1)]})
	return found


# Whether nothing that is called comes near `at_s`. Rocks, debris and flotsam do not count: something to
# look at between them is the point.
static func _is_quiet(plan: CrossingPlan, at_s: float, from: SeaSightTable) -> bool:
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		var ordinary: bool = beat.kind == CrossingBeat.Kind.FLOTSAM or beat.kind == CrossingBeat.Kind.DEBRIS or (beat.kind == CrossingBeat.Kind.ROCK and not beat.is_waterspout())
		if not ordinary and at_s > beat.time_s - from.before_beat_s and at_s < beat.time_s + from.after_beat_s:
			return false
	return true


## Where the middle of `entry` is now, in the crossing's coordinates: beside the vessel's lateral
## position and down the sea at the speed of everything else that floats.
func spot_of(entry: Dictionary, crossing: Crossing) -> Vector2:
	var deck: Vector2 = crossing.deck_center()
	var since: float = crossing.elapsed_s - float(entry["time_s"])
	var x: float = deck.x + (float(entry["lane"]) - crossing.steer.position) * Crossing.TILE_PX
	# la-balsa-de-verdad: a crew that steers over to it goes by it, not over it.
	var hits := CrossingHits.of(crossing)
	if hits != null:
		x += hits.aside_of(crossing, x, (entry["sight"] as SeaSightData).region.size.x / 2.0, since)
	return Vector2(x, deck.y + since * crossing.beat_speed_px())


## The entries on the sea now.
func on_sea(crossing: Crossing) -> Array[Dictionary]:
	var shown: Array[Dictionary] = []
	for entry: Dictionary in passing:
		var sight := entry["sight"] as SeaSightData
		if CrossingArt.picture(crossing).grow(maxf(sight.region.size.x, sight.region.size.y)).has_point(spot_of(entry, crossing)):
			shown.append(entry)
	return shown


func _speak(crossing: Crossing) -> void:
	var session := crossing.session()
	if session == null or crossing.finished:
		return
	for index: int in passing.size():
		var entry: Dictionary = passing[index]
		var from_s: float = float(entry["time_s"]) - table.speak_before_s
		if _spoken.has(index) or crossing.elapsed_s < from_s:
			continue
		_spoken[index] = true
		# A rider who joined late, or came back, does not hear of what has gone by.
		if crossing.elapsed_s > float(entry["time_s"]):
			continue
		var peer: int = entry["peer"]
		var speaker: PlayerBody = crossing.body_of(peer)
		var state: Crossing.Rider = crossing.rider_state(peer)
		if speaker == null or speaker.meters.dead or speaker.downed or (state != Crossing.Rider.ABOARD and state != Crossing.Rider.TIED):
			continue
		# la-ultima-lectura: nor does anybody joke about an empty raft with a man in the water, or beside another raft.
		var met: bool = crossing.encounters.any(func(encounter: CrossingEncounter) -> bool: return encounter.is_met_now(crossing))
		if speaker.has_node(NodePath(CoopSession.BUBBLE_NAME)) or _in_danger(crossing) or met:
			continue
		var sight := entry["sight"] as SeaSightData
		session.show_bubble(speaker, crossing.words.line(session, "sight_%s" % sight.id, sight.line, CoopSession.locale_of(session)), null, table.line_s)


# Whether a call has the line row (asked by name, as the run HUD does).
func _in_danger(crossing: Crossing) -> bool:
	var hud: Node = crossing.get_node_or_null(^"Hud")
	return hud != null and hud.has_method(&"danger_called") and hud.call(&"danger_called") == true


func _run_seed(crossing: Crossing) -> int:
	var session := crossing.session()
	var value: Variant = session.world_state.get("run_seed", 0) if session != null else 0
	return value if value is int else 0


func _island_left(crossing: Crossing) -> int:
	var session := crossing.session()
	var travel: Node = session.get_node_or_null(TRAVEL_NAME) if session != null else null
	return int(travel.call(&"journey_index")) if travel != null and travel.has_method(&"journey_index") else 1


func _draw() -> void:
	var crossing := get_parent() as Crossing
	if crossing == null or crossing.finished:
		return
	draw_set_transform(Vector2(CrossingRide.slip_px(crossing), 0.0))
	for entry: Dictionary in on_sea(crossing):
		var sight := entry["sight"] as SeaSightData
		if sight.texture == null:
			continue
		var bob: float = float(CrossingArt.hazard_frame(0, 2, crossing.elapsed_s))
		var size: Vector2 = sight.region.size
		var at: Vector2 = (spot_of(entry, crossing) - global_position - size * 0.5).round()
		# It rides up and down behind a waterline that stays: the picture loses a row as it dips.
		draw_texture_rect_region(sight.texture, Rect2(at + Vector2(0.0, bob), size - Vector2(0.0, bob)), Rect2(sight.region.position, size - Vector2(0.0, bob)))
		var line_y: float = at.y + size.y - 1.0
		draw_rect(Rect2(at.x - FOAM_REACH_PX + bob, line_y, size.x + FOAM_REACH_PX * 2.0 - bob * 2.0, 1.0), FOAM)
		draw_rect(Rect2(at.x + bob * 2.0, line_y + 1.0, size.x * 0.4, 1.0), FOAM)
		draw_rect(Rect2(at.x + size.x * 0.6 - bob, line_y + 1.0, size.x * 0.4, 1.0), FOAM)
