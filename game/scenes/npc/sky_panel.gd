class_name SkyPanel
extends HudHoldPanel
## la-leccion (npcs-dialogue "The night sky panel"): the window where a player points at Polaris,
## opened by Caridad's ask (at her house) or by her charts' "Mirar el cielo" (anywhere). A hold panel
## of its own size in the middle of the screen: the sky drawn by a SkyView, then three rows (who asks,
## a hint, the keys). The arrows move the highlight to the nearest star that way (on a gamepad the
## pad, whose left and right pick a slot elsewhere), interact points at the highlighted star (an ask
## to the host) and closes, pause closes with nothing picked. The sky keeps turning with the clock
## while it is open. It never pauses and closes as the other hold panels do: when its player goes
## down, leaves or walks out of her reach (a sky from her ask; a sky from the charts goes with them).

## The player pointed at `star_id` (the lesson's role sends it to the host).
signal pointed(star_id: StringName)

## The window: centred, above the strip.
const WINDOW_AT: Vector2 = Vector2(150.0, 22.0)
const WINDOW_WIDTH: float = 340.0
## The sky's top-left corner inside the window.
const SKY_AT: Vector2 = Vector2(4.0, 4.0)
## The rows under the sky: who asks, the hint, the keys.
const ROWS: int = 3
const ROW_GAP_PX: float = 3.0
## The panel's own left and right (the arrow keys), and the gamepad's pad left and right.
const LEFT_ACTIONS: Array[StringName] = [&"list_left", &"slot_prev"]
const RIGHT_ACTIONS: Array[StringName] = [&"list_right", &"slot_next"]

var view: SkyView = SkyView.new()
var sky: PolarisSky = null
## The sky's turn now (degrees); it grows while the panel is open.
var turn: float = 0.0
var mode: LeccionTuning.SkyMode = LeccionTuning.SkyMode.CHARTS
var highlighted: StringName = &""
## The teacher's name for the head row.
var teacher_name: String = ""
## The last star pointed at (tests read it).
var picked: StringName = &""
var tuning: LeccionTuning = LeccionTuning.standard()


func _init() -> void:
	super()
	name = "SkyPanel"
	view.position = WINDOW_AT + SKY_AT
	view.size = tuning.sky_size
	add_child(view)


# The rows stand under the sky, in the size the words are read at.
func _lay_out() -> void:
	var rect: Rect2 = panel_rect()
	_panel.position = rect.position
	_panel.size = rect.size
	var line_px: float = Letra.list_row_px()
	var rows_top: float = rect.position.y + SKY_AT.y + tuning.sky_size.y + ROW_GAP_PX
	for index: int in _rows.size():
		var row: Label = _rows[index]
		row.visible = index < ROWS
		Letra.dress(row, true)
		row.position = Vector2(rect.position.x + PADDING.x, rows_top + line_px * index)
		row.size = Vector2(rect.size.x - 2.0 * PADDING.x, line_px)


## lo-chiquito: as tall as the sky and its rows.
func panel_rect() -> Rect2:
	var rows_px: float = Letra.list_row_px() * ROWS + Letra.tail_px()
	return Rect2(WINDOW_AT, Vector2(WINDOW_WIDTH, SKY_AT.y + tuning.sky_size.y + ROW_GAP_PX + rows_px + PADDING.y))


## con-ojos-frescos: the night sky is a paper for the HUD, asked by name: the journey's row and the small pieces of
## the top that it would cut in two go while it is open.
func card_rect() -> Rect2:
	return panel_rect()


func is_showing() -> bool:
	return is_open()


## Opens the panel on `of_sky` at `at_turn` for `of_mode`, at `at` (her body, or the player's own for
## her charts) with `reach` pixels to stand within. The highlight starts on the brightest star in
## view that is not the pole star.
func show_sky(of_sky: PolarisSky, at_turn: float, of_mode: LeccionTuning.SkyMode, at: Node2D, reach: float, name_of_teacher: String = "") -> bool:
	if of_sky == null:
		return false
	sky = of_sky
	turn = fposmod(at_turn, 360.0)
	mode = of_mode
	teacher_name = name_of_teacher
	picked = &""
	highlighted = sky.brightest(turn)
	return _start(at, reach)


## Moves the highlight to the nearest star in `direction` (it stays when none lies that way).
func aim(direction: Vector2) -> void:
	if sky == null:
		return
	var next: StringName = sky.nearest_toward(highlighted, direction, turn)
	if not next.is_empty():
		highlighted = next
		_refresh()


## Points at the highlighted star: the panel closes and says which (`pointed`). Returns whether a
## star was pointed at.
func point() -> bool:
	if not _open or highlighted.is_empty():
		return false
	picked = highlighted
	close()
	pointed.emit(picked)
	return true


func step(delta: float) -> void:
	if _open and sky != null:
		turn = fposmod(turn + tuning.turn_deg_per_hour / DayClock.HOUR_S * delta, 360.0)
		if not sky.visible(sky.star(highlighted), turn):
			highlighted = sky.brightest(turn)
	super.step(delta)


func _input(event: InputEvent) -> void:
	if _open and not event.is_echo():
		for action: StringName in LEFT_ACTIONS:
			if InputMap.has_action(action) and event.is_action_pressed(action):
				aim(Vector2.LEFT)
				get_viewport().set_input_as_handled()
				return
		for action: StringName in RIGHT_ACTIONS:
			if InputMap.has_action(action) and event.is_action_pressed(action):
				aim(Vector2.RIGHT)
				get_viewport().set_input_as_handled()
				return
	super._input(event)


func _move(direction: int) -> void:
	aim(Vector2.UP if direction < 0 else Vector2.DOWN)


func _choose() -> void:
	point()


func _refresh() -> void:
	if sky == null:
		return
	view.sky = sky
	view.turn = turn
	view.highlight = highlighted
	view.shapes = mode != LeccionTuning.SkyMode.CHARTS
	view.guided = mode == LeccionTuning.SkyMode.GUIDED
	view.queue_redraw()
	if mode == LeccionTuning.SkyMode.CHARTS:
		_set_row(0, text.line(&"sky_head_charts", locale))
		_set_row(1, text.line(&"sky_hint_charts", locale), true)
	else:
		_set_row(0, text.line(&"sky_head_teacher", locale) % teacher_name)
		_set_row(1, text.line(&"sky_hint_guided" if mode == LeccionTuning.SkyMode.GUIDED else &"sky_hint_teacher", locale), true)
	# The hint is there to be read; only quieter than who asks.
	_rows[1].modulate = FOOT
	_set_row(2, text.line(&"sky_foot", locale) % [_arrows(), _key(INTERACT_ACTION), _close_key()])


# The arrows' name for the device in hand.
func _arrows() -> String:
	var device: InputLabels.Device = hud.device if hud != null and is_instance_valid(hud) else InputLabels.Device.KEYBOARD
	return text.line(&"sky_arrows_gamepad" if device == InputLabels.Device.GAMEPAD else &"sky_arrows_keyboard", locale)
