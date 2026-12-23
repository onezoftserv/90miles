class_name SmokeSigns
extends EdgeSign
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

const LINE_KEY: StringName = &"smoke_sign"

var tuning: SmokeSignTuning = SmokeSignTuning.standard()
## How many times the player remarked on it this run, for the tests.
var lines_said: int = 0

var _met: Dictionary[int, bool] = {}
var _rect: Rect2 = Rect2()
var _t: float = 0.0


func _init() -> void:
	name = &"SmokeSigns"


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
	return window_in(_rect) if shown() else Rect2()


## How big the whole sign is: the smoke, its window's edge, and room for the arrow on any side.
func sign_px() -> Vector2:
	return whole_px(tuning.size_px)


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
	return _edge_rect(point, tuning.size_px)


# The whole camp is met with the first of its people.
func _meet(first: NpcBody, people: Array[NpcBody]) -> void:
	for npc: NpcBody in people:
		if npc.global_position.distance_to(first.global_position) <= tuning.camp_tiles * PlayerBody.TILE_SIZE:
			_met[npc.get_instance_id()] = true


func _on_new_island() -> void:
	_met.clear()


# "There's smoke over there", on the first islands of a run.
func _remark() -> void:
	if lines_said < tuning.lines_a_run and _say_once(LINE_KEY, _text.line(LINE_KEY, CoopSession.locale_of(session)), tuning.line_delay_s, tuning.line_s):
		lines_said += 1


## Which cell of the loop shows now.
func cell() -> int:
	return int(_t / tuning.cell_s) % maxi(int(tuning.sheet.get_width() / tuning.size_px.x), 1)


func _draw() -> void:
	if not shown():
		return
	draw_texture_rect_region(tuning.sheet, _draw_window(_rect), Rect2(Vector2(tuning.size_px.x * cell(), 0.0), tuning.size_px))
