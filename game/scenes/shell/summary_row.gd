class_name SummaryRow
extends HBoxContainer
## One player's row on the run summary (endings-progression "Cause of death on the run summary"):
## the fate ("Balsero: Murió (sed)"), their nickname and what for (los-nombretes), the Cuban one-liner under
## it, and, for a death,
## what to do next time (que-no-te-pase), hidden when there is nothing to say. Built in code, like the
## rest of the summary's labels.
## en-que-paro: beside the words, the player's own head in a well, lit while they live and dark once they died,
## and what they died of: a dry jug, the shark itself. Drawing only.

const ART: SummaryArt = preload(SummaryArt.STANDARD_PATH)
const RAFT_ROUTE: StringName = &"raft"
## The well's side, and where a 32 px frame goes in it so that the head is in the middle.
const WELL_PX: float = 24.0
const FRAME_AT: Vector2 = Vector2(-4.0, -1.0)
const DEAD_TINT: Color = Color(0.60784314, 0.67843137, 0.71764706)
const RAISED: String = "La Caridad ya te había levantado una vez en este viaje. Los milagros también van por la libreta: uno por cabeza."

var well: Panel = Panel.new()
## The player's figure in the well; null until show_entry was told their look.
var figure: AnimatedSprite2D = null
## What they died of, or the raft they left on.
var end: TextureRect = TextureRect.new()
var fate: Label
var nickname: Label
var line: Label
## cuarenta-viajes: that the medal had already got them up once in this run.
var raised: Label
var tip: Label


var _words: VBoxContainer = VBoxContainer.new()


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override(&"separation", 6)
	well.name = "Well"
	well.clip_contents = true
	# A finger that starts on it moves the list, as anywhere else in the row.
	well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.custom_minimum_size = Vector2(WELL_PX, WELL_PX)
	well.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(well)
	_words.name = "Words"
	_words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_words.add_theme_constant_override(&"separation", 2)
	_words.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_words)
	end.name = "End"
	end.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	end.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	end.custom_minimum_size.y = WELL_PX
	add_child(end)
	# Clear of the list's scroll bar.
	var clear := Control.new()
	clear.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clear)
	fate = _make_label("Fate")
	fate.add_theme_color_override(&"font_color", PrizeRow.TITLE_INK)
	nickname = _make_label("Nickname")
	line = _make_label("Line")
	raised = _make_label("Raised")
	tip = _make_label("Tip")


## Shows a RunSummary entry: fate, one-liner and tip (each hidden when there is none). `look` is the
## player's own ({slot, pinta}, RunSummary.looks); a player who was removed has none and shows a shadow.
## `own`: the reader's own row.
func show_entry(entry: Dictionary, look: Dictionary = {}, own: bool = true) -> void:
	_show_figure(entry.get("dead", false), look)
	_show_end(entry)
	var player_name: String = entry.get("name", GameSettings.DEFAULT_NAME)
	if entry.get("cause", &"") == DeathCause.REMOVED:
		# se-acabo-pa-todos: they went, and their time to come back is over. Nobody saw them die.
		fate.text = Habla.t("%s: Se desconectó") % player_name
	elif entry.get("dead", false):
		fate.text = Habla.t("%s: Murió (%s)") % [player_name, entry.get("cause_label", "")]
	elif entry.get("cut", false):
		# aunque-se-caiga: nobody here knows how it ended for them.
		fate.text = Habla.t("%s: Llegó hasta aquí" if entry.get("left", false) else "%s: Sigue de viaje") % player_name
	else:
		fate.text = Habla.t("%s: Sobrevivió") % player_name
		if entry.has("route"):
			fate.text += Habla.t(" (se fue en: %s)") % entry["route"]
	nickname.text = entry.get("nickname", "")
	nickname.visible = not nickname.text.is_empty()
	line.text = entry.get("line", "")
	line.visible = not line.text.is_empty()
	raised.text = Habla.t(RAISED)
	raised.visible = own and entry.get("dead", false) and entry.get("raised", false)
	var advice: String = entry.get("tip", "")
	var lead: String = "Pa' que no te pase otra vez: %s"
	if not own:
		# ese-ya-me-lo-se: it happened to them, not to the reader.
		lead = "Pa' que no te pase a ti: %s"
	elif entry.get("again", false):
		# la-misma-piedra: the run before ended the same way. cuarenta-viajes: "let's see if this does it" is for
		# advice they have not read.
		lead = "Otra vez la misma piedra. Te lo dije una vez y te lo digo otra: %s" if entry.get("told", false) else "Otra vez la misma piedra. A ver si con esto: %s"
	set_tip(Habla.t(lead) % advice if not advice.is_empty() else "")


## Shows `text` under the one-liner; an empty text hides the line again.
func set_tip(text: String) -> void:
	tip.text = text
	tip.visible = not text.is_empty()


func _show_figure(dead: bool, look: Dictionary) -> void:
	well.theme_type_variation = &"HudSlotSelected" if not dead else &"HudSlot" if look.is_empty() else &"HudSlotEmpty"
	if figure != null:
		figure.queue_free()
	figure = LobbyCrew.figure_of(look.get("slot", 0), look.get("pinta", ""))
	figure.name = "Figure"
	figure.position = FRAME_AT
	well.add_child(figure)
	if dead:
		figure.stop()
		figure.modulate = DEAD_TINT if not look.is_empty() else Color.BLACK


func _show_end(entry: Dictionary) -> void:
	end.texture = null
	if entry.get("dead", false):
		end.texture = ART.end_of(entry.get("cause", &""), GameState.content)
	elif entry.get("route_id", &"") == RAFT_ROUTE:
		end.texture = ART.raft
	end.visible = end.texture != null


func _make_label(label_name: String) -> Label:
	var label := Label.new()
	label.name = label_name
	label.theme_type_variation = &"PanelLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if label_name != "Fate":
		label.visible = false
	HudStyle.keep_rows(label)
	_words.add_child(label)
	return label
