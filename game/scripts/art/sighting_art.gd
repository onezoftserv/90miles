class_name SightingArt
extends Resource
## The escape routes' sightings drawn (route sightings art pass): the dolphin pod breaking water, the
## fishing boat with its masthead lamp, and La Vieja the loggerhead, caught in a ghost net, freed, and
## swimming; deriva-a-la-vista: the lancha varada of wreck-repair, half sunk, bailed, mended.
## RouteSightingLook shows the animation `animation_for` picks from the sighting's vessel and
## care stage, each frame centred on the sighting's origin and moved by its vessel's offset. Art data
## only: nothing here changes the simulation.

const STANDARD_PATH: String = "res://assets/art/creatures/sighting_art.tres"

## The pod's one loop, the boat's bob, and the turtle's three looks.
const POD_SWIM: StringName = &"swim"
const BOAT_IDLE: StringName = &"idle"
const TURTLE_NETTED: StringName = &"netted"
const TURTLE_FREED: StringName = &"freed"
const TURTLE_SWIM: StringName = &"swim"
const NO_ANIMATION: StringName = &""
## el-espejo-brilla: the steps and the directions tried for a carrier that keeps off the beach.
const SHIFT_STEP_PX: float = 8.0
const SHIFT_TURNS: int = 8
## barcos-de-verdad: a boat may cover this much of a dock's picture (px squared) and still lie beside it.
const DOCK_BRUSH_PX2: float = 160.0
## deriva-a-la-vista: a route's own sheet (`route_frames`) plays one look per care stage: half sunk
## until bailed (FREE), bailed while its parts go in (FEED), mended once it takes riders (RIDE).
const WRECK_SUNK: StringName = &"sunk"
const WRECK_BAILED: StringName = &"bailed"
const WRECK_MENDED: StringName = &"mended"

## Three dolphins arching in turn, 48x16, water line about row 11.
@export var dolphin_pod: SpriteFrames = null
## The fishing boat side-on, bow toward +x, 96x72 (barcos-de-verdad: a crew of three fits), its water
## line in `water_rows`.
@export var fishing_boat: SpriteFrames = null
## La Vieja from above, head toward +x, 32x24: netted, freed and swim.
@export var turtle: SpriteFrames = null
## pod-a-nado: where the pod swims on a dolphin route's crossing, from the deck's centre (its riders
## swim there), one pod frame each, out of step by `crossing_pod_phases` frames.
@export var crossing_pod_offsets: Array[Vector2] = []
@export var crossing_pod_phases: Array[int] = []
## deriva-a-la-vista: a route's own frames, by route id, over its vessel's (the lancha varada of
## wreck_repair over the fishing boat), each with WRECK_SUNK, WRECK_BAILED and WRECK_MENDED.
@export var route_frames: Dictionary[StringName, SpriteFrames] = {}
## la-chalupa: routes whose carrier another look draws (the guard's dinghy, drawn beached on its landing
## cell by the squad's own look): their sighting shows nothing of its own.
@export var drawn_elsewhere: Array[StringName] = []
## Where each vessel's centred frame stands from the sighting's origin (DataEnums.Vessel -> px), so its
## water line sits a little under the origin. A vessel this does not name stands on the origin.
@export var offsets: Dictionary[int, Vector2] = {}
## el-espejo-brilla: the routes whose carrier keeps off the beach (route id -> px): it is drawn up to this
## far out from the shore cell it is called from, as far as it takes to lie wholly on water.
@export var keeps_off: Dictionary[StringName, float] = {}
## barcos-de-verdad: the frame row of each boat's water line, by route id. A boat is drawn with that row
## `float_px` under its origin, cut there with the ripple on it, and only its hull has to lie on water:
## a masthead may stand over the beach behind it. A route this does not name is drawn whole, by `offsets`.
@export var water_rows: Dictionary[StringName, int] = {}
@export var float_px: float = 3.0
## How much of a boat round its water line is the hull: so many rows over it, and a few under.
@export var hull_rows: Vector2i = Vector2i(8, 4)

@export_group("Mirror")
## el-espejo-brilla: the item whose light a carrier is hailed with by day (a route that asks for it shows
## MirrorHailLook), and its frames: `away` from the sun, `small` as it catches it, and `full`.
@export var mirror_item: StringName = &"mirror"
@export var mirror: SpriteFrames = null
## Where the glass is held up, from the hailer's feet; x is towards the carrier.
@export var mirror_hand_px: Vector2 = Vector2(6.0, -31.0)
## One turn of the wrist, and how much of it the light shows: under three flashes a second.
@export var mirror_turn_s: float = 0.4
@export_range(0.0, 1.0, 0.05) var mirror_lit_share: float = 0.6
## The patch of sun it throws on the carrier: its size and place, from where the carrier is drawn.
@export var mirror_patch: Rect2 = Rect2(-6.0, -5.0, 9.0, 5.0)
@export var mirror_light: Color = Color(1.0, 0.97, 0.72, 0.85)
## How much of that light shows in the air between the two.
@export_range(0.0, 1.0, 0.05) var mirror_beam: float = 0.35

static var _standard: SightingArt = null


## The shipped sighting art.
static func standard() -> SightingArt:
	if _standard == null:
		_standard = load(STANDARD_PATH) as SightingArt
	return _standard


## The frames of a sighting of `vessel`: the pod, the turtle, or the boat for any other carrier.
func frames_for(vessel: int) -> SpriteFrames:
	match vessel:
		DataEnums.Vessel.DOLPHIN_POD:
			return dolphin_pod
		DataEnums.Vessel.TURTLE:
			return turtle
	return fishing_boat


## deriva-a-la-vista: the frames of `route`'s sighting: its own when `route_frames` names it, else its
## vessel's.
func frames_for_route(route: RouteData) -> SpriteFrames:
	if route == null:
		return null
	if route_frames.has(route.id):
		return route_frames[route.id]
	return frames_for(route.vessel)


## The animation `route`'s sighting plays at care stage `stage`: a route with its own frames one per
## stage (sunk, bailed, mended), any other `animation_for` its vessel; la-chalupa: none for a route
## another look draws (`drawn_elsewhere`).
func animation_for_route(route: RouteData, stage: int) -> StringName:
	if route == null or stage == RouteSighting.Stage.GONE or drawn_elsewhere.has(route.id):
		return NO_ANIMATION
	if not route_frames.has(route.id):
		return animation_for(route.vessel, stage)
	match stage:
		RouteSighting.Stage.FREE:
			return WRECK_SUNK
		RouteSighting.Stage.FEED:
			return WRECK_BAILED
	return WRECK_MENDED


## el-espejo-brilla: how far out from `at` (world pixels) `route`'s carrier is drawn over `terrain`: the
## shortest whole-pixel step, up to its `keeps_off`, that puts all that floats of it (`afloat_rect`) on
## water, else the one that leaves least of it ashore. None for a carrier that does not keep off.
## barcos-de-verdad: among those it takes the first that also leaves the boat clear of `docks` (rects in
## the same pixels), so a boat tied at a dock lies along it and not under it.
## fuera-de-la-arena: the ground is read at its driest, whatever the tide is now: a boat that came in over
## sand the sea had covered would be left lying on it when the water goes down.
func shift_for(route: RouteData, at: Vector2, terrain: TerrainQuery, docks: Array[Rect2] = []) -> Vector2:
	if route == null or terrain == null or not keeps_off.has(route.id):
		return Vector2.ZERO
	var lies: Rect2 = afloat_rect(route)
	lies.position += at
	var size: Vector2 = _frame_size(route)
	var drawn := Rect2(at + offset_for_route(route) - size * 0.5, size)
	var best := Vector2.ZERO
	var least: float = _cost(lies, drawn, terrain, docks)
	var out: float = SHIFT_STEP_PX
	while out <= keeps_off[route.id] and least > 0.0:
		for turn: int in SHIFT_TURNS:
			var step: Vector2 = (Vector2.RIGHT.rotated(TAU * float(turn) / float(SHIFT_TURNS)) * out).round()
			var cost: float = _cost(Rect2(lies.position + step, lies.size), Rect2(drawn.position + step, size), terrain, docks)
			if cost < least:
				best = step
				least = cost
		out += SHIFT_STEP_PX
	return best


# What is wrong with a carrier there: every cell of it ashore, and then how much of it a dock and it hide
# of one another (a brush of DOCK_BRUSH_PX2 is a boat alongside).
static func _cost(lies: Rect2, drawn: Rect2, terrain: TerrainQuery, docks: Array[Rect2]) -> float:
	var hidden: float = 0.0
	for dock: Rect2 in docks:
		hidden += dock.intersection(drawn).get_area()
	return float(_ashore(lies, terrain)) + (minf(hidden / (drawn.size.x * drawn.size.y), 0.99) if hidden > DOCK_BRUSH_PX2 else 0.0)


## barcos-de-verdad: what has to lie on water of `route`'s carrier as it is drawn, from its origin: a
## boat's hull round its water line, or a swimmer's whole frame.
func afloat_rect(route: RouteData) -> Rect2:
	var size: Vector2 = _frame_size(route)
	if not water_rows.has(route.id):
		return Rect2(offset_for(route.vessel) - size * 0.5, size)
	return Rect2(-size.x * 0.5, float_px - float(hull_rows.x), size.x, float(hull_rows.x + hull_rows.y))


func _frame_size(route: RouteData) -> Vector2:
	return frames_for_route(route).get_frame_texture(animation_for_route(route, RouteSighting.Stage.RIDE), 0).get_size()


## Where `route`'s centred frame stands from its origin: a boat's water line `float_px` under it, any
## other carrier by its vessel's own offset.
func offset_for_route(route: RouteData) -> Vector2:
	if route == null:
		return Vector2.ZERO
	if not water_rows.has(route.id):
		return offset_for(route.vessel)
	return Vector2(0.0, float_px - float(water_rows[route.id]) + _frame_size(route).y * 0.5)


# How many of the cells under `rect` (world pixels) are not water, or are not at some hour of the tide.
static func _ashore(rect: Rect2, terrain: TerrainQuery) -> int:
	var ground: TerrainQuery = RaftBed.built(terrain)
	var grid := terrain as GridTerrain
	var from := Vector2i((rect.position / IslandLayout.TILE).floor())
	var to := Vector2i(((rect.end - Vector2.ONE) / IslandLayout.TILE).floor())
	var count: int = 0
	for y: int in range(from.y, to.y + 1):
		for x: int in range(from.x, to.x + 1):
			var cell := Vector2i(x, y)
			if not TerrainQuery.is_water(ground.terrain_at(cell)) or (grid != null and grid.tidal.has(cell)):
				count += 1
	return count


## el-espejo-brilla: whether `route`'s carrier can be hailed with the mirror's light: one of its
## requirements, however deep, asks for the item.
func hails_by_mirror(route: RouteData) -> bool:
	return route != null and route.requirements.any(_asks_for_mirror)


func _asks_for_mirror(condition: ConditionData) -> bool:
	if condition == null:
		return false
	if condition.kind == ConditionData.Kind.HAS_ITEM and condition.ref_id == mirror_item:
		return not condition.negate
	return condition.children.any(func(child: DataPart) -> bool: return _asks_for_mirror(child as ConditionData))


func offset_for(vessel: int) -> Vector2:
	return offsets.get(vessel, Vector2.ZERO)


## The animation a sighting of `vessel` at care stage `stage` (RouteSighting.Stage) plays: the pod and
## the boat their one loop; the turtle netted until she is freed, calm while she is fed, swimming once
## she takes riders. Nothing once a tended carrier is gone.
static func animation_for(vessel: int, stage: int) -> StringName:
	if stage == RouteSighting.Stage.GONE:
		return NO_ANIMATION
	match vessel:
		DataEnums.Vessel.DOLPHIN_POD:
			return POD_SWIM
		DataEnums.Vessel.TURTLE:
			match stage:
				RouteSighting.Stage.FREE:
					return TURTLE_NETTED
				RouteSighting.Stage.FEED:
					return TURTLE_FREED
			return TURTLE_SWIM
	return BOAT_IDLE
