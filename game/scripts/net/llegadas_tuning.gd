class_name LlegadasTuning
extends Resource
## el-polizon: what somebody who joins a run already going brings, and what is said of them, as data
## (res://resources/llegadas_tuning.tres).

const PATH: String = "res://resources/llegadas_tuning.tres"

## The islands the party has reached (the first is 1) from which a newcomer brings something.
@export var gift_from_island: int
## What they bring: item id -> units. A raft asks this much more for each player past the first.
@export var gift: Dictionary[StringName, int] = {}
## Spanish then English: the newcomer's own line about it.
@export var gift_line: PackedStringArray = PackedStringArray()
## Spanish and English, as many in each: what the others read, with the newcomer's name for the %s. One
## list for each Llegadas.How.
@export var ashore_es: PackedStringArray = PackedStringArray()
@export var ashore_en: PackedStringArray = PackedStringArray()
@export var aboard_es: PackedStringArray = PackedStringArray()
@export var aboard_en: PackedStringArray = PackedStringArray()
@export var ahead_es: PackedStringArray = PackedStringArray()
@export var ahead_en: PackedStringArray = PackedStringArray()
## Spanish then English: what the newcomer reads, one for each Llegadas.How.
@export var own_ashore: PackedStringArray = PackedStringArray()
@export var own_aboard: PackedStringArray = PackedStringArray()
@export var own_ahead: PackedStringArray = PackedStringArray()

static var _standard: LlegadasTuning


static func standard() -> LlegadasTuning:
	if _standard == null:
		_standard = load(PATH) as LlegadasTuning
	return _standard


## What the others read of `named`, who came `how`; `nth` picks the line, the same on every peer.
func of_them(how: Llegadas.How, nth: int, named: String, locale: String) -> String:
	var english: bool = locale.begins_with("en")
	var lines: PackedStringArray = ashore_en if english else ashore_es
	match how:
		Llegadas.How.ABOARD:
			lines = aboard_en if english else aboard_es
		Llegadas.How.AHEAD:
			lines = ahead_en if english else ahead_es
	return "" if lines.is_empty() else lines[posmod(nth, lines.size())] % named


func of_self(how: Llegadas.How, locale: String) -> String:
	var pair: PackedStringArray = own_ashore
	match how:
		Llegadas.How.ABOARD:
			pair = own_aboard
		Llegadas.How.AHEAD:
			pair = own_ahead
	return in_locale(pair, locale)


static func in_locale(pair: PackedStringArray, locale: String) -> String:
	return "" if pair.size() < 2 else pair[1 if locale.begins_with("en") else 0]
