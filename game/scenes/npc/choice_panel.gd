class_name ChoicePanel
extends HudHoldPanel
## The choice panel (la-farera, npcs-dialogue "Choices in a talk"): opens on the HUD of the player
## whose talk with a standing NPC ran to a last line that ends with choices. It shows the NPC's name,
## one row per choice that holds for this player (at most three) and the keys. Up and down move the
## highlight, interact asks the host for the highlighted choice and closes, pause closes with nothing
## picked (the question comes back when that line plays again). Nothing here changes the game.

var choices: NpcChoices = null
var npc: NpcData = null
## The talk's last line the choices answer.
var line_id: StringName = &""
var shown: Array[ChoiceData] = []
var highlighted: int = 0


func _init() -> void:
	super()
	name = "ChoicePanel"


## Opens the panel for `of_npc`, who stands at `speaker`, with `picks` for the line `at_line`.
func show_for(of_npc: NpcData, at_line: StringName, picks: Array[ChoiceData], speaker: Node2D) -> bool:
	if of_npc == null or picks.is_empty():
		return false
	npc = of_npc
	line_id = at_line
	shown = picks.slice(0, NpcChoices.MAX_CHOICES)
	highlighted = 0
	return _start(speaker, NpcChoices.REACH_TILES * IslandLayout.TILE)


## How many rows can be chosen.
func choice_count() -> int:
	return shown.size()


## Asks the host for row `index` and closes. Returns whether an ask was sent.
func choose(index: int) -> bool:
	if not _open or choices == null or npc == null or index < 0 or index >= shown.size():
		return false
	choices.send_ask(npc.id, line_id, shown[index].id)
	close()
	return true


## The words of `choice` in `locale` (Spanish when the English is empty).
static func label_of(choice: ChoiceData, locale: String) -> String:
	if choice == null:
		return ""
	return choice.label_en if locale.begins_with("en") and not choice.label_en.is_empty() else choice.label_es


func _move(direction: int) -> void:
	if choice_count() > 0:
		highlighted = posmod(highlighted + direction, choice_count())
		_refresh()


func _choose() -> void:
	choose(highlighted)


func _refresh() -> void:
	if npc == null:
		return
	var row: int = 0
	_set_row(row, text.line(&"choice_head", locale) % npc.get_display_name(locale), true)
	row += 1
	for index: int in shown.size():
		_set_row(row, label_of(shown[index], locale), false, index == highlighted)
		row += 1
	_clear_rows(row)
	_set_row(PANEL_LINES - 1, text.line(&"choice_foot", locale) % [_key(INTERACT_ACTION), _key(PAUSE_ACTION)])
