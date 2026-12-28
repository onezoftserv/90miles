class_name NoteLabel
extends PanelContainer
## The note on the HUD until the reading panel exists (secret-cay "Note on the HUD until the
## reading panel", "Map hint"; design.md decision 8): a HUD panel top-centre under the clock and
## objective rows, as wide as its words (lo-justo) and 360 px at most, its text word-wrapped, shown for the tuning's base time plus a time per
## character, then hidden. It is a HudPanel, so the interact prompt keeps clear of it. The chest
## and the hunt reach every peer's label through `show_in`, each in that peer's language.

## A text went up on this label.
signal shown(text: String)

const GROUP: StringName = &"note_labels"
const POSITION: Vector2 = Vector2(140.0, 46.0)
const WIDTH: float = 360.0

var tuning: SecretTuning = SecretTuning.standard()
## The session whose run this HUD shows, or null.
var session: CoopSession = null
## Seconds the current text stays up.
var time_left_s: float = 0.0

var _covered: bool = false

@onready var label: Label = $Text


## Shows `text_es` or `text_en` on the note label of every HUD bound to `run_session`, in that
## HUD's language (Spanish unless English is set), clean (`soft_es`, `soft_en`) when this install asked
## for soft speech (las-malas-palabras).
static func show_in(run_session: CoopSession, text_es: String, text_en: String, soft_es: String = "", soft_en: String = "") -> void:
	if run_session == null or not run_session.is_inside_tree():
		return
	var english: bool = CoopSession.locale_of(run_session).begins_with("en")
	show_read(run_session, Habla.pick(text_en, soft_en) if english and not text_en.is_empty() else Habla.pick(text_es, soft_es))


## The same with a text that is already read (mijo-y-mija: with a player's name in it, which may be "Socio").
static func show_read(run_session: CoopSession, text: String) -> void:
	if run_session == null or not run_session.is_inside_tree():
		return
	for node: Node in run_session.get_tree().get_nodes_in_group(GROUP):
		var note := node as NoteLabel
		if note != null and note.session == run_session:
			note.show_text(text)


## la-ultima-lectura: whether a HUD bound to `run_session` has `text` up now.
static func shows(run_session: CoopSession, text: String) -> bool:
	return run_session != null and run_session.is_inside_tree() and run_session.get_tree().get_nodes_in_group(GROUP).any(func(node: Node) -> bool:
		var note := node as NoteLabel
		return note != null and note.session == run_session and note.shown_text() == text)


## lo-que-hay-aqui: takes `text` off every HUD bound to `run_session` that has it up: what it asks is past.
static func take_off(run_session: CoopSession, text: String) -> void:
	if run_session == null or not is_instance_valid(run_session) or not run_session.is_inside_tree():
		return
	for node: Node in run_session.get_tree().get_nodes_in_group(GROUP):
		var note := node as NoteLabel
		if note != null and note.session == run_session and note.shown_text() == text:
			note.time_left_s = 0.0
			note.visible = false


func _ready() -> void:
	add_to_group(GROUP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	position = POSITION
	custom_minimum_size = Vector2(WIDTH, 0.0)
	size = Vector2(WIDTH, 0.0)
	visible = false


## Follows `run_session` from now on. el-canal-68: and reads the line of each run flag it sets during
## play (HudText.flag_lines).
func bind(run_session: CoopSession) -> void:
	if session != null and session.run_flag_set_live.is_connected(_on_run_flag_set):
		session.run_flag_set_live.disconnect(_on_run_flag_set)
	session = run_session
	if session != null and not session.run_flag_set_live.is_connected(_on_run_flag_set):
		session.run_flag_set_live.connect(_on_run_flag_set)


## el-canal-68 (coop-networking "A flag's line on every peer"): the line run flag `id` carries, in this
## HUD's language, if it has one.
func line_for_flag(id: StringName) -> String:
	var words := HudText.load_default()
	if words == null:
		return ""
	if LaBalsa.is_built_flag(id):
		return LaBalsa.built_line(session.run_record, CoopSession.locale_of(session))
	return words.flag_line(id, CoopSession.locale_of(session))


func _on_run_flag_set(id: StringName) -> void:
	var text: String = line_for_flag(id)
	if not text.is_empty():
		show_text(text)


## Shows `text` for note_base_s + note_per_char_s per character.
func show_text(text: String) -> void:
	# la-pantalla-responde: a new note pops into its place.
	if text != shown_text():
		HudPop.play(self, HudPop.POP, Vector2.DOWN)
	label.text = text
	time_left_s = tuning.note_base_s + tuning.note_per_char_s * text.length()
	visible = true
	dress()
	shown.emit(text)


## la-letra-al-momento: the note in the letters picked now, for a player who changes them while it is up.
func dress() -> void:
	Letra.dress(label)
	# The label wraps at the panel's inner width, so it is measured at that width before the panel
	# fits its height round it. lo-justo: no wider than its rows need, about the same middle.
	var edges: float = get_theme_stylebox(&"panel").get_minimum_size().x
	var wide: float = Letra.label_px(label.text, WIDTH - edges) + edges
	custom_minimum_size.x = wide
	label.size = Vector2(wide - edges, label.size.y)
	label.update_minimum_size()
	update_minimum_size()
	size = Vector2(wide, get_combined_minimum_size().y)
	position = Vector2(POSITION.x + floorf((WIDTH - wide) / 2.0), POSITION.y + ObjectiveRow.drop_px())


## lo-justo: whether another window (a sign being read) lies over the label: it is not drawn and its time
## stands still, so its words are read once the window leaves.
func cover(value: bool) -> void:
	_covered = value
	# Its own colour is the capture scene's to hide it by (RunHud.set_staged).
	self_modulate.a = 0.0 if value else 1.0
	label.modulate.a = self_modulate.a


## los-menus-contestan: whether another window lies over it now.
func is_covered() -> bool:
	return _covered


## The text on show, or "" while hidden.
func shown_text() -> String:
	return label.text if visible else ""


func _process(delta: float) -> void:
	step(delta)


## Counts the text's time down by `delta` and hides it when it runs out.
func step(delta: float) -> void:
	if not visible:
		return
	# segunda-lectura: a goal that takes a second row meanwhile, or gives it back, moves what stands under it.
	position.y = POSITION.y + ObjectiveRow.drop_px()
	if _covered:
		return
	time_left_s -= delta
	if time_left_s <= 0.0:
		time_left_s = 0.0
		HudGhost.leave(self)
		visible = false
