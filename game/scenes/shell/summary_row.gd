class_name SummaryRow
extends VBoxContainer
## One player's row on the run summary (endings-progression "Cause of death on the run summary"):
## the fate ("Balsero: Murió (sed)"), their nickname and what for (los-nombretes), the Cuban one-liner under it, and, for a death,
## what to do next time (que-no-te-pase), hidden when there is nothing to say. Built in code, like the
## rest of the summary's labels.

var fate: Label
var nickname: Label
var line: Label
var tip: Label


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fate = _make_label("Fate")
	nickname = _make_label("Nickname")
	line = _make_label("Line")
	tip = _make_label("Tip")


## Shows a RunSummary entry: fate, one-liner and tip (each hidden when there is none). `own`: the reader's own row.
func show_entry(entry: Dictionary, own: bool = true) -> void:
	var player_name: String = entry.get("name", GameSettings.DEFAULT_NAME)
	if entry.get("dead", false):
		fate.text = Habla.t("%s: Murió (%s)") % [player_name, entry.get("cause_label", "")]
	elif entry.get("cut", false):
		# aunque-se-caiga: nobody here knows how it ended for them.
		fate.text = Habla.t("%s: Sigue de viaje") % player_name
	else:
		fate.text = Habla.t("%s: Sobrevivió") % player_name
		if entry.has("route"):
			fate.text += Habla.t(" (se fue en: %s)") % entry["route"]
	nickname.text = entry.get("nickname", "")
	nickname.visible = not nickname.text.is_empty()
	line.text = entry.get("line", "")
	line.visible = not line.text.is_empty()
	var advice: String = entry.get("tip", "")
	var lead: String = "Pa' que no te pase otra vez: %s"
	if not own:
		# ese-ya-me-lo-se: it happened to them, not to the reader.
		lead = "Pa' que no te pase a ti: %s"
	elif entry.get("again", false):
		# la-misma-piedra: the run before ended the same way.
		lead = "Otra vez la misma piedra. A ver si con esto: %s"
	set_tip(Habla.t(lead) % advice if not advice.is_empty() else "")


## Shows `text` under the one-liner; an empty text hides the line again.
func set_tip(text: String) -> void:
	tip.text = text
	tip.visible = not text.is_empty()


func _make_label(label_name: String) -> Label:
	var label := Label.new()
	label.name = label_name
	label.theme_type_variation = &"PanelLabel"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if label_name != "Fate":
		label.visible = false
	add_child(label)
	return label
