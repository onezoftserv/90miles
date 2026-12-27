class_name CraftList
extends Control
## The workbench crafting list (inventory-hud "Workbench crafting list", "Crafting list contents",
## "Choosing a recipe"; design D2, D7): opened by the local player's interact press on a bench, at
## the left edge above the strip's lines (4,154 to 288,302) on a HUD panel. It never pauses. Its left
## column (con-su-dibujo) lists, sorted by the recipes' list order, then what can be made as it opens (la-lista-entera), then
## Spanish name, every known workbench recipe
## that makes an item and every known build-site recipe whose output is a structure, read from the recipe files and the player's
## crafter, so a new recipe file shows with no script change; the highlighted one lists each input
## and tag as carried/needed, each required tool as "Con qué <tool phrase>" and the speed-up tool as
## "Más rápido con: <a tool that does it>", in the right column, each beside its picture in a slot of the
## strip's: lit for what is carried, dark for what is short. What is carried short is dimmed, the speed-up
## tool never; a workbench row missing anything is dimmed, and a build-site row with nothing of its own in
## the bag, or whose site already lies unfinished (con-algo-en-la-mano). Rows and the highlighted
## recipe's lines stay inside the panel: a list too long for it scrolls, keeping the highlighted
## row on show. The two columns share no line, so moving the highlight never moves a row. The arrows, D-pad up and
## down, the wheel (routed from RunHud) and the pointer move the highlight; interact (E, A) or a
## click chooses. A choice this peer can see is refused (a dimmed row) shows its line and keeps the list open; otherwise the craft request goes to
## the host (`CoopSession.craft`, which starts the craft or places the site) and the list closes.
## It also closes when the player leaves the bench's reach, goes down, lies down to rest or leaves, a screen shows,
## or pause is pressed, which it takes before the pause menu can. While it is open, and until
## interact is let go after it closes, the player's intent carries no interact press
## (`PlayerBody.hud_holds_interact`), so the host never sees a press meant for the list.
## Opened at a raft's work point instead (inventory-hud "Raft work list", island-stop), it is the
## raft's list: a head line with the raft's state, then every known mend and fitting recipe; a row
## the raft cannot take now is dimmed and refused with its reason, and a choice asks the host to
## open that job on the raft (`CoopSession.craft` with the raft's path).

## A craft request went to the host: the recipe and the bench's path in the session.
signal craft_sent(recipe_id: StringName, station_path: NodePath)
signal opened
signal closed

const RECT: Rect2 = HudHoldPanel.RECT
## Lines start inside the panel's edge.
const PADDING: Vector2 = HudHoldPanel.PADDING
const LINE_HEIGHT: float = 10.0
## con-su-dibujo: the names' column, at the normal size and with large letters: the longest name of a recipe
## fits it. The highlighted recipe's own column takes the rest, past a rule in the middle of the gap.
const NAMES_PX: float = 122.0
const LARGE_NAMES_PX: float = 152.0
const COLUMN_GAP_PX: float = 9.0
const FINGER_ROW_PX: float = 24.0
## The bar under the highlighted row reaches this far past its words.
const BAR_PX: float = HudHoldPanel.BAR_PX
## A slot with the picture of what a line names, the space to its words, and between two of them.
const WELL_PX: float = 18.0
const WELL_GAP_PX: float = 4.0
const PART_GAP_PX: float = 1.0
const WELL: StringName = &"HudSlot"
const WELL_SHORT: StringName = &"HudSlotEmpty"
## dicho-a-tiempo: the last line names the keys that move the highlight and make it.
const FOOT_LINES: int = 1
## Lines a column holds inside the panel's padding, over the keys' line, and with large letters.
const PANEL_LINES: int = floori((RECT.size.y - 2.0 * PADDING.y) / LINE_HEIGHT) - FOOT_LINES
const LARGE_PANEL_LINES: int = 12
const DIM: Color = Color(1.0, 1.0, 1.0, 0.5)
const FULL: Color = Color(1.0, 1.0, 1.0, 1.0)
const FOOT: Color = Color(1.0, 1.0, 1.0, 0.7)
## The highlighted row, in the selection's sun yellow; the others keep the theme's label colour.
const HIGHLIGHT: Color = HudStyle.SUN
## la-lista (Don't Starve Together's crafting menu, whose hovered recipe slides out): the highlighted
## row stands this far right of the others.
const NUDGE_PX: float = 2.0
## la-lista: a refused choice shakes its row sideways, one whole-pixel step per frame pair, for
## SHAKE_STEPS.size() steps (DST's head shake when it can't be done).
const SHAKE_STEP_S: float = 1.0 / 30.0
const SHAKE_STEPS: PackedFloat32Array = [-2.0, 2.0, -2.0, 1.0, -1.0, 1.0, 0.0]
## la-lista-entera: the space between a row's words and what its right end says of the recipes past it.
const MORE_GAP_PX: float = 6.0
const MORE_ABOVE: String = "↑ %d"
const MORE_BELOW: String = "↓ %d"
const INTERACT_ACTION: StringName = &"interact"
const UP_ACTION: StringName = &"list_up"
const DOWN_ACTION: StringName = &"list_down"

## The local player, or null.
var body: PlayerBody = null
var session: CoopSession = null
var text: HudText = HudText.load_default()
## The last device the player used, for the keys the last line names; RunHud sets it.
var device: InputLabels.Device = InputLabels.Device.KEYBOARD
## Where a refusal shows; RunHud sets it.
var notice: HudNotice = null
## Whether the HUD takes input now (no pause menu, summary or host-lost screen); RunHud answers.
var input_open: Callable = func() -> bool: return true
var screen_shown: bool = false
## The bench the list is open at, or null.
var bench: Workbench = null
## The raft the list is open at (the raft's list), or null.
var raft: Raft = null
var highlighted: int = 0
var _open: bool = false
# la-lista: the recipe whose row shakes, and the seconds it has shaken; -1: none.
var _shaking: int = -1
var _shake_s: float = 0.0
var _recipes: Array[RecipeData] = []
# The raft's state line and its fittings' lines (two at most), over the rows in the raft's list.
var _heads: Array[Label] = []
# One label per row on show: row label k shows recipe _first_row + k.
var _rows: Array[Label] = []
var _first_row: int = 0
# con-su-dibujo: the highlighted recipe's column: its name beside its picture, then one line and one slot
# per thing it says; a line with no picture hides its slot.
var _title: Label = null
var _title_well: Panel = null
var _details: Array[Label] = []
var _wells: Array[Panel] = []
var _pictures: Dictionary[String, Texture2D] = {}
var _bar: ColorRect = null
var _rule: ColorRect = null
var _foot: Label = null
## The highlighted recipe's words, beside the list.
var note: RecipeNote = RecipeNote.new()
# la-lista-entera: how many recipes lie above the first row on show, and below the last.
var _above: Label = null
var _below: Label = null
# The body whose interact press this list holds, until interact is let go.
var _held_body: PlayerBody = null
# recetas-de-oficio: the oficio of the bound player this list listens to, or null.
var _oficio: Oficio = null

@onready var panel: PanelContainer = $Panel


## Whether the list offers `recipe`: a known workbench recipe that makes an item, or a known
## build-site recipe whose output is a structure (vessels stay with their routes); a site the
## host places by the same rule (`SitePlacer.places`).
static func offers(recipe: RecipeData) -> bool:
	if recipe == null or recipe.availability != RecipeData.Availability.KNOWN:
		return false
	if recipe.build_site:
		return SitePlacer.places(recipe)
	return recipe.station == RecipeData.Station.WORKBENCH and recipe.output_kind == RecipeData.OutputKind.ITEM


## Whether the raft's list offers `recipe`: a known mend or fitting.
static func offers_on_raft(recipe: RecipeData) -> bool:
	return recipe != null and recipe.availability == RecipeData.Availability.KNOWN and Raft.is_job_recipe(recipe)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Runs while the solo pause freezes the run, so a held interact is let go of there too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	# la-ficha-en-grande: with large letters it reaches up to the libreta's card; what the player opened
	# reads over it.
	z_index = 1
	visible = false
	_bar = _strip(HudStyle.BAR)
	_rule = _strip(HudStyle.TRACK)
	add_child(note)


## la-ficha-en-grande: the list's window at the size the words are read at. With large letters it holds
## the same lines, wider and up from over the notice row.
static func window() -> Rect2:
	return HudHoldPanel.window((panel_lines() + FOOT_LINES) * Letra.list_row_px())


static func panel_lines() -> int:
	return LARGE_PANEL_LINES if Letra.is_large() else PANEL_LINES


## con-su-dibujo: how wide the names' column is, and where the highlighted recipe's starts and how wide it is.
static func names_px() -> float:
	return LARGE_NAMES_PX if Letra.is_large() else NAMES_PX


## toca-la-fila: how tall a name's row is: on a phone, as tall as a finger needs.
static func names_row_px() -> float:
	return FINGER_ROW_PX if TouchNames.on else Letra.list_row_px()


## How many names show under `heads` lines of the raft's state.
func rows_on_show(heads: int) -> int:
	return mini(_recipes.size(), floori((panel_lines() - heads) * Letra.list_row_px() / names_row_px()))


## The recipe whose name is at `at` in the HUD, or -1.
func row_at(at: Vector2) -> int:
	for slot: int in _rows.size():
		var row: Label = _rows[slot]
		if row.visible and at.x < sheet_left() and at.y >= row.position.y and at.y < row.position.y + row.size.y:
			return _first_row + slot
	return -1


## Pulls the names `by` rows up; the highlight stays among those on show.
func scroll(by: int) -> void:
	var shown: int = rows_on_show(head_texts().size())
	_first_row = clampi(_first_row + by, 0, _recipes.size() - shown)
	highlight(clampi(highlighted, _first_row, _first_row + shown - 1))
	_show()


static func sheet_left() -> float:
	return window().position.x + PADDING.x + names_px() + COLUMN_GAP_PX


static func sheet_px() -> float:
	return window().end.x - PADDING.x - sheet_left()


## Follows `player` from now on; an open list closes.
func bind(player: PlayerBody, run_session: CoopSession = null) -> void:
	close()
	_let_go()
	body = player
	session = run_session
	_follow_oficio(Oficio.of(player))


# recetas-de-oficio: the notice row says what the bound player learns ("Aprendiste: Calafateo"). The
# list is the HUD's one view of recipes, so the line lives here; an open list is not rebuilt (it
# shows what was known when it opened).
func _follow_oficio(next: Oficio) -> void:
	if is_instance_valid(_oficio) and _oficio.learned.is_connected(_on_recipe_learned):
		_oficio.learned.disconnect(_on_recipe_learned)
	_oficio = next
	if is_instance_valid(_oficio):
		_oficio.learned.connect(_on_recipe_learned)


func _on_recipe_learned(recipe_id: StringName) -> void:
	if notice == null or not is_instance_valid(notice) or not is_instance_valid(body):
		return
	var recipe := body.crafter.recipe_for(recipe_id, false)
	if recipe != null:
		notice.show_line(text.line(&"recipe_learned", _locale()) % recipe.get_display_name(_locale()), HudNotice.AUTO_S, HudNotice.Priority.NEWS)


func set_screen_shown(value: bool) -> void:
	screen_shown = value
	if value:
		close()


func is_open() -> bool:
	return _open


## Opens the list at `at` for the bound player.
func open(at: Workbench) -> void:
	if not is_instance_valid(body) or not is_instance_valid(at) or screen_shown or not input_open.call():
		return
	bench = at
	raft = null
	_recipes = _offered()
	_start()


## Opens the raft's list at `at` (its work point was pressed) for the bound player.
func open_raft(at: Raft) -> void:
	if not is_instance_valid(body) or not is_instance_valid(at) or screen_shown or not input_open.call():
		return
	bench = null
	raft = at
	_recipes = _offered_on_raft()
	_start(_first_to_do())


# a-la-primera: the raft's list opens on the first thing it can still take, not on one it has.
func _first_to_do() -> int:
	for index: int in _recipes.size():
		if not raft.refusal(_recipes[index]) in [&"raft_has_it", &"raft_whole"]:
			return index
	return 0


func _start(row: int = 0) -> void:
	highlighted = row
	_first_row = 0
	_pictures.clear()
	_hold()
	# la-pantalla-responde: it comes from the side it hangs on; it closes at once.
	if not _open:
		HudPop.play(self, HudPop.SLIDE, Vector2.LEFT)
	_open = true
	visible = true
	_show()
	opened.emit()


func close() -> void:
	if not _open:
		return
	_open = false
	_shaking = -1
	visible = false
	bench = null
	raft = null
	closed.emit()


## The raft's list's head lines (its state, then its fittings on up to two lines when it has any);
## none outside it.
func head_texts() -> PackedStringArray:
	var texts: PackedStringArray = []
	for label: Label in _heads:
		if label.visible:
			texts.append(label.text)
	return texts


## Whether a list input counts now: the list is open, the HUD takes input, and no text field is
## being typed in.
func accepts_input() -> bool:
	if not _open or not input_open.call():
		return false
	return get_viewport() == null or not get_viewport().gui_get_focus_owner() is LineEdit


## Moves the highlight one row down (1) or up (-1), wrapping round.
func step(direction: int) -> void:
	if _recipes.is_empty():
		return
	highlight(posmod(highlighted + direction, _recipes.size()))


func highlight(index: int) -> void:
	if index < 0 or index >= _recipes.size() or index == highlighted:
		return
	highlighted = index
	# el-ambiente: a tick as the highlight moves.
	AudioManager.play_sfx(&"ui_tick")
	_show()


## Chooses row `index`: refused with its line, the list staying open, or sent to the host, the
## list closing. Returns whether it was sent.
func choose(index: int) -> bool:
	if not _open or index < 0 or index >= _recipes.size():
		return false
	var recipe := _recipes[index]
	var refusal: StringName = raft.refusal_for(body, recipe) if is_instance_valid(raft) else _bench_refusal(recipe)
	if not refusal.is_empty():
		_shaking = index
		_shake_s = 0.0
		# el-ambiente: the refusal's buzz with the shake.
		AudioManager.play_sfx(InventoryStrip.REFUSE_SOUND)
		if notice != null:
			notice.show_line(text.refusal(refusal, _locale()))
		return false
	var station: Node = bench
	if is_instance_valid(raft):
		station = raft
	var station_path: NodePath = session.get_path_to(station) if is_instance_valid(session) else NodePath()
	if is_instance_valid(session):
		session.craft(recipe.id, station_path)
	craft_sent.emit(recipe.id, station_path)
	close()
	return true


## la-lista: how far right row `index` is drawn now: NUDGE_PX for the highlighted row, plus the
## refusal shake's step.
func row_nudge_px(index: int) -> float:
	var nudge: float = NUDGE_PX if index == highlighted else 0.0
	if index == _shaking:
		nudge += SHAKE_STEPS[mini(floori(_shake_s / SHAKE_STEP_S), SHAKE_STEPS.size() - 1)]
	return nudge


## la-lista: ages the refusal shake by `delta`.
func shake_step(delta: float) -> void:
	if _shaking < 0:
		return
	_shake_s += delta
	if _shake_s >= SHAKE_STEP_S * SHAKE_STEPS.size():
		_shaking = -1


# Why the bench would not take `recipe` now, or "": an item recipe lacks something; a build stands unfinished already,
# or (con-algo-en-la-mano) there is nothing for it in the bag, and all it would leave is an empty site by the bench.
func _bench_refusal(recipe: RecipeData) -> StringName:
	if not recipe.build_site:
		return &"" if body.crafter.can_craft(recipe) else &"missing_materials"
	if has_unfinished_site(recipe.id):
		return &"in_progress"
	return &"" if body.crafter.can_begin(recipe) else &"missing_materials"


## Whether a site of `recipe_id` stands unfinished in the session, as this peer has it.
func has_unfinished_site(recipe_id: StringName) -> bool:
	return is_instance_valid(session) and session.has_unfinished_site(recipe_id)


## How many recipes the list offers, on show or scrolled out of it.
func recipe_count() -> int:
	return _recipes.size()


## The texts of the rows on show, top first.
func row_texts() -> PackedStringArray:
	var texts: PackedStringArray = []
	for label: Label in _rows:
		if label.visible:
			texts.append(label.text)
	return texts


## The label showing recipe `index`, or null while it is scrolled out of the panel.
func row_label(index: int) -> Label:
	var at: int = index - _first_row
	return _rows[at] if at >= 0 and at < _rows.size() and _rows[at].visible else null


## Whether recipe `index`'s row is dimmed: one the bench or the raft refuses, or a raft recipe missing something.
func row_dimmed(index: int) -> bool:
	return index >= 0 and index < _recipes.size() and _is_dimmed(_recipes[index])


## The highlighted recipe's lines: its inputs, tags and tools.
func detail_texts() -> PackedStringArray:
	var texts: PackedStringArray = []
	for label: Label in _details:
		if label.visible:
			texts.append(label.text.replace("\n", " "))
	return texts


## con-su-dibujo: the name over them, "" when its column has no room for it.
func title_text() -> String:
	return _title.text.replace("\n", " ") if _title != null and _title.visible else ""


func detail_dimmed(index: int) -> bool:
	return _details[index].modulate.a < 1.0


# Pause first, before the pause menu's _unhandled_input; then the list's own keys and buttons.
func _input(event: InputEvent) -> void:
	if not _open or event.is_echo() or PlayerInput.is_to_get_up(event, body):
		return
	# Interact first: a player who gave it the gamepad's B chooses with it, and Start closes.
	if not event.is_action_pressed(INTERACT_ACTION) and InputLabels.closes(event):
		close()
		get_viewport().set_input_as_handled()
		return
	if not accepts_input():
		return
	if event.is_action_pressed(UP_ACTION):
		step(-1)
	elif event.is_action_pressed(DOWN_ACTION):
		step(1)
	elif event.is_action_pressed(INTERACT_ACTION):
		choose(highlighted)
	else:
		return
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	shake_step(delta)
	if _open and not _may_stay_open():
		close()
	elif _open:
		_show()
	if _held_body != null and not _open and not Input.is_action_pressed(INTERACT_ACTION):
		_let_go()


func _may_stay_open() -> bool:
	var anchor := _anchor()
	if not is_instance_valid(body) or anchor == null or screen_shown or not input_open.call():
		return false
	# primero-lo-que-pasa: it closes as they lie down, or the press that gets them up would choose in the dark.
	if body.downed or body.left_island or body.rest_state != 0:
		return false
	# From where its press was answered: a raft's jobs answer all along it, not only at their own point.
	return anchor.distance_from(body.global_position) <= PlayerBody.HOLD_REACH_PX


# What the list is open at: the bench's point, or the raft's work point; null once it is gone.
func _anchor() -> Interactable:
	if is_instance_valid(raft):
		return raft.work_point if not raft.is_queued_for_deletion() else null
	return bench.interactable if is_instance_valid(bench) else null


func _hold() -> void:
	if _held_body != body:
		_let_go()
	_held_body = body
	body.hold_interact(self)


func _let_go() -> void:
	if is_instance_valid(_held_body):
		_held_body.release_interact(self)
	_held_body = null


func _offered() -> Array[RecipeData]:
	var found: Array[RecipeData] = []
	for recipe: RecipeData in body.crafter.known_recipes():
		if offers(recipe):
			found.append(recipe)
	# The bench's order: the recipe's `list_order` (the fire, the rain catcher and the ropes first, so the
	# list opens on the fire), then what the player can make now, then the Spanish name. Set as the list
	# opens: nothing changes place under the highlight.
	var ready: Dictionary[StringName, bool] = {}
	for recipe: RecipeData in found:
		ready[recipe.id] = not recipe.build_site and body.crafter.can_craft(recipe)
	found.sort_custom(func(a: RecipeData, b: RecipeData) -> bool:
		if a.list_order != b.list_order:
			return a.list_order < b.list_order
		if ready[a.id] != ready[b.id]:
			return ready[a.id]
		return a.name_es < b.name_es)
	return found


func _offered_on_raft() -> Array[RecipeData]:
	var found: Array[RecipeData] = []
	for recipe: RecipeData in body.crafter.known_recipes():
		# el-ciclon: the raft says which of them it takes at all now (the tie, only before the storm).
		if offers_on_raft(recipe) and (not is_instance_valid(raft) or raft.offers(recipe)):
			found.append(recipe)
	# primero-remienda: a raft that lacks something opens its list on the mend; a whole one, by name.
	# lo-que-se-llevo-el-ciclon: with the hurricane coming the tie goes before all: it is what the goal asks for.
	found.sort_custom(func(a: RecipeData, b: RecipeData) -> bool:
		if _ties_now(a) != _ties_now(b):
			return _ties_now(a)
		if _mends_now(a) != _mends_now(b):
			return _mends_now(a)
		return a.name_es < b.name_es)
	return found


func _ties_now(recipe: RecipeData) -> bool:
	return is_instance_valid(raft) and recipe.output_kind == RecipeData.OutputKind.VESSEL_TIE and not raft.tied


func _mends_now(recipe: RecipeData) -> bool:
	return is_instance_valid(raft) and recipe.output_kind == RecipeData.OutputKind.VESSEL_REPAIR and raft.integrity < raft.max_integrity


# The raft's head line, then the rows, then the highlighted recipe's lines, from the bound player's
# inventory as this peer has it. The rows on show are the window of them that fits beside those
# lines and holds the highlight.
func _show() -> void:
	var locale := _locale()
	var rect: Rect2 = window()
	var line_px: float = Letra.list_row_px()
	panel.position = rect.position
	panel.size = rect.size
	_show_foot(rect, line_px)
	var head_lines: int = _show_head(locale)
	var row_px: float = names_row_px()
	var shown: int = rows_on_show(head_lines)
	_first_row = clampi(_first_row, highlighted - shown + 1, highlighted)
	_first_row = clampi(_first_row, 0, _recipes.size() - shown)
	_rows = _pool(_rows, shown, true)
	var row_width: float = names_px()
	var past: int = _recipes.size() - _first_row - shown
	var top: float = rect.position.y + PADDING.y + head_lines * line_px
	_above = _show_more(_above, MORE_ABOVE, _first_row, top, rect)
	_below = _show_more(_below, MORE_BELOW, past, top + (shown - 1) * row_px, rect)
	_bar.visible = false
	for slot: int in shown:
		var index: int = _first_row + slot
		var recipe := _recipes[index]
		var row := _rows[slot]
		var marked: bool = (slot == 0 and _first_row > 0) or (slot == shown - 1 and past > 0)
		# el-manual "Te tiro un cabo": a lent recipe shows the makes it has left, "Amarre marinero (2)".
		var mark_px: float = 0.0
		if marked:
			mark_px = Letra.width_px((_above if slot == 0 and _first_row > 0 else _below).text) + MORE_GAP_PX
		row.text = Letra.cut(recipe.get_display_name(locale) + Oficio.uses_mark(_oficio, recipe.id), row_width - mark_px)
		_fit(row, row_width)
		row.size.y = row_px
		row.position = Vector2(rect.position.x + PADDING.x + row_nudge_px(index), top + slot * row_px)
		row.modulate = DIM if _is_dimmed(recipe) else FULL
		if index == highlighted:
			row.add_theme_color_override(&"font_color", HIGHLIGHT)
			_bar.visible = true
			_bar.position = Vector2(rect.position.x + PADDING.x - BAR_PX, row.position.y)
			_bar.size = Vector2(row_width + 2.0 * BAR_PX, row_px)
		else:
			row.remove_theme_color_override(&"font_color")
	# la-ficha-del-banco: what the highlighted recipe is and is for.
	note.show_words(_recipes[highlighted].get_description(locale) if not _recipes.is_empty() else "", rect)
	_show_sheet(top, rect.end.y - PADDING.y - FOOT_LINES * line_px)


# con-su-dibujo: the highlighted recipe's column between `top` and `foot`: its picture and name, then what it
# brings and asks for, each beside its picture. The name goes when there is no room for it: its row says it.
func _show_sheet(top: float, foot: float) -> void:
	var lines: Array[Array] = _detail_lines(_recipes[highlighted]) if not _recipes.is_empty() else ([] as Array[Array])
	var left: float = sheet_left()
	var tall: float = 0.0
	for line: Array in lines:
		tall += _part_px(line) + PART_GAP_PX
	_rule.visible = not _recipes.is_empty()
	_rule.position = Vector2(left - ceilf(COLUMN_GAP_PX / 2.0), top)
	_rule.size = Vector2(1.0, foot - top)
	if _title == null:
		_title = Label.new()
		_title_well = _well()
		_ready_label(_title)
	var name_rows: PackedStringArray = Letra.wrap(_recipes[highlighted].get_display_name(_locale()), sheet_px() - WELL_PX - WELL_GAP_PX) if not _recipes.is_empty() else PackedStringArray()
	var head_px: float = maxf(WELL_PX, name_rows.size() * Letra.list_row_px()) + PART_GAP_PX
	_title.visible = not name_rows.is_empty() and tall + head_px <= foot - top
	_title_well.visible = _title.visible
	var at: float = top
	if _title.visible:
		_place_part(_title, _title_well, "\n".join(name_rows), picture_of(_recipes[highlighted]), at, false)
		at += head_px
	_details = _pool(_details, lines.size(), false)
	while _wells.size() < lines.size():
		_wells.append(_well())
	for i: int in _wells.size():
		_wells[i].visible = false
	for i: int in lines.size():
		_place_part(_details[i], _wells[i], "\n".join(_part_rows(lines[i])), lines[i][2], at, lines[i][1])
		at += _part_px(lines[i]) + PART_GAP_PX


# A line's words, broken into the rows the column has room for.
func _part_rows(line: Array) -> PackedStringArray:
	return Letra.wrap(line[0], sheet_px() - _part_indent(line[0], line[2] != null))


# A line with no picture stands under the other lines' words, unless that would cost it a row more.
func _part_indent(words: String, pictured: bool) -> float:
	var beside: float = WELL_PX + WELL_GAP_PX
	if pictured or Letra.wrap(words, sheet_px() - beside).size() == Letra.wrap(words, sheet_px()).size():
		return beside
	return 0.0


func _part_px(line: Array) -> float:
	return maxf(_part_rows(line).size() * Letra.list_row_px(), WELL_PX if line[2] != null else 0.0)


func _place_part(label: Label, well: Panel, words: String, picture: Texture2D, top: float, short: bool) -> void:
	var indent: float = _part_indent(words.replace("\n", " "), picture != null)
	var rows: int = words.count("\n") + 1
	var tall: float = maxf(rows * Letra.list_row_px(), WELL_PX if picture != null else 0.0)
	label.text = words
	Letra.dress(label, true)
	label.size = Vector2(sheet_px() - indent, tall)
	label.position = Vector2(sheet_left() + indent, top)
	label.modulate = DIM if short else FULL
	well.visible = picture != null
	if picture == null:
		return
	well.theme_type_variation = WELL_SHORT if short else WELL
	well.position = Vector2(sheet_left(), top + floorf((tall - WELL_PX) / 2.0))
	well.size = Vector2(WELL_PX, WELL_PX)
	var icon := well.get_child(0) as TextureRect
	icon.texture = picture
	icon.modulate = DIM if short else FULL
	# A picture smaller than a tile stands in the slot's middle, at whole pixels.
	icon.size = picture.get_size()
	icon.position = ((well.size - icon.size) / 2.0).floor()


func _well() -> Panel:
	var well := Panel.new()
	well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.add_child(icon)
	add_child(well)
	return well


func _strip(color: Color) -> ColorRect:
	var strip := ColorRect.new()
	strip.color = color
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.visible = false
	add_child(strip)
	return strip


## con-su-dibujo: the picture of what `recipe` makes: its own, else its item's; null for one with neither.
static func picture_of(recipe: RecipeData) -> Texture2D:
	return recipe.icon if recipe.icon != null else HudText.item_picture(recipe.output_item_id)


## The panel's last line: the keys that move the highlight and choose, for the device in use.
func foot_text() -> String:
	var locale := _locale()
	return text.line(&"craft_foot", locale) % [InputLabels.arrow_label(UP_ACTION, device, text, locale), InputLabels.arrow_label(DOWN_ACTION, device, text, locale), InputLabels.label_for(INTERACT_ACTION, device, text, locale)]


## la-lista-entera: "↑ 2" and "↓ 6" as the list shows them now, "" for an end that is on show.
func more_texts() -> PackedStringArray:
	return PackedStringArray([_above.text if _above != null and _above.visible else "", _below.text if _below != null and _below.visible else ""])


# The mark at the right end of the row at `top`: how many recipes lie past it. None for 0.
func _show_more(label: Label, format: String, count: int, top: float, rect: Rect2) -> Label:
	if label == null:
		label = Label.new()
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.focus_mode = Control.FOCUS_NONE
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)
	label.visible = count > 0
	label.text = format % count
	_fit(label, names_px())
	label.size.y = names_row_px()
	label.position = Vector2(rect.position.x + PADDING.x, top)
	return label


func _show_foot(rect: Rect2, line_px: float) -> void:
	if _foot == null:
		_foot = Label.new()
		_foot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_foot.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
		_foot.focus_mode = Control.FOCUS_NONE
		_foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_foot.modulate = FOOT
		add_child(_foot)
	_foot.text = Letra.cut(foot_text(), rect.size.x - 2.0 * PADDING.x)
	_fit(_foot, rect.size.x - 2.0 * PADDING.x)
	_foot.position = Vector2(rect.position.x + PADDING.x, rect.end.y - PADDING.y - line_px)


# The raft's state line over the rows, and its fittings' line when it has any, in the raft's list
# only; returns the lines they take.
func _show_head(locale: String) -> int:
	var texts: PackedStringArray = []
	var row_width: float = window().size.x - 2.0 * PADDING.x
	if is_instance_valid(raft):
		texts.append(InteractPrompt.raft_state_line(raft, text, locale))
		# cabos-sueltos: four or more fittings wrap onto a second head line, whole.
		texts.append_array(InteractPrompt.raft_fittings_lines(raft, text, locale, row_width))
	while _heads.size() < texts.size():
		var label := Label.new()
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
		label.focus_mode = Control.FOCUS_NONE
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)
		_heads.append(label)
	for i: int in _heads.size():
		_heads[i].visible = i < texts.size()
		if _heads[i].visible:
			_heads[i].text = Letra.cut(texts[i], row_width)
			_heads[i].modulate = FULL if i == 0 else HudStyle.QUIET
			_fit(_heads[i], row_width)
			_heads[i].position = window().position + PADDING + Vector2(0.0, i * Letra.list_row_px())
	return texts.size()


# A row the bench would refuse. primero-el-remiendo: on the raft's list one missing an input or a tool, and one the
# raft cannot take now. On a raft that can sail, a row dimmed only for its materials
# can still be chosen: the job lies on the raft and says what to bring (Raft.refusal_for).
func _is_dimmed(recipe: RecipeData) -> bool:
	if is_instance_valid(raft):
		return not raft.refusal(recipe).is_empty() or not raft.has_all(body, recipe)
	return not _bench_refusal(recipe).is_empty()


# What the player has of item `id` for the list open now.
func _have(id: StringName) -> int:
	return raft.at_hand(body, id) if is_instance_valid(raft) else body.inventory.count_id(id)


# Each line of `recipe` as [text, dimmed, picture]: inputs and tags as carried/needed, tools, the speed-up,
# what comes out of it and how long it takes.
func _detail_lines(recipe: RecipeData) -> Array[Array]:
	var locale := _locale()
	var inventory := body.inventory
	var lines: Array[Array] = []
	var carried_format: String = text.line(&"carried", locale)
	# pa-que-sirve: raft work says what it brings before what it asks for.
	for does: String in RaftWork.does_lines(recipe, raft if is_instance_valid(raft) else null, text, locale):
		lines.append([does, false, null])
	for id: StringName in recipe.inputs:
		var have: int = _have(id)
		lines.append([carried_format % [have, recipe.inputs[id], HudText.item_name(id, locale)], have < recipe.inputs[id], HudText.item_picture(id)])
	for tag: DataEnums.ItemTag in recipe.input_tags:
		var carried: int = inventory.count_tag(tag, true)
		lines.append([carried_format % [carried, recipe.input_tags[tag], text.tag_name(tag, locale)], carried < recipe.input_tags[tag], _found("tag%d" % tag, HudText.tag_picture.bind(tag, inventory))])
	for capability: DataEnums.Capability in recipe.tools:
		lines.append([text.line(&"needs_tool", locale) % text.tool_phrase(capability, locale), inventory.capability_slot(capability) < 0, _found("tool%d" % capability, HudText.tool_picture.bind(capability, inventory))])
	if recipe.fast_tool != DataEnums.Capability.NONE:
		lines.append([text.line(&"faster", locale) % HudText.tool_name(recipe.fast_tool, locale), false, _found("fast%d" % recipe.fast_tool, HudText.tool_picture.bind(recipe.fast_tool))])
	# la-lista-entera: a recipe named for the work ("Torcer soga") says what comes out of it.
	if recipe.output_kind == RecipeData.OutputKind.ITEM and not recipe.build_site and not recipe.output_item_id.is_empty():
		var made: String = HudText.item_name(recipe.output_item_id, locale)
		if made != recipe.get_display_name(locale):
			lines.append([text.line(&"makes", locale) % [recipe.output_count, made], false, null])
	# la-primera-pagina: how long it takes these hands, a fire they build too; not what goes up in stages, which
	# stops and goes on, and shows at its site how far it is.
	# lo-que-cuesta: with why it is that long and what it takes from the body.
	var takes: String = takes_line(recipe, body.crafter, text, locale)
	if not takes.is_empty():
		lines.append([takes, false, null])
	if recipe.work_energy_per_s > 0.0 and body.meters.energy <= SurvivalMeters.EMPTY_EPSILON:
		lines.append([text.line(&"no_strength", locale), true, null])
	return lines


## lo-que-cuesta: "Toma 20 s · Energía -10": the seconds `recipe` takes these hands (and "manos mojás" when that is
## why), then the strength it takes; "" for what is done in a moment and costs nothing. What goes up in stages is
## in no list: its own site says what each stage takes (InteractPrompt.stage_price).
static func takes_line(recipe: RecipeData, crafter: Crafter, words: HudText, locale: String) -> String:
	if recipe.is_staged():
		return ""
	var said := PackedStringArray()
	var seconds: float = crafter.seconds_now(recipe)
	if seconds >= InteractPrompt.SAYS_TIME_S:
		said.append(words.line(&"takes_seconds", locale) % ceili(seconds - 0.01))
		if crafter.wet_hands(recipe):
			said[0] += ", " + words.line(&"hold_wet", locale)
	var price: Vector2 = crafter.price_of(recipe)
	if price.x >= InteractPrompt.SAYS_ENERGY:
		said.append(EffectLine.change(DataEnums.Meter.ENERGY, -price.x, words, locale))
	if price.y >= InteractPrompt.SAYS_ENERGY:
		said.append(EffectLine.change(DataEnums.Meter.THIRST, -price.y, words, locale))
	return EffectLine.SEPARATOR.join(said)


# The picture `find` finds, looked for once each time the list opens: it goes through every item.
func _found(key: String, find: Callable) -> Texture2D:
	if not _pictures.has(key):
		_pictures[key] = find.call()
	return _pictures[key]


# A line as wide as the panel leaves it, at the size the words are read at.
func _fit(label: Label, width: float) -> void:
	Letra.dress(label)
	label.size = Vector2(width, Letra.list_row_px())


func _ready_label(label: Label) -> void:
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	label.focus_mode = Control.FOCUS_NONE
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


# `labels` with exactly `count` shown, made as needed; rows take clicks and the pointer, never focus.
func _pool(labels: Array[Label], count: int, as_rows: bool) -> Array[Label]:
	while labels.size() < count:
		var label := Label.new()
		# Before the label is in the tree: there, a new shape makes the engine look for what is under the mouse.
		label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if as_rows else Control.CURSOR_ARROW
		_ready_label(label)
		if as_rows:
			label.mouse_filter = Control.MOUSE_FILTER_STOP
			var slot: int = labels.size()
			label.mouse_entered.connect(_on_row_pointed.bind(slot))
			label.gui_input.connect(_on_row_input.bind(slot))
		labels.append(label)
	for i: int in labels.size():
		labels[i].visible = i < count
	return labels


# The pointer entered row label `slot`, which shows recipe _first_row + slot.
func _on_row_pointed(slot: int) -> void:
	if accepts_input() and not TouchNames.glass():
		highlight(_first_row + slot)


func _on_row_input(event: InputEvent, slot: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if accepts_input():
		var index: int = _first_row + slot
		# con-los-dedos: a finger is wider than a row, so on a phone the first tap only points at it.
		var pointed: bool = highlighted == index or not TouchNames.glass()
		highlight(index)
		if pointed:
			choose(index)


func _locale() -> String:
	return CoopSession.locale_of(session)
