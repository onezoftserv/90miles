class_name FingerMenus
extends RefCounted
## a-la-medida-del-dedo: the menus on a phone. Each window comes from the same scene a computer shows and is
## laid out again once it is ready: the large letters, everything a finger presses at least TALL high, its
## way out always in sight at the bottom, and what does not fit in between scrolls. On a phone PhoneFrame calls this.
## los-menus-en-grande: on a computer GameShell does, only for whoever picked the large letters, with ROW for TALL and
## without what only a glass needs; with "Normal" every window is the one its scene draws.

## A finger's row, in the picture's pixels: 6 mm on a 6.5 inch phone, 7 with the gap to the next.
const TALL: float = 32.0
## The same row for whoever presses with keys, a gamepad or a mouse: the large letters with their edges.
const ROW: float = 24.0
const GAP: int = 4
## The list of "Lo visto", as wide as its longest heading with its cells.
const SEEN_LIST_PX: float = 271.0
## What is pressed in "Recuerdos", at the left of what is told of it.
const PRESSED_PX: float = 264.0
## The least width of a button that stands alone at a window's foot.
const FOOT_WIDTH: float = 128.0
## siempre-a-la-vista: the most a row of the summary's goal takes, beside the foot's two buttons.
const GOAL_WIDTH: float = 310.0
## The run's menu, in its two sizes on a computer.
const MENU_WIDTH: float = 168.0
const MENU_WIDTH_LARGE: float = 240.0
## A window that needs the room takes all of the picture but this.
const PAGE: Rect2 = Rect2(8.0, 4.0, 624.0, 352.0)
## a-su-paso, in Comodidad.
const BATTERY: String = "Gastar menos batería"
## la-zurda, beside it.
const LEFT_HAND: String = "Modo zurdo"
## The marks of the map by name, beside it.
const MAP_SIDE: float = 128.0
## From one word to the next beside the libreta's route: a fork's two and its stop's stand between two stops.
const ROUTE_ROW: float = 13.0
const ROUTE_WORDS_Y: float = 1.0
## A finger moves this much before it scrolls: a tap is never still.
const DEADZONE: int = 8
## The mirror of "Tu pinta" and the person in it, in whole pixels of their drawing.
const FIGURE_SCALE: float = 6.0
const FIGURE_SCALE_BESIDE: float = 5.0
## What a finger presses or writes in, by the name of its class in the theme, a pale row among them.
const PRESSED: Array[StringName] = [&"Button", RecuerdosScreen.LOCKED_LOOK, &"OptionButton", &"CheckBox", &"LineEdit"]
## How far one press of a key reads on in a text with more than it shows.
const READ_ON_ROWS: int = 2
## The bar beside a list with more than it shows.
const BAR_WIDTH: float = 6.0
## los-ajustes-al-dedo: the "-" and the "+" of a volume, as wide as they are tall and a little more, and the
## cells between them in whole pixels of their drawing.
const STEP_WIDTH: float = 44.0
const LEVEL_SCALE: int = 2
const LEVEL_NUMBER: float = 56.0
## The pictures of a box to tick or of a list that opens grow with the letters.
const PICTURE_SCALE: int = 2
## A box to tick stands beside the letters, whose row has more under them than over them.
const TICK_UP: int = -2
## la-entrada-al-dedo: the title's two columns, under the thumbs, and its last row; between them, what the
## chosen button does and the raft.
const COLUMN: Vector2 = Vector2(200.0, 32.0)
const COLUMNS_TOP: float = 204.0
## Between the columns, a little off them.
const MIDDLE: Rect2 = Rect2(218.0, 204.0, 204.0, 112.0)
## What stands over them, from the top of the picture: the logo, the line under it, the goal, and what went wrong.
const LOGO_Y: float = 4.0
const FLAVOUR_Y: float = 87.0
const GOAL_AT: Rect2 = Rect2(20.0, 105.0, 600.0, 40.0)
const TITLE_GOAL_WIDTH: float = 520.0
const TROUBLE_AT: Rect2 = Rect2(60.0, 148.0, 520.0, 50.0)

static var _themes: Dictionary[float, Theme] = {}


## Whether `node` is a window that is laid out for fingers.
static func knows(node: Node) -> bool:
	return node is NamePrompt or node is ConfirmBox or node is ClaveScreen or node is OficioScreen or node is PintaScreen or node is InviteScreen or node is TocTocScreen \
			or node is RecuerdosScreen or node is SummaryScreen or node is LibretaEnding or node is ReportScreen \
			or node is SettingsScreen or node is SoundScreen or node is ComfortScreen or node is JoinScreen \
			or node is CreditsScreen or node is HostLostScreen \
			or node is TitleScreen or node is PauseMenu or node is LobbyScreen or node is ControlsCard \
			or node is LicencesPage or node is MapPage or node is LibretaPage


static func lay_out(screen: Node) -> void:
	# A window over the whole game is a layer, and what is laid out is its frame.
	var root := (screen if screen is Control else screen.get_node(^"%Frame")) as Control
	root.theme = theme(row_px())
	# What is moved loses the focus, which a gamepad cannot do without.
	var held: Control = root.get_viewport().gui_get_focus_owner()
	if screen is NamePrompt:
		_name(screen as NamePrompt)
	elif screen is ConfirmBox:
		_question(screen as ConfirmBox)
	elif screen is ClaveScreen:
		_clave(screen as ClaveScreen)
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
	elif screen is SettingsScreen:
		_settings(screen as SettingsScreen)
	elif screen is SoundScreen:
		_sound(screen as SoundScreen)
	elif screen is ComfortScreen:
		_comfort(screen as ComfortScreen)
	elif screen is JoinScreen:
		_join(screen as JoinScreen)
	elif screen is CreditsScreen:
		_credits(screen as CreditsScreen)
	elif screen is HostLostScreen:
		_host_lost(screen as HostLostScreen)
	elif screen is TitleScreen:
		_title(screen as TitleScreen)
	elif screen is PauseMenu:
		_pause(screen as PauseMenu)
	elif screen is LobbyScreen:
		_lobby(screen as LobbyScreen)
	elif screen is ControlsCard:
		_controls(screen as ControlsCard)
	elif screen is LicencesPage:
		_licences(screen as LicencesPage)
	elif screen is MapPage:
		_map(screen as MapPage)
	elif screen is LibretaPage:
		_libreta(screen as LibretaPage)
	if held != null and root.get_viewport().gui_get_focus_owner() == null and held.is_visible_in_tree():
		held.grab_focus()


## los-menus-en-grande: the run's menu is there as long as the run: it goes to the large letters, and back, as they are
## picked in it.
static func follow(menu: PauseMenu) -> void:
	menu.frame.theme = theme(ROW) if Letra.is_large() else null
	_middle(menu.frame, MENU_WIDTH_LARGE if Letra.is_large() else MENU_WIDTH)


## The game's theme with what a finger needs over it: the large letters and rows of `tall`. What is not here
## (colours, windows) is still the game's own.
static func theme(tall: float = TALL) -> Theme:
	if not _themes.has(tall):
		_themes[tall] = _grown(ThemeDB.get_project_theme(), tall)
	return _themes[tall]


## The least height of what is pressed here.
static func row_px() -> float:
	return TALL if TouchNames.on else ROW


static func _grown(from: Theme, tall: float) -> Theme:
	var made := Theme.new()
	var row: float = Letra.MENU_FONT.get_height(Letra.LARGE_FONT_PX)
	made.default_font = Letra.MENU_FONT
	made.default_font_size = Letra.LARGE_FONT_PX
	made.set_constant(&"line_spacing", &"Label", int(Letra.ROW_PX[Letra.Size.LARGE] - row))
	for type: StringName in from.get_font_size_type_list():
		# A default font hides the theme's own: the title's bigger letters keep theirs.
		if from.has_font_size(&"font_size", type) and from.get_font_size(&"font_size", type) > Letra.LARGE_FONT_PX:
			made.set_font_size(&"font_size", type, from.get_font_size(&"font_size", type))
	made.set_stylebox(&"focus", &"ScrollContainer", _ring_inside())
	for pressed: StringName in PRESSED:
		# A kind of button with boxes of its own keeps them: what is set here for every button would hide them.
		for type: StringName in [pressed] + Array(from.get_type_variation_list(pressed)):
			for state: StringName in from.get_stylebox_list(type):
				if state != &"focus":
					made.set_stylebox(state, type, _taller(from.get_stylebox(state, type), tall - row))
	for type: StringName in from.get_icon_type_list():
		for icon: StringName in from.get_icon_list(type):
			made.set_icon(icon, type, bigger(from.get_icon(icon, type), PICTURE_SCALE))
	made.set_constant(&"v_separation", &"PopupMenu", int(tall - row))
	made.set_constant(&"check_v_offset", &"CheckBox", TICK_UP)
	# Nobody drags the bar of a list with a finger; it says that there is more.
	var bar := from.get_stylebox(&"scroll", &"VScrollBar").duplicate() as StyleBox
	bar.content_margin_left = BAR_WIDTH / 2.0
	bar.content_margin_right = BAR_WIDTH / 2.0
	made.set_stylebox(&"scroll", &"VScrollBar", bar)
	return made


static func _taller(box: StyleBox, spare: float) -> StyleBox:
	var tall := box.duplicate() as StyleBox
	tall.content_margin_top = ceilf(spare / 2.0)
	tall.content_margin_bottom = floorf(spare / 2.0)
	tall.content_margin_left = maxf(box.content_margin_left, 0.0) + GAP
	tall.content_margin_right = maxf(box.content_margin_right, 0.0) + GAP
	return tall


## `icon` drawn `times` as large, its pixels whole.
static func bigger(icon: Texture2D, times: int) -> Texture2D:
	var picture: Image = icon.get_image() if icon != null else null
	if picture == null:
		return icon
	picture = picture.duplicate() as Image
	picture.resize(picture.get_width() * times, picture.get_height() * times, Image.INTERPOLATE_NEAREST)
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


static func _clave(screen: ClaveScreen) -> void:
	_middle(screen.panel, ClaveScreen.WIDTH_LARGE)
	for button: Button in [screen.paste_button, screen.use_button, screen.back_button]:
		_foot(button)


static func _oficio(screen: OficioScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	var list := screen.get_node(^"%List") as Control
	list.custom_minimum_size.x = 184.0
	scrolled(list)
	scrolled(screen.get_node(^"%About") as Control, true)
	_foot(screen.back_button)
	_foot(screen.clave_button)


static func _pinta(screen: PintaScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	# cual-es-cual: the row of friends aboard takes some of the mirror's height.
	var mirror := func() -> void: screen.size_mirror(FIGURE_SCALE_BESIDE if screen.friends_row.visible else FIGURE_SCALE)
	screen.friends_row.visibility_changed.connect(mirror)
	mirror.call()
	_foot(screen.back_button)
	if not TouchNames.on:
		return
	# One press goes on to the next, as a click does; the arrows at the sides go both ways. They are
	# buttons of their own here, so the row draws none.
	for row: int in screen.rows().size():
		(screen.rows()[row] as StepRow).arrow = null
		_with_arrows(screen.rows()[row], screen.step.bind(row, -1), screen.step.bind(row, 1))


static func _invite(screen: InviteScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	_told([screen.router_line, screen.router_button, screen.windows_line, screen.windows_button, screen.steps, screen.field, screen.help])
	if TouchNames.on:
		screen.copy = PhoneNet.send
		screen.copy_button.text = PhoneNet.SEND_TEXT
	_move(screen.back_button, screen.copy_button.get_parent())
	_foot(screen.back_button)


static func _toc_toc(screen: TocTocScreen) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	_told([screen.get_node(^"%Why") as Control, screen.steps, screen.router_line, screen.router_button, screen.field])
	if TouchNames.on:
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
	scrolled(rows, true)


# The three columns of a computer become two: all there is to press at the left, scrolling, and what it is
# at the right, over the level, the record and the log.
static func _recuerdos(screen: RecuerdosScreen) -> void:
	_page(screen.get_node(^"Panel") as Control)
	var about := screen.effect.get_parent() as Control
	var left := _rows()
	about.get_parent().add_child(left)
	var endings := screen.get_node(^"%EndingsSide") as Control
	for part: StringName in [&"%List", &"%Boosts"]:
		_move(screen.get_node(NodePath(part)) as Control, left)
	# "Lo visto" and "La balsa" have lists of their own, and need the room.
	var others: Array[Control] = [screen.seen_page, screen.raft_page]
	if TouchNames.on:
		_move(endings, left)
	else:
		# Nothing in the log under the endings takes the focus: it has a box of its own, which is read on.
		endings.custom_minimum_size.x = PRESSED_PX
		scrolled(screen.endings_log, true)
		others.append(endings)
	var pressed := scrolled(left)
	about.get_parent().move_child(pressed, 0)
	for page: Control in others:
		page.visibility_changed.connect(func() -> void: pressed.visible = not others.any(func(other: Control) -> bool: return other.visible))
	# The longest words about a cay, in large letters under its postcard.
	screen.seen_page.scroll.custom_minimum_size.x = SEEN_LIST_PX
	(screen.seen_page.picture.get_parent() as BoxContainer).add_theme_constant_override(&"separation", GAP - 1)
	screen.seen_page.about.add_theme_constant_override(&"line_spacing", screen.seen_page.about.get_theme_constant(&"line_spacing") - 1)
	left.get_parent_control().size_flags_horizontal = Control.SIZE_FILL
	left.custom_minimum_size.x = PRESSED_PX
	# The button that gives a point back is a "-" and no wider.
	screen.get_node(^"%Boosts").child_entered_tree.connect(func(row: Node) -> void:
		for button: Node in row.get_children():
			(button as Control).custom_minimum_size.x = row_px())
	var line := _line()
	about.add_child(line)
	var more := _rows()
	about.add_child(more)
	for label: Label in [screen.level, screen.record, screen.log_label]:
		_move(label, more)
	# It scrolls there, so none of the last runs it tells (RecuerdosScreen.LOG_SHOWN) is left out for room.
	screen.log_rows = 0
	var box := scrolled(more, true)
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
	# In large letters the longest notes are wider than the page.
	screen.note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	screen.inset_cap_px = row_px()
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
	if not TouchNames.on:
		# The doors stand one over another here, so up and down go to them.
		_read_on(screen.scroll)
	# la-clave: "Copiar la clave" with them: beside "Otra vez" and the goal there is no room for it.
	var buttons: Array[Button] = [screen.copy_button, screen.recuerdos_button, screen.oficio_button, screen.pinta_button]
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
	# With no edge over and under them, two rows are as tall as a phone's button; on a computer, or with a third row, the
	# foot grows and the list gives up the room.
	var snug := screen.goal_plate.get_theme_stylebox(&"panel").duplicate() as StyleBox
	snug.content_margin_top = 0.0
	snug.content_margin_bottom = 0.0
	screen.goal_plate.add_theme_stylebox_override(&"panel", snug)


# A phone's folders are closed to its owner: the text goes by whatever they write to people with.
static func _report(screen: ReportScreen) -> void:
	_page(screen.get_node(^"Panel") as Control)
	if TouchNames.on:
		screen.save_button.hide()
		screen.copy = PhoneNet.send
		screen.copy_button.text = PhoneNet.SEND
	_foot(screen.save_button)
	_foot(screen.copy_button)
	_foot(screen.back_button)


static func _settings(screen: SettingsScreen) -> void:
	_middle(screen.panel, 560.0)
	if TouchNames.on:
		# What stood between the two lines is a computer's screen.
		screen.get_node(^"Panel/Rows/ScreenRule").queue_free()
	screen.name_field.custom_minimum_size.x = 260.0
	_volume(screen.volume_down, screen.volume_bar, screen.volume_up, screen.volume_value)
	_foot(screen.back_button)


static func _sound(screen: SoundScreen) -> void:
	_middle(screen.get_node(^"Panel") as Control, 520.0)
	for part: StringName in screen.values:
		_volume(screen.downs[part], screen.bars[part], screen.ups[part], screen.values[part])
	_foot(screen.back_button)


static func _comfort(screen: ComfortScreen) -> void:
	_middle(screen.get_node(^"Panel") as Control, 560.0)
	for picker: OptionButton in [screen.size_picker, screen.shake_picker]:
		picker.custom_minimum_size.x = 160.0
	if TouchNames.on:
		# Two that only a phone has, each beside one of the short ones: seven rows would not fit.
		_own_box(screen, screen.reduce_flashes_box, &"LeftHand", LEFT_HAND, &"left_handed")
		_own_box(screen, screen.vibration_box, &"Battery", BATTERY, &"saves_battery")
	_foot(screen.back_button)


# A yes-or-no of the settings that a computer does not ask, in the same row as `beside`.
static func _own_box(screen: ComfortScreen, beside: CheckBox, called: StringName, words: String, setting: StringName) -> void:
	var row := HBoxContainer.new()
	beside.add_sibling(row)
	_move(beside, row)
	var box := CheckBox.new()
	box.name = called
	box.text = words
	row.add_child(box)
	for each: CheckBox in [beside, box]:
		each.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.toggled.connect(func(on: bool) -> void:
		screen.settings.set(setting, on)
		screen._keep())
	# The window is told whose settings it shows after it is laid out, and then its first picker has the focus.
	screen.size_picker.focus_entered.connect(func() -> void: box.set_pressed_no_signal(screen.settings.get(setting)))


static func _join(screen: JoinScreen) -> void:
	_middle(screen.get_node(^"Panel") as Control, 520.0)
	screen.status.custom_minimum_size.x = 0.0
	for button: Button in [screen.paste_button, screen.connect_button, screen.knock_button, screen.back_button]:
		_foot(button)


static func _credits(screen: CreditsScreen) -> void:
	var panel := screen.get_node(^"Panel") as Control
	_page(panel)
	_foot(screen.back_button)
	if not TouchNames.on:
		return
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override(&"separation", GAP * 2)
	screen.back_button.add_sibling(foot)
	var licences := Button.new()
	licences.name = &"Licences"
	licences.text = LicencesPage.TITLE
	licences.pressed.connect(func() -> void: LicencesPage.over(screen, panel, licences))
	foot.add_child(licences)
	var yours := Button.new()
	yours.name = &"YourData"
	yours.text = PhonePrivacy.TITLE
	yours.pressed.connect(func() -> void: LicencesPage.over(screen, panel, yours, PhonePrivacy.TITLE, [PackedStringArray([PhonePrivacy.TITLE, PhonePrivacy.text()])]))
	foot.add_child(yours)
	_move(screen.back_button, foot)
	_foot(licences)
	_foot(yours)


static func _licences(screen: LicencesPage) -> void:
	_page(screen.get_node(^"%Panel") as Control)
	if screen.list.visible:
		scrolled(screen.list)
	screen.read_in(scrolled(screen.text))
	_foot(screen.back_button)


static func _host_lost(screen: HostLostScreen) -> void:
	_middle(screen.get_node(^"%Frame") as Control, 440.0)
	_foot(screen.return_button)
	_foot(screen.back_button)


# Playing alone is under the left thumb and playing with others under the right one; the rest is a row at the foot.
# The shell finds the buttons in the menu's column, so they stay in it, and only where each one goes is this one's.
static func _title(screen: TitleScreen) -> void:
	var menu := screen.get_node(^"%Menu") as VBoxContainer
	var more := screen.get_node(^"%More") as GridContainer
	more.columns = more.get_child_count()
	menu.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	menu.position = Vector2(PAGE.position.x, COLUMNS_TOP)
	menu.size = Vector2(PAGE.size.x, PAGE.end.y - COLUMNS_TOP)
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.sort_children.connect(func() -> void:
		var step: float = COLUMN.y + GAP
		var alone: Array[Button] = []
		for called: String in ["GoOn", "Solo", "Recuerdos"]:
			var button := menu.get_node(called) as Button
			menu.fit_child_in_rect(button, Rect2(Vector2(0.0, step * alone.size()), COLUMN))
			if button.visible:
				alone.append(button)
		var others: Array[Button] = [menu.get_node(^"Host"), menu.get_node(^"Join")]
		for row: int in others.size():
			menu.fit_child_in_rect(others[row], Rect2(Vector2(PAGE.size.x - COLUMN.x, step * row), COLUMN))
			others[row].focus_neighbor_left = others[row].get_path_to(alone[mini(row, alone.size() - 1)])
		# Straight across: by itself the focus takes the nearest, which is the row at the foot.
		for row: int in alone.size():
			alone[row].focus_neighbor_right = alone[row].get_path_to(others[mini(row, 1)])
		menu.fit_child_in_rect(more, Rect2(0.0, PAGE.end.y - COLUMNS_TOP - TALL, PAGE.size.x, TALL)))
	# What it says stands still: a finger that chooses a button has already pressed it.
	var said := VBoxContainer.new()
	said.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(said)
	_move(screen.get_node(^"%DescriptionPanel"), said)
	screen.description.custom_minimum_size.x = 0.0
	_put(said, MIDDLE)
	var trouble := VBoxContainer.new()
	trouble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	trouble.alignment = BoxContainer.ALIGNMENT_END
	screen.add_child(trouble)
	_move(screen.status, trouble)
	_put(trouble, TROUBLE_AT)
	screen.hint.hide()
	for word: Control in [said, trouble]:
		screen.move_child(word, menu.get_index())
		# Out of the menu's sight with it: a window over the title has nothing standing round it.
		word.visible = menu.visible
		menu.visibility_changed.connect(func() -> void: word.visible = menu.visible)
	# They were two and two, and are one row now.
	for button: Control in more.get_children():
		button.focus_neighbor_top = NodePath()
		button.focus_neighbor_bottom = NodePath()
	screen.raft.position = Vector2(roundf((PAGE.end.x + PAGE.position.x - screen.raft.size.x) / 2.0), MIDDLE.end.y - screen.raft.size.y)
	screen.logo.position.y = LOGO_Y
	screen.flavour.position.y = FLAVOUR_Y
	_put(screen.goal_plate.get_parent() as Control, GOAL_AT)
	# It measured its words with the small letters.
	screen.goal.minimum_size_changed.connect(func() -> void:
		var space: float = HudStyle.text_px(" ", Letra.MENU_FONT, Letra.LARGE_FONT_PX) + 1.0
		screen.goal.custom_minimum_size.x = HudStyle.snug_px(screen.goal.text, TITLE_GOAL_WIDTH - space, Letra.MENU_FONT, Letra.LARGE_FONT_PX) + space)
	# Its corner has a button now.
	screen.version.position.y = PAGE.position.y


# Two and two under "Seguir", so that they are all in sight; what ends the run is last, with keeping it at its side.
static func _pause(menu: PauseMenu) -> void:
	if not TouchNames.on:
		_middle(menu.frame, MENU_WIDTH_LARGE)
		return
	_middle(menu.frame, 440.0)
	var box := menu.get_node(^"%Box") as BoxContainer
	box.add_theme_constant_override(&"separation", GAP * 2)
	for doors: Array in [
		[menu.libreta_button, menu.map_button, menu.invite_button], [menu.settings_button, menu.controls_button],
		[menu.copy_button], [menu.leave_button, menu.abandon_button],
	]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", GAP * 2)
		box.add_child(row)
		for door: Button in doors:
			_move(door, row)
			door.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			door.size_flags_stretch_ratio = 1.0


static func _lobby(screen: LobbyScreen) -> void:
	_middle(screen.panel, 560.0)
	if not TouchNames.on:
		# A host alone, with three friends to call for and the words about Windows, filled more than the picture.
		(screen.get_node(^"Panel/Box") as BoxContainer).add_theme_constant_override(&"separation", GAP)
	for button: Button in [screen.copy_button, screen.invite_button, screen.oficio_button, screen.pinta_button, screen.recuerdos_button, screen.start_button, screen.leave_button, screen.clave_button]:
		_foot(button)
	# The other addresses beside the button too, in the height it has anyway: with a journey to go on with and three
	# friends who still read what they won, the window was taller than the picture.
	var said := _rows()
	said.add_theme_constant_override(&"separation", 0)
	said.alignment = BoxContainer.ALIGNMENT_CENTER
	screen.addresses.get_parent().add_child(said)
	said.get_parent().move_child(said, 0)
	_move(screen.addresses, said)
	_move(screen.other_addresses, said)
	# quien-toca: who could not come in, in the place of the note under the address and of the journey's line while it
	# is told: all three together are taller than the picture.
	_move(screen.knock, screen.note_row)
	screen.note_row.move_child(screen.knock, 0)
	screen.knock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# la-clave: and the clave's button in the row of "Empezar viaje", for a row of its own is taller than the picture.
	_move(screen.clave_button, screen.start_button.get_parent())
	screen.start_button.get_parent().move_child(screen.clave_button, 1)
	var journey_waits: Array[bool] = [false]
	var one: Callable = func() -> void:
		# la-clave: the note also gives its place to the trip's line.
		screen.note.visible = screen.start_button.visible and not screen.knock.visible and not (TouchNames.on and screen.trip_line.visible)
		# A computer's rows leave room for both.
		if TouchNames.on and screen.knock.visible and screen.rematch_line.visible:
			journey_waits[0] = true
			screen.rematch_line.hide()
		elif journey_waits[0] and not screen.knock.visible:
			journey_waits[0] = false
			screen.rematch_line.show()
	for line: Label in [screen.knock, screen.note, screen.rematch_line, screen.trip_line]:
		line.visibility_changed.connect(one)


# The player's own glass in small, in the place of the list. The card writes its rows again for a run.
static func _controls(card: ControlsCard) -> void:
	if TouchNames.away:
		# con-mando-y-teclas: with either in hand, the list a computer shows, in its own letters.
		card.theme = null
		return
	_page(card.panel)
	if not TouchNames.on:
		# Every key there is, in one look: its rows as near as those of any other text.
		card.grid.add_theme_constant_override(&"v_separation", 0)
		(card.get_node(^"Panel/Rows") as BoxContainer).add_theme_constant_override(&"separation", GAP)
		_foot(card.back_button)
		return
	card.get_node(^"Panel/Rows/Rule").queue_free()
	card.grid.hide()
	var picture := GlassPicture.new()
	picture.name = &"Glass"
	picture.card = card
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.grid.add_sibling(picture)
	card.grid.child_order_changed.connect(picture.ask)
	_foot(card.back_button)


# The chart takes all the height the island's name leaves; at its right, the marks by name, how near it is, and
# the way out.
static func _map(screen: MapPage) -> void:
	(screen.get_node(^"Sheet") as Control).hide()
	screen.page.theme_type_variation = &"HudNote"
	_page(screen.page)
	screen.title_label.hide()
	(screen.get_node(^"%Legend") as Control).hide()
	var chart := screen.get_node(^"%Chart") as Control
	var column := chart.get_parent() as Control
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP * 2)
	column.get_parent().add_child(row)
	_move(column, row)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var map := FingerMap.new()
	map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(map)
	column.move_child(map, chart.get_index())
	_move(chart, map)
	# It says where north is wherever the chart is dragged.
	_move(screen.get_node(^"%Rose"), map)
	var side := _rows()
	side.size_flags_horizontal = Control.SIZE_FILL
	side.custom_minimum_size.x = MAP_SIDE
	row.add_child(side)
	map.names = _rows()
	map.names.add_theme_constant_override(&"separation", 0)
	side.add_child(map.names)
	scrolled(map.names)
	# Nobody drags it with keys or a gamepad: the whole island, always.
	map.whole = not TouchNames.on
	if not map.whole:
		var steps := HBoxContainer.new()
		steps.add_theme_constant_override(&"separation", GAP * 2)
		side.add_child(steps)
		map.farther = _step(steps, "-", map.step.bind(-1))
		map.nearer = _step(steps, "+", map.step.bind(1))
	_move(screen.back_button, side)
	map.hold(screen, chart)


# The notebook stays as it is drawn: it is nearly as large as the picture already. The route's words are the large
# ones, so it has the whole page to itself but for the miles; which stretch the party is on is written beside it.
static func _libreta(screen: LibretaPage) -> void:
	screen.line_px = ROUTE_ROW
	screen.words_y = ROUTE_WORDS_Y
	screen.route_title.hide()
	screen.act_label.hide()
	# Letters with less air over them: two rows of the usual ones would lie on each other.
	var close := FontVariation.new()
	close.base_font = Letra.MENU_FONT
	close.spacing_top = int(ROUTE_ROW - Letra.MENU_FONT.get_height(Letra.LARGE_FONT_PX))
	var words := Theme.new()
	words.default_font = close
	(screen.get_node(^"%Track") as Control).theme = words
	screen.back_button.position = Vector2((PhoneFit.BASE.x - FOOT_WIDTH) / 2.0, PhoneFit.BASE.y - TALL - 2.0)
	screen.back_button.size = Vector2(FOOT_WIDTH, TALL)


static func _step(row: Control, sign: String, does: Callable) -> Button:
	var made := Button.new()
	made.text = sign
	made.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	made.pressed.connect(does)
	row.add_child(made)
	return made


# --- pieces -----------------------------------------------------------------------------------------

# As big as the picture lets it be. By its edges and not its size: before its first frame a text that wraps asks
# for more height than it will have, and a size would keep that.
static func _page(panel: Control) -> void:
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = PAGE.position.x
	panel.offset_top = PAGE.position.y
	panel.offset_right = PAGE.end.x
	panel.offset_bottom = PAGE.end.y


static func _put(box: Control, at: Rect2) -> void:
	box.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	box.position = at.position
	box.size = at.size


# In the middle, `width` wide and as tall as what it holds.
static func _middle(panel: Control, width: float) -> void:
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.offset_left = -width / 2.0
	panel.offset_right = width / 2.0
	panel.offset_top = 0.0
	panel.offset_bottom = 0.0
	# Words that wrap ask for many rows until they know their width, and the engine does not always tell the window
	# when they need fewer: it stayed as tall as its first moment.
	for inside: Node in panel.get_children():
		if inside is Container and not (inside as Container).sort_children.is_connected(panel.update_minimum_size):
			(inside as Container).sort_children.connect(panel.update_minimum_size)


# A volume's row: its two buttons a finger wide, and its cells as big as they are.
static func _volume(down: Button, bar: LevelBar, up: Button, number: Label) -> void:
	down.custom_minimum_size.x = STEP_WIDTH
	up.custom_minimum_size.x = STEP_WIDTH
	number.custom_minimum_size.x = LEVEL_NUMBER
	# A row gives what it holds its own size and scale: the bar keeps the bigger one inside a box of its own.
	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.custom_minimum_size = bar.custom_minimum_size * LEVEL_SCALE
	var place: int = bar.get_index()
	bar.get_parent().add_child(box)
	box.get_parent().move_child(box, place)
	_move(bar, box)
	bar.position = Vector2.ZERO
	bar.scale = Vector2(LEVEL_SCALE, LEVEL_SCALE)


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
static func scrolled(inner: Control, only_read: bool = false) -> ScrollContainer:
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
	# A list draws nothing outside itself, and a row is as wide as the list. A phone may have a gamepad in hand.
	var rings := Theme.new()
	for type: StringName in [&"Button", &"LineEdit"]:
		rings.set_stylebox(&"focus", type, _ring_inside())
	scroll.theme = rings
	if only_read and not TouchNames.on:
		_read_on(scroll)
	return scroll


# The ring of what has the focus, inside its edge and not just outside it.
static func _ring_inside() -> StyleBox:
	var ring := ThemeDB.get_project_theme().get_stylebox(&"focus", &"Button").duplicate() as StyleBoxTexture
	ring.set_expand_margin_all(0.0)
	return ring


# los-menus-en-grande: nobody drags it with keys or a gamepad. While there is more than it shows it takes the focus, as
# a button does, and up and down read on in it before they leave it.
static func _read_on(box: ScrollContainer) -> void:
	var bar: VScrollBar = box.get_v_scroll_bar()
	var ask := func() -> void: box.focus_mode = Control.FOCUS_ALL if bar.max_value > bar.page else Control.FOCUS_NONE
	bar.changed.connect(ask)
	ask.call()
	# Only while the box itself has the focus, and not something in it.
	box.focus_entered.connect(box.set_draw_focus_border.bind(true))
	box.focus_exited.connect(box.set_draw_focus_border.bind(false))
	ReadOn.hold(box, box.has_focus)
	box.gui_input.connect(func(event: InputEvent) -> void:
		if not ReadOn.takes(event):
			return
		var way: int = ReadOn.way_of(event)
		var was: int = box.scroll_vertical
		box.scroll_vertical += way * int(READ_ON_ROWS * Letra.ROW_PX[Letra.Size.LARGE])
		if way == 0 or box.scroll_vertical != was:
			box.accept_event())
