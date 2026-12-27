class_name RouteSightingLook
extends AnimatedSprite2D
## A route sighting's look (route sightings art pass): the `Look` child of a RouteSighting, in
## `art_view`. Every frame it reads its sighting (shown, vessel, care stage) and plays the animation
## SightingArt picks, centred on the sighting's origin and moved by the vessel's offset, and out over the
## water for one that keeps off the beach; hidden while the sighting is not showing. It never writes the
## sighting, and each peer draws the stage it holds. barcos-de-verdad: a boat (SightingArt.water_rows) is
## cut at its water line and turns see-through round whoever stands behind it; it sorts by where it lies.
## la-tierra-viva: a boat that keeps off the beach comes in from farther out and leaves the same way
## (SightingArrival), and the pod comes up one dolphin at a time (SightingPod); whoever lands in the middle
## of its hour finds it in its place. A carrier with one picture that lies afloat dips by a pixel.
## lo-que-el-ciclon-se-lleva: a boat that the hurricane takes before this peer's eyes drifts out to sea; one whose work is
## done in their sight (the tarp tied over it) gets the puff of any finished work with its new picture.

const NODE_NAME: StringName = &"Look"
## Pier.GROUP: named here so that this script, read early, does not read the island's.
const DOCKS: StringName = &"piers"
## los-trastos-del-monte: read when it is first needed, as site_placer.gd does: named as a class here it
## closes a ring of loads with the session that leaves build_site.tscn empty.
const SEE_THROUGH_PATH: String = "res://scenes/art/see_through.gd"
## la-tierra-viva: a window that opens after the island has been up this long is seen opening.
const SEEN_AFTER_S: float = 1.0
## Seconds a carrier of one picture is up, and down, by a pixel.
const BOB_S: float = 0.8
## Where the puffs of a finished work open on a boat, from its middle: it is some three of them long.
const PUFFS_AT: Array[float] = [-22.0, 0.0, 22.0]
## StormTaken.GROUP, by its text: that script names the session.
const TAKEN: StringName = &"storm_takes"

var data: SightingArt = SightingArt.standard()
## el-espejo-brilla: how far out the carrier is drawn from its sighting (SightingArt.shift_for), read from
## the ground each time it comes into view, and again when the island has put up a dock; la-tierra-viva: and
## on its way in or out.
var shift: Vector2 = Vector2.ZERO
var arrival: SightingArrival = SightingArrival.new()
var pod: SightingPod = null

var _rest: Vector2 = Vector2.ZERO
var _docks_seen: int = -1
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
	if sighting.gone and _torn_away(delta, sighting):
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
	elif _docks_up() != _docks_seen:
		_look_for_room(sighting, CoopSession.of(sighting))
		position = _rest
	if swims:
		_swim(delta, here)
		return
	if sprite_frames != frames:
		sprite_frames = frames
	if animation != wanted or not is_playing():
		if wanted == SightingArt.WRECK_MENDED and (animation == SightingArt.WRECK_SUNK or animation == SightingArt.WRECK_BAILED) and is_playing() and _age_s > SEEN_AFTER_S:
			_puff()
		play(wanted)
	if slides:
		_slide(delta, here, sighting)
		if not visible:
			return
	shift = _rest + arrival.offset()
	position = shift
	# It dips into the water, whose line stays.
	offset = data.offset_for_route(sighting.route) + Vector2(0.0, 1.0 if _bobs and fposmod(_age_s, BOB_S * 2.0) >= BOB_S else 0.0)
	# A swimmer keeps the ripple painted in its own frames.
	if data.water_rows.has(sighting.route.id):
		BoatAfloat.put(self, data.float_px)
	elif not has_node(^"SeeThrough"):
		# los-trastos-del-monte: a car is as tall as who stands behind it.
		(load(SEE_THROUGH_PATH) as GDScript).call(&"over", self)


# A boat that nobody tied, on its way out as the storm tears it off; false when there is none to see: it was gone
# before this peer came, or out of sight.
func _torn_away(delta: float, sighting: RouteSighting) -> bool:
	if not visible or not sighting.route.storm_tie or sighting.freed:
		return false
	if not arrival.torn:
		if _age_s <= SEEN_AFTER_S:
			return false
		var session := CoopSession.of(sighting)
		arrival.tear_off(_open_way(sighting, session) if session != null else Vector2.LEFT)
		add_to_group(TAKEN)
	arrival.advance(EarClock.s(delta))
	self_modulate.a = arrival.alpha()
	shift = _rest + arrival.offset()
	position = shift
	visible = not arrival.over()
	if not visible:
		remove_from_group(TAKEN)
	return true


## Where it is drawn on the screen while the storm takes it, the first of its way with it.
func busy_rect() -> Rect2:
	var size: Vector2 = sprite_frames.get_frame_texture(animation, frame).get_size()
	return get_global_transform_with_canvas() * Rect2(offset - size / 2.0, size).grow(8.0)


# The puff of a finished work, over the whole of it.
func _puff() -> void:
	for along: float in PUFFS_AT:
		var puff := BuildPuff.new()
		# Its dust and none of the knocks: the boat has a sound of its own (CreatureSounds).
		puff.half = true
		puff.position = offset + Vector2(along, 0.0)
		add_child(puff)


func _come_into_view(sighting: RouteSighting, swims: bool, slides: bool, frames: SpriteFrames, wanted: StringName) -> void:
	var session := CoopSession.of(sighting)
	_look_for_room(sighting, session)
	shift = _rest
	position = shift
	var late: bool = _age_s > SEEN_AFTER_S
	visible = true
	arrival.going = 0
	self_modulate.a = 1.0
	if swims:
		if pod == null:
			pod = SightingPod.new()
			add_child(pod)
		pod.frames = frames
		pod.position = data.offset_for_route(sighting.route)
		pod.come(not late)
	elif slides and late and session != null:
		arrival.come(_open_way(sighting, session))
	_bobs = frames.get_frame_count(wanted) == 1 and session != null and SightingArt._ashore(_lies(sighting), session.terrain) == 0


# el-espejo-brilla: a boat and a pod keep off the beach they are called from.
func _look_for_room(sighting: RouteSighting, session: CoopSession) -> void:
	_docks_seen = _docks_up()
	_rest = data.shift_for(sighting.route, sighting.position, session.terrain, _docks(session)) if session != null else Vector2.ZERO


# What has to lie on water of the carrier in its place, in the session's pixels.
func _lies(sighting: RouteSighting) -> Rect2:
	var lies: Rect2 = data.afloat_rect(sighting.route)
	lies.position += sighting.position + _rest
	return lies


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
	return SightingArrival.open_way(ways, _lies(sighting), session.terrain)


func _docks_up() -> int:
	return get_tree().get_node_count_in_group(DOCKS) if is_inside_tree() else 0


# The docks of the island `session` plays on (its decor is the session's sibling), in the session's pixels.
func _docks(session: CoopSession) -> Array[Rect2]:
	var found: Array[Rect2] = []
	var island: Node = session.get_parent()
	for node: Node in get_tree().get_nodes_in_group(DOCKS):
		if island != null and island.is_ancestor_of(node):
			var dock: Rect2 = node.call(&"boards_rect")
			found.append(Rect2(dock.position - session.global_position, dock.size))
	return found
