class_name RecuerdosScreen
extends Control
## los-recuerdos, la-experiencia: the "Recuerdos" page of the title screen. It shows what carries
## from one run to the next on this install: the Experiencia level and its line, the runs, landings
## and furthest island, and every keepsake file, opened or not. An opened keepsake is chosen for the
## next run with a press (at most two; a press on a chosen one puts it back), saved in the profile
## at once. A closed one shows how it opens. The list is read from the keepsake files, so a new
## keepsake shows with no script change. Volver and Esc go back; the shell decides where.

signal back_requested

const HEADING: String = "Recuerdos"
const LEVEL_LINE: String = "Experiencia %d de %d. %s"
const RECORD_LINE: String = "Travesías: %d · Llegaste: %d · Isla más lejana: %d"
const RECORD_NONE: String = "Todavía no has salido al mar."
## la-herencia: what the next run starts knowing.
const CARRIED_LINE: String = "Lo aprendido: %s"
const TAUGHT_LINE: String = "Recetas aprendidas: %d"
const CHOSEN_MARK: String = "%s  ✓"
const LOCKED_MARK: String = "%s  (cerrado)"
const HINT_LINE: String = "Cómo se abre: %s"
const NOTE: String = "Escoge hasta %d para la próxima travesía. Ocupan un hueco en el bulto."
const FULL_NOTE: String = "Ya llevas %d. Quita uno para escoger otro."
const NONE_OPEN_NOTE: String = "Todavía no tienes recuerdos. Se abren jugando."
const BACK_TEXT: String = "Volver"
## los-puntos: the points heading, a boost's row and its give-back button.
const POINTS_LINE: String = "Puntos: %d"
const BOOST_TEXT: String = "%s %d/%d"
const REFUND_TEXT: String = "−"
const COST_LINE: String = "Cuesta %d puntos. Lo que compras se queda; puedes devolverlo cuando quieras."

## The profile on show (beside the settings file), or null before `show_profile`.
var perfil: Perfil = null
## The keepsake ids on show, top to bottom.
var ids: Array[StringName] = []

@onready var heading: Label = %Heading
@onready var level: Label = %Level
@onready var record: Label = %Record
@onready var effect: Label = %Effect
@onready var hint: Label = %Hint
@onready var note: Label = %Note
@onready var back_button: Button = %Back
@onready var points: Label = %Points
@onready var _list: VBoxContainer = %List
@onready var _boosts: VBoxContainer = %Boosts


func _ready() -> void:
	heading.text = HEADING
	back_button.text = BACK_TEXT
	back_button.pressed.connect(back_requested.emit)


## Shows `shown` (this install's profile): the level, the record and the keepsakes. The first
## keepsake (or Volver, with none) takes the focus.
func show_profile(shown: Perfil) -> void:
	perfil = shown
	var tuning := Experiencia.tuning()
	level.text = LEVEL_LINE % [shown.experiencia_level, tuning.max_level, tuning.level_line(shown.experiencia_level)]
	record.text = RECORD_LINE % [shown.runs, shown.landings, shown.best_island] if shown.runs > 0 else RECORD_NONE
	var learned := PackedStringArray()
	var carried: String = Herencia.kept_line(Herencia.carried_levels(shown))
	if not carried.is_empty():
		learned.append(CARRIED_LINE % carried)
	if not shown.taught_recipes.is_empty():
		learned.append(TAUGHT_LINE % shown.taught_recipes.size())
	if not learned.is_empty():
		record.text += "\n" + " · ".join(learned)
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	ids.clear()
	for keepsake: KeepsakeData in Recuerdos.all():
		ids.append(keepsake.id)
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(toggle.bind(keepsake.id))
		button.focus_entered.connect(describe.bind(keepsake.id))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
	for row: Node in _boosts.get_children():
		if row != points:
			_boosts.remove_child(row)
			row.queue_free()
	for boost: StringName in Puntos.tuning().boosts:
		var row := HBoxContainer.new()
		row.name = String(boost)
		var buy := Button.new()
		buy.alignment = HORIZONTAL_ALIGNMENT_LEFT
		buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buy.pressed.connect(buy_boost.bind(boost))
		buy.focus_entered.connect(describe_boost.bind(boost))
		buy.mouse_entered.connect(buy.grab_focus)
		var back := Button.new()
		back.text = REFUND_TEXT
		back.pressed.connect(refund_boost.bind(boost))
		back.focus_entered.connect(describe_boost.bind(boost))
		row.add_child(buy)
		row.add_child(back)
		_boosts.add_child(row)
	_refresh()
	var shown_buttons := buttons()
	if shown_buttons.is_empty():
		back_button.grab_focus()
	else:
		shown_buttons[0].grab_focus()
		describe(ids[0])


## The keepsake buttons, top to bottom (one per id in `ids`).
func buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _list.get_children():
		if child is Button and not child.is_queued_for_deletion():
			found.append(child as Button)
	return found


## The text of the button for `id`: its name, marked when chosen or still closed.
func button_text(id: StringName) -> String:
	var keepsake := Recuerdos.data(id)
	if keepsake == null:
		return ""
	if perfil == null or not perfil.has_keepsake(id):
		return LOCKED_MARK % keepsake.name_es
	if perfil.chosen().has(id):
		return CHOSEN_MARK % keepsake.name_es
	return keepsake.name_es


## Shows what `id` does, and how it opens.
func describe(id: StringName) -> void:
	var keepsake := Recuerdos.data(id)
	if keepsake == null:
		return
	var open: bool = perfil != null and perfil.has_keepsake(id)
	effect.text = keepsake.effect_es
	hint.text = HINT_LINE % keepsake.unlock_hint_es if not open else ""


## Chooses `id` for the next run, or puts it back. A closed keepsake, or a third one, is only
## described. Returns whether `id` is chosen now.
func toggle(id: StringName) -> bool:
	describe(id)
	if perfil == null:
		return false
	var was: bool = perfil.chosen().has(id)
	var now: bool = perfil.toggle_chosen(id, Recuerdos.MAX_CHOSEN)
	_refresh()
	if not was and not now and perfil.has_keepsake(id):
		note.text = FULL_NOTE % Recuerdos.MAX_CHOSEN
	return now


## los-puntos: the buy button of each boost, in table order.
func boost_buttons() -> Array[Button]:
	var found: Array[Button] = []
	for row: Node in _boosts.get_children():
		if row is HBoxContainer and not row.is_queued_for_deletion():
			found.append(row.get_child(0) as Button)
	return found


## los-puntos: the text of `boost`'s button: its name and rank of top.
func boost_text(boost: StringName) -> String:
	var t := Puntos.tuning()
	return BOOST_TEXT % [t.name_of(boost), Puntos.rank(perfil, boost), t.max_rank.get(boost, 0)]


## los-puntos: shows what one rank of `boost` does and what it costs.
func describe_boost(boost: StringName) -> void:
	var t := Puntos.tuning()
	effect.text = t.effect_of(boost)
	hint.text = COST_LINE % t.cost.get(boost, 0)


## los-puntos: buys one rank of `boost` (saved at once). Returns whether it was bought.
func buy_boost(boost: StringName) -> bool:
	describe_boost(boost)
	var bought: bool = Puntos.buy(perfil, boost)
	_refresh()
	return bought


## los-puntos: gives one rank of `boost` back for its points. Returns whether one was given back.
func refund_boost(boost: StringName) -> bool:
	describe_boost(boost)
	var given: bool = Puntos.refund(perfil, boost)
	_refresh()
	return given


func _refresh() -> void:
	if perfil != null:
		points.text = POINTS_LINE % perfil.puntos
		var boost_list: Array[StringName] = Puntos.tuning().boosts
		var shown_boosts := boost_buttons()
		for i: int in mini(shown_boosts.size(), boost_list.size()):
			shown_boosts[i].text = boost_text(boost_list[i])
	var shown_buttons := buttons()
	for i: int in mini(shown_buttons.size(), ids.size()):
		shown_buttons[i].text = button_text(ids[i])
	note.text = NOTE % Recuerdos.MAX_CHOSEN if perfil != null and not perfil.keepsakes.is_empty() else NONE_OPEN_NOTE


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
