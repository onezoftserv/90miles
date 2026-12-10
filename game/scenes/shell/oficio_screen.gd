class_name OficioScreen
extends Control
## recetas-de-oficio "Choosing a background": a paper window over Ajustes listing every background
## file by its Spanish name. The focused one shows its description, its skill line, the recipes
## only it knows ("Sabe hacer") and its manía; a press (or Enter) keeps it in the install's
## settings and closes; Esc or "Volver" closes keeping the one it had. The list is read from
## game/resources/backgrounds/ and the recipes' `backgrounds`, so a new background or recipe file
## shows with no script change. The choice is sent to the host when the next run starts.

## The window is done: the settings are saved (when a background was picked) and it can go.
signal closed

const HEADING: String = "Tu oficio"
const BACK_TEXT: String = "Volver"
const KNOWS: String = "Sabe hacer: %s"
const KNOWS_NOTHING: String = "Sabe hacer: lo de to' el mundo"
const MANIA: String = "Manía: %s"
const CHOSEN_MARK: String = "%s  ✓"
const LIST_COMMA: String = ", "
## el-recomendado: a background that opens once a run has landed, while it is still closed.
const LOCKED_MARK: String = "%s  (cerrado)"
const LOCKED_LINE: String = "Cerrado. Se abre cuando una travesía tuya llegue al otro lado."
const CONTENT_TYPE: StringName = &"backgrounds"
const RECIPES: StringName = &"recipes"

var settings: GameSettings
## The background ids on show, top to bottom.
var ids: Array[StringName] = []
## el-recomendado: the install's profile (beside the settings file), read when the list is shown.
var perfil: Perfil = null

@onready var heading: Label = %Heading
@onready var description: Label = %Description
@onready var skill: Label = %Skill
@onready var knows: Label = %Knows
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
		names.append(recipe.name_es)
	return KNOWS % LIST_COMMA.join(names) if not names.is_empty() else KNOWS_NOTHING


func _ready() -> void:
	heading.text = HEADING
	back_button.text = BACK_TEXT
	back_button.pressed.connect(close)


## Shows the backgrounds, the one `source` keeps marked and focused.
func ask(source: GameSettings) -> void:
	settings = source
	perfil = Perfil.load_from(Perfil.path_beside(source.path)) if source != null else null
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	ids = background_ids(GameState.content)
	var focused: Button = null
	for id: StringName in ids:
		var data := GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData
		var button := Button.new()
		button.text = CHOSEN_MARK % data.name_es if id == settings.background_id else data.name_es
		if is_locked(id):
			button.text = LOCKED_MARK % data.name_es
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(pick.bind(id))
		button.focus_entered.connect(describe.bind(id))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
		if id == settings.background_id:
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


## Shows what `id` is: its story, its skill, what only it makes and its manía.
func describe(id: StringName) -> void:
	var data := GameState.content.get_entry(CONTENT_TYPE, id) as BackgroundData
	if data == null:
		return
	if is_locked(id):
		description.text = LOCKED_LINE
		skill.text = ""
		knows.text = ""
		mania.text = ""
		return
	description.text = data.description_es
	skill.text = data.skill_summary_es
	knows.text = knows_line(GameState.content, id)
	mania.text = MANIA % data.mania_es if not data.mania_es.is_empty() else ""


## Keeps `id` as the install's background and closes. A background still closed is only described.
func pick(id: StringName) -> void:
	if is_locked(id):
		describe(id)
		return
	if settings != null and GameState.content.has_entry(CONTENT_TYPE, id):
		settings.background_id = id
		settings.save()
	close()


## Closes keeping the background as it is.
func close() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		close()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
