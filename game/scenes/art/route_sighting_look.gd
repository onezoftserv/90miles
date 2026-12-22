class_name RouteSightingLook
extends AnimatedSprite2D
## A route sighting's look (route sightings art pass): the `Look` child of a RouteSighting, in
## `art_view`. Every frame it reads its sighting (shown, vessel, care stage) and plays the animation
## SightingArt picks, centred on the sighting's origin and moved by the vessel's offset, and out over the
## water for one that keeps off the beach; hidden while the sighting is not showing. It never writes the
## sighting, and each peer draws the stage it holds.
## la-tierra-viva: a boat that keeps off the beach comes in from farther out and leaves the same way
## (SightingArrival), and the pod comes up one dolphin at a time (SightingPod); whoever lands in the middle
## of its hour finds it in its place. A carrier with one picture that lies afloat rides the water by a pixel.

const NODE_NAME: StringName = &"Look"
## la-tierra-viva: a window that opens after the island has been up this long is seen opening.
const SEEN_AFTER_S: float = 1.0
## Seconds a carrier of one picture is up, and down, by a pixel.
const BOB_S: float = 0.8

var data: SightingArt = SightingArt.standard()
## el-espejo-brilla: how far out the carrier is drawn from its sighting (SightingArt.shift_for), read from
## the ground each time it comes into view; la-tierra-viva: and on its way in or out.
var shift: Vector2 = Vector2.ZERO
var arrival: SightingArrival = SightingArrival.new()
var pod: SightingPod = null

var _rest: Vector2 = Vector2.ZERO
var _age_s: float = 0.0
var _bobs: bool = false


static func create() -> RouteSightingLook:
	var look := RouteSightingLook.new()
	look.name = NODE_NAME
	return look


func _init() -> void:
	add_to_group(&"art_view")
	centered = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false


func _process(delta: float) -> void:
	step(delta)


## Draws the sighting as it is now, `delta` seconds on.
func step(delta: float = 0.0) -> void:
	_age_s += delta
	var sighting := get_parent() as RouteSighting
	if sighting == null or sighting.route == null or data == null:
		visible = false
		return
	var here: bool = sighting.shown()
	var swims: bool = sighting.route.vessel == DataEnums.Vessel.DOLPHIN_POD
	var slides: bool = data.keeps_off.has(sighting.route.id) and not swims
	if not here and (not visible or sighting.gone or not (swims or slides)):
		visible = false
		return
	# deriva-a-la-vista: a route with its own sheet (the lancha varada) before its vessel's.
	var frames: SpriteFrames = data.frames_for_route(sighting.route)
	var wanted: StringName = data.animation_for_route(sighting.route, sighting.stage())
	if frames == null or wanted == SightingArt.NO_ANIMATION or not frames.has_animation(wanted):
		visible = false
		return
	if not visible:
		_come_into_view(sighting, swims, slides, frames, wanted)
	if swims:
		_swim(delta, here)
		return
	if sprite_frames != frames:
		sprite_frames = frames
	if animation != wanted or not is_playing():
		play(wanted)
	if slides:
		_slide(delta, here, sighting)
		if not visible:
			return
	var bob: float = 1.0 if _bobs and fposmod(_age_s, BOB_S * 2.0) >= BOB_S else 0.0
	shift = _rest + arrival.offset() + Vector2(0.0, bob)
	offset = data.offset_for(sighting.route.vessel) + shift


func _come_into_view(sighting: RouteSighting, swims: bool, slides: bool, frames: SpriteFrames, wanted: StringName) -> void:
	# el-espejo-brilla: a boat and a pod keep off the beach they are called from.
	var session := CoopSession.of(sighting)
	_rest = data.shift_for(sighting.route, sighting.position, session.terrain) if session != null else Vector2.ZERO
	shift = _rest
	var late: bool = _age_s > SEEN_AFTER_S
	visible = true
	arrival.going = 0
	self_modulate.a = 1.0
	if swims:
		if pod == null:
			pod = SightingPod.new()
			add_child(pod)
		pod.frames = frames
		pod.position = data.offset_for(sighting.route.vessel) + _rest
		pod.come(not late)
	elif slides and late and session != null:
		arrival.come(_open_way(sighting, session))
	var size: Vector2 = frames.get_frame_texture(wanted, 0).get_size()
	_bobs = frames.get_frame_count(wanted) == 1 and session != null and SightingArt._ashore(sighting.position + data.offset_for(sighting.route.vessel) + _rest, size, session.terrain) == 0


func _swim(delta: float, here: bool) -> void:
	if not here:
		pod.leave()
	elif pod.leaving_s >= 0.0:
		pod.come(false)
	pod.advance(delta)
	visible = not pod.over()


func _slide(delta: float, here: bool, sighting: RouteSighting) -> void:
	var session := CoopSession.of(sighting)
	if not here and arrival.going >= 0:
		arrival.leave(_open_way(sighting, session, true) if session != null else Vector2.RIGHT)
	elif here and arrival.going < 0:
		arrival.come(arrival.way)
	arrival.advance(delta)
	self_modulate.a = arrival.alpha()
	visible = not arrival.over()


func _open_way(sighting: RouteSighting, session: CoopSession, out: bool = false) -> Vector2:
	var ways: Array[Vector2] = SightingArrival.FROM.duplicate()
	if out:
		ways.reverse()
	var size: Vector2 = data.frames_for_route(sighting.route).get_frame_texture(data.animation_for_route(sighting.route, sighting.stage()), 0).get_size()
	return SightingArrival.open_way(ways, sighting.position + data.offset_for(sighting.route.vessel) + _rest, size, session.terrain)
