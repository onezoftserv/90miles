class_name SuertesTuning
extends Resource
## a-quien-le-toca: the times and words of rock, paper, scissors between two players, as data
## (res://resources/suertes_tuning.tres). The script has no numbers of its own.

const PATH: String = "res://resources/suertes_tuning.tres"

## Seconds a dare stands, and before the same player may dare again.
@export var dare_stands_s: float
@export var dare_every_s: float
## Seconds to choose a hand; one not chosen is chance's.
@export var choose_s: float
## Seconds the hands show before the next round, or before what the players say of it.
@export var show_s: float
## A draw is played again until this many rounds.
@export var rounds: int
## The two farther apart than this (tiles) are not playing any more.
@export var apart_tiles: float
## What a game gives each of the two, once in this many seconds.
@export var animo: float
@export var animo_every_s: float
## Spanish then English: rock, paper, scissors.
@export var hands_es: PackedStringArray = PackedStringArray()
@export var hands_en: PackedStringArray = PackedStringArray()
## The dare over the darer's head; what the loser says, and both after the last draw. As many in each language.
@export var dare: PackedStringArray = PackedStringArray()
@export var lost_es: PackedStringArray = PackedStringArray()
@export var lost_en: PackedStringArray = PackedStringArray()
@export var drawn: PackedStringArray = PackedStringArray()

static var _standard: SuertesTuning


static func standard() -> SuertesTuning:
	if _standard == null:
		_standard = load(PATH) as SuertesTuning
	return _standard


## What the row `index` of the pair `es`, `en` says in `locale`; empty for one that is not there.
static func pick(es: PackedStringArray, en: PackedStringArray, index: int, locale: String) -> String:
	var lines: PackedStringArray = en if locale.begins_with("en") else es
	return lines[index] if index >= 0 and index < lines.size() else ""


static func pair(line: PackedStringArray, locale: String) -> String:
	return "" if line.size() < 2 else line[1 if locale.begins_with("en") else 0]
