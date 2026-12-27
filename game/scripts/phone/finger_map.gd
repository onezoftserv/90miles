class_name FingerMap
extends Control
## el-mapa-con-dos-dedos: the map page's chart under fingers. This box is what shows of the chart, which lies in
## it as large as the island is at the pixels a cell takes now: MapPage draws it as it always does, and here it
## is only sized and moved. One finger drags it; two bring it nearer round what is between them, as the two
## buttons do round the middle. A tap on a mark, or on its name in the list at the side, rings every one of
## its kind and lights the name, and brings the nearest into sight when none is.
##
## FingerMenus builds it and PhoneFrame brings the fingers. los-menus-en-grande: on a computer, for whoever reads in
## large letters, the `whole` island stands still in it and only the names are pressed. It sends nothing and changes
## nothing of the run.

const GROUP: StringName = &"finger_map"
## The pixels a cell may take, past the whole island in the box.
const STEPS: Array[int] = [3, 4, 6, 8, 12]
## The marks are drawn this many times their size: 2.5 mm on a 6.5 inch phone.
const MARK_SCALE: int = 2
## The picture beside a name in the list: they are not all as wide, and the names stand in line.
const NAMED_BY: Vector2i = Vector2i(22, 22)
## A tap this near a mark means it; a finger that moved as much as a list needs was dragging.
const REACH_PX: float = 14.0
const RING_PX: float = 2.0
## Kept between a mark brought into sight and the edge.
const EDGE_PX: float = 24.0
## Kept round what is known, in cells, when the chart opens on it.
const ROUND_CELLS: int = 2

## The island is never larger than the box: there is nothing to drag nor to bring nearer.
var whole: bool = false
var page: MapPage = null
var chart: Control = null
## The kind rung now, or none.
var lit: StringName = &""
## The list of the marks at the side, and its two buttons.
var names: VBoxContainer = null
var nearer: Button = null
var farther: Button = null
# The pixels a cell takes; 0 before there is an island.
var _px: int = 0
var _layout: IslandLayout = null
var _rings: Control = Control.new()
var _edge: Control = Control.new()
# Each finger on it, where it is now (the picture's pixels).
var _fingers: Dictionary[int, Vector2] = {}
var _landed: Vector2 = Vector2.ZERO
var _dragged: bool = false
# Where the chart would be if it could stand between two pixels: a slow finger moves it by less than one at a time.
var _at: Vector2 = Vector2.ZERO
# Two fingers: how far apart they landed, the pixels of a cell then, and the cell between them.
var _span: float = 0.0
var _span_px: int = 0
var _between: Vector2 = Vector2.ZERO


## Takes the chart of `of_page` into itself; the caller has put this where the chart was.
func hold(of_page: MapPage, of_chart: Control) -> void:
	page = of_page
	chart = of_chart
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group(GROUP)
	page.tuning = page.tuning.duplicate() as MapTuning
	page.tuning.cell_px_max = STEPS[-1]
	var large: Dictionary[StringName, Texture2D] = {}
	for kind: StringName in page.tuning.mark_art:
		large[kind] = FingerMenus.bigger(page.tuning.mark_art[kind], MARK_SCALE)
	page.tuning.mark_art = large
	var ground: Dictionary[DataEnums.Terrain, Texture2D] = {}
	for terrain: DataEnums.Terrain in page.tuning.ground_art:
		ground[terrain] = FingerMenus.bigger(page.tuning.ground_art[terrain], MARK_SCALE)
	page.tuning.ground_art = ground
	page.mate_scale = MARK_SCALE
	chart.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_rings.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rings.draw.connect(_draw_rings)
	chart.add_child(_rings)
	# Dragged, the chart's own frame goes out of the box.
	_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge.set_anchors_preset(Control.PRESET_FULL_RECT)
	_edge.draw.connect(func() -> void: _edge.draw_rect(Rect2(Vector2.ZERO, size).grow(-0.5), MapPage.INK, false, 1.0))
	add_child(_edge)
	# It is drawn again whenever what it shows changed: a mark that moved, a new one, another language.
	chart.draw.connect(_rings.queue_redraw)
	chart.draw.connect(_name_marks.call_deferred)
	resized.connect(open)


func _process(_delta: float) -> void:
	var built: IslandLayout = page.keeper.layout if is_instance_valid(page.keeper) else null
	if built != _layout:
		_layout = built
		light(&"")
		open()


# --- how near ---------------------------------------------------------------------------------------

## The pixels a cell takes now.
func cell_px() -> int:
	return _px


## The pixels a cell takes with the whole island in the box.
func whole_px() -> int:
	if _layout == null or _layout.size.x <= 0 or _layout.size.y <= 0:
		return 0
	var room: Vector2 = (size - _edges()) / Vector2(_layout.size)
	return clampi(floori(minf(room.x, room.y)), 1, STEPS[-1])


## The chart as it opens: all that is known of the island, as near as that lets it be.
func open() -> void:
	_px = whole_px()
	_size_chart()
	_place(Vector2.ZERO)
	var known: Rect2i = _known()
	if known.has_area() and not whole:
		var room: Vector2 = (size - _edges()) / Vector2(known.size)
		go_to(floori(minf(room.x, room.y)), size / 2.0)
		_bring(Vector2(known.position) + Vector2(known.size) / 2.0, size / 2.0)


# The cells the map knows, and a few round them.
func _known() -> Rect2i:
	if _layout == null:
		return Rect2i()
	var least: Vector2i = _layout.size
	var most := Vector2i(-1, -1)
	for y: int in _layout.size.y:
		for x: int in _layout.size.x:
			var cell := Vector2i(x, y)
			if page.keeper.known_at(cell) != MapKeeper.Known.UNSEEN:
				least = least.min(cell)
				most = most.max(cell)
	return Rect2i(least, most - least + Vector2i.ONE).grow(ROUND_CELLS) if most.x >= 0 else Rect2i()


## `px` pixels a cell, with what is at `about` (this box's own pixels) still there.
func go_to(px: int, about: Vector2) -> void:
	if _layout == null:
		return
	var cell: Vector2 = _cell_at(about)
	var least: int = whole_px()
	px = clampi(px, least, maxi(least, STEPS[-1]))
	if px != _px:
		_px = px
		_size_chart()
	_bring(cell, about)


## One step nearer (1) or farther (-1), round the middle of what shows.
func step(by: int) -> void:
	var next: int = _next(by)
	if next != _px:
		go_to(next, size / 2.0)


func _next(by: int) -> int:
	var least: int = whole_px()
	if by > 0:
		for px: int in STEPS:
			if px > _px:
				return px
		return _px
	for i: int in range(STEPS.size() - 1, -1, -1):
		if STEPS[i] < _px:
			return maxi(STEPS[i], least)
	return least


# As large as the island is now, or as the box when that is larger: MapPage finds the same pixels a cell in it.
func _size_chart() -> void:
	chart.size = size.max(Vector2(_layout.size) * _px + _edges()) if _layout != null else size
	_rings.size = chart.size
	chart.queue_redraw()
	if nearer != null:
		nearer.disabled = _layout == null or _next(1) == _px
		farther.disabled = _layout == null or _next(-1) == _px


static func _edges() -> Vector2:
	return Vector2.ONE * 2.0 * (MapPage.FRAME_PX + 1.0)


func _cell_at(at: Vector2) -> Vector2:
	return (at - chart.position - page.chart_origin(_px)) / maxi(_px, 1)


func _bring(cell: Vector2, to: Vector2) -> void:
	_place(to - page.chart_origin(_px) - cell * _px)


# Never past an edge of the chart.
func _place(at: Vector2) -> void:
	_at = at.clamp((size - chart.size).min(Vector2.ZERO), Vector2.ZERO)
	chart.position = _at.round()


# --- the marks --------------------------------------------------------------------------------------

## What the marks of `kind` cover on the chart.
func boxes(kind: StringName) -> Array[Rect2]:
	return all_boxes().get(kind, [] as Array[Rect2])


## The same for every kind there is, where MapPage draws them: a bench or a sign steps aside from what it would cover,
## and further with marks this large. One's own pin stands on its point.
func all_boxes() -> Dictionary[StringName, Array]:
	var found: Dictionary[StringName, Array] = {}
	if _layout == null or _px <= 0:
		return found
	for mark: Array in page.chart_marks(page.chart_origin(_px), _px):
		(found.get_or_add(mark[0], [] as Array[Rect2]) as Array[Rect2]).append(mark[1])
	for mark: Array in page.party_marks():
		(found.get_or_add(mark[0], [] as Array[Rect2]) as Array[Rect2]).append(page.mark_box(mark[0], Vector2(mark[1] as Vector2i)))
	return found


## Rings every mark of `kind` and lights its name; the one already lit, or none, puts it out.
func light(kind: StringName) -> void:
	lit = &"" if kind == lit else kind
	_rings.queue_redraw()
	for button: Button in _buttons():
		button.set_pressed_no_signal(button.name == lit)
	if lit.is_empty():
		return
	var here := Rect2(-chart.position, size)
	var nearest: Vector2 = Vector2.INF
	for box: Rect2 in boxes(lit):
		if here.encloses(box):
			return
		var spot: Vector2 = box.get_center()
		if spot.distance_to(here.get_center()) < nearest.distance_to(here.get_center()):
			nearest = spot
	if nearest.is_finite():
		var room: Rect2 = here.grow(-EDGE_PX)
		_place(chart.position + nearest.clamp(room.position, room.end) - nearest)


## The boxes the lit marks are in: marks that stand together share one, or the rings would hide them.
func rings() -> Array[Rect2]:
	var found: Array[Rect2] = []
	for mark: Rect2 in boxes(lit):
		var box: Rect2 = mark.grow(RING_PX)
		var again: bool = true
		while again:
			again = false
			for i: int in range(found.size() - 1, -1, -1):
				if found[i].grow(RING_PX * 2.0).intersects(box):
					box = box.merge(found[i])
					found.remove_at(i)
					again = true
		found.append(box)
	return found


func _draw_rings() -> void:
	if lit.is_empty():
		return
	for box: Rect2 in rings():
		_rings.draw_rect(box.grow(RING_PX), HudStyle.OUTLINE, false, RING_PX)
		_rings.draw_rect(box, HudStyle.SUN, false, RING_PX)


func _buttons() -> Array[Button]:
	var found: Array[Button] = []
	if names != null:
		found.assign(names.get_children())
	return found


# The list says only what is on this chart.
func _name_marks() -> void:
	if names == null or not is_inside_tree():
		return
	var here: Dictionary[StringName, Array] = all_boxes()
	var kinds: Array[StringName] = page.legend().filter(func(kind: StringName) -> bool: return here.has(kind))
	var said: Array[StringName] = []
	said.assign(_buttons().map(func(button: Button) -> StringName: return button.name))
	if said != kinds:
		# Whoever plays with a gamepad stays where they were in the list.
		var chosen: Control = get_viewport().gui_get_focus_owner()
		var was: String = String(chosen.name) if chosen != null and chosen.get_parent() == names else ""
		for button: Button in _buttons():
			names.remove_child(button)
			button.queue_free()
		for kind: StringName in kinds:
			names.add_child(_name_of(kind))
		if not was.is_empty():
			var again: Control = names.get_node_or_null(was) as Control
			(again if again != null else page.back_button as Control).grab_focus()
	for button: Button in _buttons():
		button.text = page.word_of(button.name)
	if not lit.is_empty() and not kinds.has(lit):
		light(&"")


func _name_of(kind: StringName) -> Button:
	var made := Button.new()
	made.name = kind
	made.theme_type_variation = &"NoteButton"
	made.toggle_mode = true
	made.set_pressed_no_signal(kind == lit)
	made.icon = _in_line(page.art_of(kind))
	# cual-es-cual: a friend's name is nobody's to translate.
	made.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	made.alignment = HORIZONTAL_ALIGNMENT_LEFT
	made.custom_minimum_size.y = FingerMenus.row_px()
	made.toggled.connect(func(_on: bool) -> void: light(kind))
	return made


static func _in_line(art: Texture2D) -> Texture2D:
	var picture := Image.create_empty(NAMED_BY.x, NAMED_BY.y, false, Image.FORMAT_RGBA8)
	var drawn: Image = art.get_image()
	drawn.convert(Image.FORMAT_RGBA8)
	picture.blit_rect(drawn, Rect2i(Vector2i.ZERO, drawn.get_size()), (NAMED_BY - drawn.get_size()) / 2)
	return ImageTexture.create_from_image(picture)


# --- fingers ----------------------------------------------------------------------------------------

## A finger lands at `at`, in the picture's pixels. True when the chart takes it.
func press(finger: int, at: Vector2) -> bool:
	if _layout == null or _fingers.size() >= 2 or not is_visible_in_tree() or not get_global_rect().has_point(at):
		return false
	_fingers[finger] = at
	if _fingers.size() == 1:
		_landed = at
		_dragged = false
	else:
		_dragged = true
		_open()
	return true


## The finger moved. True while it is the chart's, also outside the box.
func drag(finger: int, at: Vector2) -> bool:
	if not _fingers.has(finger):
		return false
	var by: Vector2 = at - _fingers[finger]
	_fingers[finger] = at
	if _fingers.size() == 2:
		var middle: Vector2 = _middle()
		go_to(roundi(_span_px * _apart() / _span), middle)
		_bring(_between, middle)
	elif _dragged:
		_place(_at + by)
	elif at.distance_to(_landed) > FingerMenus.DEADZONE:
		_dragged = true
		_place(_at + at - _landed)
	return true


## The finger lifts, or the phone took it away (`taken`). True when it was the chart's.
func release(finger: int, taken: bool = false) -> bool:
	if not _fingers.has(finger):
		return false
	var at: Vector2 = _fingers[finger]
	_fingers.erase(finger)
	if not _dragged and not taken:
		light(_kind_at(at - global_position - chart.position))
	return true


func let_go() -> void:
	_fingers.clear()


# Two fingers are down: what is between them stays between them.
func _open() -> void:
	_span = maxf(_apart(), 1.0)
	_span_px = _px
	_between = _cell_at(_middle())


func _apart() -> float:
	return (_fingers.values()[0] as Vector2).distance_to(_fingers.values()[1])


func _middle() -> Vector2:
	return ((_fingers.values()[0] as Vector2) + (_fingers.values()[1] as Vector2)) / 2.0 - global_position


# The kind of the mark a tap at `at` of the chart means: the nearest within reach, or none, which puts out.
func _kind_at(at: Vector2) -> StringName:
	var best: StringName = &""
	var least: float = REACH_PX
	var here: Dictionary[StringName, Array] = all_boxes()
	for kind: StringName in here:
		for box: Rect2 in here[kind]:
			var off: float = box.get_center().distance_to(at)
			if off < least:
				least = off
				best = kind
	return best if best != lit else &""
