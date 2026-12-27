class_name ApuntesTable
extends Resource
## apuntes: the numbers and the notes, in game/resources/apuntes.tres. The script has no numbers
## of its own.

const PATH: String = "res://resources/apuntes.tres"

## Seconds a creature must be watched unseen, without a break, to be written down.
@export var watch_s: float = 0.0
## Tiles a creature can be watched from (a row may set its own).
@export var sight_tiles: float = 0.0
## How many notes can be in use at once.
@export var max_in_use: int = 0
## The watcher counts as standing still under this speed, in pixels a second.
@export var still_px_per_s: float = 0.0
## bicho-que-se-ve-venir: seconds, by the player's clock, in which nobody takes notes after they were hurt or swung.
@export var calm_after_s: float = 0.0
## One row per creature kind.
@export var rows: Array[Apunte] = []

@export_group("Drawing")
## lo-chiquito: the scrap of paper over a creature being watched and the pencil that writes on it, the
## scrap's lift over the feet, the line's colour, where on the scrap it starts and how long it gets, and the
## rises and falls of the hand, a pixel a step.
@export var scrap: Texture2D = null
@export var pencil: Texture2D = null
@export var scrap_lift_px: float = 0.0
@export var line_color: Color = Color.BLACK
@export var line_at: Vector2 = Vector2.ZERO
@export var line_px: int = 0
@export var line_hand: PackedInt32Array = PackedInt32Array()
## The perk marks: their size, their lift over the feet and their colours.
@export var mark_px: float = 0.0
@export var mark_lift_px: float = 0.0
@export var mark_color: Color = Color.WHITE
@export var mark_outline: Color = Color.BLACK

static var _standard: ApuntesTable = null


## The game's table, loaded on first use.
static func standard() -> ApuntesTable:
	if _standard == null:
		_standard = load(PATH) as ApuntesTable
	return _standard


func row_for(creature_id: StringName) -> Apunte:
	for row: Apunte in rows:
		if row != null and row.creature_id == creature_id:
			return row
	return null


## Tiles `row`'s kind can be watched from.
func sight_of(row: Apunte) -> float:
	return row.sight_tiles if row != null and row.sight_tiles > 0.0 else sight_tiles


## What is wrong with the table; empty when it is sound.
func problems() -> PackedStringArray:
	var found := PackedStringArray()
	if watch_s <= 0.0 or sight_tiles <= 0.0 or max_in_use <= 0:
		found.append("no watch time, no sight or no room for a note in use")
	if scrap == null or pencil == null or line_px <= 0 or line_hand.is_empty():
		found.append("no paper, no pencil or no line to write")
	var seen: Dictionary[StringName, bool] = {}
	for row: Apunte in rows:
		if row == null or row.creature_id.is_empty() or seen.has(row.creature_id):
			found.append("a row has no creature of its own")
			continue
		seen[row.creature_id] = true
		if row.text_es.is_empty() or row.text_en.is_empty():
			found.append("%s: the entry needs both languages" % row.creature_id)
		if row.perk != Apunte.Perk.NONE and (row.perk_es.is_empty() or row.perk_en.is_empty()):
			found.append("%s: the perk needs its line in both languages" % row.creature_id)
		if row.perk == Apunte.Perk.AWARE_MARK and row.mark_states.is_empty():
			found.append("%s: a mark with no state to show in" % row.creature_id)
	return found
