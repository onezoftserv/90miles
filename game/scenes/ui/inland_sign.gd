class_name InlandSign
extends EdgeSign
## la-que-no-salio (ui-shell "A red rag inland"): what somebody left far inland (InlandPieces) flies a red
## rag on a pole. While this peer's player has not been to it and nobody has taken anything from it, the
## rag waves at the view's edge in its direction, and once an island the player says which way it is from
## the landing, in one of several ways. Each peer draws its own; nothing is sent. The same with 1 player.

const LINE_KEY: StringName = &"inland_rag"
## la-ultima-lectura: the same where the pole that a bottle's letter tells of stands too, which is another one.
const OTHER_KEY: StringName = &"inland_rag_otro"
## la-tropa-entera: and the same for a friend of whoever read that letter.
const SECOND_KEY: StringName = &"inland_rag_segundo"
## BotellaKeeper, by name: its class names the island's keeper, which preloads the island.
const BOTTLE: NodePath = ^"Travel/Botella"

var tuning: InlandPiecesTuning = InlandPiecesTuning.standard()

var _been: bool = false
var _rect: Rect2 = Rect2()
var _t: float = 0.0


func _init() -> void:
	name = &"InlandSign"


## Places the rag for this frame, or hides it.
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
func rag_rect() -> Rect2:
	return _rect


## What stands far inland on this island with nothing taken from it yet, or null.
func site() -> SetPieceSite:
	if not is_instance_valid(session):
		return null
	for id: StringName in tuning.pieces:
		var found := session.get_node_or_null(NodePath(SetPieceSite.NAME_FORMAT % id)) as SetPieceSite
		if found != null and not found.is_queued_for_deletion() and found.is_open():
			return found
	return null


func _place(delta: float) -> Rect2:
	var player: PlayerBody = _player()
	if player == null:
		return Rect2()
	_follow_island(delta)
	var at: SetPieceSite = site()
	if at == null or _been:
		return Rect2()
	var point: Vector2 = _at(at)
	if SiteArrow.VIEW.has_point(point):
		_been = at.global_position.distance_to(player.global_position) <= tuning.seen_tiles * PlayerBody.TILE_SIZE
		return Rect2()
	if held or _blind():
		return Rect2()
	return _edge_rect(point, tuning.size_px)


func _on_new_island() -> void:
	_been = false


func _remark() -> void:
	var at: SetPieceSite = site()
	var player: PlayerBody = _player()
	if at == null or player == null:
		return
	var locale: String = CoopSession.locale_of(session)
	var way: StringName = VariantWatch.heading_key(at.cell - CreatureNav.cell_of(player.global_position))
	var bottle: Node = session.get_node_or_null(BOTTLE)
	var key: StringName = LINE_KEY
	if bottle != null and bottle.call(&"on_wreck_island") == true:
		# la-tropa-entera: whoever has the pole only from their libreta says that there are two, and nothing of a letter.
		key = OTHER_KEY if bottle.call(&"knows_of_wreck") == true else SECOND_KEY
	_say_once(key, _text.line(key, locale), tuning.line_delay_s, tuning.line_s, _text.line(way, locale))


func _draw() -> void:
	if not shown():
		return
	var cloth: Rect2 = _draw_window(_rect)
	var foot := Vector2(cloth.position.x + 2.0, cloth.end.y)
	var high: float = cloth.size.y - 2.0
	draw_rect(Rect2(foot - Vector2(1.0, high + 1.0), Vector2(4.0, high + 1.0)), tuning.outline_color)
	draw_rect(Rect2(foot - Vector2(0.0, high), Vector2(2.0, high)), tuning.pole_color)
	# The rag, a column a pixel: it hangs from the pole and its waves grow towards the loose end.
	var long: int = int(cloth.size.x) - 6
	var columns: Array[Vector2] = []
	for x: int in long:
		var share: float = float(x) / long
		columns.append(Vector2(foot.x + 2.0 + x, foot.y - high + 1.0 + roundf(sin((_t / tuning.wave_s - share) * TAU) * 1.6 * share)))
	for top: Vector2 in columns:
		draw_rect(Rect2(top - Vector2(0.0, 1.0), Vector2(2.0, 10.0)), tuning.outline_color)
	for index: int in long:
		var folded: bool = sin((_t / tuning.wave_s - float(index) / long) * TAU) < -0.3
		draw_rect(Rect2(columns[index], Vector2(1.0, 8.0)), tuning.fold_color if folded else tuning.rag_color)
