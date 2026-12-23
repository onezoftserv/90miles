class_name SmokeSigns
extends Control
## el-humito (ui-shell "Smoke inland"): people on the island keep a fire, and its smoke is seen from
## anywhere on it. While somebody this peer's player has not met yet stands out of view, one wisp of
## smoke climbs at the view's edge, where the line from the view's centre to them leaves FRAME: the
## nearest first, then the next. People standing together share one. It says that somebody is there, never who. The first times in a run the player remarks on it.
## No smoke for somebody who hides (NpcData.shows_smoke), none in a weather that blinds sight, none for
## a player at sea, and it never covers a HUD window or an arrow. Each peer draws its own from the people
## every peer already has: nothing is sent and the simulation never changes. The same with 1 player.
## el-humo-se-ve: puffs that leave a small fire, grow, lean and come apart, painted by tools/art/smoke.py, in
## a small window of the HUD's with the raft arrow's own arrow beside it: on the bare sand of the view's edge
## it was taken for a fire standing there.

## lejos-de-la-boca: the band the sign keeps to, right under the rows at the top. The raft arrow's starts as low as
## the windows at the sides end, and a sign this tall hung from there over the player's head and what they said.
const FRAME: Rect2 = Rect2(8.0, 48.0, 624.0, 252.0)
## Where four rows of large letters stand over the player's head: they reach up into the band, so with those a sign
## to the north starts beside them, and does not step aside each time somebody speaks.
const LARGE_WORDS: Rect2 = Rect2(234.0, 80.0, 172.0, 100.0)
const LINE_KEY: StringName = &"smoke_sign"
## Steps of 8 px along the frame's edge the smoke tries each way to get clear of a window (the libreta's
## card is 240 px wide).
const SLIDE_TRIES: int = 20
## The window's edge round the smoke, and how far out of the window the arrow's middle stands.
const PAD_PX: float = 2.0
const ARROW_OUT_PX: float = 6.0
const STRAIGHT: Texture2D = preload("res://assets/art/ui/arrow_straight.png")
const DIAGONAL: Texture2D = preload("res://assets/art/ui/arrow_diagonal.png")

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
var _octant: int = 0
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


## The whole sign's rect in HUD pixels, window and arrow; empty while hidden.
func smoke_rect() -> Rect2:
	return _rect


## The window's rect in it.
func window_rect() -> Rect2:
	return _rect.grow(-_arrow_room()) if shown() else Rect2()


## How big the whole sign is: the smoke, its window's edge, and room for the arrow on any side.
func sign_px() -> Vector2:
	return tuning.size_px + Vector2.ONE * 2.0 * (PAD_PX + _arrow_room())


## The way the sign points, one of SiteArrow.DIRECTIONS.
func direction() -> Vector2i:
	return SiteArrow.DIRECTIONS[_octant]


func _arrow_room() -> float:
	return ARROW_OUT_PX + floorf(SiteArrow.ARROW_SIZE.x * 0.5)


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
	var room: Vector2 = sign_px()
	var half: Vector2 = room / 2.0
	# la-jaba-en-la-mano: on a phone, what the buttons leave of it.
	var frame: Rect2 = SiteArrow.free_of(FRAME)
	_octant = SiteArrow.octant_of(point)
	var centre: Vector2 = SiteArrow.place(point, frame).get_center().clamp(frame.position + half, frame.end - half)
	var blocked: Array[Rect2] = []
	blocked.assign(avoid.call())
	if Letra.is_large():
		blocked.append(LARGE_WORDS)
	return TeammatePointers.clear_place(Rect2((centre - half).floor(), room), blocked, 8.0, SLIDE_TRIES, frame)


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


## Which cell of the loop shows now.
func cell() -> int:
	return int(_t / tuning.cell_s) % maxi(int(tuning.sheet.get_width() / tuning.size_px.x), 1)


func _draw() -> void:
	if not shown():
		return
	var window: Rect2 = window_rect()
	draw_style_box(get_theme_stylebox(&"panel", &"HudPanelThin"), window)
	draw_texture_rect_region(tuning.sheet, window.grow(-PAD_PX), Rect2(Vector2(tuning.size_px.x * cell(), 0.0), tuning.size_px))
	var out := Vector2(direction())
	var at: Vector2 = window.get_center().floor() + (out * (window.size * 0.5 + Vector2.ONE * ARROW_OUT_PX)).round()
	SiteArrow.draw_arrow(self, _octant, at, STRAIGHT, DIAGONAL)
