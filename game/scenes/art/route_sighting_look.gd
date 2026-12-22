class_name RouteSightingLook
extends AnimatedSprite2D
## A route sighting's look (route sightings art pass): the `Look` child of a RouteSighting, in
## `art_view`. Every frame it reads its sighting (shown, vessel, care stage) and plays the animation
## SightingArt picks, centred on the sighting's origin and moved by the vessel's offset, and out over the
## water for one that keeps off the beach; hidden while the sighting is not showing. It never writes the
## sighting, and each peer draws the stage it holds. barcos-de-verdad: a boat (SightingArt.water_rows) is
## cut at its water line and turns see-through round whoever stands behind it; it sorts by where it lies.

const NODE_NAME: StringName = &"Look"
## Pier.GROUP: named here so that this script, read early, does not read the island's.
const DOCKS: StringName = &"piers"
## los-trastos-del-monte: read when it is first needed, as site_placer.gd does: named as a class here it
## closes a ring of loads with the session that leaves build_site.tscn empty.
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"

var data: SightingArt = SightingArt.standard()
## el-espejo-brilla: how far out the carrier is drawn from its sighting (SightingArt.shift_for), read from
## the ground each time it comes into view, and again when the island has put up a dock.
var shift: Vector2 = Vector2.ZERO
var _docks_seen: int = -1


static func create() -> RouteSightingLook:
	var look := RouteSightingLook.new()
	look.name = NODE_NAME
	return look


func _init() -> void:
	add_to_group(&"art_view")
	centered = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _process(_delta: float) -> void:
	step()


## Draws the sighting as it is now.
func step() -> void:
	var sighting := get_parent() as RouteSighting
	if sighting == null or sighting.route == null or not sighting.shown() or data == null:
		visible = false
		return
	# deriva-a-la-vista: a route with its own sheet (the lancha varada) before its vessel's.
	var frames: SpriteFrames = data.frames_for_route(sighting.route)
	var wanted: StringName = data.animation_for_route(sighting.route, sighting.stage())
	if frames == null or wanted == SightingArt.NO_ANIMATION or not frames.has_animation(wanted):
		visible = false
		return
	if sprite_frames != frames:
		sprite_frames = frames
	if animation != wanted or not is_playing():
		play(wanted)
	var docks: int = get_tree().get_node_count_in_group(DOCKS) if is_inside_tree() else 0
	if not visible or docks != _docks_seen:
		_docks_seen = docks
		# el-espejo-brilla: a boat and a pod keep off the beach they are called from.
		var session := CoopSession.of(sighting)
		shift = data.shift_for(sighting.route, sighting.position, session.terrain, _docks(session)) if session != null else Vector2.ZERO
	position = shift
	offset = data.offset_for_route(sighting.route)
	visible = true
	# A swimmer keeps the ripple painted in its own frames.
	if data.water_rows.has(sighting.route.id):
		BoatAfloat.put(self, data.float_px)
	elif not has_node(^"SeeThrough"):
		# los-trastos-del-monte: a car is as tall as who stands behind it.
		(load(SEE_THROUGH_PATH) as GDScript).call(&"over", self)


# The docks of the island `session` plays on (its decor is the session's sibling), in the session's pixels.
func _docks(session: CoopSession) -> Array[Rect2]:
	var found: Array[Rect2] = []
	var island: Node = session.get_parent()
	for node: Node in get_tree().get_nodes_in_group(DOCKS):
		if island != null and island.is_ancestor_of(node):
			var dock: Rect2 = node.call(&"boards_rect")
			found.append(Rect2(dock.position - session.global_position, dock.size))
	return found
