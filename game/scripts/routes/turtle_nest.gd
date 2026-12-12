class_name TurtleNest
extends Interactable
## el-nido (escape-routes "The turtle nest"): a tended carrier's nest in the sand, a low mound of
## turned sand on the beach near her (Vieja's eggs). IslandRoutes puts it at the same path on every
## peer, from the layout alone. Holding interact digs it up, once, by hand: the host lays the eggs
## beside the hole and, from then on, the carrier of `route` refuses everyone on this island
## (RouteSighting.spurned). This node only reports the dig and draws itself: the mound, then the
## open pit (client-side drawing, never the simulation).

## The node's name under the session: "Nest_" and the route id.
const NAME_PREFIX: String = "Nest_"
## Its sheet in StructureArtData's stills: two 16x16 frames side by side, the mound, then the dug pit
## (tools/art structure_sheets.json).
const ART_KIND: StringName = &"turtle_nest"
const FRAME_PX: int = 16

## The route whose carrier this nest is (turtle).
var route: RouteData = null
## Dug up, on this peer.
var dug: bool = false:
	set(value):
		if value == dug:
			return
		dug = value
		enabled = not dug
		queue_redraw()


static func node_name(route_id: StringName) -> String:
	return NAME_PREFIX + String(route_id)


func _init() -> void:
	# Flat on the sand: under the players and the things that stand up.
	z_index = -1


## Every peer: the nest of `of_route`, with its hold and its prompt ("nest_" and the route id).
func setup(of_route: RouteData) -> void:
	route = of_route
	hold_time_s = of_route.nest_hold_s
	prompt_id = StringName("nest_%s" % of_route.id)


func _draw() -> void:
	var sheet: Texture2D = StructureArtData.standard().still_for(ART_KIND)
	if sheet == null:
		return
	var frame: int = 1 if dug else 0
	var half := Vector2(FRAME_PX, FRAME_PX) / 2.0
	draw_texture_rect_region(sheet, Rect2(-half, half * 2.0), Rect2(frame * FRAME_PX, 0, FRAME_PX, FRAME_PX))
