class_name RestOverlay
extends CanvasLayer
## rest-and-sleep (ui-shell "Eyes closed"): what this peer reads while its own player rests, over
## the ScreenFade that closes their eyes (the same layer, later in the tree, so it is drawn above
## the fade and under the run menu): what they are doing, how many of the party sleep, their energy
## filling (el-sueno-cunde) and how to get up. With the eyes open it shows one short line for a moment
## (why they could not lie down, what woke them) or the standing hint that a rest is possible here.
## Drawing only: the RestKeeper tells it what to show and nothing reads it back. quien-duerme: over the
## lines, a RestPicture of whoever sleeps; the lines of a player awake at the dominoes table stand in a
## window under the objective, off the player and the table.

## el-sueno-claro: one above ScreenFade's layer (8), so the lines are drawn over the closed eyes
## whatever the order of the two in the tree (two CanvasLayers on one layer stack by their index
## among their own siblings, which put these lines under the fade: a black screen), and under the
## pause menu (10).
const LAYER: int = 9
const VIEW: Vector2 = Vector2(640.0, 360.0)
## The strip under the HUD's objective row, where the hint and the short lines go, in a thin dark window
## as wide as their words (lo-justo).
const LINE_RECT: Rect2 = Rect2(170.0, 45.0, 300.0, 12.0)
## letra-clara: the HUD's clock, journey and objective rows end above this; windows below it that
## lie on the strip push the line down, LINE_GAP_PX under them. el-sueno-que-paga: so does a window
## beside those rows that reaches down past them (the meters, for a line wide enough to touch them).
const HUD_ROWS_END_Y: float = 42.0
const LINE_GAP_PX: float = 2.0
const TEXT_COLOR: Color = Color(1.0, 0.93, 0.87)
const DIM_COLOR: Color = Color(0.72, 0.66, 0.58)
## el-sueno-claro: the "z" that rise beside the title while the eyes are closed: how many, how long one
## takes to rise, where they start (right of the screen's middle, level with the title) and how far
## they go (up and a little right), in whole pixels.
const Z_COUNT: int = 3
const Z_RISE_S: float = 2.4
const Z_FROM: Vector2 = Vector2(372.0, 148.0)
## con-ojos-frescos: every overlay, so a HUD finds the one of its session (it stands outside it).
const GROUP: StringName = &"rest_overlays"
## quien-duerme: where the picture's top and the first row under it stand, how far the rows are from one
## another, and how much more the last, how to get up, stands apart; at the table they are tighter.
const PICTURE_Y: float = 80.0
const ROWS_Y: float = 173.0
## con-ojos-frescos: a roof (a palm, until ultima-vuelta) is taller than a fire and a bed: with one, all of it goes
## down this far, or the top of the screen cuts it.
const ROOF_DOWN_PX: float = 32.0
const ROW_PX: float = 18.0
const LAST_ROW_PX: float = 6.0
const TABLE_ROW_PX: float = 12.0
## al-despertar: what is told under the title breaks in two rows rather than run off the screen, this far from it.
const COUNT_MARGIN_PX: float = 8.0
const Z_RISE: Vector2 = Vector2(14.0, -40.0)
const Z_COLOR: Color = Color(0.86, 0.92, 1.0)
## el-sueno-cunde: the energy bar over closed eyes, the HUD's own (which the fade covers), in a row of its
## own between the count and how to get up, this far under the row's top.
const ENERGY_SCENE: PackedScene = preload("res://scenes/ui/energy_bar.tscn")
const ENERGY_DOWN_PX: float = 2.0
## al-despertar: the Salud bar stands before it in the same row, this far apart.
const HEALTH_SCENE: PackedScene = preload("res://scenes/ui/health_bar.tscn")
const BARS_APART_PX: float = 12.0

## el-sueno-claro: the session whose HUD the line steps under; found up the tree when not given (the
## keeper gives it when it moves this overlay beside the shell's fade, out of the session).
var session: CoopSession = null
var _note_left_s: float = 0.0
var _hint: String = ""
var _hint_passes: bool = false
# Whether a window lies on the strip, so the line stands under it.
var _under_page: bool = false
## el-domino: the resting lines are on show over open eyes (the dominoes table), so the short line shows
## under them too.
var _eyes_open: bool = false
## las-letras-en-su-sitio: the eyes are opening: what lay over them is still drawn and goes down with the dark, though
## to whoever asks it is gone.
var _leaving: bool = false
# las-letras-en-su-sitio: how much of it is drawn now.
var _drawn: float = 1.0
# How far down the picture and its rows stand now.
var _down_px: float = 0.0
var _title: Label
## el-sueno-claro: the hour while the eyes are closed (it races while the whole party sleeps).
var _clock: Label
var _zs: Array[Label] = []
var _z_s: float = 0.0
var _count: Label
# al-despertar: its words in one row, as told.
var _count_line: String = ""
var _energy: MeterBar
var _health: MeterBar
var _wake: Label
var _line: Label
var _line_panel: PanelContainer
## quien-duerme: who sleeps, over the lines, and the window behind the lines of the dominoes table.
var _picture: RestPicture
var _table: PanelContainer


func _init() -> void:
	layer = LAYER
	add_to_group(GROUP)
	_table = PanelContainer.new()
	_table.theme_type_variation = &"HudPanelThin"
	_table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_table)
	_picture = RestPicture.new()
	_picture.position = Vector2(floorf((VIEW.x - RestPicture.SIZE_PX.x) * 0.5), PICTURE_Y)
	add_child(_picture)
	_clock = _centred(DIM_COLOR)
	_title = _centred(TEXT_COLOR)
	_count = _centred(TEXT_COLOR)
	_energy = ENERGY_SCENE.instantiate() as MeterBar
	add_child(_energy)
	_energy.size = _energy.get_combined_minimum_size()
	_health = HEALTH_SCENE.instantiate() as MeterBar
	add_child(_health)
	_health.size = _health.get_combined_minimum_size()
	_wake = _centred(DIM_COLOR)
	_line_panel = PanelContainer.new()
	_line_panel.theme_type_variation = &"HudPanelThin"
	_line_panel.position = LINE_RECT.position
	_line_panel.size = LINE_RECT.size
	_line_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_line_panel)
	_line = Label.new()
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line_panel.add_child(_line)
	for i: int in Z_COUNT:
		var z := Label.new()
		z.text = "z"
		z.mouse_filter = Control.MOUSE_FILTER_IGNORE
		z.add_theme_color_override(&"font_color", Z_COLOR)
		add_child(z)
		_zs.append(z)
	show_awake()
	_draw_line()


func _process(delta: float) -> void:
	if _note_left_s > 0.0:
		_note_left_s -= EarClock.s(delta)
		if _note_left_s <= 0.0:
			_draw_line()
	_place_line()
	_follow_dark()
	if _title.visible and not _eyes_open:
		_z_s = fmod(_z_s + EarClock.s(delta), Z_RISE_S)
		_draw_zs()


## el-sueno-claro: each "z" rises from Z_FROM along Z_RISE in Z_RISE_S, a third of the way behind the
## one before, in whole-pixel steps, fading in at the bottom and out at the top.
func _draw_zs() -> void:
	for i: int in _zs.size():
		var z: Label = _zs[i]
		z.visible = _title.visible and not _eyes_open
		var t: float = fmod(_z_s / Z_RISE_S + float(i) / float(_zs.size()), 1.0)
		z.position = ((_picture.position + _picture.z_from if _picture.visible else Z_FROM) + Z_RISE * t).floor()
		z.modulate.a = clampf(minf(t * 4.0, (1.0 - t) * 3.0), 0.0, 1.0)


# las-letras-en-su-sitio: what is drawn over closed eyes is as strong as the dark behind it, in the fade's own steps,
# or the sleeper and the lines stand whole over an island that is still seen. With no fade there is no dark to follow.
func _follow_dark() -> void:
	var fade: ScreenFade = ScreenFade.over(self)
	var dark: float = fade.drawn_alpha() if fade != null and _title.visible and not _eyes_open else 1.0
	if _leaving:
		dark = minf(dark, _drawn)
		# A cover that comes in that moment (the run's end, a trip) is not theirs: they are over with it.
		if fade == null or fade.phase != ScreenFade.Phase.IN or dark <= 0.0:
			show_awake()
			dark = 1.0
	_drawn = dark
	for child: Node in get_children():
		var piece := child as Control
		if piece == null or piece == _line_panel or piece == _table:
			continue
		# A "z" already uses its own alpha to come and go.
		if piece is Label and _zs.has(piece as Label):
			piece.self_modulate.a = dark
		else:
			piece.modulate.a = dark
	# What woke them is read with the light, and not whole over the dark.
	_line_panel.modulate.a = 0.0 if _leaving else 1.0


## letra-clara: the line steps down under every window of this session's HUD that lies on its strip
## (the libreta's card, the note label), so two papers never stack on each other; it goes back up
## when they leave.
func _place_line() -> void:
	# lo-justo: as wide as its words and as tall as their size, about the strip's middle.
	Letra.dress(_line)
	var tall: Vector2 = Vector2(Letra.width_px(_line.text) + 2.0 * HudStyle.WORDS_PAD, Letra.row_px() + 2.0)
	_line_panel.size = tall.max(_line_panel.get_combined_minimum_size())
	var rect := Rect2(Vector2(floorf(LINE_RECT.get_center().x - _line_panel.size.x * 0.5), line_top()), _line_panel.size)
	var windows: Array[Rect2] = _hud_windows()
	if _table.visible:
		windows.append(table_rect())
	# al-despertar: a page or a note lies over the strip's middle. The meters window and its words stand beside
	# it: under them the hint is read all the same.
	var pages: Array[Rect2] = windows.filter(func(window: Rect2) -> bool: return window.end.x > LINE_RECT.get_center().x)
	_under_page = _under(rect, pages).position.y > rect.position.y
	rect = _under(rect, windows)
	_line_panel.position = rect.position
	_line_panel.visible = _line_wanted()


# The windows of this session's HUD on show, in HUD pixels.
func _hud_windows() -> Array[Rect2]:
	var windows: Array[Rect2] = []
	var own: CoopSession = session if is_instance_valid(session) else CoopSession.of(self)
	if own == null or not is_inside_tree():
		return windows
	for node: Node in get_tree().get_nodes_in_group(RunHud.GROUP):
		var hud := node as RunHud
		if hud != null and hud.session == own:
			windows.append_array(hud.panel_rects())
			# lo-que-dice-el-sueno: and the paper being read, which the answer to a press was written across.
			windows.append_array(hud.read_windows())
	# Its own window is among them.
	if _table.visible:
		windows.erase(table_rect())
	return windows


# `rect`, stepped down under every one of `windows` that reaches it from under the HUD's top rows.
static func _under(rect: Rect2, windows: Array[Rect2]) -> Rect2:
	for i: int in 4:
		var moved: bool = false
		for blocker: Rect2 in windows:
			if blocker.intersects(rect) and blocker.end.y > HUD_ROWS_END_Y:
				rect.position.y = blocker.end.y + LINE_GAP_PX
				moved = true
		if not moved:
			break
	return rect


## Where the line stands with nothing over it: under the goal, whatever the size of its letters.
static func line_top() -> float:
	return LINE_RECT.position.y + ObjectiveRow.drop_px()


## Where the line sits now (letra-clara).
func line_rect() -> Rect2:
	return Rect2(_line_panel.position, _line_panel.size)


## Eyes closed: `title`, the party count (may be empty), how to get up, and the hour now (may be
## empty; el-sueno-claro). el-domino: `eyes_open` for a player at the dominoes table, awake: the short
## line keeps showing under the three, and no "z" rise.
func show_resting(title: String, count: String, wake: String, clock: String = "", eyes_open: bool = false) -> void:
	_clock.text = clock
	_clock.visible = not clock.is_empty()
	_leaving = false
	if not _title.visible:
		_z_s = 0.0
	_title.text = title
	_count_line = count
	_wake.text = wake
	_title.visible = true
	_count.visible = not count.is_empty()
	_wake.visible = true
	_eyes_open = eyes_open
	if eyes_open:
		_energy.visible = false
		_health.visible = false
	_picture.visible = _picture.visible and not eyes_open
	_place_rows()
	_draw_zs()
	_draw_line()
	_follow_dark()


## quien-duerme: who sleeps, this player first, what they sleep by and the hour in seconds since dawn.
func show_sleepers(who: Array[Dictionary], by: RestPicture.By, time_s: float) -> void:
	_picture.show_sleepers(who, by, time_s)
	_picture.visible = _title.visible and not _eyes_open and not who.is_empty()
	var down: float = ROOF_DOWN_PX if by == RestPicture.By.ROOF and _picture.visible else 0.0
	if down != _down_px:
		_down_px = down
		_picture.position.y = PICTURE_Y + _down_px
		_place_rows()


func picture() -> RestPicture:
	return _picture


func table_shown() -> bool:
	return _table.visible


## The window behind the lines of the dominoes table.
func table_rect() -> Rect2:
	return Rect2(_table.position, _table.size)


# The rows under the picture; at the table, tight in their window under the objective's row and under whatever
# the HUD shows there meanwhile (a note, a boss's bar).
func _place_rows() -> void:
	var rows: Array[Label] = []
	var wide: float = 0.0
	var told: PackedStringArray = Letra.wrap(_count_line, VIEW.x - 2.0 * COUNT_MARGIN_PX)
	_count.text = "\n".join(told)
	var more: int = maxi(told.size() - 1, 0) if _count.visible else 0
	for row: Label in [_clock, _title, _count, _wake] as Array[Label]:
		if row.visible:
			rows.append(row)
			wide = maxf(wide, Letra.widest_px(told) if row == _count else Letra.width_px(row.text))
	_table.visible = _eyes_open
	var step: float = maxf(TABLE_ROW_PX if _eyes_open else ROW_PX, Letra.row_px() + 1.0)
	var y: float = ROWS_Y + _down_px
	if _eyes_open:
		var room := Vector2(wide + 2.0 * HudStyle.WORDS_PAD, step * rows.size() + Letra.row_px() * more + 2.0)
		var at: Rect2 = _under(Rect2(Vector2(floorf((VIEW.x - room.x) * 0.5), line_top()), room), _hud_windows())
		_table.position = at.position
		_table.size = at.size
		y = at.position.y + 1.0
	for row: Label in rows:
		if row == _wake and _energy.visible:
			var both: float = _energy.size.x + (_health.size.x + BARS_APART_PX if _health.visible else 0.0)
			_health.position = Vector2(floorf((VIEW.x - both) * 0.5), y + ENERGY_DOWN_PX)
			_energy.position = Vector2(_health.position.x + both - _energy.size.x, y + ENERGY_DOWN_PX)
			y += step
		var under: int = more if row == _count else 0
		_place_row(row, y + (LAST_ROW_PX if row == _wake and not _eyes_open else 0.0), 1 + under)
		y += step + Letra.row_px() * under


func _place_row(row: Label, y: float, lines: int) -> void:
	Letra.dress(row)
	row.position = Vector2(0.0, y)
	row.size = Vector2(VIEW.x, Letra.row_px() * lines + 1.0)


## el-sueno-cunde: with the eyes closed, the energy the player has now and its arrow.
func show_energy(energy: float, mark: MeterTrend.Mark) -> void:
	_energy.visible = _title.visible and not _eyes_open
	_dress_bar(_energy)
	_energy.show_value(energy)
	_energy.show_trend(mark)
	_place_rows()


## al-despertar: with the eyes closed, the Salud of a player who is `hurt`, and its arrow. Once on show it stays
## until they get up, so one sees it reach the end.
func show_health(health: float, hurt: bool, mark: MeterTrend.Mark) -> void:
	_health.visible = _title.visible and not _eyes_open and (hurt or _health.visible)
	_dress_bar(_health)
	_health.show_value(health)
	_health.show_trend(mark)
	_place_rows()


# que-se-vea-de-lejos: the bar in the letters of now.
func _dress_bar(row: MeterBar) -> void:
	if row.letters == Letra.size:
		return
	row.dress(Letra.size)
	row.size = row.get_combined_minimum_size()


## Eyes open: the lines, the hour, the bars and the "z" go.
func show_awake() -> void:
	_energy.visible = false
	_health.visible = false
	_clock.visible = false
	_title.visible = false
	_count.visible = false
	_wake.visible = false
	_picture.visible = false
	_table.visible = false
	_eyes_open = false
	_leaving = false
	_draw_zs()
	_draw_line()


## las-letras-en-su-sitio: the rest is over. What lay over the closed eyes goes down with the dark, and is put away
## when the light is there; with no dark on the screen, at once.
func open_eyes() -> void:
	var fade: ScreenFade = ScreenFade.over(self)
	if not resting_shown() or _eyes_open or fade == null or fade.phase != ScreenFade.Phase.IN:
		show_awake()
		return
	_leaving = true
	_draw_line()
	_follow_dark()


## One short line for `seconds`, in place of the hint.
func note(text: String, seconds: float) -> void:
	_line.text = text
	_note_left_s = seconds if not text.is_empty() else 0.0
	_draw_line()


## The standing hint ("[R] Echar una siesta"), or "" for none. `passes`: one told for a while only.
func hint(text: String, passes: bool = false) -> void:
	_hint_passes = passes
	if _hint == text:
		return
	_hint = text
	_draw_line()


## las-letras-en-su-sitio: whether the eyes are opening, and what lay over them is still drawn.
func is_leaving() -> bool:
	return _leaving


## Whether the eyes-closed lines are on show.
func resting_shown() -> bool:
	return _title.visible and not _leaving


## The eyes-closed title and count on show, or "".
func title_shown() -> String:
	return _title.text if resting_shown() else ""


## el-sueno-claro: the hour on show while the eyes are closed, or "".
func clock_shown() -> String:
	return _clock.text if _clock.visible and not _leaving else ""


## el-sueno-claro: how many "z" rise now.
func zs_shown() -> int:
	var shown: int = 0
	for z: Label in _zs:
		if z.visible and not _leaving:
			shown += 1
	return shown


## el-sueno-cunde: the energy on show while the eyes are closed, or -1.
func energy_shown() -> float:
	return _energy.bar.value if _energy.visible and not _leaving else -1.0


## al-despertar: the Salud on show while the eyes are closed, or -1.
func health_shown() -> float:
	return _health.bar.value if _health.visible and not _leaving else -1.0


func count_shown() -> String:
	return _count_line if _count.visible and not _leaving else ""


## The short line or hint on show, or "".
func line_shown() -> String:
	return _line.text if _line_panel.visible else ""


func _draw_line() -> void:
	if _note_left_s <= 0.0:
		_line.text = _hint
	# Eyes closed there is nothing to read but the three lines (el-domino: at the table, the line too).
	_line_panel.visible = _line_wanted()


# lo-justo: a hint that stands as long as the place holds waits for the window over its strip to leave,
# instead of landing under it on top of the player and the prompt; a line with its own time steps under.
func _line_wanted() -> bool:
	if _line.text.is_empty() or (resting_shown() and not _eyes_open):
		return false
	# las-letras-en-su-sitio: the cards put away for the dark come back a frame after the eyes open: the standing hint
	# waits for the light, or it showed over their place for that one frame.
	return _note_left_s > 0.0 or _hint_passes or not (_under_page or _leaving)


func _centred(colour: Color) -> Label:
	var label := Label.new()
	label.size.x = VIEW.x
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override(&"font_color", colour)
	add_child(label)
	return label
