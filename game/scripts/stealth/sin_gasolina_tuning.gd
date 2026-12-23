class_name SinGasolinaTuning
extends Resource
## sin-gasolina: how long the coast guard keeps a player it rowed away, and what is said, as data
## (res://resources/sin_gasolina_tuning.tres).

const PATH: String = "res://resources/sin_gasolina_tuning.tres"

## Seconds from being rowed away until the coast guard sets them ashore again.
@export var wait_s: float
## They were given water and bread meanwhile: thirst and hunger are at least this once they are ashore.
@export var thirst_to: float
@export var hunger_to: float
## What they are sent off with, the first time on each island: item id to how many.
@export var jabita: Dictionary[StringName, int] = {}
## agua-con-azucar: Spanish then English: what each player of a whole party sent back reads on the beach.
@export var party_line: PackedStringArray = PackedStringArray()
## Spanish then English: what the one who waits reads, with the time left for the %s, and once the time is
## up but nobody can bring them yet.
@export var waiting_line: PackedStringArray = PackedStringArray()
@export var soon_line: PackedStringArray = PackedStringArray()
## Spanish and English, as many in each: what the others read when somebody is rowed away, with their name
## for the %s.
@export var gone_es: PackedStringArray = PackedStringArray()
@export var gone_en: PackedStringArray = PackedStringArray()
## Spanish and English, as many in each: what they read once ashore, and what the others read, with their
## name for the %s.
@export var self_es: PackedStringArray = PackedStringArray()
@export var self_en: PackedStringArray = PackedStringArray()
@export var others_es: PackedStringArray = PackedStringArray()
@export var others_en: PackedStringArray = PackedStringArray()

## Spanish then English: said with the jabita in hand.
@export var jabita_line: PackedStringArray = PackedStringArray()

static var _standard: SinGasolinaTuning


static func standard() -> SinGasolinaTuning:
	if _standard == null:
		_standard = load(PATH) as SinGasolinaTuning
	return _standard


## What the one who waits reads with `left_s` to go.
func of_waiting(left_s: float, locale: String) -> String:
	if left_s <= 0.0:
		return _in_locale(soon_line, locale)
	var seconds: int = ceili(left_s)
	return _in_locale(waiting_line, locale) % ("%d:%02d" % [floori(seconds / 60.0), seconds % 60])


## What the others read when `named` is rowed away; `nth` picks the line, the same on every peer.
func of_gone(nth: int, named: String, locale: String) -> String:
	var line: String = _pick(gone_en if locale.begins_with("en") else gone_es, nth)
	return line if line.is_empty() else line % named


## What they read once ashore; `nth` picks the line.
func of_self(nth: int, locale: String) -> String:
	return _pick(self_en if locale.begins_with("en") else self_es, nth)


## agua-con-azucar: what each player of a party sent back reads, before the line of the jabita.
func of_party(locale: String) -> String:
	return _in_locale(party_line, locale)


## What they read of the jabita, after the line above.
func of_jabita(locale: String) -> String:
	return _in_locale(jabita_line, locale)


## What the others read of `named`; `nth` picks the line, the same on every peer.
func of_them(nth: int, named: String, locale: String) -> String:
	var line: String = _pick(others_en if locale.begins_with("en") else others_es, nth)
	return line if line.is_empty() else line % named


static func _pick(lines: PackedStringArray, nth: int) -> String:
	return "" if lines.is_empty() else lines[posmod(nth, lines.size())]


static func _in_locale(pair: PackedStringArray, locale: String) -> String:
	return "" if pair.size() < 2 else pair[1 if locale.begins_with("en") else 0]
