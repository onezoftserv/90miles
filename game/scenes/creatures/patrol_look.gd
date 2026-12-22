class_name PatrolLook
extends Node2D
## A patrol boat's look (guardacostas-stealth decision 11): the `PatrolLook` child of creature.tscn, in
## `art_view`, used on every peer, the host's too. For a boat in sight (its lap or an alert) it draws the
## launch (art-guardacostas D3): GuardacostasArt's hull on `hull`, side-on and mirrored when heading
## west, `move` while its drawn position moves and `idle` otherwise, drawn so its searchlight covers the
## boat's position, cut at its water line and see-through round a swimmer behind it (barcos-de-verdad); and, while the boat's light is on, the searchlight
## as a PointLight2D with the generated cone texture (PatrolCone) rotated to the beam: under the night
## CanvasModulate a light brightens the sand it covers, which reads as a searchlight. It also speaks the
## loudhailer: when the boat's `alert_serial` changes, a call window over the boat (art-guardacostas D6,
## the session's `show_call`) shows a line of its PatrolData in the session's language: `alert_lines_<locale>` when the boat is
## alerting after the change (PatrolRoute.is_alert_state: a lock, a search, a chase or a docked boat), else `give_up_lines_<locale>`, picked by
## `alert_serial` mod the line count so every peer shows the same line. It reads the creature's synced
## position, facing, state, clock, beam, light and serial and never writes any of them. A creature that
## is not a patrol boat draws nothing.
##
## la-vigilancia: the cone is drawn at the reach of the boat's synced `vigilance` level (the texture
## scaled from the base reach), and the first time the boat is in sight at a level higher than the one
## last called, the loudhailer calls that level's `vigil_lines_<locale>` line. CreatureRig processes no frames, so tests drive `step` themselves.

const LIGHT_COLOR: Color = Color(1.0, 0.93, 0.72)
const LIGHT_ENERGY: float = 1.2
const MOVE: StringName = &"move"
const IDLE: StringName = &"idle"
## How far the drawn boat moves in a frame before it shows `move`.
const MOVING_PX: float = 0.01
## barcos-de-verdad: the hull sorts, and hides whoever is past it, from this many px over its water line.
const AFLOAT_PX: float = 3.0

## True while the hull is drawn (the boat is in its lap or an alert).
var hull_visible: bool = false
## The launch's sprite, or null before the first step of a patrol boat.
var hull: AnimatedSprite2D = null
## True while the hull shows mirrored (heading west).
var mirrored: bool = false
## The searchlight, or null before the first step of a patrol boat.
var light: PointLight2D = null
## The loudhailer line shown last, and how many have been shown.
var last_line: String = ""
var lines_shown: int = 0

## la-moto: true while the hull is drawn from the patrol's own frames (on its middle), not the launch's.
var own_hull: bool = false

var _serial: int = -1
# la-vigilancia: the level whose line was called last (-1 before the first step learns it).
var _vigil_called: int = -1
var _last_position: Vector2 = Vector2.INF
var _art: GuardacostasArt = GuardacostasArt.standard()


func _ready() -> void:
	# After the creature's own physics callbacks and the players' look: reads this frame's state.
	process_priority = 1


func _process(delta: float) -> void:
	step(delta)


## Draws the boat as it is now, `delta` seconds after the last step.
func step(_delta: float) -> void:
	var creature := get_parent() as Creature
	if creature == null or not creature.is_patrol():
		_hide()
		return
	var state: int = creature.state_id
	var in_sight: bool = PatrolRoute.is_in_sight_state(state)
	hull_visible = in_sight
	if hull == null:
		_make_hull(creature.data.patrol)
	_draw_hull(creature)
	if light == null:
		_make_light(creature.data.patrol)
	light.visible = in_sight and creature.light_on
	light.rotation = deg_to_rad(creature.beam)
	light.texture_scale = reach_scale(creature.data.patrol, creature.vigilance)
	if not _speak(creature, state):
		_speak_vigilance(creature, in_sight)


## The top of the drawn launch over the boat's position, where a call window's tail points
## (art-guardacostas D6).
static func top_y() -> float:
	var art: GuardacostasArt = GuardacostasArt.standard()
	return art.hull_top_y() if art != null else -16.0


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
	hull.visible = false
	# Under the searchlight's own child, which lights the sand and not the hull.
	add_child(hull)
	move_child(hull, 0)


# The launch side-on, mirrored by its heading, moving or idle, its lamp on the boat's position.
func _draw_hull(creature: Creature) -> void:
	hull.visible = hull_visible
	if absf(creature.facing.x) > 0.01:
		mirrored = creature.facing.x < 0.0
	var moved: bool = _last_position != Vector2.INF and creature.position.distance_to(_last_position) > MOVING_PX
	_last_position = creature.position
	if not hull_visible or hull.sprite_frames == null:
		return
	hull.flip_h = mirrored
	var corner: Vector2 = _own_offset(creature.data.patrol) if own_hull else _art.hull_offset(mirrored)
	var row: int = creature.data.patrol.hull_water_row if own_hull else _art.hull_water_row
	hull.position.y = corner.y + float(row) - AFLOAT_PX if row > 0 else 0.0
	hull.offset = corner - hull.position
	var animation: StringName = MOVE if moved else IDLE
	if hull.sprite_frames.has_animation(animation) and (not hull.is_playing() or hull.animation != animation):
		hull.play(animation)
	BoatAfloat.put(hull, AFLOAT_PX if row > 0 else BoatAfloat.UNCUT_Y)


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
	var text: String = line_for(creature.data.patrol, CoopSession.locale_of(session), alerting, serial, creature.alert_cause)
	if text.is_empty():
		return false
	last_line = text
	lines_shown += 1
	session.show_call(creature, text)
	return true


# la-vigilancia: the first step learns the level (a joiner hears nothing old); afterwards, the first
# frame the boat is in sight at a higher level than the one last called, it calls that level's line.
func _speak_vigilance(creature: Creature, in_sight: bool) -> void:
	var level: int = creature.vigilance
	if _vigil_called < 0:
		_vigil_called = level
		return
	if level <= _vigil_called or not in_sight:
		if level < _vigil_called:
			_vigil_called = level
		return
	_vigil_called = level
	var session: CoopSession = CoopSession.of(creature)
	if session == null:
		return
	var text: String = creature.data.patrol.vigil_line(level, CoopSession.locale_of(session))
	if text.is_empty():
		return
	last_line = text
	lines_shown += 1
	session.show_call(creature, text)


## The cone texture's scale at vigilance `level`: the level's reach over the base reach it was drawn at.
static func reach_scale(patrol: PatrolData, level: int) -> float:
	if patrol == null or patrol.searchlight_range_tiles <= 0.0:
		return 1.0
	return patrol.vigil_range_tiles(level) / patrol.searchlight_range_tiles


## The loudhailer line for `serial`: the alert lines while the boat is alerting, else the give-up lines,
## in `locale` ("es", else English), picked by serial mod the line count. "" without any.
## por-que-vinieron: an alert says what it is about when the patrol has a line for its cause.
static func line_for(patrol: PatrolData, locale: String, alerting: bool, serial: int, cause: int = 0) -> String:
	var spanish: bool = locale == "es"
	var about: String = patrol.cause_line(cause, locale) if alerting else ""
	if not about.is_empty():
		return about
	var lines: PackedStringArray
	if alerting:
		lines = patrol.alert_lines_es if spanish else patrol.alert_lines_en
	else:
		lines = patrol.give_up_lines_es if spanish else patrol.give_up_lines_en
	if lines.is_empty():
		return ""
	return lines[posmod(serial, lines.size())]


func _hide() -> void:
	hull_visible = false
	if hull != null:
		hull.visible = false
	if light != null:
		light.visible = false
