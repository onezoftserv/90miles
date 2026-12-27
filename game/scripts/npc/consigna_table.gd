class_name ConsignaTable
extends Resource
## las-consignas (island-generation "Painted slogans", "The order and the cache"): every word
## and number of the slogans. One file, game/resources/consignas.tres: which islands carry them,
## how many and how far apart, the slogans, the words round them, and what the cache holds.

const PATH: String = "res://resources/consignas.tres"

@export_group("Where")
## The journey's island numbers (1-based) that carry slogans.
@export var islands: PackedInt32Array = PackedInt32Array()
## How many slogans an island carries (drawn from `slogans` by the island's seed).
@export var per_island: int = 5
## Slogans stand at least this many tiles from the landing and from each other, when the island
## has such cells.
@export var min_landing_tiles: float = 4.0
@export var min_apart_tiles: float = 4.0
## The found note lies this many tiles from the landing, as (min, max).
@export var hint_tiles: Vector2 = Vector2(3.0, 9.0)
## The cache lies this many tiles from the last slogan of the order, as (min, max).
@export var cache_tiles: Vector2 = Vector2(1.0, 3.0)

@export_group("Reading")
## A player must stand within this many tiles of a slogan for the host to count the reading.
@export var reach_tiles: float = 2.5
## The host counts one reading per player in this many seconds.
@export var read_gap_s: float = 0.2

@export_group("Words")
@export var slogans: Array[ConsignaData] = []
## A slogan's sign: the painted words, then the mark (two %s).
@export_multiline var sign_es: String = ""
@export_multiline var sign_en: String = ""
## letra-fresca: the same from the second slogan a player reads in a run (two %s): who paints there was said.
@export_multiline var sign_again_es: String = ""
@export_multiline var sign_again_en: String = ""
## The found note: one %s for the order. The order is said with these, each one %s for a mark
## ("el gallo"): the first, the ones between, the last; joined by `order_join`.
@export_multiline var hint_es: String = ""
@export_multiline var hint_en: String = ""
@export var first_es: String = ""
@export var first_en: String = ""
@export var next_es: String = ""
@export var next_en: String = ""
@export var last_es: String = ""
@export var last_en: String = ""
@export var order_join: String = ", "
## The libreta's entry for a slogan read: the mark ("un gallo"), then the slogan (two %s).
@export var libreta_es: String = ""
@export var libreta_en: String = ""
## lo-que-acaba-de-pasar: the libreta's line for a slogan with another read before it this run.
@export var libreta_again_es: String = ""
@export var libreta_again_en: String = ""
## The libreta's entry when the order is read whole and the cache shows.
@export_multiline var solved_es: String = ""
@export_multiline var solved_en: String = ""

@export_group("Cache")
## What the cache holds, index by index.
@export var loot_ids: Array[StringName] = []
@export var loot_counts: PackedInt32Array = PackedInt32Array()

static var _standard: ConsignaTable = null


## The game's table (loaded on first use, never as an exported default).
static func standard() -> ConsignaTable:
	if _standard == null:
		_standard = load(PATH) as ConsignaTable
		if _standard == null:
			_standard = ConsignaTable.new()
	return _standard


func holds_slogans(index: int) -> bool:
	return islands.has(index) and not slogans.is_empty() and per_island > 0


## The sign's words for slogan `row` in `locale`, as they are painted (the sign says them); letra-fresca: `again`,
## with another read before it this run.
func sign_text(row: int, locale: String, again: bool = false) -> String:
	var slogan := slogans[row]
	var es: String = (sign_again_es if again else sign_es) % [slogan.text_es, slogan.mark_a_es]
	var en: String = (sign_again_en if again else sign_en) % [slogan.text_en, slogan.mark_a_en]
	return Habla.raw(es, en, locale)


## The found note's words in `locale` for the slogans `rows` (table rows, in reading order), as they are written.
func hint_text(rows: PackedInt32Array, locale: String) -> String:
	var parts := PackedStringArray()
	for at: int in rows.size():
		var slogan := slogans[rows[at]]
		var form: String = Habla.raw(first_es, first_en, locale) if at == 0 else (Habla.raw(last_es, last_en, locale) if at == rows.size() - 1 else Habla.raw(next_es, next_en, locale))
		parts.append(form % Habla.raw(slogan.mark_the_es, slogan.mark_the_en, locale))
	return Habla.raw(hint_es, hint_en, locale) % order_join.join(parts)


## The libreta's line for slogan `row`: both languages, as a line the libreta can keep. lo-que-acaba-de-pasar:
## `again`, with another read before it this run, in fewer words.
func libreta_line(row: int, again: bool = false) -> DialogueLineData:
	var slogan := slogans[row]
	var line := DialogueLineData.new()
	line.id = StringName("consigna_%s" % slogan.id)
	line.text_es = (libreta_again_es if again else libreta_es) % [slogan.mark_a_es, slogan.text_es]
	line.text_en = (libreta_again_en if again else libreta_en) % [slogan.mark_a_en, slogan.text_en]
	return line


## The libreta's line for the order read whole.
func solved_line() -> DialogueLineData:
	var line := DialogueLineData.new()
	line.id = &"consignas_solved"
	line.text_es = solved_es
	line.text_en = solved_en
	return line
