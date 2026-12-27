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
## las-paginas-claras: what was won since the last look has a badge (NewBadge) and the focus on opening; each
## side counts as looked at once it has shown. A keepsake that can come has a check box, one still closed is
## a pale row with dark letters. A boost says what is missing to pay it, or what giving it back returns.
## lo-visto: "Lo visto" turns it to a third side, the cays and the ways off seen and still to see (LoVistoPage).
## la-vitrina: every row has its picture (RowPicture, VitrinaArt), what is closed as a dark shape; the one looked
## at stands in a glass case over its words; the level, the points and the log's heading are drawn, not only said.
## la-balsa-con-nombre: "La balsa" turns it to a fourth, the names and the things to fly that points buy once
## every boost is bought (BalsaPage); its button has the badge from then until the first one is bought.

signal back_requested
## la-balsa-con-nombre: the raft's page changed what the raft is called or what flies on it (already saved).
signal raft_changed

const ART: VitrinaArt = preload(VitrinaArt.STANDARD_PATH)
## la-vitrina: how large the thing in the case is drawn, in whole pixels of its own.
const CASE_SCALE: float = 2.0
## A keepsake's row, with a check box or without one.
const ROW_PX: float = 19.0

## The four sides of the page. "Finales", "Lo visto" and "La balsa" lead to theirs, and on it to "Recuerdos".
enum PageSide { KEEPSAKES, ENDINGS, SEEN, RAFT }

## la-bulla: the page turning as it opens or a boost is given back, and the chime of a choice.
const PAGE_SOUND: StringName = &"page_turn"
const PICK_SOUND: StringName = &"keepsake_pick"

const HEADING: String = "Recuerdos"
const LEVEL_LINE: String = "Ayuda del mar: %d de %d. %s"
## sin-regalo: under the level, what it eases and how it moves, in the tuning's own numbers.
const EASING_LINE: String = "Sed y hambre −%d%%, %s por isla, la guardia tarda %d s más en volver y, si caes, aguantas %d s más. La balsa pierde %d%% menos con cada golpe y %d%% menos al llegar."
const EASING_ITEMS: String = "coco y madera +%d%%"
const EASING_ITEMS_APART: String = "coco +%d%%, madera +%d%%"
## una-meta-a-tu-alcance: the same for the run summary, without the patrol and the fall.
const EASING_SHORT: String = "La próxima viene más suave: sed y hambre −%d%%, %s por isla, golpes a la balsa −%d%%."
## a-las-claras: the same when the level has not moved.
const EASING_SAME: String = "La próxima viene igual de suave: sed y hambre −%d%%, %s por isla, golpes a la balsa −%d%%."
const EASING_NONE: String = "El mar todavía no te afloja nada."
## a-las-claras: and a run given up or cut short, which is neither. One more row and the page outgrows the screen's edges.
const LEVEL_STEPS: String = "Si pierdes, la ayuda sube %s; si llegas, baja %s; si lo dejas a medias, igual."
## cada-oficio-cumple: a guest's own level eases nothing in somebody else's run.
const LEVEL_OF_HOST: String = "En partida ajena cuenta la ayuda de quien hospeda."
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
## A closed keepsake, an ending not read and a boost out of reach are pale rows: "(cerrado)" made the list
## too wide for the page.
const LOCKED_LOOK: StringName = &"LockedButton"
const CHECK_THEME: StringName = &"CheckBox"
const HINT_LINE: String = "Cómo se abre: %s"
const NOTE: String = "Escoge hasta %d para la próxima travesía. Ocupan un hueco en el bulto."
const FULL_NOTE: String = "Ya llevas %d. Quita uno para escoger otro."
const NONE_OPEN_NOTE: String = "Todavía no tienes recuerdos. Se abren jugando."
const BACK_TEXT: String = "Volver"
## los-puntos: the points heading, a boost's row and its give-back button.
const POINTS_LINE: String = "Puntos: %d"
const POINTS_DONE: String = "Puntos: %d. Ya lo compraste todo."
## la-balsa-con-nombre: every boost bought, and the raft's page still sells.
const POINTS_RAFT: String = "Puntos: %d. Gástalos en la balsa."
## cada-cosa-su-nombre: while they pay for nothing there.
const POINTS_RAFT_SAVE: String = "Puntos: %d. Ve juntando pa' la balsa."
## cada-cosa-su-nombre: both when the bank holds no more.
const POINTS_LINE_FULL: String = "Puntos: %d. No caben más."
const POINTS_RAFT_FULL: String = "Puntos: %d. No caben más: gástalos en la balsa."
const BOOST_TEXT: String = "%s %d/%d"
const REFUND_TEXT: String = "−"
## la-bitacora: the last runs, newest first.
const LOG_HEADING: String = "Bitácora"
const LOG_LANDED: String = "%d · Llegaste en %d días"
const LOG_LOST: String = "%d · Isla %d, día %d · %s"
## ultima-vuelta: as many as LOG_ROWS holds under its heading; it was four, over an empty half of the page.
const LOG_SHOWN: int = 7
## la-vitrina: the most rows the log takes under the glass case, its heading among them, so the page keeps its size;
## the oldest run goes first.
const LOG_ROWS: int = 8
const COST_LINE: String = "Cuesta %d puntos. Lo que compras se queda; puedes devolverlo cuando quieras."
const COST_SHORT: String = "Cuesta %d puntos. Te faltan %d."
const COST_SHORT_ONE: String = "Cuesta %d puntos. Te falta uno."
const COST_OWNED: String = "Ya es tuyo. Con − te devuelven %d puntos."

## lo-ganado: the endings' side of the page.
const ENDINGS_HEADING: String = "Finales"
const SEEN_HEADING: String = "Lo visto"
const RAFT_HEADING: String = "La balsa"
const ENDINGS_NOTE: String = "Has leído %d de %d. Los que faltan dicen cómo se llega."
const ENDINGS_ALL_NOTE: String = "Ya los leíste todos."
const UNREAD_NAME: String = "¿?"
const ENDING_READ: String = "Ya lo leíste."
## una-meta-a-tu-alcance: the party landed and this player had died on the way.
const LOG_LANDED_WITHOUT: String = "%d · Tu gente llegó, día %d"
const LOG_LANDED_ONE_DAY: String = "%d · Llegaste en un día"
## A run named after its ending: "5 · Solo, día 4".
const LOG_ENDING: String = "%d · %s, día %d"
## A landing's length, the one the summary calls the fastest.
const LOG_LENGTH: String = " · %s"

## The profile on show (beside the settings file), or null before `show_profile`.
var perfil: Perfil = null
## The keepsake ids on show, top to bottom.
var ids: Array[StringName] = []
## lo-ganado: the side on show; whether it is the endings, and their buttons' ids, top to bottom.
var side: PageSide = PageSide.KEEPSAKES
var showing_endings: bool:
	get:
		return side == PageSide.ENDINGS
var ending_ids: Array[StringName] = []
## las-estampas-guardadas: the look the player stands in on the endings' pictures ("" for the slot's own);
## whoever opens the page sets it before `show_profile`.
var pinta: String = ""
## mijo-y-mija: and the seat they had, whose own look stands there when they picked none.
var slot: int = 0
## la-vitrina: the room of the log under the glass case, in rows; 0 where it scrolls (FingerMenus).
var log_rows: int = LOG_ROWS:
	set(value):
		log_rows = value
		_say_log()

# la-vitrina: the cells after the level's line and after the points.
var _level_bar: LevelBar = null
var _points_bar: LevelBar = null

# las-paginas-claras: what had not been looked at when each side showed, marked for as long as the page is open.
var _news: Array[StringName] = []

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
@onready var seen_button: Button = %Seen
@onready var seen_page: LoVistoPage = %SeenPage
@onready var raft_button: Button = %RaftSide
@onready var raft_page: BalsaPage = %RaftPage
@onready var stamp: EndingStamp = %Stamp
@onready var endings_log: Label = %EndingsLog
@onready var case_box: Control = %Case
@onready var case_thing: TextureRect = %CaseThing
@onready var _endings_side: VBoxContainer = %EndingsSide
@onready var _endings: VBoxContainer = %Endings
@onready var _list: VBoxContainer = %List
@onready var _boosts: VBoxContainer = %Boosts
@onready var _about: VBoxContainer = %About


func _ready() -> void:
	MenuLook.keep_rows(self)
	heading.text = HEADING
	back_button.text = BACK_TEXT
	back_button.pressed.connect(back_requested.emit)
	_level_bar = LevelBar.small(Experiencia.tuning().max_level)
	_points_bar = LevelBar.small(Puntos.tuning().max_banked)
	AfterWords.put(level, _level_bar)
	AfterWords.put(points, _points_bar)
	for log_shown: Label in [log_label, endings_log]:
		var rule := HSeparator.new()
		AfterWords.put(log_shown, rule, true)
	turn_button.pressed.connect(func() -> void: show_side(PageSide.KEEPSAKES if side == PageSide.ENDINGS else PageSide.ENDINGS))
	seen_button.pressed.connect(func() -> void: show_side(PageSide.KEEPSAKES if side == PageSide.SEEN else PageSide.SEEN))
	raft_button.pressed.connect(func() -> void: show_side(PageSide.KEEPSAKES if side == PageSide.RAFT else PageSide.RAFT))
	raft_page.changed.connect(_refresh)
	raft_page.changed.connect(raft_changed.emit)


## Shows `shown` (this install's profile): the level, the record and the keepsakes. The first
## keepsake (or Volver, with none) takes the focus.
func show_profile(shown: Perfil) -> void:
	shown.refresh()
	perfil = shown
	AudioManager.play_sfx(PAGE_SOUND)
	var tuning := Experiencia.tuning()
	level.text = Habla.t(LEVEL_LINE) % [shown.experiencia_level, tuning.max_level, tuning.level_line(shown.experiencia_level, Habla.locale, shown.landings)]
	level.text += "\n" + easing_text(shown.experiencia_level, shown.landings > 0)
	_level_bar.level = shown.experiencia_level
	record.text = Habla.t(RECORD_LINE) % [shown.runs, shown.landings, shown.best_mile, Journey.total_miles()] if shown.runs > 0 else RECORD_NONE
	var album_total: int = AlbumKeeper.total_kinds()
	if shown.runs > 0 and not shown.album_seen.is_empty() and album_total > 0:
		record.text += Habla.t(ALBUM_PART) % [mini(shown.album_seen.size(), album_total), album_total]
	var learned := PackedStringArray()
	var carried: String = Herencia.raised_line(Herencia.carried_levels(shown))
	if not carried.is_empty():
		learned.append(Habla.t(CARRIED_LINE) % carried)
	if not shown.taught_recipes.is_empty():
		learned.append(Habla.t(TAUGHT_LINE) % shown.taught_recipes.size())
	if not learned.is_empty():
		record.text += "\n" + " · ".join(learned)
	endings_log.text = log_text(shown)
	_say_log()
	stamp.pinta = pinta
	stamp.slot = slot
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	ids.clear()
	for keepsake: KeepsakeData in Recuerdos.all():
		ids.append(keepsake.id)
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		button.clip_text = true
		button.custom_minimum_size.y = ROW_PX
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
		back.pressed.connect(_give_back.bind(boost, buy))
		back.focus_entered.connect(describe_boost.bind(boost))
		row.add_child(buy)
		row.add_child(back)
		_boosts.add_child(row)
	_list_endings()
	seen_page.show_profile(shown)
	raft_page.show_profile(shown)
	_news.clear()
	turn_page(false)
	_look()
	_refresh()
	var first: Button = _first_of(buttons(), ids, perfil.keepsakes)
	if first == null:
		back_button.grab_focus()
	else:
		first.grab_focus()
		describe(ids[buttons().find(first)])


# las-paginas-claras: the side on show has been looked at: what it had to show of new keeps its mark here.
func _look() -> void:
	if perfil == null:
		return
	if side == PageSide.KEEPSAKES or showing_endings:
		_news.append_array(perfil.look_at(ending_ids if showing_endings else ids))
	_mark_news(buttons(), ids)
	_mark_news(ending_buttons(), ending_ids)
	NewBadge.show_on(turn_button, not showing_endings and ending_ids.any(func(id: StringName) -> bool: return perfil.unseen.has(String(id))))


func _mark_news(shown: Array[Button], shown_ids: Array[StringName]) -> void:
	for i: int in mini(shown.size(), shown_ids.size()):
		NewBadge.show_on(shown[i], _news.has(shown_ids[i]))


# las-paginas-claras: where the focus lands: on what is new, else on the first one that is open, else on the
# first. Null for an empty list.
func _first_of(shown: Array[Button], shown_ids: Array[StringName], open: PackedStringArray) -> Button:
	for i: int in shown.size():
		if _news.has(shown_ids[i]):
			return shown[i]
	for i: int in shown.size():
		if open.has(String(shown_ids[i])):
			return shown[i]
	return shown[0] if not shown.is_empty() else null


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
		button.theme_type_variation = &"" if read else LOCKED_LOOK
		button.focus_entered.connect(describe_ending.bind(id))
		if not read:
			button.pressed.connect(refuse)
		button.mouse_entered.connect(button.grab_focus)
		_endings.add_child(button)
		RowPicture.show_on(button, ART.of_ending(id, read))


## recien-llegao: an ending nobody has read, or a cay nobody has seen, is pressed: nothing opens, and no click may say
## it did. On a phone a tap is how its row is read.
static func refuse() -> void:
	if not TouchNames.on:
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)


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
	show_side(PageSide.ENDINGS if to_endings else PageSide.KEEPSAKES)


## lo-visto: turns the page to `to`.
func show_side(to: PageSide) -> void:
	var turned: bool = side != to
	if turned:
		LeafTurn.play($Panel as Control, to < side, 2.0)
	side = to
	heading.text = [HEADING, ENDINGS_HEADING, SEEN_HEADING, RAFT_HEADING][to]
	turn_button.text = HEADING if to == PageSide.ENDINGS else ENDINGS_HEADING
	seen_button.text = HEADING if to == PageSide.SEEN else SEEN_HEADING
	raft_button.text = HEADING if to == PageSide.RAFT else RAFT_HEADING
	turn_button.icon = ART.sides[PageSide.KEEPSAKES if to == PageSide.ENDINGS else PageSide.ENDINGS]
	seen_button.icon = ART.sides[PageSide.KEEPSAKES if to == PageSide.SEEN else PageSide.SEEN]
	raft_button.icon = ART.sides[PageSide.KEEPSAKES if to == PageSide.RAFT else PageSide.RAFT]
	for part: Control in [_list, _boosts, level, record, log_label] as Array[Control]:
		part.visible = to == PageSide.KEEPSAKES
	_endings_side.visible = to == PageSide.ENDINGS
	stamp.visible = to == PageSide.ENDINGS
	case_box.visible = to == PageSide.KEEPSAKES
	_about.visible = to == PageSide.KEEPSAKES or to == PageSide.ENDINGS
	seen_page.visible = to == PageSide.SEEN
	raft_page.visible = to == PageSide.RAFT
	if not turned:
		return
	AudioManager.play_sfx(PAGE_SOUND)
	_look()
	_refresh()
	if to == PageSide.SEEN:
		seen_page.take_focus()
		return
	if to == PageSide.RAFT:
		raft_page.refresh()
		raft_page.take_focus()
		return
	var open: PackedStringArray = PackedStringArray()
	if perfil != null:
		open = perfil.endings if showing_endings else perfil.keepsakes
	var first: Button = _first_of(ending_buttons(), ending_ids, open) if showing_endings else _first_of(buttons(), ids, open)
	if first != null:
		first.grab_focus()


## sin-regalo: what Experiencia `level` eases, in the tuning's numbers, and how a run moves it:
## "Sed y hambre −12%, coco y madera +75% por isla, ..." at level 3. The shares are the islands'
## own, so the late islands stay thinner than the early ones. cada-oficio-cumple: and whose level counts in
## somebody else's run.
## cada-cosa-su-nombre: at level 0, nothing of what the sea has "not yet" done to a player who has `landed`.
static func easing_text(level: int, landed: bool = false) -> String:
	var tuning := Experiencia.tuning()
	var at: int = Experiencia.clamp_level(level, tuning)
	var steps: String = Habla.t(LEVEL_STEPS) % [_levels_text(tuning.levels_per_loss), _levels_text(tuning.levels_per_win)] + " " + Habla.t(LEVEL_OF_HOST)
	if at <= 0:
		return steps if landed else Habla.t(EASING_NONE) + " " + steps
	return Habla.t(EASING_LINE) % [_eased_drains(at), _eased_items(at), roundi(Experiencia.patrol_bonus_s(at, tuning)), roundi(Experiencia.downed_bonus_s(at, tuning)),
		_eased_hits(at), roundi((1.0 - Experiencia.raft_wear_factor(at, tuning)) * 100.0)] + " " + steps


## una-meta-a-tu-alcance: what `level` eases, in one short line for the run summary; "" for none. `same`: it is what
## the run before had too.
static func short_easing_text(level: int, same: bool = false) -> String:
	var at: int = Experiencia.clamp_level(level, Experiencia.tuning())
	return Habla.t(EASING_SAME if same else EASING_SHORT) % [_eased_drains(at), _eased_items(at), _eased_hits(at)] if at > 0 else ""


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


## Shows what `id` does, and how it opens.
func describe(id: StringName) -> void:
	var keepsake := Recuerdos.data(id)
	if keepsake == null:
		return
	var open: bool = perfil != null and perfil.has_keepsake(id)
	effect.text = Habla.field(keepsake, "effect")
	hint.text = Habla.t(HINT_LINE) % Recuerdos.hint_text(keepsake, perfil) if not open else ""
	_stand_in_case(keepsake.sprite, not open)


# la-vitrina: what is looked at stands in the case, its shape alone while it is closed.
func _stand_in_case(thing: Texture2D, shut: bool) -> void:
	case_thing.texture = thing
	case_thing.modulate = Color.BLACK if shut else Color.WHITE
	case_thing.custom_minimum_size = thing.get_size() * CASE_SCALE if thing != null else Vector2.ZERO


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
	else:
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
	if not was and not now and perfil.has_keepsake(id):
		note.text = Habla.t(FULL_NOTE) % Recuerdos.MAX_CHOSEN
	return now


# The log beside the keepsakes, with as many of the last runs as `log_rows` has room for.
func _say_log() -> void:
	if perfil == null or log_label == null:
		return
	# cuarenta-viajes: a run more is worth more than how long one took.
	var fits: Callable = (func(row: String) -> bool: return _rows_in(log_label, row) == 1) if log_rows > 0 else Callable()
	var runs: int = LOG_SHOWN
	log_label.text = log_text(perfil, runs, fits)
	while log_rows > 0 and runs > 1 and _rows_in(log_label) > log_rows:
		runs -= 1
		log_label.text = log_text(perfil, runs, fits)


# How many rows `text` (`label`'s own when none is given) takes at the least width it is given.
static func _rows_in(label: Label, text: String = label.text) -> int:
	var font: Font = label.get_theme_font(&"font")
	var tall: int = label.get_theme_font_size(&"font_size")
	var rows: int = 0
	for row: String in text.split("\n"):
		var paragraph := TextParagraph.new()
		paragraph.width = label.custom_minimum_size.x
		paragraph.add_string(row, font, tall)
		rows += paragraph.get_line_count()
	return rows


## la-bitacora: the log's text for `shown`: a heading and its last `runs`, newest first ("" with none).
## cuarenta-viajes: a landing's row ends with how long it took, while `fits` says that it does (always, with none).
static func log_text(shown: Perfil, runs: int = LOG_SHOWN, fits: Callable = Callable()) -> String:
	if shown == null or shown.run_log.is_empty():
		return ""
	var lines := PackedStringArray([Habla.t(LOG_HEADING)])
	for entry: Dictionary in shown.run_log.slice(0, runs):
		var read: String = Finales.title(StringName(entry.get("ending", "")))
		if not read.is_empty():
			# lo-que-acaba-de-pasar: what the name means in English is on the endings' page; here it would take a row.
			lines.append(Habla.t(LOG_ENDING) % [entry["number"], read.get_slice(" (", 0), entry["days"]])
		elif entry["landed"] and not (entry["end"] as String).is_empty():
			lines.append(Habla.t(LOG_LANDED_WITHOUT) % [entry["number"], entry["days"]])
		elif entry["landed"] and entry["days"] == 1:
			lines.append(Habla.t(LOG_LANDED_ONE_DAY) % entry["number"])
		elif entry["landed"]:
			lines.append(Habla.t(LOG_LANDED) % [entry["number"], entry["days"]])
		else:
			lines.append(Habla.t(LOG_LOST) % [entry["number"], entry["islands"], entry["days"], _ended_by(entry)])
		# cuarenta-viajes: whoever always lands read the same row seven times over.
		if entry["landed"] and (entry["end"] as String).is_empty() and int(entry.get("seconds", 0)) > 0:
			var timed: String = lines[-1] + LOG_LENGTH % SummaryScreen.format_length(entry["seconds"])
			if not fits.is_valid() or fits.call(timed):
				lines[-1] = timed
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


## los-puntos: shows what one rank of `boost` does and what it costs. las-paginas-claras: what is missing to
## pay it, or, with every rank bought, what giving one back returns.
func describe_boost(boost: StringName) -> void:
	var t := Puntos.tuning()
	effect.text = t.effect_of(boost)
	_stand_in_case(ART.of_boost(boost, t, GameState.content), false)
	var cost: int = t.cost.get(boost, 0)
	var missing: int = cost - (perfil.puntos if perfil != null else 0)
	if Puntos.rank(perfil, boost) >= t.max_rank.get(boost, 0):
		hint.text = Habla.t(COST_OWNED) % cost
	elif missing > 1:
		hint.text = Habla.t(COST_SHORT) % [cost, missing]
	elif missing == 1:
		hint.text = Habla.t(COST_SHORT_ONE) % cost
	else:
		hint.text = Habla.t(COST_LINE) % cost


## los-puntos: buys one rank of `boost` (saved at once). Returns whether it was bought.
func buy_boost(boost: StringName) -> bool:
	var bought: bool = Puntos.buy(perfil, boost)
	describe_boost(boost)
	_refresh()
	if bought:
		AudioManager.play_sfx(PICK_SOUND)
	else:
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
	return bought


## los-puntos: gives one rank of `boost` back for its points. Returns whether one was given back.
func refund_boost(boost: StringName) -> bool:
	var given: bool = Puntos.refund(perfil, boost)
	describe_boost(boost)
	_refresh()
	if given:
		AudioManager.play_sfx(PAGE_SOUND)
	else:
		MenuSounds.say(MenuSoundTuning.Said.REFUSED)
	return given


# las-paginas-claras: "−" with nothing left to give back goes out, and the focus stays on its row.
func _give_back(boost: StringName, buy: Button) -> void:
	refund_boost(boost)
	if Puntos.rank(perfil, boost) <= 0:
		buy.grab_focus()


func _refresh() -> void:
	if perfil != null:
		var full: bool = perfil.puntos >= Puntos.tuning().max_banked
		var words: String = POINTS_DONE
		if Puntos.left_to_buy(perfil):
			words = POINTS_LINE_FULL if full else POINTS_LINE
		elif RaftShop.left_to_buy(perfil):
			words = POINTS_RAFT_FULL if full else (POINTS_RAFT if perfil.puntos >= RaftShop.cheapest(perfil) else POINTS_RAFT_SAVE)
		points.text = Habla.t(words) % perfil.puntos
		_points_bar.level = perfil.puntos
		NewBadge.show_on(raft_button, RaftShop.can_start(perfil) and side != PageSide.RAFT)
		var boost_list: Array[StringName] = Puntos.tuning().boosts
		var shown_boosts := boost_buttons()
		for i: int in mini(shown_boosts.size(), boost_list.size()):
			shown_boosts[i].text = boost_text(boost_list[i])
			# lo-ganado: a rank the bank can't pay for yet reads dimmed; one owned never does.
			var owned: bool = Puntos.rank(perfil, boost_list[i]) > 0
			shown_boosts[i].theme_type_variation = &"" if owned or Puntos.can_buy(perfil, boost_list[i]) else LOCKED_LOOK
			RowPicture.show_on(shown_boosts[i], ART.of_boost(boost_list[i], Puntos.tuning(), GameState.content))
			var give_back := shown_boosts[i].get_parent().get_child(1) as Button
			give_back.disabled = not owned
			give_back.focus_mode = Control.FOCUS_ALL if owned else Control.FOCUS_NONE
	var shown_buttons := buttons()
	for i: int in mini(shown_buttons.size(), ids.size()):
		shown_buttons[i].text = Habla.field(Recuerdos.data(ids[i]), "name")
		var open: bool = perfil != null and perfil.has_keepsake(ids[i])
		shown_buttons[i].theme_type_variation = &"" if open else LOCKED_LOOK
		RowPicture.show_on(shown_buttons[i], Recuerdos.data(ids[i]).sprite, not open)
		shown_buttons[i].icon = get_theme_icon(&"checked" if perfil.chosen().has(ids[i]) else &"unchecked", CHECK_THEME) if open else null
	if side == PageSide.SEEN:
		note.text = seen_page.note()
		return
	if side == PageSide.RAFT:
		note.text = raft_page.note()
		return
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
