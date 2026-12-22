class_name RouteSightingLook
extends AnimatedSprite2D
## A route sighting's look (route sightings art pass): the `Look` child of a RouteSighting, in
## `art_view`. Every frame it reads its sighting (shown, vessel, care stage) and plays the animation
## SightingArt picks, centred on the sighting's origin and moved by the vessel's offset, and out over the
## water for one that keeps off the beach; hidden while the sighting is not showing. It never writes the
## sighting, and each peer draws the stage it holds.

const NODE_NAME: StringName = &"Look"

var data: SightingArt = SightingArt.standard()
## el-espejo-brilla: how far out the carrier is drawn from its sighting (SightingArt.shift_for), read from
## the ground each time it comes into view.
var shift: Vector2 = Vector2.ZERO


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
	var vessel: int = sighting.route.vessel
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
	if not visible:
		# el-espejo-brilla: a boat and a pod keep off the beach they are called from.
		var session := CoopSession.of(sighting)
		shift = data.shift_for(sighting.route, sighting.position, session.terrain) if session != null else Vector2.ZERO
	offset = data.offset_for(vessel) + shift
	visible = true
