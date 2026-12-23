class_name SmokeSigns
extends Control
## el-humito (ui-shell "Smoke inland"): people on the island keep a fire, and its smoke is seen from
## anywhere on it. While somebody this peer's player has not met yet stands out of view, one wisp of
## smoke climbs at the view's edge, where the line from the view's centre to them leaves the raft-site
## arrow's FRAME: the nearest first, then the next. People standing together share one. It says that
## somebody is there, never who. The first times in a run the player remarks on it.
## No smoke for somebody who hides (NpcData.shows_smoke), none in a weather that blinds sight, none for
## a player at sea, and it never covers a HUD window or an arrow. Each peer draws its own from the people
## every peer already has: nothing is sent and the simulation never changes. The same with 1 player.

const LINE_KEY: StringName = &"smoke_sign"
## Steps of 8 px along the frame's edge the smoke tries each way to get clear of a window (the libreta's
## card is 240 px wide).
const SLIDE_TRIES: int = 16

var tuning: SmokeSignTuning = SmokeSignTuning.standard()
var session: CoopSession = null
var local_peer: int = CoopSession.HOST_ID
## Maps a point of the world's canvas into HUD pixels (RunHud.world_to_hud).
var to_hud: Callable = func(point: Vector2) -> Vector2: return point
## Whether the HUD wants the smoke away (a screen, the crafting list or a sign note).
var held: bool = false
## The rects the smoke never covers (the HUD's windows and the arrows).
var avoid: Callable = func() -> Array[Rect2]: return []
## How many times the player remarked on it this run, for the tests.
var lines_said: int = 0

var _met: Dictionary[int, bool] = {}
var _layout_id: int = 0
var _stood_s: float = 0.0
var _said_here: bool = false
var _rect: Rect2 = Rect2()
var _t: float = 0.0
var _text: HudText = HudText.load_default()


func _init() -> void:
	name = &"SmokeSigns"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Places the smoke for this frame, or hides it.
func tick(delta: float = 0.0) -> void:
	_t += maxf(delta, 0.0)
	var had: bool = shown()
	_rect = _place(delta)
	if shown() or had:
		queue_redraw()
	if shown():
		_remark()


func shown() -> bool:
	return _rect.has_area()


## The smoke's rect in HUD pixels; empty while hidden.
func smoke_rect() -> Rect2:
	return _rect


## The people this peer's player has yet to meet, the nearest first.
func unmet() -> Array[NpcBody]:
	var found: Array[NpcBody] = []
	var player: PlayerBody = _player()
	if player == null:
		return found
	for node: Node in get_tree().get_nodes_in_group(NpcBody.GROUP):
		var npc := node as NpcBody
		if npc == null or npc.is_queued_for_deletion() or npc.data == null or not npc.data.shows_smoke or not npc.is_visible_in_tree():
			continue
		if CoopSession.of(npc) == session and not _met.has(npc.get_instance_id()):
			found.append(npc)
	found.sort_custom(func(a: NpcBody, b: NpcBody) -> bool:
		return a.global_position.distance_squared_to(player.global_position) < b.global_position.distance_squared_to(player.global_position))
	return found


func _player() -> PlayerBody:
	if not is_instance_valid(session) or not is_inside_tree() or session.has_left(local_peer):
		return null
	var player := session.body(local_peer)
	return null if player == null or player.taken or player.captive else player


func _place(delta: float) -> Rect2:
	var player: PlayerBody = _player()
	if player == null:
		return Rect2()
	_follow_island(delta)
	var people: Array[NpcBody] = unmet()
	var tile: float = PlayerBody.TILE_SIZE
	for npc: NpcBody in people:
		if npc.global_position.distance_to(player.global_position) <= tuning.met_tiles * tile and SiteArrow.VIEW.has_point(_at(npc)):
			_meet(npc, people)
	people = people.filter(func(npc: NpcBody) -> bool: return not _met.has(npc.get_instance_id()))
	if people.is_empty() or held or _blind():
		return Rect2()
	var point: Vector2 = _at(people[0])
	if SiteArrow.VIEW.has_point(point):
		return Rect2()
	var frame: Rect2 = SiteArrow.frame
	var half: Vector2 = tuning.size_px / 2.0
	var centre: Vector2 = SiteArrow.place(point).get_center().clamp(frame.position + half, frame.end - half)
	var blocked: Array[Rect2] = []
	blocked.assign(avoid.call())
	return TeammatePointers.clear_place(Rect2((centre - half).floor(), tuning.size_px), blocked, 8.0, SLIDE_TRIES)


# The whole camp is met with the first of its people.
func _meet(first: NpcBody, people: Array[NpcBody]) -> void:
	for npc: NpcBody in people:
		if npc.global_position.distance_to(first.global_position) <= tuning.camp_tiles * PlayerBody.TILE_SIZE:
			_met[npc.get_instance_id()] = true


func _at(npc: NpcBody) -> Vector2:
	return to_hud.call(npc.get_global_transform_with_canvas().origin)


# Fog and a squall hide it (what keeps a launch from being seen, as LaunchSight has it).
func _blind() -> bool:
	var weather: WeatherData = WeatherManager.sky.weather.current
	return weather != null and (weather.patrols_in_port or weather.disabled_senses.has(DataEnums.Sense.SIGHT))


func _follow_island(delta: float) -> void:
	var layout: IslandLayoutData = ChainVariants.layout_on(session)
	var id: int = layout.get_instance_id() if layout != null else 0
	if id != _layout_id:
		_layout_id = id
		_met.clear()
		_stood_s = 0.0
		_said_here = false
	_stood_s += maxf(delta, 0.0)


# "There's smoke over there": this peer's own player, in a bubble only this peer sees.
func _remark() -> void:
	if _said_here or lines_said >= tuning.lines_a_run or _stood_s < tuning.line_delay_s:
		return
	var player: PlayerBody = _player()
	if player == null or not ConditionCheck.can_speak(player) or player.has_node(NodePath(CoopSession.BUBBLE_NAME)):
		return
	_said_here = true
	lines_said += 1
	var locale: String = CoopSession.locale_of(session)
	session.show_bubble(player, OtrosOjos.say(session, LINE_KEY, _text.line(LINE_KEY, locale), locale), null, tuning.line_s)


func _draw() -> void:
	if not shown():
		return
	var foot := Vector2(roundf(_rect.get_center().x), _rect.end.y - 2.0)
	var climb: float = _rect.size.y - tuning.puff_px - 4.0
	# Puffs grow as they climb and shrink away at the top; every outline first, then the shaded side, then
	# the lit one, so the column reads as one.
	for coat: int in 3:
		for i: int in tuning.puffs:
			var t: float = fmod(_t / tuning.rise_s + float(i) / float(tuning.puffs), 1.0)
			var at := foot - Vector2(roundf(sin((t * 1.5 + 0.1) * TAU) * tuning.sway_px * t), roundf(2.0 + climb * t))
			var radius: float = roundf(lerpf(1.0, tuning.puff_px, minf(t * 1.4, 1.0)) * minf((1.0 - t) * 5.0, 1.0))
			if radius < 1.0:
				continue
			match coat:
				0:
					draw_circle(at, radius + 1.0, tuning.outline_color)
				1:
					draw_circle(at, radius, tuning.shade_color)
				2:
					draw_circle(at + Vector2(1.0, -1.0), radius - 1.0, tuning.smoke_color)
	draw_rect(Rect2(foot - Vector2(2.0, 0.0), Vector2(4.0, 2.0)), tuning.ember_color)
