class_name PatrolLook
extends Node2D
## A patrol boat's look (guardacostas-stealth decision 11): the `PatrolLook` child of creature.tscn, in
## `art_view`, used on every peer, the host's too. For a boat in sight (its lap or an alert) it draws the
## launch (art-guardacostas D3): GuardacostasArt's hull on `hull`, side-on and mirrored when heading
## west, from its stern or its bow when heading up or down the picture (del-agua-a-la-balsa), `move` while its drawn position moves and `idle` otherwise, drawn so its searchlight covers the
## boat's position, cut at its water line and see-through round a swimmer behind it (barcos-de-verdad); and, while the boat's light is on, the searchlight
## as a PointLight2D with the generated cone texture (PatrolCone) rotated to the beam: under the night
## CanvasModulate a light brightens the sand it covers, which reads as a searchlight. It also speaks the
## loudhailer: when the boat's `alert_serial` changes, a call window over the boat (art-guardacostas D6,
## the session's `show_call`) shows a line of its PatrolData in the session's language: `alert_lines_<locale>` when the boat is
## alerting after the change (PatrolRoute.is_alert_state: a lock, a search, a chase or a docked boat), else `give_up_lines_<locale>`;
## atencion-atencion: of its ways, the one this peer's player never read or read longest ago
## (CoopSession.called), the plain first one before any other. It reads the creature's synced
## position, facing, state, clock, beam, light and serial and never writes any of them. A creature that
## is not a patrol boat draws nothing.
##
## la-vigilancia: the cone is drawn at the reach of the boat's synced `vigilance` level (the texture
## scaled from the base reach), and the first time the boat is in sight at a level higher than the one
## last called, the loudhailer calls one of that level's ways (`vigil_ways`).
## un-texto-a-la-vez: it waits until that boat's last call has been read, and of several boats one calls a
## level: the next one says it is the same (`vigil_echo_<locale>`), once an island, and the others nothing. CreatureRig processes no frames, so tests drive `step` themselves.
## la-ultima-lectura: what it tells of the watch comes on a quiet pass: not while it is after somebody or has its
## people ashore, nor right after it was said that all is quiet.
##
## te-llevan-preso (art-pass "The launch comes from the open sea", "Whoever is in a guard's boat sits in it"): the rule
## has the boat there or gone from one instant to the next; drawn, it sails in from the open sea in the last seconds of
## its horizon and out to it from where it was last seen, its light and whoever is on its deck with it (`trip`). Whoever
## it hauled aboard, or its dinghy brought, sits on the deck behind the near rail (BoatRider). hasta-la-lancha: for a
## peer that joins when they are there already, too.

## Every patrol look of the tree: the boats of an island ask each other who has called a level.
const GROUP: StringName = &"patrol_looks"
## lo-que-acaba-de-pasar, la-ultima-lectura: what a boat has called out of these is not called again by any boat of the
## island for this long: the light turns to the next one, and nobody shouts the same thing every twenty seconds, nor
## two boats at one swimmer.
const ONCE_CAUSES: Array[StringName] = [&"noise", &"smoke", &"water"]
const AGAIN_S: float = 60.0
## la-ultima-lectura: how long after a boat said that all is quiet no other word of the watch comes, and how long ago
## at most another's was called for it to be the same (`vigil_echo_<locale>`).
const QUIET_S: float = 20.0
const ECHO_S: float = 15.0
const LIGHT_COLOR: Color = Color(1.0, 0.93, 0.72)
const LIGHT_ENERGY: float = 1.2
const MOVE: StringName = &"move"
const IDLE: StringName = &"idle"
## How far the drawn boat moves in a frame before it shows `move`.
const MOVING_PX: float = 0.01
## barcos-de-verdad: the hull sorts, and hides whoever is past it, from this many px over its water line.
const AFLOAT_PX: float = 3.0
## del-agua-a-la-balsa: how long a hull that turns right round is seen from its bow or its stern on the way.
const COMES_ROUND_S: float = 0.4
## te-llevan-preso: how long the launch takes to come in from the open sea or to go out to it, how far it is seen on the
## way, and how long and in how many steps it fades at the far end.
const SAIL_S: float = 1.6
const SAIL_PX: float = 112.0
const FADE_S: float = 0.6
const FADE_STEPS: float = 4.0
## The boat's clock went on more than this since it was last drawn: nobody watched it come or go.
const UNWATCHED_S: float = 1.0
## How the water is looked over for the way out: in steps of this many px.
const LOOK_PX: float = 16.0
## Whoever is on the deck: they sort over the hull and under its near side; hauled aboard no farther from the boat.
const DECK_PX: float = 1.0
const HAULED_PX: float = 48.0
## How long somebody who is taken may be in none of the boats drawn.
const UNSEATED_S: float = 0.4
## The place on the stern of a hull of its own (la-moto), from the boat's: from the side with the bow toward +x, and
## from an end.
const OWN_STERN: Vector2 = Vector2(-26.0, -4.0)
const OWN_STERN_END: Vector2 = Vector2(0.0, 6.0)

enum Trip {
	## At the place its rule has it, or nowhere.
	NONE,
	IN,
	OUT,
}

## True while the hull is drawn (the boat is in its lap or an alert).
var hull_visible: bool = false
## The launch's sprite, or null before the first step of a patrol boat.
var hull: AnimatedSprite2D = null
## True while the hull shows mirrored (heading west), or did when it was last seen from its side.
var mirrored: bool = false
## The searchlight, or null before the first step of a patrol boat.
var light: PointLight2D = null
## The loudhailer line shown last, and how many have been shown.
var last_line: String = ""
var lines_shown: int = 0

## la-moto: true while the hull is drawn from the patrol's own frames (on its middle), not the launch's.
var own_hull: bool = false
## un-texto-a-la-vez: the level this boat has called itself, and whether it said it was the same as another's.
var vigil_said: int = 0
var vigil_echoed: bool = false

## del-agua-a-la-balsa: the view of the hull drawn, CreatureAnim.SIDE, UP (from its stern) or DOWN (from its bow).
var view: StringName = CreatureAnim.SIDE

## te-llevan-preso: the way it is on, outside its rule, and who is on its deck.
var trip: Trip = Trip.NONE
var riders: Array[BoatRider] = []

var _near: NearSide = null
var _trip_s: float = 0.0
# The way to the open sea, and where the boat was last drawn in sight (absolute px).
var _sea: Vector2 = Vector2.ZERO
var _left_at: Vector2 = Vector2.INF
# In sight at the last step (-1: there was none), the boat's clock then, and its light.
var _was_in_sight: int = -1
var _route_t: float = 0.0
var _shone: bool = false
var _seen_before: bool = false
# hasta-la-lancha: this peer first saw the boat in sight with its squad gone, and it has not left or landed one since.
var _came_late: bool = false
var _unseated_s: float = 0.0
var _turn: SideTurn = SideTurn.new()
var _has_ends: bool = false
var _serial: int = -1
# la-vigilancia: the level whose line was called last (-1 before the first step learns it).
var _vigil_called: int = -1
# un-texto-a-la-vez: how long its last call still takes to read.
var _call_left_s: float = 0.0
# la-ultima-lectura: seconds since its last call and since it said that all was quiet, and the level that last call was
# about (0: anything else).
var _call_ago_s: float = INF
var _quiet_ago_s: float = INF
var _last_vigil: int = 0
# lo-que-acaba-de-pasar: seconds since this boat called each cause out, whether the alert on now was called out by it, and
# whether it was not, because of the same cause called just before.
var _cause_ago_s: Dictionary[int, float] = {}
var _called_out: bool = false
var _hushed: bool = false
var _last_position: Vector2 = Vector2.INF
var _art: GuardacostasArt = GuardacostasArt.standard()


func _ready() -> void:
	# After the creature's own physics callbacks and the players' look: reads this frame's state.
	process_priority = 1
	add_to_group(GROUP)


func _process(delta: float) -> void:
	step(delta)


## Draws the boat as it is now, `delta` seconds after the last step.
func step(delta: float) -> void:
	_call_left_s = maxf(_call_left_s - delta, 0.0)
	_call_ago_s += delta
	_quiet_ago_s += delta
	for cause: int in _cause_ago_s:
		_cause_ago_s[cause] += delta
	var creature := get_parent() as Creature
	if creature == null or not creature.is_patrol():
		_hide()
		return
	var state: int = creature.state_id
	# te-llevan-preso: a guest hears that it is there some frames before where.
	var in_sight: bool = PatrolRoute.is_in_sight_state(state) and (_was_in_sight != 0 or creature.has_come())
	hull_visible = in_sight
	if hull == null:
		_make_hull(creature.data.patrol)
	_sail(creature, in_sight, delta)
	_draw_hull(creature, delta)
	_step_deck(creature, delta)
	if light == null:
		_make_light(creature.data.patrol)
	_shine(creature, in_sight)
	if not _speak(creature, state):
		_speak_vigilance(creature, in_sight)


## The top of the drawn launch over the boat's position, where a call window's tail points
## (art-guardacostas D6).
static func top_y() -> float:
	var art: GuardacostasArt = GuardacostasArt.standard()
	return art.hull_top_y() if art != null else -16.0


# --- in from the open sea and out to it (te-llevan-preso) ------------------------------------------

# Begins, goes on with and ends the boat's way in or out, and puts the whole drawing where it is on it.
func _sail(creature: Creature, in_sight: bool, delta: float) -> void:
	var watched: bool = _was_in_sight >= 0 and absf(creature.route_t - _route_t) <= UNWATCHED_S + delta
	_route_t = creature.route_t
	_trip_s += delta
	if in_sight:
		# Called by a raft it saw leave, the rule has it at its place with no horizon before it: its clock jumps, and it is
		# seen to come all the same.
		if _was_in_sight == 0 and (trip != Trip.IN if watched else PatrolRoute.is_alert_state(creature.state_id)):
			_set_out(creature, Trip.IN, 0.0)
	elif _was_in_sight == 1:
		if watched and _left_at.is_finite():
			_set_out(creature, Trip.OUT, 0.0)
	elif creature.state_id == PatrolRoute.State.HORIZON:
		var left_s: float = creature.data.patrol.horizon_warning_s - creature.route_t
		if trip != Trip.IN and watched and left_s <= SAIL_S:
			_set_out(creature, Trip.IN, SAIL_S - left_s)
	elif trip == Trip.IN:
		# Called home before it was there.
		_set_out(creature, Trip.OUT, 0.0)
	_was_in_sight = 1 if in_sight else 0
	if trip == Trip.OUT and (in_sight or _trip_s >= SAIL_S):
		trip = Trip.NONE
	elif trip == Trip.IN and in_sight and _trip_s >= SAIL_S:
		trip = Trip.NONE
	var share: float = clampf(_trip_s / SAIL_S, 0.0, 1.0)
	var off: Vector2 = Vector2.ZERO
	match trip:
		Trip.IN:
			off = _sea * SAIL_PX * (1.0 - share) * (1.0 - share)
		Trip.OUT:
			off = _left_at + _sea * SAIL_PX * share * share - creature.global_position
	position = off.round()
	modulate.a = sail_alpha()
	if trip != Trip.OUT:
		_left_at = creature.global_position + position


func _set_out(creature: Creature, way: Trip, since_s: float) -> void:
	_sea = _open_sea(creature, _left_at if way == Trip.OUT else creature.global_position)
	trip = way if _sea != Vector2.ZERO else Trip.NONE
	_trip_s = since_s


## How much of the boat is drawn on its way, in even steps: all of it at the place its rule has it.
func sail_alpha() -> float:
	if trip == Trip.NONE:
		return 1.0
	var near_s: float = _trip_s if trip == Trip.IN else SAIL_S - _trip_s
	return clampf(ceilf(near_s / FADE_S * FADE_STEPS) / FADE_STEPS, 0.0, 1.0)


# The way from `at` with nothing but water on it for as far as the boat is seen to go, and land the nearest behind it.
func _open_sea(creature: Creature, at: Vector2) -> Vector2:
	var best: Vector2 = Vector2.ZERO
	var best_px: float = INF
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP] as Array[Vector2]:
		var px: float = 0.0
		while px <= SAIL_PX and GroundLook.is_water(creature, at + way * px):
			px += LOOK_PX
		if px <= SAIL_PX:
			continue
		var behind: float = 0.0
		while behind < SAIL_PX * 8.0 and GroundLook.is_water(creature, at - way * behind):
			behind += LOOK_PX
		if behind < best_px:
			best_px = behind
			best = way
	return best


# The searchlight, at the boat's rule; on its way in it comes up in steps, and on its way out it goes down as it goes.
func _shine(creature: Creature, in_sight: bool) -> void:
	light.texture_scale = reach_scale(creature.data.patrol, creature.vigilance)
	light.energy = LIGHT_ENERGY * (sail_alpha() if in_sight or trip == Trip.OUT else sail_alpha() * 0.5)
	if in_sight:
		light.visible = creature.light_on
		light.rotation = deg_to_rad(creature.beam)
		_shone = creature.light_on
	elif trip == Trip.IN:
		light.visible = creature.data.patrol.searchlight_phases.has(WeatherManager.phase())
		light.rotation = (-_sea).angle()
	else:
		light.visible = trip == Trip.OUT and _shone


# --- the deck (te-llevan-preso) --------------------------------------------------------------------

## Whoever its dinghy brought alongside climbs over to the deck.
func take_aboard(rider: BoatRider) -> void:
	if not is_instance_valid(rider):
		return
	rider.change_to(self)
	rider.place = BoatRider.free_place(riders)
	riders.append(rider)


func _step_deck(creature: Creature, delta: float) -> void:
	for index: int in range(riders.size() - 1, -1, -1):
		var gone: bool = not is_instance_valid(riders[index]) or not riders[index].holds()
		if not gone and hull.visible:
			continue
		if is_instance_valid(riders[index]):
			riders[index].leave()
		riders.remove_at(index)
	if creature.is_inside_tree():
		var waits: PlayerBody = null
		for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
			var body := node as PlayerBody
			if body == null or body.multiplayer != creature.multiplayer or BoatRider.of(body) != null:
				continue
			if body.taken and body.led_away:
				waits = body
			if not hull_visible or not body.captive_aboard:
				continue
			if (body.left_island and not body.led_away) or body.global_position.distance_to(creature.global_position) > HAULED_PX:
				continue
			var made := BoatRider.board(body, self, true, not _seen_before)
			if made != null:
				made.place = BoatRider.free_place(riders)
				riders.append(made)
		_seat_the_rowed(creature)
		# Taken, and no boat this peer sees has them, not even the dinghy that is about to: nobody who is gone stands on
		# the beach.
		_unseated_s = _unseated_s + delta if waits != null else 0.0
		if _unseated_s > UNSEATED_S:
			IslandArrival.out_of_sight(waits)
	_seen_before = true
	for rider: BoatRider in riders:
		var seat: Vector2 = deck_px(rider.place)
		var ground: float = hull.position.y + DECK_PX
		rider.sit(delta, global_position + Vector2(seat.x, ground), ground - seat.y)
		if rider.over >= 1.0 and rider.body.taken:
			# At the launch: whoever is taken watches somebody else from here on.
			IslandArrival.out_of_sight(rider.body)
	_show_near_side()


# hasta-la-lancha: whoever the squad has rowed out sits on the deck, for a peer as well that did not see them come over
# from the dinghy: it joined later, or players had stolen the dinghy.
func _seat_the_rowed(creature: Creature) -> void:
	_came_late = (_came_late or not _seen_before) and hull_visible and creature.squad_state == PatrolRoute.Squad.NONE
	if not hull_visible or creature.squad_state != PatrolRoute.Squad.NONE:
		return
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		var body := node as PlayerBody
		if body == null or body.multiplayer != creature.multiplayer or not BoatRider.was_set_down(body, creature):
			continue
		if not ((body.captive and not body.captive_aboard and body.led_away) or (body.taken and _came_late)):
			continue
		if BoatRider.of(body) != null or not _is_theirs(creature, body):
			continue
		var made := BoatRider.board(body, self, false, true)
		if made != null:
			made.place = BoatRider.free_place(riders)
			riders.append(made)


# Whether `creature` is the boat whose squad set `body` down. While another's is out, a captive is that one's, led past
# here, and so is whoever lies at its own landing. Of two that landed theirs at one place it is the nearer.
static func _is_theirs(creature: Creature, body: PlayerBody) -> bool:
	for node: Node in creature.get_tree().get_nodes_in_group(GROUP):
		var other := node.get_parent() as Creature
		if other == null or other == creature or other.multiplayer != creature.multiplayer or not other.is_patrol():
			continue
		if other.squad_state != PatrolRoute.Squad.NONE and (body.captive or other.landing == creature.landing):
			return false
		if other.landing == creature.landing and other.global_position.distance_to(body.global_position) < creature.global_position.distance_to(body.global_position):
			return false
	return true


## Where whoever has place `index` on the deck sits, from the boat's place, for the hull as it is drawn now.
func deck_px(index: int) -> Vector2:
	if own_hull:
		return Vector2(-OWN_STERN.x if mirrored else OWN_STERN.x, OWN_STERN.y) if view == CreatureAnim.SIDE else OWN_STERN_END
	var spots: Array[Vector2i] = _art.hull_deck if view == CreatureAnim.SIDE else (_art.hull_deck_up if view == CreatureAnim.UP else _art.hull_deck_down)
	if spots.is_empty():
		return Vector2.ZERO
	var spot: Vector2i = spots[index % spots.size()]
	if hull.flip_h:
		spot.x = _art.hull_cell.x - 1 - spot.x
	return hull.position + hull.offset + Vector2(spot)


# The hull's near rail over whoever sits on the deck; nothing with nobody there.
func _show_near_side() -> void:
	var wanted: bool = not riders.is_empty() and hull.visible and not own_hull
	if not wanted:
		if _near != null:
			_near.visible = false
		return
	if _near == null:
		_near = NearSide.along(_art.hull_rail)
		add_child(_near)
	_near.visible = true
	_near.rail_of(_art.hull_rail if view == CreatureAnim.SIDE else (_art.hull_rail_up if view == CreatureAnim.UP else _art.hull_rail_down))
	_near.show_of(hull.sprite_frames.get_frame_texture(hull.animation, hull.frame), hull.position, hull.offset, hull.flip_h, hull.material)


func _make_hull(patrol: PatrolData) -> void:
	# Its lamp is on the boat's position and its water line well south of it: the hull sorts by the second.
	y_sort_enabled = true
	hull = AnimatedSprite2D.new()
	hull.name = &"Hull"
	hull.centered = false
	hull.sprite_frames = _art.hull_frames if _art != null else null
	# la-moto: a patrol with hull frames of its own (the jet-ski) is drawn from them, on its middle.
	if patrol != null and patrol.hull_frames != null:
		hull.sprite_frames = patrol.hull_frames
		own_hull = true
	_has_ends = hull.sprite_frames != null and SideTurn.has_views(hull.sprite_frames.get_animation_names(), MOVE)
	_turn.through_s = COMES_ROUND_S
	_turn.lasts_s = 0.0
	hull.visible = false
	# Under the searchlight's own child, which lights the sand and not the hull.
	add_child(hull)
	move_child(hull, 0)


# The launch side-on, mirrored by its heading, or from its end, moving or idle, its place on the boat's position.
func _draw_hull(creature: Creature, delta: float) -> void:
	hull.visible = hull_visible or trip != Trip.NONE
	var goes: Vector2 = creature.facing
	if trip != Trip.NONE:
		goes = _sea if trip == Trip.OUT else -_sea
	var heading: Vector2 = _turn.step(goes, _has_ends, delta)
	view = CreatureAnim.facing_suffix(heading) if _has_ends and heading != Vector2.ZERO else CreatureAnim.SIDE
	if view == CreatureAnim.SIDE and absf(heading.x) > 0.01:
		mirrored = heading.x < 0.0
	var moved: bool = trip != Trip.NONE or (_last_position != Vector2.INF and creature.position.distance_to(_last_position) > MOVING_PX)
	_last_position = creature.position
	if not hull.visible or hull.sprite_frames == null:
		return
	hull.flip_h = mirrored and view == CreatureAnim.SIDE
	var patrol: PatrolData = creature.data.patrol
	var corner: Vector2 = _own_offset(patrol) if own_hull else _art.hull_offset(mirrored)
	var row: int = patrol.hull_water_row if own_hull else _art.hull_water_row
	if view != CreatureAnim.SIDE:
		var place: Vector3i = _end_place(patrol)
		corner = -Vector2(place.x, place.y)
		row = place.z
	hull.position.y = corner.y + float(row) - AFLOAT_PX if row > 0 else 0.0
	hull.offset = corner - hull.position
	var animation: StringName = MOVE if moved else IDLE
	if view != CreatureAnim.SIDE:
		animation = StringName("%s_%s" % [animation, view])
	if hull.sprite_frames.has_animation(animation) and (not hull.is_playing() or hull.animation != animation):
		hull.play(animation)
	BoatAfloat.put(hull, AFLOAT_PX if row > 0 else BoatAfloat.UNCUT_Y)


## se-ve-al-preso: what the hull covers of the picture as it lies, down to its water line, from the boat's place: by the
## way it faces, not by the turn it is still drawn in, and whichever way its bow is, so it is the same on every screen.
func lies_in(creature: Creature) -> Rect2:
	var side: bool = not _has_ends or CreatureAnim.facing_suffix(creature.facing) == CreatureAnim.SIDE
	if own_hull or hull == null or hull.sprite_frames == null:
		return Rect2()
	if side:
		var there: Vector2 = _art.hull_offset(false)
		var back: Vector2 = _art.hull_offset(true)
		return Rect2(there, Vector2(_art.hull_cell.x, _art.hull_water_row)).merge(Rect2(back, Vector2(_art.hull_cell.x, _art.hull_water_row)))
	var up: bool = CreatureAnim.facing_suffix(creature.facing) == CreatureAnim.UP
	var place: Vector3i = _art.hull_up_px if up else _art.hull_down_px
	var size: Vector2 = hull.sprite_frames.get_frame_texture(&"idle_up" if up else &"idle_down", 0).get_size()
	return Rect2(-Vector2(place.x, place.y), Vector2(size.x, place.z))


# The pixel of the end view drawn that lies on the boat's position, and its water row.
func _end_place(patrol: PatrolData) -> Vector3i:
	if own_hull:
		return patrol.hull_up_px if view == CreatureAnim.UP else patrol.hull_down_px
	return _art.hull_up_px if view == CreatureAnim.UP else _art.hull_down_px


# la-moto: the patrol's own hull drawn with its middle on its position, mirrored or not (the frames' first
# cell sets the size), or centred for one that names no middle.
func _own_offset(patrol: PatrolData) -> Vector2:
	var frames: SpriteFrames = hull.sprite_frames
	var animation: StringName = IDLE if frames.has_animation(IDLE) else MOVE
	if not frames.has_animation(animation) or frames.get_frame_count(animation) == 0:
		return Vector2.ZERO
	var size: Vector2 = frames.get_frame_texture(animation, 0).get_size()
	if patrol.hull_middle_px == Vector2i.ZERO:
		return -size / 2.0
	var middle_x: float = size.x - 1.0 - float(patrol.hull_middle_px.x) if mirrored else float(patrol.hull_middle_px.x)
	return -Vector2(middle_x, float(patrol.hull_middle_px.y))


func _make_light(patrol: PatrolData) -> void:
	light = PointLight2D.new()
	light.name = "Searchlight"
	var cone: ImageTexture = PatrolCone.texture(patrol.searchlight_cone_deg, patrol.searchlight_range_tiles)
	light.texture = cone
	# The texture's apex is at its left edge: shift it so the apex is on the boat.
	light.offset = Vector2(cone.get_width() / 2.0, 0.0)
	light.color = LIGHT_COLOR
	light.energy = LIGHT_ENERGY
	light.shadow_enabled = false
	light.visible = false
	add_child(light)


# The loudhailer: the first step only learns the serial (a client that joins mid-alert says nothing),
# each change after it speaks the next line. True when a line was shown.
func _speak(creature: Creature, state: int) -> bool:
	var serial: int = creature.alert_serial
	if _serial < 0:
		_serial = serial
		return false
	if serial == _serial:
		return false
	_serial = serial
	var session: CoopSession = CoopSession.of(creature)
	if session == null:
		return false
	var alerting: bool = PatrolRoute.is_alert_state(state)
	if _is_known(session, creature, alerting):
		return false
	if alerting and PatrolData.ALERT_CAUSES[creature.alert_cause] == &"sweep" and _announces(session, creature):
		return true
	var text: String = session.called(_stem(creature.data, alerting, creature.alert_cause),
			ways_for(creature.data.patrol, CoopSession.locale_of(session), alerting, creature.alert_cause))
	if text.is_empty():
		return false
	_call(session, creature, text)
	if not alerting and creature.alert_cause != PatrolData.TAKEN:
		_quiet_ago_s = 0.0
	return true


# la-ultima-lectura: the squad of a sweep lands because the watch has tightened: that level's own line says that the shore
# will be searched, so it goes in place of the sweep's and not after the search. False when the level was called already.
func _announces(session: CoopSession, creature: Creature) -> bool:
	var level: int = creature.vigilance
	if _vigil_called < 0 or level <= _vigil_called:
		return false
	_vigil_called = level
	if _others(session).any(func(look: PatrolLook) -> bool: return look.vigil_said >= level):
		return false
	return _call_level(session, creature, level)


# lo-que-acaba-de-pasar: whether what `creature` would call out now has just been said: one of ONCE_CAUSES that a boat of
# the island called out moments ago, the end of an alert that nobody announced, or that all is quiet while another boat
# has its people ashore looking. la-ultima-lectura: nor that, over a call of its own that nobody has had time to read, or
# as it leaves for port in a squall.
# A boat that passes by calls out its report always, and so does one with somebody aboard.
func _is_known(session: CoopSession, creature: Creature, alerting: bool) -> bool:
	if creature.data.patrol.passes_by:
		return false
	if alerting:
		var cause: int = creature.alert_cause
		var once: bool = ONCE_CAUSES.has(PatrolData.ALERT_CAUSES[cause])
		var again: bool = once and (_just_called(cause) or _others(session).any(func(look: PatrolLook) -> bool: return look._just_called(cause)))
		if once and not again:
			_cause_ago_s[cause] = 0.0
		_called_out = _called_out or not again
		_hushed = not _called_out
		return again
	var hushed: bool = _hushed
	_hushed = false
	_called_out = false
	if creature.alert_cause == PatrolData.TAKEN:
		return false
	# la-ultima-lectura: a boat that goes back to port for the rain does not go on with its round.
	if LaunchSight.in_port(session):
		_quiet_ago_s = 0.0
		return true
	return hushed or _call_left_s > 0.0 or _others(session).any(func(look: PatrolLook) -> bool:
		return (look.get_parent() as Creature).squad_state != PatrolRoute.Squad.NONE)


func _just_called(cause: int) -> bool:
	return _cause_ago_s.get(cause, INF) < AGAIN_S


func _call(session: CoopSession, creature: Creature, text: String, vigil: int = 0) -> void:
	last_line = text
	lines_shown += 1
	_call_ago_s = 0.0
	_last_vigil = vigil
	_call_left_s = CallWindows.show_s(text)
	session.show_call(creature, text)


# la-vigilancia: the first step learns the level (a joiner hears nothing old); afterwards, the first
# frame the boat is in sight at a higher level than the one last called, it calls that level's line.
# un-texto-a-la-vez: once its last call has been read; and a level another boat has called is not called again.
# la-ultima-lectura: on a quiet pass; and it is the same as what another boat said only while those are its last words.
func _speak_vigilance(creature: Creature, in_sight: bool) -> void:
	var level: int = creature.vigilance
	if _vigil_called < 0:
		_vigil_called = level
		return
	if level <= _vigil_called or not in_sight:
		if level < _vigil_called:
			_vigil_called = level
		return
	if _call_left_s > 0.0 or PatrolRoute.is_alert_state(creature.state_id) or creature.squad_state != PatrolRoute.Squad.NONE:
		return
	var session: CoopSession = CoopSession.of(creature)
	if session == null:
		_vigil_called = level
		return
	var others: Array[PatrolLook] = _others(session)
	if _quiet_ago_s < QUIET_S or others.any(func(look: PatrolLook) -> bool: return look._quiet_ago_s < QUIET_S):
		return
	for other: PatrolLook in others:
		if other.vigil_said < level:
			continue
		if other._call_left_s > 0.0:
			return
		_vigil_called = level
		var echo: String = creature.data.patrol.vigil_echo(CoopSession.locale_of(session))
		if echo.is_empty() or other._last_vigil < level or other._call_ago_s >= ECHO_S or vigil_echoed or others.any(func(look: PatrolLook) -> bool: return look.vigil_echoed):
			return
		vigil_echoed = true
		_call(session, creature, echo, level)
		return
	_vigil_called = level
	_call_level(session, creature, level)


# This boat is the one that tells the island of `level`. False when that level has no words.
func _call_level(session: CoopSession, creature: Creature, level: int) -> bool:
	vigil_said = level
	var text: String = session.called("%s_vigil_%d" % [creature.data.id, level],
			creature.data.patrol.vigil_ways(level, CoopSession.locale_of(session)))
	if text.is_empty():
		return false
	_call(session, creature, text, level)
	return true


# The looks of the other boats in `session`.
func _others(session: CoopSession) -> Array[PatrolLook]:
	var found: Array[PatrolLook] = []
	for node: Node in get_tree().get_nodes_in_group(GROUP) if is_inside_tree() else []:
		var look := node as PatrolLook
		if look != null and look != self and not look.is_queued_for_deletion() and CoopSession.of(look.get_parent()) == session:
			found.append(look)
	return found


## The cone texture's scale at vigilance `level`: the level's reach over the base reach it was drawn at.
static func reach_scale(patrol: PatrolData, level: int) -> float:
	if patrol == null or patrol.searchlight_range_tiles <= 0.0:
		return 1.0
	return patrol.vigil_range_tiles(level) / patrol.searchlight_range_tiles


## The ways of the loudhailer line, in `locale` ("es", else English): while the boat is alerting, the lines of
## what it is about when the patrol has them for its `cause` (por-que-vinieron), else its alert lines;
## otherwise the give-up lines, or what it says as it goes on with somebody it caught aboard.
static func ways_for(patrol: PatrolData, locale: String, alerting: bool, cause: int = 0) -> PackedStringArray:
	var spanish: bool = locale == "es"
	if not alerting:
		var taken: PackedStringArray = patrol.taken_lines_es if spanish else patrol.taken_lines_en
		if cause == PatrolData.TAKEN and not taken.is_empty():
			return taken
		return patrol.give_up_lines_es if spanish else patrol.give_up_lines_en
	var about: PackedStringArray = patrol.cause_ways(cause, locale)
	if not about.is_empty():
		return about
	return patrol.alert_lines_es if spanish else patrol.alert_lines_en


# atencion-atencion: what the ways of that line are remembered by.
static func _stem(data: CreatureData, alerting: bool, cause: int) -> String:
	if not alerting:
		return "%s_%s" % [data.id, "taken" if cause == PatrolData.TAKEN and not data.patrol.taken_lines_es.is_empty() else "give_up"]
	if data.patrol.cause_line(cause, "es").is_empty():
		return "%s_alert" % data.id
	return "%s_%s" % [data.id, PatrolData.ALERT_CAUSES[cause]]


func _hide() -> void:
	hull_visible = false
	trip = Trip.NONE
	if hull != null:
		hull.visible = false
	if light != null:
		light.visible = false
