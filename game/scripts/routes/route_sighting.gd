class_name RouteSighting
extends Interactable
## dolphins, fishing-boat (escape-routes "Sightings"): the carrier a SIGHTING route starts from, seen
## just off the beach: the dolphin pod at dawn, the fishing boat's lamp at its hour. IslandRoutes puts
## one per offered SIGHTING route at the same path on every peer. It shows, and can be used, only while
## the route's clock and weather requirements hold on the session's shared clock (`showing`). The host's
## use asks the island's routes to start the route for the player who used it; they check the rest.
## The drawing is a rough placeholder (client-side only, never the simulation).

const SIGHTING_GROUP: StringName = &"route_sightings"
## The node's name under the session: "Sighting_" and the route id.
const NAME_PREFIX: String = "Sighting_"
const HOLD_S: float = 1.0
const OUTLINE: Color = Color(0.08, 0.1, 0.16)
const FIN: Color = Color(0.45, 0.55, 0.66)
const HULL: Color = Color(0.86, 0.84, 0.76)
const LAMP: Color = Color(1.0, 0.86, 0.35)

var route: RouteData = null
var climate: ClimateState = null
## The island's routes that placed it (each session has its own: never looked up by group).
var routes: IslandRoutes = null
var _shown: bool = false


static func node_name(route_id: StringName) -> String:
	return NAME_PREFIX + String(route_id)


func _ready() -> void:
	add_to_group(SIGHTING_GROUP)
	hold_time_s = HOLD_S
	if route != null:
		prompt_id = StringName("route_%s" % route.id)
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


## The window is read again at the moment of use, not only once a frame.
func use(by: Node) -> void:
	_refresh()
	super.use(by)


func shown() -> bool:
	return _shown


func _refresh() -> void:
	var now: bool = showing(route, climate)
	enabled = now
	if now != _shown:
		_shown = now
		queue_redraw()


func _draw() -> void:
	if not _shown or route == null:
		return
	if route.vessel == DataEnums.Vessel.DOLPHIN_POD:
		for offset: Vector2 in [Vector2(-6, 2), Vector2(0, -2), Vector2(6, 3)]:
			var fin := PackedVector2Array([offset + Vector2(-3, 2), offset + Vector2(1, -4), offset + Vector2(3, 2)])
			draw_colored_polygon(fin, FIN)
			draw_polyline(fin + PackedVector2Array([fin[0]]), OUTLINE, 1.0)
		return
	var hull := PackedVector2Array([Vector2(-8, -1), Vector2(8, -1), Vector2(6, 3), Vector2(-6, 3)])
	draw_colored_polygon(hull, HULL)
	draw_polyline(hull + PackedVector2Array([hull[0]]), OUTLINE, 1.0)
	draw_line(Vector2(0, -1), Vector2(0, -7), OUTLINE, 1.0)
	draw_rect(Rect2(Vector2(-1, -9), Vector2(2, 2)), LAMP)


# Host: the island's routes decide (discovered, the window, the requirements, the riders).
func _on_interacted(by: Node) -> void:
	if route == null or not (by is PlayerBody) or not is_instance_valid(routes) or not multiplayer.is_server():
		return
	routes.start_for(routes.peer_of(by as PlayerBody), route.id)
