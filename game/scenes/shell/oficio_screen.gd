class_name OficioScreen
extends Control
## recetas-de-oficio "Choosing a background": a paper window listing every background file by its
## Spanish name. The focused one shows its description, its skill line, the recipes only it knows
## ("Sabe hacer"), what it starts the run with ("Lleva", oficio-cierto) and its manía; a press (or
## Enter) keeps it in the install's settings, says which one (`picked`) and closes; Esc or "Volver"
## closes keeping the one it had. The list is read from game/resources/backgrounds/, the recipes'
## `backgrounds` and the backgrounds' `starting_items`, so a new background, recipe or kit shows
## with no script change. The choice is sent to the host when the next run starts.
## oficio-cierto: it opens over Ajustes, over the title before a solo run ("Jugar solo" asks it
## first, with START_HEADING) and over the lobby.

## The window is done: the settings are saved (when a background was picked) and it can go.
signal closed
## oficio-cierto: `id` was picked (just before `closed`); a closed window with no pick sends nothing.
signal picked(id: StringName)

const HEADING: String = "Tu oficio"
## oficio-cierto: the heading when the window opens before a solo run.
const START_HEADING: String = "¿Qué oficio llevas?"
const KIT: String = "Lleva: %s"
const KIT_NOTHING: String = "Lleva: lo que tiene puesto"
## One kit entry of more than one unit: "Clavos ×4".
const KIT_COUNT: String = "%s ×%d"
const ITEMS: StringName = &"items"
const BACK_TEXT: String = "Volver"
## con-los-dedos: on a phone, what the heading says once a tap shows an oficio that is not the one kept.
const AGAIN_HEADING: String = "Toca otra vez para elegirlo"
const KNOWS: String = "Sabe hacer: %s"
const KNOWS_NOTHING: String = "Sabe hacer: lo de to' el mundo"
const MANIA: String = "Manía: %s"
const CHOSEN_MARK: String = "%s  ✓"
const LIST_COMMA: String = ", "
## el-recomendado: a background that opens once a run has landed, while it is still closed.
const LOCKED_MARK: String = "%s  (cerrado)"
const LOCKED_LINE: String = "Cerrado. Se abre cuando una travesía tuya llegue al otro lado."
## antes-de-zarpar: what the profile knows of the focused oficio's landings, once any run has landed.
## cada-oficio-cumple: of the runs, because a player who died on the way counts theirs when the party lands.
const LANDED_ONCE: String = "Con este oficio ya llegó un viaje tuyo."
const LANDED_TIMES: String = "Con este oficio ya llegaron %d viajes tuyos."
const NEVER_LANDED: String = "Este todavía no ha visto la Yuma."
const CONTENT_TYPE: StringName = &"backgrounds"
const RECIPES: StringName = &"recipes"

var settings: GameSettings
## The background ids on show, top to bottom.
var ids: Array[StringName] = []
## el-recomendado: the install's profile (beside the settings file), read when the list is shown.
var perfil: Perfil = null
## oficio-cierto: the heading shown (HEADING; START_HEADING before a solo run). Set before `ask`.
var heading_text: String = HEADING
## antes-de-zarpar: the oficio the window opens on, when it is not the saved one (one just won). Set
## before `ask`.
var open_on: StringName = &""
## antes-de-zarpar: the landings made with the focused oficio.
var landings: Label = Label.new()

# On a phone, the oficio on show, which the next tap on it picks.
var _touched: StringName = &""

static var _flag: Texture2D = null

@onready var heading: Label = %Heading
@onready var description: Label = %Description
@onready var skill: Label = %Skill
@onready var knows: Label = %Knows
@onready var kit: Label = %Kit
@onready var mania: Label = %Mania
@onready var back_button: Button = %Back
@onready var _list: VBoxContainer = %List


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
		return first.name_es.naturalnocasecmp_to(second.name_es) < 0)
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
	heading.text = heading_text
	back_button.text = BACK_TEXT
	back_button.pressed.connect(close)
	landings.name = "Landings"
	landings.theme_type_variation = &"PanelLabel"
	landings.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	landings.add_theme_color_override(&"font_color", HudStyle.TRACK)
	mania.add_sibling(landings)


## Shows the backgrounds, the one `source` keeps marked and focused.
func ask(source: GameSettings) -> void:
	settings = source
	heading.text = heading_text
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
		button.text = CHOSEN_MARK % Habla.field(data, "name") if id == saved else Habla.field(data, "name")
		if is_locked(id):
			button.text = Habla.t(LOCKED_MARK) % Habla.field(data, "name")
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_on_pressed.bind(id))
		button.focus_entered.connect(describe.bind(id))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
		if has_landed(id):
			button.icon = landed_flag()
			button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if id == open_on or (focused == null and id == saved):
			focused = button
	if focused == null and _list.get_child_count() > 0:
		focused = _list.get_child(0) as Button
	if focused != null:
		focused.grab_focus()
		describe(ids[focused.get_index()])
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


## antes-de-zarpar: the little red flag beside an oficio that has landed, the same one that stands at the
## best run on the summary's strip.
static func landed_flag() -> Texture2D:
	if _flag == null:
		var image := Image.create_empty(7, 7, false, Image.FORMAT_RGBA8)
		image.fill_rect(Rect2i(0, 0, 1, 7), HudStyle.CREAM)
		image.fill_rect(Rect2i(1, 0, 6, 2), HudStyle.ALERT)
		image.fill_rect(Rect2i(1, 2, 4, 2), HudStyle.ALERT)
		_flag = ImageTexture.create_from_image(image)
	return _flag


## Shows what `id` is: its story, its skill, what only it makes and its manía.
func describe(id: StringName) -> void:
	var data := GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData
	if data == null:
		return
	if is_locked(id):
		description.text = LOCKED_LINE
		skill.text = ""
		knows.text = ""
		kit.text = ""
		mania.text = ""
		landings.text = ""
		return
	description.text = Habla.field(data, "description")
	skill.text = Habla.field(data, "skill_summary")
	knows.text = knows_line(GameState.content, id)
	kit.text = kit_line(GameState.content, id)
	mania.text = Habla.t(MANIA) % Habla.field(data, "mania") if not Habla.field(data, "mania").is_empty() else ""
	landings.text = landings_line(id)


# con-los-dedos: a mouse reads an oficio by passing over it and a finger only by pressing it, so on a
# phone the first tap shows it and the second picks it.
func _on_pressed(id: StringName) -> void:
	if TouchNames.on and _touched != id:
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


## Closes keeping the background as it is.
func close() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
