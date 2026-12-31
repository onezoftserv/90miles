class_name OficioScreen
extends Control
## recetas-de-oficio "Choosing a background": a paper window listing every background file by its
## Spanish name. The focused one shows its description, its skill line, the recipes only it knows
## ("Sabe hacer"), what it starts the run with ("Lleva", oficio-cierto) and its manía; a press (or
## Enter) keeps it in the install's settings, says which one (`picked`) and closes; Esc or "Volver"
## closes keeping the one it had. The list is read from game/resources/backgrounds/, the recipes'
## `backgrounds` and the backgrounds' `starting_items`, so a new background, recipe or kit shows
## with no script change. The choice is sent to the host when the next run starts.
## cada-oficio-su-lugar: each one stands in the list with a tool of its trade, and its words beside the
## place it comes from, with the player's own figure in it; what it carries and what only it makes show as
## their pictures too. The window keeps the height of its longest oficio, so it never jumps.
## oficio-cierto: it opens over Ajustes, over the title before a solo run ("Jugar a solas" asks it
## first, with START_HEADING) and over the lobby.

## The window is done: the settings are saved (when a background was picked) and it can go.
signal closed
## oficio-cierto: `id` was picked (just before `closed`); a closed window with no pick sends nothing.
signal picked(id: StringName)
## la-clave: a clave was put in (`number`) or dropped (0) in this window.
signal clave_changed(number: int)

const HEADING: String = "Tu oficio"
## oficio-cierto: the heading when the window opens before a solo run.
const START_HEADING: String = "¿Qué oficio llevas?"
const KIT: String = "Lleva: %s"
const KIT_NOTHING: String = "Lleva: lo que tiene puesto"
## One kit entry of more than one unit: "Clavos ×4".
const KIT_COUNT: String = "%s ×%d"
const ITEMS: StringName = &"items"
const BACK_TEXT: String = "Volver"
## la-clave (ui-shell "Tengo una clave"): the button before a solo run, and the line of the words kept.
const CLAVE_TEXT: String = "Tengo una clave"
const DROP_TEXT: String = "Quitar la clave"
const CLAVE_LINE: String = "Clave: %s"
const CLAVE_SCENE: PackedScene = preload("res://scenes/shell/clave_screen.tscn")
## con-los-dedos: on a phone, what the heading says once a tap shows an oficio that is not the one kept.
const AGAIN_HEADING: String = "Toca otra vez para elegirlo"
const KNOWS: String = "Sabe hacer: %s"
const KNOWS_NOTHING: String = "Sabe hacer: lo de to' el mundo"
const MANIA: String = "Manía: %s"
const CHOSEN_MARK: String = "%s  ✓"
const LIST_COMMA: String = ", "
## el-recomendado: a background that opens once a run has landed, while it is still closed.
const LOCKED_MARK: String = "%s  ({cerrado|cerrada})"
const LOCKED_LINE: String = "Cerrado. Se abre cuando una travesía tuya llegue al otro lado."
## antes-de-zarpar: what the profile knows of the focused oficio's landings, once any run has landed.
## cada-oficio-cumple: of the runs, because a player who died on the way counts theirs when the party lands.
const LANDED_ONCE: String = "Este ya vio la Yuma una vez."
const LANDED_TIMES: String = "Este ya vio la Yuma %d veces."
const NEVER_LANDED: String = "Este todavía no ha visto la Yuma."
## antes-de-zarpar: the flag's node on a button of the list, and its distance from the button's end.
const LANDED_FLAG: StringName = &"Landed"
const FLAG_GAP: int = 6
## Its width and the air before it. FLAG_GAP lies in the button's own margin.
const FLAG_ROOM_PX: float = 13.0
const CONTENT_TYPE: StringName = &"backgrounds"
const RECIPES: StringName = &"recipes"
## cada-oficio-su-lugar: the window's width and the gap between the list and the words (the scene's own).
const PANEL_WIDTH: float = 480.0
const LIST_GAP: float = 10.0

var settings: GameSettings
## mijo-y-mija: the look slot of whoever is asked: their own look stands in the place shown.
var seat: int = 0
var _her: bool = Habla.woman
var _worn: String = ""
## The background ids on show, top to bottom.
var ids: Array[StringName] = []
## el-recomendado: the install's profile (beside the settings file), read when the list is shown.
var perfil: Perfil = null
## oficio-cierto: the heading shown (HEADING; START_HEADING before a solo run). Set before `ask`.
var heading_text: String = HEADING
## antes-de-zarpar: the oficio the window opens on, when it is not the saved one (one just won). Set
## before `ask`.
var open_on: StringName = &""
## la-clave: true where a clave can be put in (the title, before a solo run). Set before `ask`.
var takes_clave: bool = false
## la-clave: the number the run will have, or 0 for one of its own. Set before `ask`.
var clave: int = 0
## la-clave: the window the button opens, while it is open; else null.
var clave_screen: ClaveScreen = null

# On a phone, the oficio on show, which the next tap on it picks.
var _touched: StringName = &""

@onready var heading: Label = %Heading
@onready var description: Label = %Description
@onready var skill: Label = %Skill
@onready var knows: Label = %Knows
@onready var kit: Label = %Kit
@onready var mania: Label = %Mania
## antes-de-zarpar: the landings made with the focused oficio.
@onready var landings: Label = %Landings
@onready var back_button: Button = %Back
@onready var clave_button: Button = %Clave
@onready var clave_line: Label = %ClaveLine
@onready var place: OficioScene = %Place
@onready var _list: VBoxContainer = %List
@onready var _kit_items: HBoxContainer = %KitItems
@onready var _knows_items: HBoxContainer = %KnowsItems


## The background files' ids, sorted by Spanish name; those a landed run opens go last.
static func background_ids(catalog: ContentCatalog) -> Array[StringName]:
	var found: Array[StringName] = []
	if catalog == null:
		return found
	for id: StringName in catalog.list_ids(CONTENT_TYPE):
		if catalog.get_entry(CONTENT_TYPE, id) is BackgroundData:
			found.append(id)
	# el-recomendado: the backgrounds a landed run opens go last, whatever their name.
	found.sort_custom(func(a: StringName, b: StringName) -> bool:
		var first := catalog.get_entry(CONTENT_TYPE, a) as BackgroundData
		var second := catalog.get_entry(CONTENT_TYPE, b) as BackgroundData
		if first.needs_win != second.needs_win:
			return second.needs_win
		return Habla.said(first.name_es, false).naturalnocasecmp_to(Habla.said(second.name_es, false)) < 0)
	return found


## The recipes only some backgrounds know that `background_id` knows, sorted by Spanish name.
static func recipes_of(catalog: ContentCatalog, background_id: StringName) -> Array[RecipeData]:
	var found: Array[RecipeData] = []
	if catalog == null:
		return found
	for id: StringName in catalog.list_ids(RECIPES):
		var recipe := catalog.get_entry(RECIPES, id) as RecipeData
		if recipe != null and recipe.is_oficio() and recipe.backgrounds.has(background_id):
			found.append(recipe)
	found.sort_custom(func(a: RecipeData, b: RecipeData) -> bool: return a.name_es.naturalnocasecmp_to(b.name_es) < 0)
	return found


## The "Sabe hacer" line of `background_id`.
static func knows_line(catalog: ContentCatalog, background_id: StringName) -> String:
	var names := PackedStringArray()
	for recipe: RecipeData in recipes_of(catalog, background_id):
		names.append(Habla.field(recipe, "name"))
	return Habla.t(KNOWS) % LIST_COMMA.join(names) if not names.is_empty() else KNOWS_NOTHING


## oficio-cierto: the "Lleva" line of `background_id`: each starting item by its Spanish name, in the
## data's order, with its count past one.
static func kit_line(catalog: ContentCatalog, background_id: StringName) -> String:
	var data := catalog.get_entry(CONTENT_TYPE, background_id) as BackgroundData if catalog != null else null
	var names := PackedStringArray()
	if data != null:
		for id: StringName in data.starting_items:
			var count: int = data.starting_items[id]
			var item := catalog.get_entry(ITEMS, id) as ItemData
			if count <= 0 or item == null:
				continue
			names.append(Habla.field(item, "name") if count == 1 else KIT_COUNT % [Habla.field(item, "name"), count])
	return Habla.t(KIT) % LIST_COMMA.join(names) if not names.is_empty() else KIT_NOTHING


func _ready() -> void:
	MenuLook.keep_rows(self)
	heading.text = heading_text
	back_button.text = BACK_TEXT
	back_button.pressed.connect(close)
	clave_button.pressed.connect(_on_clave_pressed)


## Shows the backgrounds, the one `source` keeps marked and focused, to whoever sits in look slot `slot`. With no look
## picked they are in the one the host `dealt` them (cual-es-cual), in a lobby, or else in their seat's own.
func ask(source: GameSettings, slot: int = 0, dealt: String = "") -> void:
	settings = source
	seat = clampi(slot, 0, NetPeers.MAX_PLAYERS - 1)
	_worn = settings.pinta if settings != null and not settings.pinta.is_empty() else dealt
	_her = Pinta.is_woman(_worn, seat)
	heading.text = heading_text
	_show_clave()
	perfil = Perfil.load_from(Perfil.path_beside(source.path)) if source != null else null
	# With no settings (a title on its own), the fresh install's background is the one marked.
	var saved: StringName = settings.background_id if settings != null else GameSettings.DEFAULT_BACKGROUND
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_touched = saved
	ids = background_ids(GameState.content)
	var focused: Button = null
	for id: StringName in ids:
		var data := GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData
		var button := Button.new()
		button.text = CHOSEN_MARK % Habla.field(data, "name", _her) if id == saved else Habla.field(data, "name", _her)
		if is_locked(id):
			button.text = Habla.t(LOCKED_MARK, _her) % Habla.field(data, "name", _her)
			button.theme_type_variation = RecuerdosScreen.LOCKED_LOOK
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon = data.icon
		button.pressed.connect(_on_pressed.bind(id))
		button.focus_entered.connect(describe.bind(id))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
		if has_landed(id):
			button.add_child(_landed_flag())
			button.custom_minimum_size.x = button.get_combined_minimum_size().x + FLAG_ROOM_PX
		if id == open_on or (focused == null and id == saved):
			focused = button
	if focused == null and _list.get_child_count() > 0:
		focused = _list.get_child(0) as Button
	if focused != null:
		focused.grab_focus()
		_keep_height()
		describe(ids[focused.get_index()])
		# algo-que-querer: the one on show is the one a finger has already read, the saved one or not.
		_touched = ids[focused.get_index()]
	else:
		back_button.grab_focus()


## The list's buttons, top to bottom (one per id in `ids`).
func buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _list.get_children():
		if child is Button and not child.is_queued_for_deletion():
			found.append(child as Button)
	return found


## el-recomendado: whether `id` is a background this install has not opened yet: its data asks for
## a landed run and the profile holds none.
func is_locked(id: StringName) -> bool:
	var data := GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData
	return data != null and data.needs_win and (perfil == null or not perfil.won)


## antes-de-zarpar: whether a run of this install landed with oficio `id`.
func has_landed(id: StringName) -> bool:
	return perfil != null and perfil.count_of(Perfil.LANDED_AS_COUNT % String(id)) > 0


## antes-de-zarpar: how often this install landed with `id`; "" while no run has landed.
func landings_line(id: StringName) -> String:
	if perfil == null or perfil.landings <= 0:
		return ""
	var times: int = perfil.count_of(Perfil.LANDED_AS_COUNT % String(id))
	if times <= 0:
		return Habla.t(NEVER_LANDED)
	return Habla.t(LANDED_ONCE) if times == 1 else Habla.t(LANDED_TIMES) % times


# antes-de-zarpar: the little flag at the right end of an oficio that has landed; its tool stands at the left.
func _landed_flag() -> TextureRect:
	var flag := TextureRect.new()
	flag.name = LANDED_FLAG
	flag.texture = (%LandingsRow/Mark as TextureRect).texture
	flag.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	flag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flag.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, FLAG_GAP)
	return flag


## Shows what `id` is: where it comes from and its story, its skill, what only it makes, what it
## carries and its manía. A closed one shows its place in the dark and how it opens.
func describe(id: StringName) -> void:
	var data := GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData
	if data == null:
		return
	var shut: bool = is_locked(id)
	place.show_place(data.portrait, _worn, shut, seat)
	var lines: Dictionary[Label, String] = lines_of(id)
	for label: Label in lines:
		label.text = lines[label]
	for row: Control in [%StoryRule, %SkillRow, %KnowsRow, %KitRow]:
		row.visible = not shut
	(%ManiaRow as Control).visible = not mania.text.is_empty()
	(%LandingsRow as Control).visible = not landings.text.is_empty()
	_show_items(_kit_items, kit_pictures(GameState.content, id))
	_show_items(_knows_items, knows_pictures(GameState.content, id))


## cada-oficio-su-lugar: what each label says of `id`.
func lines_of(id: StringName) -> Dictionary[Label, String]:
	var data := GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData
	if is_locked(id):
		return {description: LOCKED_LINE, skill: "", knows: "", kit: "", mania: "", landings: ""}
	return {
		description: Habla.field(data, "description", _her),
		skill: Habla.field(data, "skill_summary", _her),
		knows: knows_line(GameState.content, id),
		kit: kit_line(GameState.content, id),
		mania: Habla.t(MANIA) % Habla.field(data, "mania", _her) if not Habla.field(data, "mania", _her).is_empty() else "",
		landings: landings_line(id),
	}


## cada-oficio-su-lugar: the pictures of what `background_id` starts the run with, in the data's order.
static func kit_pictures(catalog: ContentCatalog, background_id: StringName) -> Array[Texture2D]:
	var found: Array[Texture2D] = []
	var data := catalog.get_entry(CONTENT_TYPE, background_id) as BackgroundData if catalog != null else null
	if data != null:
		for id: StringName in data.starting_items:
			if data.starting_items[id] > 0:
				found.append(HudText.item_picture(id))
	return found.filter(func(picture: Texture2D) -> bool: return picture != null)


## cada-oficio-su-lugar: the pictures of what only `background_id` knows how to make.
static func knows_pictures(catalog: ContentCatalog, background_id: StringName) -> Array[Texture2D]:
	var found: Array[Texture2D] = []
	for recipe: RecipeData in recipes_of(catalog, background_id):
		found.append(CraftList.picture_of(recipe))
	return found.filter(func(picture: Texture2D) -> bool: return picture != null)


func _show_items(box: HBoxContainer, pictures: Array[Texture2D]) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()
	for picture: Texture2D in pictures:
		var item := TextureRect.new()
		item.texture = picture
		item.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		box.add_child(item)
	box.visible = not pictures.is_empty()


# cada-oficio-su-lugar: gives the words the room of the longest oficio, so going down the list never
# moves the window. On a phone, and in large letters, the window is as big as the picture and the words scroll
# (FingerMenus).
func _keep_height() -> void:
	if TouchNames.on or Letra.is_large():
		return
	var about: VBoxContainer = %About
	var room: float = PANEL_WIDTH - _panel_padding() - _list.get_combined_minimum_size().x - LIST_GAP
	about.custom_minimum_size = Vector2(room, 0.0)
	var tallest: float = 0.0
	for id: StringName in ids:
		describe(id)
		tallest = maxf(tallest, _height_in(room))
	about.custom_minimum_size.y = tallest


func _panel_padding() -> float:
	return (%Panel as PanelContainer).get_theme_stylebox(&"panel").get_minimum_size().x


# How tall what `describe` just wrote is in `room` pixels of width, before any layout has run.
func _height_in(room: float) -> float:
	var about: VBoxContainer = %About
	var tall: float = 0.0
	var parts: int = 0
	for part: Control in about.get_children():
		if not part.visible:
			continue
		parts += 1
		if not part is HBoxContainer:
			tall += part.get_combined_minimum_size().y
			continue
		var words: Label = null
		var taken: float = 0.0
		var row_tall: float = 0.0
		for child: Control in part.get_children():
			if not child.visible:
				continue
			if child is Label:
				words = child as Label
				continue
			taken += child.get_combined_minimum_size().x + part.get_theme_constant(&"separation")
			row_tall = maxf(row_tall, child.get_combined_minimum_size().y)
		if words != null:
			var font: Font = words.get_theme_font(&"font")
			var px: int = words.get_theme_font_size(&"font_size")
			var rows: int = HudStyle.wrap(words.text, room - taken, font, px).size()
			row_tall = maxf(row_tall, rows * font.get_height(px) + (rows - 1) * words.get_theme_constant(&"line_spacing"))
		tall += maxf(row_tall, part.custom_minimum_size.y)
	return tall + maxi(parts - 1, 0) * about.get_theme_constant(&"separation")


# con-los-dedos: a mouse reads an oficio by passing over it and a finger only by pressing it, so on a
# phone the first tap shows it and the second picks it.
func _on_pressed(id: StringName) -> void:
	if TouchNames.glass() and _touched != id:
		_touched = id
		describe(id)
		heading.text = heading_text if is_locked(id) else Habla.t(AGAIN_HEADING)
		return
	pick(id)


## Keeps `id` as the install's background, says so (`picked`) and closes. A background still closed
## is only described.
func pick(id: StringName) -> void:
	if is_locked(id):
		describe(id)
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
		return
	if not GameState.content.has_entry(CONTENT_TYPE, id):
		return
	if settings != null:
		settings.background_id = id
		settings.save()
	picked.emit(id)
	close()


## la-clave: opens the window where a clave is typed, over this one.
func ask_clave() -> void:
	if clave_screen != null:
		return
	clave_screen = CLAVE_SCENE.instantiate() as ClaveScreen
	add_child(clave_screen)
	MenuLook.hold_behind(%Panel as Control, true)
	clave_screen.chosen.connect(_take_clave)
	clave_screen.closed.connect(_on_clave_closed)


func _on_clave_pressed() -> void:
	if clave == 0:
		ask_clave()
	else:
		_take_clave(0)


func _take_clave(number: int) -> void:
	clave = number
	_show_clave()
	clave_changed.emit(clave)


func _on_clave_closed() -> void:
	if clave_screen == null:
		return
	clave_screen.queue_free()
	clave_screen = null
	MenuLook.hold_behind(%Panel as Control, false)
	clave_button.grab_focus()


func _show_clave() -> void:
	clave_button.visible = takes_clave
	clave_button.text = DROP_TEXT if clave != 0 else CLAVE_TEXT
	clave_line.visible = takes_clave and clave != 0
	clave_line.text = Habla.t(CLAVE_LINE) % Clave.words_of(clave) if clave != 0 else ""


## Closes keeping the background as it is.
func close() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
