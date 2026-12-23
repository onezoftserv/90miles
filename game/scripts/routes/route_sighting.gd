class_name RouteSighting
extends Interactable
## dolphins, fishing-boat (escape-routes "Sightings"): the carrier a SIGHTING route starts from, seen
## just off the beach: the dolphin pod at dawn, the fishing boat's lamp at its hour. IslandRoutes puts
## one per offered SIGHTING route at the same path on every peer. It shows, and can be used, only while
## the route's clock and weather requirements hold on the session's shared clock (`showing`). The host's
## use asks the island's routes to start the route for the player who used it; they check the rest.
## Its look is the `Look` child (RouteSightingLook, SightingArt): client-side only, never the simulation.
## turtle-route: a carrier that needs care (RouteData "Carrier care": Vieja in a ghost net) is first
## freed (a long hold, quicker with a blade), then fed one item a use, and only then ridden. That
## progress is the host's; IslandRoutes sends it to every peer (`set_care`), so prompts read the same
## stage everywhere. Once its riders leave, a tended carrier is gone for everyone.
## el-nido: once anyone digs up the carrier's nest (TurtleNest) she is `spurned`: whatever her stage,
## she takes nobody for the rest of the island and her prompt says why; using her does nothing.
## rutas-claras: while she is being tended her prompt shows to everyone, with what she still wants
## (InteractPrompt.care_lines); a hold with nothing she takes in hand tells the player what it is.
## el-bote-amarrado: a carrier whose freeing is a tie against the hurricane (RouteData.storm_tie: the
## family's boat) offers it only while the island's hurricane's ties are open; the host ties it
## through IslandRoutes.tie_against_storm, which reads the window again on the host's sky.
## la-chalupa: a carrier with a guard radius (RouteData.guard_radius_tiles: the guard's dinghy) is not
## offered while a shore soldier stands within it (`guarded`), on every peer from the soldiers' places.

const SIGHTING_GROUP: StringName = &"route_sightings"
## The node's name under the session: "Sighting_" and the route id.
const NAME_PREFIX: String = "Sighting_"
const HOLD_S: float = 1.0

## turtle-route: what using a tended carrier does now.
enum Stage {
	FREE,
	FEED,
	RIDE,
	GONE,
}

var route: RouteData = null
var climate: ClimateState = null
## The island's routes that placed it (each session has its own: never looked up by group).
var routes: IslandRoutes = null
var _shown: bool = false
## turtle-route, the host's and then every peer's: freed from the net, items fed, left with riders.
var freed: bool = false
var fed: int = 0
var gone: bool = false
## el-nido, every peer's: her nest was dug up on this island, so she carries nobody.
var spurned: bool = false


static func node_name(route_id: StringName) -> String:
	return NAME_PREFIX + String(route_id)


func _ready() -> void:
	add_to_group(SIGHTING_GROUP)
	hold_time_s = HOLD_S
	_apply_stage()
	interacted.connect(_on_interacted)
	_refresh()


func _process(_delta: float) -> void:
	_refresh()


## Whether `route`'s sighting shows on `climate`: every top-level requirement about the clock or the
## weather holds (an ANY_OF of only such conditions holds when one child does). Every other
## requirement (a fire, an item, a rider's energy) is the host's start check, not the sighting's.
static func showing(route: RouteData, climate: ClimateState) -> bool:
	if route == null or climate == null:
		return false
	for condition: ConditionData in route.requirements:
		if is_window(condition) and not _holds(condition, climate):
			return false
	return true


## A condition the sighting reads: a phase, a time window, a weather, or an ANY_OF of only those.
static func is_window(condition: ConditionData) -> bool:
	var K := ConditionData.Kind
	match condition.kind:
		K.DAY_PHASE_IS, K.TIME_IN_PHASE, K.WEATHER_IS_CLEAR, K.WEATHER_IS:
			return true
		K.ANY_OF:
			for child: DataPart in condition.children:
				if not (child is ConditionData and is_window(child as ConditionData)):
					return false
			return not condition.children.is_empty()
	return false


static func _holds(condition: ConditionData, climate: ClimateState) -> bool:
	var K := ConditionData.Kind
	var result: bool = false
	match condition.kind:
		K.DAY_PHASE_IS, K.TIME_IN_PHASE:
			result = ConditionCheck.clock_holds(condition, climate)
		K.WEATHER_IS_CLEAR:
			result = ConditionCheck.weather_is_clear(climate.weather_id)
		K.WEATHER_IS:
			result = climate.weather_id == condition.ref_id
		K.ANY_OF:
			for child: DataPart in condition.children:
				if _holds(child as ConditionData, climate):
					result = true
					break
	return result != condition.negate


## turtle-route: what using this carrier does now. A carrier that needs no care is always RIDE.
func stage() -> Stage:
	if gone:
		return Stage.GONE
	if route == null or not route.needs_care():
		return Stage.RIDE
	if route.free_hold_s > 0.0 and not freed:
		return Stage.FREE
	# wreck-repair: the feeding and then every care step, one unit a use.
	if fed < route.care_units():
		return Stage.FEED
	return Stage.RIDE


## Whether the carrier takes riders now (the host's start check asks).
func ready_to_ride() -> bool:
	return stage() == Stage.RIDE and not spurned


## el-nido, every peer: her nest was dug up; she refuses everyone from now on.
func set_spurned(is_spurned: bool) -> void:
	spurned = is_spurned
	_apply_stage()
	queue_redraw()


## Every peer: the tended carrier's progress, as the host has it.
func set_care(is_freed: bool, fed_count: int, is_gone: bool) -> void:
	freed = is_freed
	fed = clampi(fed_count, 0, maxi(route.care_units() if route != null else 0, 0))
	gone = is_gone
	_apply_stage()
	_refresh()
	queue_redraw()


## rutas-claras: whether `player` carries an item the care step under way takes. (The prompt shows to
## everyone at every stage now, as Interactable's own `usable_by` does, so a player with nothing to
## give still reads what the carrier wants; only a player with the item used to be offered it.)
func can_care(player: PlayerBody) -> bool:
	return not _care_item_of(player).is_empty()


# wreck-repair: the first item of the care step under way that `player` carries, or empty.
func _care_item_of(player: PlayerBody) -> StringName:
	if player == null or player.inventory == null or route == null:
		return &""
	for item_id: StringName in route.care_items_at(fed):
		if player.inventory.count_id(item_id) > 0:
			return item_id
	return &""


# The hold, prompt and tool kind follow the stage, the same on every peer.
func _apply_stage() -> void:
	if route == null:
		return
	# el-nido: a spurned carrier's prompt is her refusal, and a short hold does nothing.
	if spurned and stage() != Stage.GONE:
		hold_time_s = HOLD_S
		tool_kind = &""
		prompt_id = StringName("spurned_%s" % route.id)
		return
	match stage():
		Stage.FREE:
			hold_time_s = route.free_hold_s
			tool_kind = route.free_tool_kind
			prompt_id = StringName("free_%s" % route.id)
		Stage.FEED:
			# los-remos: a step may take each unit in a hold of its own (the rowboat's oars).
			var step_s: float = route.care_hold_at(fed)
			hold_time_s = step_s if step_s > 0.0 else HOLD_S
			tool_kind = &""
			prompt_id = route.care_prompt_at(fed)
		_:
			hold_time_s = HOLD_S
			tool_kind = &""
			prompt_id = StringName("route_%s" % route.id)


## papo: a repair's freeing hold (the wreck's bailing) is shorter while a companion who mends faster
## stands near the carrier; los-remos: so is a care step's own hold on such a carrier (the rowboat's
## oars). Every other hold is the stage's own (the wreck's nails keep their short hold).
## la-trocha-y-el-alicate: such a hold is also shorter with pliers in the carrier's hand (ToolVerbs'
## repair share), unless the stage's own tool verb already set it (the almendrón's shaft).
## cada-oficio-cumple: and it goes at the pace the player mends the raft (RepairWork).
func hold_time_for(by: Node) -> float:
	var seconds: float = super(by)
	if route == null or not route.care_is_repair or spurned:
		return seconds
	var stage_now: Stage = stage()
	if stage_now == Stage.FREE or (stage_now == Stage.FEED and route.care_hold_at(fed) > 0.0):
		return RepairWork.hold_s(seconds, by, self, tool_verb_for(by) == null)
	return seconds


## The window is read again at the moment of use, not only once a frame.
func use(by: Node) -> void:
	_refresh()
	super.use(by)


func shown() -> bool:
	return _shown


func _refresh() -> void:
	var now: bool = showing(route, climate) and not gone
	# el-bote-amarrado: a carrier tied against the hurricane offers its tie only while the hurricane's
	# ties are open on this peer; it still shows (moored loose) before and after.
	# la-chalupa: a guarded carrier (the guard's dinghy) is not offered while a soldier stands by it.
	enabled = now and not (route != null and route.storm_tie and stage() == Stage.FREE and not _storm_tie_open()) and not guarded()
	if now != _shown:
		_shown = now
		queue_redraw()


## la-chalupa (escape-routes "Steal the guard's dinghy"): whether a shore soldier of this carrier's session
## stands within its route's guard radius (RouteData.guard_radius_tiles; never with none). Read from the
## soldiers' synced places, as the captive's "Soltar" handle reads them, so every peer agrees; disabling
## the carrier stops a hold under way.
func guarded() -> bool:
	if route == null or route.guard_radius_tiles <= 0.0 or not is_inside_tree():
		return false
	var session := CoopSession.of(self)
	var reach_px: float = route.guard_radius_tiles * CreatureNav.TILE + 0.000001
	for node: Node in get_tree().get_nodes_in_group(FreeHandle.SOLDIER_GROUP):
		var soldier := node as Node2D
		if soldier == null or soldier.is_queued_for_deletion() or CoopSession.of(soldier) != session:
			continue
		if soldier.global_position.distance_to(global_position) <= reach_px:
			return true
	return false


# el-bote-amarrado: the island's hurricane lets a storm tie be made now on this peer.
func _storm_tie_open() -> bool:
	return is_instance_valid(routes) and routes.storm_tie_open()


# The looks: the pod, the boat or the turtle by its stage, and the hail (each reads this node).
func _init() -> void:
	# barcos-de-verdad: a carrier drawn out from its shore sorts where it lies, not at the cell it is called from.
	y_sort_enabled = true
	add_child(RouteSightingLook.create())
	# el-espejo-brilla: the mirror's light while somebody hails with it by day.
	add_child(MirrorHailLook.create())


# Host: freeing and feeding move the carrier's care on (and every peer hears it); a carrier ready
# to ride asks the island's routes, which decide (discovered, the window, the requirements, the riders).
func _on_interacted(by: Node) -> void:
	if route == null or not (by is PlayerBody) or not is_instance_valid(routes) or not multiplayer.is_server():
		return
	var player := by as PlayerBody
	if spurned:
		return
	match stage():
		Stage.FREE:
			# el-bote-amarrado: a tie against the hurricane holds only while its window is open on the host.
			if route.storm_tie:
				routes.tie_against_storm(route.id)
			else:
				routes.share_care(route.id, true, fed, false)
		Stage.FEED:
			var item_id: StringName = _care_item_of(player)
			if not item_id.is_empty() and player.inventory.remove_id(item_id, 1):
				routes.share_care(route.id, freed, fed + 1, false)
			elif item_id.is_empty():
				# rutas-claras: nothing she takes in hand; the player hears what she wants.
				var wanted: Array[StringName] = route.care_items_at(fed)
				routes.refuse_care(routes.peer_of(player), route.id, wanted[0] if not wanted.is_empty() else &"")
		Stage.RIDE:
			routes.start_for(routes.peer_of(player), route.id)
