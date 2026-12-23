class_name RecuerdosScreen
extends Control
## los-recuerdos, la-experiencia: the "Recuerdos" page of the title screen. It shows what carries
## from one run to the next on this install: the Experiencia level and its line, the runs, landings
## and furthest mile, and every keepsake file, opened or not. An opened keepsake is chosen for the
## next run with a press (at most two; a press on a chosen one puts it back), saved in the profile
## at once. A closed one shows how it opens. The list is read from the keepsake files, so a new
## keepsake shows with no script change. Volver and Esc go back; the shell decides where.

## lo-ganado: "Finales" turns the page to the endings: the ones read by name, the others as "¿?", each
## with how it is reached; "Recuerdos" turns it back. The run summary opens this page too.
## las-estampas-guardadas: the focused ending's picture stands over its line (EndingStamp), a read one as
## its place and an unread one as an empty page; the log moves under the names, and what belongs to the
## keepsakes (the level, the record) shows on their side alone.

signal back_requested

## la-bulla: the page turning as it opens or a boost is given back, and the chime of a choice.
const PAGE_SOUND: StringName = &"page_turn"
const PICK_SOUND: StringName = &"keepsake_pick"

const HEADING: String = "Recuerdos"
const LEVEL_LINE: String = "Experiencia %d de %d. %s"
## sin-regalo: under the level, what it eases and how it moves, in the tuning's own numbers.
const EASING_LINE: String = "Sed y hambre −%d%%, %s por isla, la guardia tarda %d s más en volver y, si caes, aguantas %d s más. La balsa pierde %d%% menos con cada golpe y %d%% menos al llegar."
const EASING_ITEMS: String = "coco y madera +%d%%"
const EASING_ITEMS_APART: String = "coco +%d%%, madera +%d%%"
## una-meta-a-tu-alcance: the same for the run summary, without the patrol and the fall.
const EASING_SHORT: String = "La próxima viene más suave: sed y hambre −%d%%, %s por isla, golpes a la balsa −%d%%."
const EASING_NONE: String = "El mar todavía no te afloja nada."
const LEVEL_STEPS: String = "Perder sube %s; llegar baja %s."
## cada-oficio-cumple: a guest's own level eases nothing in somebody else's run.
const LEVEL_OF_HOST: String = "En la partida de otro cuenta el nivel del anfitrión."
const ONE_LEVEL: String = "un nivel"
const LEVELS: String = "%s niveles"
const COUNT_WORDS: PackedStringArray = ["cero", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve"]
## cada-oficio-cumple: the runs that landed, with this player alive or not (the log says which).
const RECORD_LINE: String = "Travesías: %d · Llegaron: %d · Milla más lejana: %d de %d"
## la-bitacora: the creature album's count, after the record.
const ALBUM_PART: String = " · Álbum: %d de %d"
const RECORD_NONE: String = "Todavía no has salido al mar."
## la-herencia: what the next run starts knowing.
const CARRIED_LINE: String = "Lo aprendido: %s"
const TAUGHT_LINE: String = "Recetas aprendidas: %d"
const CHOSEN_MARK: String = "%s  ✓"
## A closed keepsake shows its name dimmed: "(cerrado)" made the list too wide for the page.
const LOCKED_ALPHA: float = 0.5
const HINT_LINE: String = "Cómo se abre: %s"
const NOTE: String = "Escoge hasta %d para la próxima travesía. Ocupan un hueco en el bulto."
const FULL_NOTE: String = "Ya llevas %d. Quita uno para escoger otro."
const NONE_OPEN_NOTE: String = "Todavía no tienes recuerdos. Se abren jugando."
const BACK_TEXT: String = "Volver"
## los-puntos: the points heading, a boost's row and its give-back button.
const POINTS_LINE: String = "Puntos: %d"
const BOOST_TEXT: String = "%s %d/%d"
const REFUND_TEXT: String = "−"
## la-bitacora: the last runs, newest first.
const LOG_HEADING: String = "Bitácora"
const LOG_LANDED: String = "%d · Llegaste en %d días"
const LOG_LOST: String = "%d · Isla %d, día %d · %s"
const LOG_SHOWN: int = 4
const COST_LINE: String = "Cuesta %d puntos. Lo que compras se queda; puedes devolverlo cuando quieras."

## lo-ganado: the endings' side of the page.
const ENDINGS_HEADING: String = "Finales"
const ENDINGS_NOTE: String = "Has leído %d de %d. Los que faltan dicen cómo se llega."
const ENDINGS_ALL_NOTE: String = "Ya los leíste todos."
const UNREAD_NAME: String = "¿?"
const ENDING_READ: String = "Ya lo leíste."
## una-meta-a-tu-alcance: the party landed and this player had died on the way.
const LOG_LANDED_WITHOUT: String = "%d · Tu gente llegó, día %d"
const LOG_LANDED_ONE_DAY: String = "%d · Llegaste en un día"
## A run named after its ending: "5 · Solo, día 4".
const LOG_ENDING: String = "%d · %s, día %d"

## The profile on show (beside the settings file), or null before `show_profile`.
var perfil: Perfil = null
## The keepsake ids on show, top to bottom.
var ids: Array[StringName] = []
## lo-ganado: whether the page shows the endings, and their buttons' ids, top to bottom.
var showing_endings: bool = false
var ending_ids: Array[StringName] = []
## las-estampas-guardadas: the look the player stands in on the endings' pictures ("" for the slot's own);
## whoever opens the page sets it before `show_profile`.
var pinta: String = ""

@onready var heading: Label = %Heading
@onready var level: Label = %Level
@onready var record: Label = %Record
@onready var effect: Label = %Effect
@onready var hint: Label = %Hint
@onready var note: Label = %Note
@onready var back_button: Button = %Back
@onready var points: Label = %Points
@onready var log_label: Label = %Log
@onready var turn_button: Button = %Turn
@onready var stamp: EndingStamp = %Stamp
@onready var endings_log: Label = %EndingsLog
@onready var _endings_side: VBoxContainer = %EndingsSide
@onready var _endings: VBoxContainer = %Endings
@onready var _list: VBoxContainer = %List
@onready var _boosts: VBoxContainer = %Boosts


func _ready() -> void:
	heading.text = HEADING
	back_button.text = BACK_TEXT
	back_button.pressed.connect(back_requested.emit)
	turn_button.pressed.connect(func() -> void: turn_page(not showing_endings))


## Shows `shown` (this install's profile): the level, the record and the keepsakes. The first
## keepsake (or Volver, with none) takes the focus.
func show_profile(shown: Perfil) -> void:
	shown.refresh()
	perfil = shown
	AudioManager.play_sfx(PAGE_SOUND)
	var tuning := Experiencia.tuning()
	level.text = Habla.t(LEVEL_LINE) % [shown.experiencia_level, tuning.max_level, tuning.level_line(shown.experiencia_level, Habla.locale, shown.landings > 0)]
	level.text += "\n" + easing_text(shown.experiencia_level)
	record.text = Habla.t(RECORD_LINE) % [shown.runs, shown.landings, shown.best_mile, Journey.total_miles()] if shown.runs > 0 else RECORD_NONE
	var album_total: int = AlbumKeeper.total_kinds()
	if shown.runs > 0 and not shown.album_seen.is_empty() and album_total > 0:
		record.text += Habla.t(ALBUM_PART) % [mini(shown.album_seen.size(), album_total), album_total]
	var learned := PackedStringArray()
	var carried: String = Herencia.kept_line(Herencia.carried_levels(shown))
	if not carried.is_empty():
		learned.append(Habla.t(CARRIED_LINE) % carried)
	if not shown.taught_recipes.is_empty():
		learned.append(Habla.t(TAUGHT_LINE) % shown.taught_recipes.size())
	if not learned.is_empty():
		record.text += "\n" + " · ".join(learned)
	log_label.text = log_text(shown)
	endings_log.text = log_label.text
	stamp.pinta = pinta
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	ids.clear()
	for keepsake: KeepsakeData in Recuerdos.all():
		ids.append(keepsake.id)
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text = true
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
		buy.clip_text = true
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
	_list_endings()
	turn_page(false)
	_refresh()
	var shown_buttons := buttons()
	if shown_buttons.is_empty():
		back_button.grab_focus()
	else:
		shown_buttons[0].grab_focus()
		describe(ids[0])


# lo-ganado: one button per ending, in the endings' order.
func _list_endings() -> void:
	for child: Node in _endings.get_children():
		_endings.remove_child(child)
		child.queue_free()
	ending_ids = Finales.ids()
	for id: StringName in ending_ids:
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text = true
		var read: bool = perfil != null and perfil.endings.has(String(id))
		button.text = Finales.title(id) if read else UNREAD_NAME
		button.modulate.a = 1.0 if read else LOCKED_ALPHA
		button.focus_entered.connect(describe_ending.bind(id))
		button.mouse_entered.connect(button.grab_focus)
		_endings.add_child(button)


## lo-ganado: the ending buttons, top to bottom (one per id in `ending_ids`).
func ending_buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _endings.get_children():
		if child is Button and not child.is_queued_for_deletion():
			found.append(child as Button)
	return found


## lo-ganado: how ending `id` is reached, and whether it was read.
func describe_ending(id: StringName) -> void:
	effect.text = Finales.hint(id)
	var read: bool = perfil != null and perfil.endings.has(String(id))
	hint.text = ENDING_READ if read else ""
	stamp.show_ending(id, read)


## lo-ganado: turns to the endings, or back to the keepsakes and boosts.
func turn_page(to_endings: bool) -> void:
	var turned: bool = showing_endings != to_endings
	showing_endings = to_endings
	heading.text = ENDINGS_HEADING if to_endings else HEADING
	turn_button.text = HEADING if to_endings else ENDINGS_HEADING
	_list.visible = not to_endings
	_boosts.visible = not to_endings
	_endings_side.visible = to_endings
	stamp.visible = to_endings
	level.visible = not to_endings
	record.visible = not to_endings
	log_label.visible = not to_endings
	if not turned:
		return
	AudioManager.play_sfx(PAGE_SOUND)
	_refresh()
	var first: Array[Button] = ending_buttons() if to_endings else buttons()
	if not first.is_empty():
		first[0].grab_focus()


## sin-regalo: what Experiencia `level` eases, in the tuning's numbers, and how a run moves it:
## "Sed y hambre −9%, coco y madera +75% por isla, ..." at level 3. The shares are the islands'
## own, so the late islands stay thinner than the early ones. cada-oficio-cumple: and whose level counts in
## somebody else's run.
static func easing_text(level: int) -> String:
	var tuning := Experiencia.tuning()
	var at: int = Experiencia.clamp_level(level, tuning)
	var steps: String = Habla.t(LEVEL_STEPS) % [_levels_text(tuning.levels_per_loss), _levels_text(tuning.levels_per_win)] + " " + Habla.t(LEVEL_OF_HOST)
	if at <= 0:
		return Habla.t(EASING_NONE) + " " + steps
	return Habla.t(EASING_LINE) % [_eased_drains(at), _eased_items(at), roundi(Experiencia.patrol_bonus_s(at, tuning)), roundi(Experiencia.downed_bonus_s(at, tuning)),
		_eased_hits(at), roundi((1.0 - Experiencia.raft_wear_factor(at, tuning)) * 100.0)] + " " + steps


## una-meta-a-tu-alcance: what `level` eases, in one short line for the run summary; "" for none.
static func short_easing_text(level: int) -> String:
	var at: int = Experiencia.clamp_level(level, Experiencia.tuning())
	return Habla.t(EASING_SHORT) % [_eased_drains(at), _eased_items(at), _eased_hits(at)] if at > 0 else ""


# How much slower thirst and hunger are at level `at`, in per cent.
static func _eased_drains(at: int) -> int:
	return roundi((1.0 - Experiencia.drain_factor(at, Experiencia.tuning())) * 100.0)


# How much less every hit takes off the raft at level `at`, in per cent.
static func _eased_hits(at: int) -> int:
	return roundi((1.0 - Experiencia.raft_hit_factor(at, Experiencia.tuning())) * 100.0)


# "coco y madera +75%" at level `at`, or each apart when they differ.
static func _eased_items(at: int) -> String:
	var tuning := Experiencia.tuning()
	var nuts: int = roundi(Experiencia.island_share(at, tuning.palm_item_id, tuning) * 100.0)
	var wood: int = roundi(Experiencia.island_share(at, &"driftwood", tuning) * 100.0)
	return Habla.t(EASING_ITEMS) % nuts if nuts == wood else Habla.t(EASING_ITEMS_APART) % [nuts, wood]


static func _levels_text(count: int) -> String:
	if count == 1:
		return Habla.t(ONE_LEVEL)
	return Habla.t(LEVELS) % (Habla.t(COUNT_WORDS[count]) if count >= 0 and count < COUNT_WORDS.size() else str(count))


## The keepsake buttons, top to bottom (one per id in `ids`).
func buttons() -> Array[Button]:
	var found: Array[Button] = []
	for child: Node in _list.get_children():
		if child is Button and not child.is_queued_for_deletion():
			found.append(child as Button)
	return found


## The text of the button for `id`: its name, marked when chosen (a closed one is dimmed instead).
func button_text(id: StringName) -> String:
	var keepsake := Recuerdos.data(id)
	if keepsake == null:
		return ""
	if perfil == null or not perfil.has_keepsake(id):
		return Habla.field(keepsake, "name")
	if perfil.chosen().has(id):
		return CHOSEN_MARK % Habla.field(keepsake, "name")
	return Habla.field(keepsake, "name")


## Shows what `id` does, and how it opens.
func describe(id: StringName) -> void:
	var keepsake := Recuerdos.data(id)
	if keepsake == null:
		return
	var open: bool = perfil != null and perfil.has_keepsake(id)
	effect.text = Habla.field(keepsake, "effect")
	hint.text = Habla.t(HINT_LINE) % Recuerdos.hint_text(keepsake, perfil) if not open else ""


## Chooses `id` for the next run, or puts it back. A closed keepsake, or a third one, is only
## described. Returns whether `id` is chosen now.
func toggle(id: StringName) -> bool:
	describe(id)
	if perfil == null:
		return false
	var was: bool = perfil.chosen().has(id)
	var now: bool = perfil.toggle_chosen(id, Recuerdos.MAX_CHOSEN)
	_refresh()
	if now != was:
		AudioManager.play_sfx(PICK_SOUND)
	if not was and not now and perfil.has_keepsake(id):
		note.text = Habla.t(FULL_NOTE) % Recuerdos.MAX_CHOSEN
	return now


## la-bitacora: the log's text for `shown`: a heading and its last runs, newest first ("" with none).
static func log_text(shown: Perfil) -> String:
	if shown == null or shown.run_log.is_empty():
		return ""
	var lines := PackedStringArray([Habla.t(LOG_HEADING)])
	for entry: Dictionary in shown.run_log.slice(0, LOG_SHOWN):
		var read: String = Finales.title(StringName(entry.get("ending", "")))
		if not read.is_empty():
			lines.append(Habla.t(LOG_ENDING) % [entry["number"], read, entry["days"]])
		elif entry["landed"] and not (entry["end"] as String).is_empty():
			lines.append(Habla.t(LOG_LANDED_WITHOUT) % [entry["number"], entry["days"]])
		elif entry["landed"] and entry["days"] == 1:
			lines.append(Habla.t(LOG_LANDED_ONE_DAY) % entry["number"])
		elif entry["landed"]:
			lines.append(Habla.t(LOG_LANDED) % [entry["number"], entry["days"]])
		else:
			lines.append(Habla.t(LOG_LOST) % [entry["number"], entry["islands"], entry["days"], _ended_by(entry)])
	return "\n".join(lines)


# la-bitacora-en-tu-idioma: what ended a logged run, in the language of now; the word it was written with
# when it kept no id, or one this game no longer has.
static func _ended_by(entry: Dictionary) -> String:
	var cause: StringName = DeathCause.checked(entry.get("died_of", ""), GameState.content, &"")
	if not cause.is_empty():
		return DeathCause.label(cause, GameState.content)
	return Habla.t(entry["end"]) if not (entry["end"] as String).is_empty() else "—"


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
	hint.text = Habla.t(COST_LINE) % t.cost.get(boost, 0)


## los-puntos: buys one rank of `boost` (saved at once). Returns whether it was bought.
func buy_boost(boost: StringName) -> bool:
	describe_boost(boost)
	var bought: bool = Puntos.buy(perfil, boost)
	_refresh()
	if bought:
		AudioManager.play_sfx(PICK_SOUND)
	return bought


## los-puntos: gives one rank of `boost` back for its points. Returns whether one was given back.
func refund_boost(boost: StringName) -> bool:
	describe_boost(boost)
	var given: bool = Puntos.refund(perfil, boost)
	_refresh()
	if given:
		AudioManager.play_sfx(PAGE_SOUND)
	return given


func _refresh() -> void:
	if perfil != null:
		points.text = Habla.t(POINTS_LINE) % perfil.puntos
		var boost_list: Array[StringName] = Puntos.tuning().boosts
		var shown_boosts := boost_buttons()
		for i: int in mini(shown_boosts.size(), boost_list.size()):
			shown_boosts[i].text = boost_text(boost_list[i])
			# lo-ganado: a rank the bank can't pay for yet reads dimmed; one owned never does.
			var reach: bool = Puntos.rank(perfil, boost_list[i]) > 0 or Puntos.can_buy(perfil, boost_list[i])
			shown_boosts[i].modulate.a = 1.0 if reach else LOCKED_ALPHA
	var shown_buttons := buttons()
	for i: int in mini(shown_buttons.size(), ids.size()):
		shown_buttons[i].text = button_text(ids[i])
		var open: bool = perfil != null and perfil.has_keepsake(ids[i])
		shown_buttons[i].modulate.a = 1.0 if open else LOCKED_ALPHA
	if showing_endings:
		var read: int = Finales.seen(perfil)
		note.text = Habla.t(ENDINGS_NOTE) % [read, ending_ids.size()] if read < ending_ids.size() else ENDINGS_ALL_NOTE
		return
	note.text = Habla.t(NOTE) % Recuerdos.MAX_CHOSEN if perfil != null and not perfil.keepsakes.is_empty() else NONE_OPEN_NOTE


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		back_requested.emit()
		if is_inside_tree():
			get_viewport().set_input_as_handled()
