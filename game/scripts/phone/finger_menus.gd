class_name FingerMenus
extends RefCounted
## a-la-medida-del-dedo: the menus on a phone. Each window comes from the same scene a computer shows and is
## laid out again once it is ready: the large letters, everything a finger presses at least TALL high, its
## way out always in sight at the bottom, and what does not fit in between scrolls. PhoneFrame alone calls
## this, so off a phone every window is the one its scene draws.

## A finger's row, in the picture's pixels: 6 mm on a 6.5 inch phone, 7 with the gap to the next.
const TALL: float = 32.0
const GAP: int = 4
## The list of "Lo visto", as wide as its longest heading with its cells.
const SEEN_LIST_PX: float = 270.0
## The least width of a button that stands alone at a window's foot.
const FOOT_WIDTH: float = 128.0
## siempre-a-la-vista: the most a row of the summary's goal takes, beside the foot's two buttons.
const GOAL_WIDTH: float = 310.0
## A window that needs the room takes all of the picture but this.
const PAGE: Rect2 = Rect2(8.0, 4.0, 624.0, 352.0)
## A finger moves this much before it scrolls: a tap is never still.
const DEADZONE: int = 8
## The mirror of "Tu pinta" and the person in it, in whole pixels of their drawing.
const FIGURE_SCALE: float = 6.0
## What a finger presses or writes in, by the name of its class in the theme, a pale row among them.
const PRESSED: Array[StringName] = [&"Button", RecuerdosScreen.LOCKED_LOOK, &"OptionButton", &"CheckBox", &"LineEdit"]
## The bar beside a list with more than it shows.
const BAR_WIDTH: float = 6.0
## The pictures of a box to tick or of a list that opens grow with the letters.
const PICTURE_SCALE: int = 2

static var _theme: Theme = null


## Whether `node` is a window that is laid out for fingers.
static func knows(node: Node) -> bool:
	return node is NamePrompt or node is ConfirmBox or node is OficioScreen or node is PintaScreen or node is InviteScreen or node is TocTocScreen \
			or node is RecuerdosScreen or node is SummaryScreen or node is LibretaEnding or node is ReportScreen


static func lay_out(screen: Control) -> void:
	screen.theme = theme()
	if screen is NamePrompt:
		_name(screen as NamePrompt)
	elif screen is ConfirmBox:
		_question(screen as ConfirmBox)
	elif screen is OficioScreen:
		_oficio(screen as OficioScreen)
	elif screen is PintaScreen:
		_pinta(screen as PintaScreen)
	elif screen is InviteScreen:
		_invite(screen as InviteScreen)
	elif screen is TocTocScreen:
		_toc_toc(screen as TocTocScreen)
	elif screen is RecuerdosScreen:
		_recuerdos(screen as RecuerdosScreen)
	elif screen is SummaryScreen:
		_summary(screen as SummaryScreen)
	elif screen is ReportScreen:
		_report(screen as ReportScreen)


## The game's theme with what a finger needs over it: the large letters and TALL rows. What is not here
## (colours, windows) is still the game's own.
static func theme() -> Theme:
	if _theme == null:
		_theme = _grown(ThemeDB.get_project_theme())
	return _theme


static func _grown(from: Theme) -> Theme:
	var made := Theme.new()
	var row: float = Letra.MENU_FONT.get_height(Letra.LARGE_FONT_PX)
	made.default_font = Letra.MENU_FONT
	made.default_font_size = Letra.LARGE_FONT_PX
	made.set_constant(&"line_spacing", &"Label", int(Letra.ROW_PX[Letra.Size.LARGE] - row))
	for type: StringName in from.get_font_size_type_list():
		# A default font hides the theme's own: the title's bigger letters keep theirs.
		if from.has_font_size(&"font_size", type) and from.get_font_size(&"font_size", type) > Letra.LARGE_FONT_PX:
			made.set_font_size(&"font_size", type, from.get_font_size(&"font_size", type))
	for type: StringName in PRESSED:
		for state: StringName in from.get_stylebox_list(type):
			if state != &"focus":
				made.set_stylebox(state, type, _taller(from.get_stylebox(state, type), row))
	for type: StringName in from.get_icon_type_list():
		for icon: StringName in from.get_icon_list(type):
			made.set_icon(icon, type, _bigger(from.get_icon(icon, type)))
	made.set_constant(&"v_separation", &"PopupMenu", int(TALL - row))
	# Nobody drags the bar of a list with a finger; it says that there is more.
	var bar := from.get_stylebox(&"scroll", &"VScrollBar").duplicate() as StyleBox
	bar.content_margin_left = BAR_WIDTH / 2.0
	bar.content_margin_right = BAR_WIDTH / 2.0
	made.set_stylebox(&"scroll", &"VScrollBar", bar)
	return made


static func _taller(box: StyleBox, row: float) -> StyleBox:
	var tall := box.duplicate() as StyleBox
	var spare: float = TALL - row
	tall.content_margin_top = ceilf(spare / 2.0)
	tall.content_margin_bottom = floorf(spare / 2.0)
	tall.content_margin_left = maxf(box.content_margin_left, 0.0) + GAP
	tall.content_margin_right = maxf(box.content_margin_right, 0.0) + GAP
	return tall


static func _bigger(icon: Texture2D) -> Texture2D:
	var picture: Image = icon.get_image() if icon != null else null
	if picture == null:
		return icon
	picture = picture.duplicate() as Image
	picture.resize(picture.get_width() * PICTURE_SCALE, picture.get_height() * PICTURE_SCALE, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(picture)


# --- the windows ------------------------------------------------------------------------------------

static func _name(screen: NamePrompt) -> void:
	_middle(screen.get_node(^"%Panel") as Control, 320.0)
	screen.done_button.custom_minimum_size.x = FOOT_WIDTH


static func _question(screen: ConfirmBox) -> void:
	_middle(screen.get_node(^"%Panel") as Control, 480.0)
	(screen.cancel_button.get_parent() as BoxContainer).add_theme_constant_override(&"separation", GAP * 4)
	for button: Button in [screen.cancel_button, screen.other_button, screen.confirm_button]:
		_foot(button)


static func _oficio(screen: OficioScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	var list := screen.get_node(^"%List") as Control
	list.custom_minimum_size.x = 184.0
	scrolled(list)
	scrolled(screen.get_node(^"%About") as Control)
	_foot(screen.back_button)


static func _pinta(screen: PintaScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	screen.size_mirror(FIGURE_SCALE)
	# One press goes on to the next, as a click does; the arrows at the sides go both ways. They are
	# buttons of their own here, so the row draws none.
	for row: int in screen.rows().size():
		(screen.rows()[row] as StepRow).arrow = null
		_with_arrows(screen.rows()[row], screen.step.bind(row, -1), screen.step.bind(row, 1))
	_foot(screen.back_button)


static func _invite(screen: InviteScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	_told([screen.router_line, screen.router_button, screen.windows_line, screen.windows_button, screen.steps, screen.field, screen.help])
	screen.copy = PhoneNet.send
	screen.copy_button.text = PhoneNet.SEND_TEXT
	_move(screen.back_button, screen.copy_button.get_parent())
	_foot(screen.back_button)


static func _toc_toc(screen: TocTocScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	_told([screen.get_node(^"%Why") as Control, screen.steps, screen.router_line, screen.router_button, screen.field])
	screen.copy = PhoneNet.send
	screen.copy_button.text = TocTocScreen.SEND_TEXT
	_foot(screen.copy_button)
	_foot(screen.back_button)


# What a window tells and asks for, scrolling, so what it answers and its buttons are always in sight.
static func _told(parts: Array[Control]) -> void:
	var rows := _rows()
	rows.name = "Told"
	var window: Node = parts[0].get_parent()
	window.add_child(rows)
	window.move_child(rows, parts[0].get_index())
	for part: Control in parts:
		_move(part, rows)
	scrolled(rows)


# The three columns of a computer become two: all there is to press at the left, scrolling, and what it is
# at the right, over the level, the record and the log.
static func _recuerdos(screen: RecuerdosScreen) -> void:
	_page(screen.get_node(^"Panel") as Control)
	var about := screen.effect.get_parent() as Control
	var left := _rows()
	about.get_parent().add_child(left)
	for part: StringName in [&"%List", &"%Boosts", &"%EndingsSide"]:
		_move(screen.get_node(NodePath(part)) as Control, left)
	var pressed := scrolled(left)
	about.get_parent().move_child(pressed, 0)
	# "Lo visto" and "La balsa" have lists of their own, and need the room.
	for page: Control in [screen.seen_page, screen.raft_page]:
		page.visibility_changed.connect(func() -> void: pressed.visible = not (screen.seen_page.visible or screen.raft_page.visible))
	# The longest words about a cay, in large letters under its postcard.
	screen.seen_page.scroll.custom_minimum_size.x = SEEN_LIST_PX
	(screen.seen_page.picture.get_parent() as BoxContainer).add_theme_constant_override(&"separation", GAP - 1)
	screen.seen_page.about.add_theme_constant_override(&"line_spacing", screen.seen_page.about.get_theme_constant(&"line_spacing") - 1)
	left.get_parent_control().size_flags_horizontal = Control.SIZE_FILL
	left.custom_minimum_size.x = 264.0
	# The button that gives a point back is a "-" and no wider.
	screen.get_node(^"%Boosts").child_entered_tree.connect(func(row: Node) -> void:
		for button: Node in row.get_children():
			(button as Control).custom_minimum_size.x = TALL)
	var line := _line()
	about.add_child(line)
	var more := _rows()
	about.add_child(more)
	for label: Label in [screen.level, screen.record, screen.log_label]:
		_move(label, more)
	# It scrolls there, so it tells every run it has.
	screen.log_rows = 0
	var box := scrolled(more)
	# The endings' side has a picture there instead.
	screen.level.visibility_changed.connect(func() -> void:
		line.visible = screen.level.visible
		box.visible = screen.level.visible)
	# The picture keeps the size it was drawn for.
	screen.stamp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for button: Button in [screen.turn_button, screen.seen_button, screen.raft_button, screen.back_button]:
		_foot(button)


# The list takes what the heading and the buttons leave, with the second row of totals as its first. The three
# doors stand at its right, where the thumb is; the foot has the two that end it.
static func _summary(screen: SummaryScreen) -> void:
	_page(screen.panel)
	screen.inset_cap_px = TALL
	var list := screen.get_node(^"%Rows") as Control
	var inset := _rows()
	screen.scroll.add_child(inset)
	_move(screen.extras, inset)
	_move(list, inset)
	var middle := HBoxContainer.new()
	middle.add_theme_constant_override(&"separation", GAP * 2)
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var place: int = screen.inset.get_index()
	screen.inset.get_parent().add_child(middle)
	middle.get_parent().move_child(middle, place)
	_move(screen.inset, middle)
	screen.inset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var doors := _rows()
	doors.size_flags_horizontal = Control.SIZE_FILL
	doors.alignment = BoxContainer.ALIGNMENT_END
	middle.add_child(doors)
	var buttons: Array[Button] = [screen.recuerdos_button, screen.oficio_button, screen.pinta_button]
	# With none of them the list has that room too.
	var shows := func() -> void: doors.visible = buttons.any(func(door: Button) -> bool: return door.visible)
	for door: Button in buttons:
		_move(door, doors)
		door.visibility_changed.connect(shows)
	shows.call()
	_foot(screen.restart_button)
	_foot(screen.home_button)
	# siempre-a-la-vista: the goal beside them, so the list keeps its height.
	_move(screen.goal_plate, screen.restart_button.get_parent())
	screen.goal_plate.get_parent().move_child(screen.goal_plate, 0)
	screen.goal_plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	screen.goal_px = GOAL_WIDTH
	# Its two rows are as tall as the button beside them, so the foot is no taller for it.
	var snug := screen.goal_plate.get_theme_stylebox(&"panel").duplicate() as StyleBox
	snug.content_margin_top = 0.0
	snug.content_margin_bottom = 0.0
	screen.goal_plate.add_theme_stylebox_override(&"panel", snug)


# A phone's folders are closed to its owner: the text goes by whatever they write to people with.
static func _report(screen: ReportScreen) -> void:
	_page(screen.get_node(^"Panel") as Control)
	screen.save_button.hide()
	screen.copy = PhoneNet.send
	screen.copy_button.text = PhoneNet.SEND
	_foot(screen.copy_button)
	_foot(screen.back_button)


# --- pieces -----------------------------------------------------------------------------------------

# As big as the picture lets it be. By its edges and not its size: before its first frame a text that wraps asks
# for more height than it will have, and a size would keep that.
static func _page(panel: Control) -> void:
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = PAGE.position.x
	panel.offset_top = PAGE.position.y
	panel.offset_right = PAGE.end.x
	panel.offset_bottom = PAGE.end.y


# In the middle, `width` wide and as tall as what it holds.
static func _middle(panel: Control, width: float) -> void:
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.offset_left = -width / 2.0
	panel.offset_right = width / 2.0
	panel.offset_top = 0.0
	panel.offset_bottom = 0.0


static func _rows() -> VBoxContainer:
	var made := VBoxContainer.new()
	made.add_theme_constant_override(&"separation", GAP * 2)
	made.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return made


# A thin line across the paper, between two things to read.
static func _line() -> ColorRect:
	var made := ColorRect.new()
	made.custom_minimum_size.y = 1.0
	made.color = Color(ThemeDB.get_project_theme().get_color(&"font_color", &"PanelLabel"), 0.4)
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return made


# `node` as the last of `to`'s; it and what it holds are still found by their names in their scene.
static func _move(node: Node, to: Node) -> void:
	var owners: Dictionary[Node, Node] = {node: node.owner}
	for below: Node in node.find_children("*", "", true, false):
		owners[below] = below.owner
	node.get_parent().remove_child(node)
	to.add_child(node)
	for moved: Node in owners:
		if owners[moved] != null:
			moved.owner = owners[moved]


# `button` between two arrows.
static func _with_arrows(button: Button, before: Callable, after: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP)
	var place: int = button.get_index()
	button.get_parent().add_child(row)
	button.get_parent().move_child(row, place)
	for arrow: Array in [[&"left", before], [&"right", after]]:
		var made := Button.new()
		made.text = TouchNames.letter(arrow[0])
		made.custom_minimum_size.x = TALL * 1.25
		made.pressed.connect(arrow[1])
		row.add_child(made)
	_move(button, row)
	row.move_child(button, 1)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL


static func _foot(button: Button) -> void:
	button.custom_minimum_size.x = FOOT_WIDTH


## `inner` in a box that scrolls under the finger, where `inner` was. The scene's names stay.
static func scrolled(inner: Control) -> ScrollContainer:
	var parent: Node = inner.get_parent()
	var place: int = inner.get_index()
	var scroll := ScrollContainer.new()
	scroll.name = String(inner.name) + "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_horizontal = inner.size_flags_horizontal
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(scroll)
	_move(inner, scroll)
	parent.move_child(scroll, place)
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return scroll
